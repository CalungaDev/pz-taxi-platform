import { BadRequestException, ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import {
  ApprovalStatus,
  DriverAvailability,
  PaymentMethod,
  PaymentStatus,
  Prisma,
  RideEventType,
  RideStatus,
  UserRole,
  VehicleStatus
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { PricingService } from '../pricing/pricing.service';
import { PaymentsService } from '../payments/payments.service';
import { CreateRideDto } from './dto/create-ride.dto';
import { EstimateRideDto } from './dto/estimate-ride.dto';
import { CompleteRideDto } from './dto/complete-ride.dto';

const ACTIVE_STATUSES: RideStatus[] = [RideStatus.REQUESTED, RideStatus.ACCEPTED, RideStatus.DRIVER_ARRIVED, RideStatus.IN_PROGRESS];
const PASSENGER_CANCEL_ALLOWED_STATUSES: ReadonlySet<RideStatus> = new Set([
  RideStatus.REQUESTED,
  RideStatus.ACCEPTED,
  RideStatus.DRIVER_ARRIVED
]);
const PUBLIC_USER_SELECT = {
  id: true,
  name: true,
  phone: true,
  email: true,
  role: true,
  status: true
} satisfies Prisma.UserSelect;

@Injectable()
export class RidesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly pricing: PricingService,
    private readonly payments: PaymentsService
  ) {}

  estimate(dto: EstimateRideDto) {
    return this.pricing.estimate(dto);
  }

  async create(passengerId: string, dto: CreateRideDto) {
    const existing = await this.prisma.ride.findFirst({ where: { passengerId, status: { in: ACTIVE_STATUSES } } });
    if (existing) throw new ConflictException('Ja existe uma corrida activa para este passageiro.');

    const estimate = await this.pricing.estimate(dto);
    const ride = await this.prisma.ride.create({
      data: {
        passengerId,
        category: dto.category,
        pickupAddress: dto.pickupAddress,
        pickupLat: dto.pickupLat,
        pickupLng: dto.pickupLng,
        destinationAddress: dto.destinationAddress,
        destinationLat: dto.destinationLat,
        destinationLng: dto.destinationLng,
        distanceKm: estimate.distanceKm,
        durationMinutes: estimate.durationMinutes,
        estimatedPrice: estimate.estimatedPrice,
        paymentMethod: dto.paymentMethod,
        paymentStatus: 'PENDING',
        passengerNote: dto.passengerNote,
        events: { create: { type: RideEventType.REQUESTED, actorId: passengerId } }
      }
    });

    await this.payments.createPendingPayment({
      rideId: ride.id,
      method: ride.paymentMethod,
      amount: Number(ride.estimatedPrice),
      payerUserId: passengerId
    });

    return this.findById(ride.id);
  }

  async active(userId: string, role: UserRole) {
    let ride = null;

    if (role === UserRole.DRIVER) {
      const driver = await this.prisma.driver.findUnique({ where: { userId } });
      ride = await this.prisma.ride.findFirst({ where: { driverId: driver?.id, status: { in: ACTIVE_STATUSES } }, include: this.includeFull() });
    } else {
      ride = await this.prisma.ride.findFirst({ where: { passengerId: userId, status: { in: ACTIVE_STATUSES } }, include: this.includeFull() });
    }

    return { ride };
  }

  async history(userId: string, role: UserRole) {
    if (role === UserRole.DRIVER) {
      const driver = await this.prisma.driver.findUnique({ where: { userId } });
      return this.prisma.ride.findMany({ where: { driverId: driver?.id }, orderBy: { createdAt: 'desc' }, take: 50, include: this.includeFull() });
    }

    return this.prisma.ride.findMany({ where: { passengerId: userId }, orderBy: { createdAt: 'desc' }, take: 50, include: this.includeFull() });
  }

  async cancelByPassenger(passengerId: string, rideId: string, reason?: string) {
    const ride = await this.requireRide(rideId);

    if (ride.passengerId !== passengerId) {
      throw new ForbiddenException('Sem permissao para cancelar esta corrida.');
    }

    if (!PASSENGER_CANCEL_ALLOWED_STATUSES.has(ride.status)) {
      throw new ConflictException('Corrida nao pode ser cancelada neste estado.');
    }

    const updatedRide = await this.prisma.$transaction(async (tx) => {
      const cancelled = await tx.ride.update({
        where: { id: rideId },
        data: {
          status: RideStatus.CANCELLED,
          cancelReason: reason,
          cancelledAt: new Date(),
          paymentStatus: 'CANCELLED',
          events: { create: { type: RideEventType.CANCELLED, actorId: passengerId, payload: { reason } } }
        },
        include: this.includeFull()
      });

      await tx.payment.update({ where: { rideId }, data: { status: 'CANCELLED' } }).catch(() => null);

      if (ride.driverId) {
        await tx.driver.update({ where: { id: ride.driverId }, data: { availability: DriverAvailability.ONLINE } });
      }
      if (ride.vehicleId) {
        await tx.vehicle.update({ where: { id: ride.vehicleId }, data: { status: VehicleStatus.AVAILABLE } });
      }

      return cancelled;
    });

    return updatedRide;
  }

  async accept(driverUserId: string, rideId: string) {
    const driver = await this.prisma.driver.findUnique({
      where: { userId: driverUserId },
      include: { vehicles: { where: { status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED }, take: 1 } }
    });

    if (!driver || driver.approvalStatus !== ApprovalStatus.APPROVED || driver.availability !== DriverAvailability.ONLINE) {
      throw new ForbiddenException('Motorista nao esta autorizado ou disponivel para aceitar corridas.');
    }

    if (!driver.vehicles[0]) {
      throw new ForbiddenException('Motorista nao possui viatura disponivel para aceitar corrida.');
    }

    const ride = await this.requireRide(rideId);
    if (ride.status !== RideStatus.REQUESTED) throw new ConflictException('Corrida nao esta disponivel para aceite.');

    return this.prisma.$transaction(async (tx) => {
      await tx.driver.update({ where: { id: driver.id }, data: { availability: DriverAvailability.ON_TRIP } });
      await tx.vehicle.update({ where: { id: driver.vehicles[0].id }, data: { status: VehicleStatus.IN_USE } });

      return tx.ride.update({
        where: { id: rideId },
        data: {
          driverId: driver.id,
          vehicleId: driver.vehicles[0].id,
          status: RideStatus.ACCEPTED,
          acceptedAt: new Date(),
          events: { create: [{ type: RideEventType.DRIVER_ASSIGNED, actorId: driverUserId }, { type: RideEventType.ACCEPTED, actorId: driverUserId }] }
        },
        include: this.includeFull()
      });
    });
  }

  async driverArrived(driverUserId: string, rideId: string) {
    return this.transitionForDriver(driverUserId, rideId, RideStatus.ACCEPTED, RideStatus.DRIVER_ARRIVED, RideEventType.DRIVER_ARRIVED, {
      driverArrivedAt: new Date()
    });
  }

  async start(driverUserId: string, rideId: string) {
    return this.transitionForDriver(driverUserId, rideId, RideStatus.DRIVER_ARRIVED, RideStatus.IN_PROGRESS, RideEventType.STARTED, {
      startedAt: new Date()
    });
  }

  async complete(driverUserId: string, rideId: string, dto: CompleteRideDto) {
    const ride = await this.requireRide(rideId);
    if (ride.status !== RideStatus.IN_PROGRESS) {
      throw new ConflictException(`Transicao invalida: ${ride.status} -> ${RideStatus.COMPLETED}.`);
    }

    const driver = await this.prisma.driver.findUnique({ where: { userId: driverUserId } });
    if (!driver || ride.driverId !== driver.id) {
      throw new ForbiddenException('Motorista nao autorizado para esta corrida.');
    }

    const nextPaymentStatus =
      dto.paymentMethod === PaymentMethod.CASH
        ? PaymentStatus.PAID_CONFIRMED_BY_DRIVER
        : PaymentStatus.PENDING_CONFIRMATION;

    await this.prisma.$transaction(async (tx) => {
      await tx.ride.update({
        where: { id: rideId },
        data: {
          status: RideStatus.COMPLETED,
          completedAt: new Date(),
          finalPrice: ride.estimatedPrice,
          paymentMethod: dto.paymentMethod,
          paymentStatus: nextPaymentStatus,
          events: { create: { type: RideEventType.COMPLETED, actorId: driverUserId } }
        }
      });

      await tx.payment.update({
        where: { rideId },
        data: {
          method: dto.paymentMethod,
          status: nextPaymentStatus,
          externalReference: dto.externalReference,
          confirmedAt: dto.paymentMethod === PaymentMethod.CASH ? new Date() : null
        }
      });

      if (ride.driverId) {
        await tx.driver.update({
          where: { id: ride.driverId },
          data: { availability: DriverAvailability.ONLINE, totalTrips: { increment: 1 } }
        });
      }
      if (ride.vehicleId) {
        await tx.vehicle.update({ where: { id: ride.vehicleId }, data: { status: VehicleStatus.AVAILABLE } });
      }
    });

    return this.findById(rideId);
  }

  private async transitionForDriver(
    driverUserId: string,
    rideId: string,
    from: RideStatus,
    to: RideStatus,
    event: RideEventType,
    extra: Record<string, unknown>
  ) {
    const ride = await this.requireRide(rideId);
    if (ride.status !== from) throw new ConflictException(`Transicao invalida: ${ride.status} -> ${to}.`);

    const driver = await this.prisma.driver.findUnique({ where: { userId: driverUserId } });
    if (!driver || ride.driverId !== driver.id) {
      throw new ForbiddenException('Motorista nao autorizado para esta corrida.');
    }

    return this.prisma.ride.update({
      where: { id: rideId },
      data: { status: to, ...extra, events: { create: { type: event, actorId: driverUserId } } },
      include: this.includeFull()
    });
  }

  private async requireRide(id: string) {
    const ride = await this.prisma.ride.findUnique({ where: { id } });
    if (!ride) throw new NotFoundException('Corrida nao encontrada.');
    return ride;
  }

  private findById(id: string) {
    return this.prisma.ride.findUnique({ where: { id }, include: this.includeFull() });
  }

  private includeFull() {
    return {
      passenger: { select: PUBLIC_USER_SELECT },
      driver: {
        select: {
          id: true,
          userId: true,
          driverType: true,
          approvalStatus: true,
          availability: true,
          rating: true,
          totalTrips: true,
          commissionRate: true,
          currentLat: true,
          currentLng: true,
          createdAt: true,
          updatedAt: true,
          user: { select: PUBLIC_USER_SELECT }
        }
      },
      vehicle: true,
      payment: true,
      events: true
    } as const;
  }
}
