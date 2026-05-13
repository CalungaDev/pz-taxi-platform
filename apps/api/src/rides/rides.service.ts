import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { DriverAvailability, PaymentStatus, RideEventType, RideStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { PricingService } from '../pricing/pricing.service';
import { PaymentsService } from '../payments/payments.service';
import { CreateRideDto } from './dto/create-ride.dto';
import { EstimateRideDto } from '../pricing/dto/estimate-ride.dto';

const ACTIVE_STATUSES: RideStatus[] = [RideStatus.REQUESTED, RideStatus.ACCEPTED, RideStatus.DRIVER_ARRIVED, RideStatus.IN_PROGRESS];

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
    if (existing) throw new BadRequestException('Já existe uma corrida activa para este passageiro.');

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
        paymentMethod: dto.paymentMethod ?? 'CASH',
        events: { create: { type: RideEventType.REQUESTED, actorId: passengerId } }
      }
    });

    await this.payments.createPendingPayment({ rideId: ride.id, method: ride.paymentMethod, amount: Number(ride.estimatedPrice), payerUserId: passengerId });
    return this.findById(ride.id);
  }

  async active(userId: string, role: string) {
    if (role === 'DRIVER') {
      const driver = await this.prisma.driver.findUnique({ where: { userId } });
      return this.prisma.ride.findFirst({ where: { driverId: driver?.id, status: { in: ACTIVE_STATUSES } }, include: this.includeFull() });
    }
    return this.prisma.ride.findFirst({ where: { passengerId: userId, status: { in: ACTIVE_STATUSES } }, include: this.includeFull() });
  }

  async history(userId: string, role: string) {
    if (role === 'DRIVER') {
      const driver = await this.prisma.driver.findUnique({ where: { userId } });
      return this.prisma.ride.findMany({ where: { driverId: driver?.id }, orderBy: { createdAt: 'desc' }, take: 50, include: this.includeFull() });
    }
    return this.prisma.ride.findMany({ where: { passengerId: userId }, orderBy: { createdAt: 'desc' }, take: 50, include: this.includeFull() });
  }

  async cancel(actorId: string, rideId: string, reason?: string) {
    const ride = await this.requireRide(rideId);
    if (ride.status === RideStatus.COMPLETED || ride.status === RideStatus.CANCELLED) throw new BadRequestException('Corrida não pode ser cancelada neste estado.');
    return this.prisma.ride.update({
      where: { id: rideId },
      data: { status: RideStatus.CANCELLED, cancelReason: reason, cancelledAt: new Date(), events: { create: { type: RideEventType.CANCELLED, actorId, payload: { reason } } } },
      include: this.includeFull()
    });
  }

  async accept(driverUserId: string, rideId: string) {
    const driver = await this.prisma.driver.findUnique({ where: { userId: driverUserId }, include: { vehicles: { where: { status: 'AVAILABLE' }, take: 1 } } });
    if (!driver) throw new NotFoundException('Motorista não encontrado.');
    const ride = await this.requireRide(rideId);
    if (ride.status !== RideStatus.REQUESTED) throw new BadRequestException('Corrida já não está disponível.');

    return this.prisma.$transaction(async (tx) => {
      await tx.driver.update({ where: { id: driver.id }, data: { availability: DriverAvailability.ON_TRIP } });
      if (driver.vehicles[0]) await tx.vehicle.update({ where: { id: driver.vehicles[0].id }, data: { status: 'IN_USE' } });
      return tx.ride.update({
        where: { id: rideId },
        data: { driverId: driver.id, vehicleId: driver.vehicles[0]?.id, status: RideStatus.ACCEPTED, acceptedAt: new Date(), events: { create: [{ type: RideEventType.DRIVER_ASSIGNED, actorId: driverUserId }, { type: RideEventType.ACCEPTED, actorId: driverUserId }] } },
        include: this.includeFull()
      });
    });
  }

  async driverArrived(driverUserId: string, rideId: string) {
    return this.transition(driverUserId, rideId, RideStatus.ACCEPTED, RideStatus.DRIVER_ARRIVED, RideEventType.DRIVER_ARRIVED, { driverArrivedAt: new Date() });
  }

  async start(driverUserId: string, rideId: string) {
    return this.transition(driverUserId, rideId, RideStatus.DRIVER_ARRIVED, RideStatus.IN_PROGRESS, RideEventType.STARTED, { startedAt: new Date() });
  }

  async complete(driverUserId: string, rideId: string) {
    const ride = await this.transition(driverUserId, rideId, RideStatus.IN_PROGRESS, RideStatus.COMPLETED, RideEventType.COMPLETED, { completedAt: new Date(), finalPrice: undefined });
    await this.prisma.payment.update({ where: { rideId }, data: { status: PaymentStatus.PAID_CONFIRMED_BY_DRIVER, confirmedAt: new Date() } }).catch(() => null);
    if (ride.driverId) await this.prisma.driver.update({ where: { id: ride.driverId }, data: { availability: DriverAvailability.ONLINE, totalTrips: { increment: 1 } } });
    if (ride.vehicleId) await this.prisma.vehicle.update({ where: { id: ride.vehicleId }, data: { status: 'AVAILABLE' } });
    return this.findById(rideId);
  }

  private async transition(actorId: string, rideId: string, from: RideStatus, to: RideStatus, event: RideEventType, extra: Record<string, unknown>) {
    const ride = await this.requireRide(rideId);
    if (ride.status !== from) throw new BadRequestException(`Transição inválida: ${ride.status} -> ${to}.`);
    return this.prisma.ride.update({
      where: { id: rideId },
      data: { status: to, ...extra, events: { create: { type: event, actorId } } },
      include: this.includeFull()
    });
  }

  private async requireRide(id: string) {
    const ride = await this.prisma.ride.findUnique({ where: { id } });
    if (!ride) throw new NotFoundException('Corrida não encontrada.');
    return ride;
  }

  private findById(id: string) {
    return this.prisma.ride.findUnique({ where: { id }, include: this.includeFull() });
  }

  private includeFull() {
    return { passenger: true, driver: { include: { user: true } }, vehicle: true, payment: true, events: true } as const;
  }
}
