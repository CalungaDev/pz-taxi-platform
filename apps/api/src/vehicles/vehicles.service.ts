import { ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { ApprovalStatus, Prisma, UserRole, VehicleOwnershipType, VehicleStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateVehicleDto } from './dto/create-vehicle.dto';
import { UpdateVehicleDto } from './dto/update-vehicle.dto';

@Injectable()
export class VehiclesService {
  constructor(private readonly prisma: PrismaService) {}

  async create(actorUserId: string, actorRole: UserRole, dto: CreateVehicleDto) {
    if (actorRole !== UserRole.DRIVER && actorRole !== UserRole.ADMIN && actorRole !== UserRole.DISPATCHER) {
      throw new ForbiddenException('Sem permissao para criar viatura.');
    }

    let driverId = dto.driverId;

    if (actorRole === UserRole.DRIVER) {
      const driver = await this.prisma.driver.findUnique({ where: { userId: actorUserId } });
      if (!driver) {
        throw new NotFoundException('Perfil de motorista nao encontrado.');
      }

      driverId = driver.id;
    }

    let approvalStatus: ApprovalStatus = ApprovalStatus.PENDING;
    let status: VehicleStatus = VehicleStatus.INACTIVE;

    if (dto.ownerType === VehicleOwnershipType.COMPANY_OWNED && (actorRole === UserRole.ADMIN || actorRole === UserRole.DISPATCHER)) {
      approvalStatus = ApprovalStatus.APPROVED;
      status = VehicleStatus.AVAILABLE;
    }

    try {
      return await this.prisma.vehicle.create({
        data: {
          driverId,
          ownershipType: dto.ownerType,
          brand: dto.brand,
          model: dto.model,
          plateNumber: dto.plateNumber,
          color: dto.color,
          year: dto.year,
          category: dto.category,
          approvalStatus,
          status
        }
      });
    } catch (error) {
      this.handleVehicleErrors(error);
      throw error;
    }
  }

  list() {
    return this.prisma.vehicle.findMany({ orderBy: { createdAt: 'desc' }, include: { driver: { include: { user: true } } } });
  }

  async listMine(userId: string) {
    const driver = await this.prisma.driver.findUnique({ where: { userId } });
    if (!driver) {
      return [];
    }

    return this.prisma.vehicle.findMany({ where: { driverId: driver.id }, orderBy: { createdAt: 'desc' } });
  }

  async update(id: string, dto: UpdateVehicleDto) {
    const existing = await this.prisma.vehicle.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException('Viatura nao encontrada.');
    }

    try {
      return await this.prisma.vehicle.update({ where: { id }, data: dto });
    } catch (error) {
      this.handleVehicleErrors(error);
      throw error;
    }
  }

  private handleVehicleErrors(error: unknown) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      throw new ConflictException('Ja existe uma viatura com esta matricula.');
    }
  }
}
