import { ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { ApprovalStatus, DriverAvailability, DriverType, UserRole } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateDriverProfileDto } from './dto/create-driver-profile.dto';
import { UpdateAvailabilityDto } from './dto/update-availability.dto';

@Injectable()
export class DriversService {
  constructor(private readonly prisma: PrismaService) {}

  async createProfile(userId: string, role: UserRole, dto: CreateDriverProfileDto) {
    if (role !== UserRole.DRIVER) {
      throw new ForbiddenException('Apenas utilizadores com role DRIVER podem criar perfil de motorista.');
    }

    const existing = await this.prisma.driver.findUnique({ where: { userId } });
    if (existing) {
      throw new ConflictException('Perfil de motorista ja existe.');
    }

    return this.prisma.driver.create({
      data: {
        userId,
        driverType: dto.driverType ?? DriverType.INTERNAL,
        commissionRate: dto.commissionRate ?? 0,
        approvalStatus: ApprovalStatus.PENDING,
        availability: DriverAvailability.OFFLINE
      }
    });
  }

  async findByUserId(userId: string) {
    const driver = await this.prisma.driver.findUnique({ where: { userId }, include: { vehicles: true } });
    if (!driver) {
      throw new NotFoundException('Perfil de motorista nao encontrado.');
    }
    return driver;
  }

  async updateAvailability(userId: string, dto: UpdateAvailabilityDto) {
    const driver = await this.prisma.driver.findUnique({ where: { userId } });
    if (!driver) {
      throw new NotFoundException('Motorista nao encontrado.');
    }

    const nextAvailability = dto.availability as DriverAvailability;
    if (nextAvailability === DriverAvailability.ONLINE && driver.approvalStatus !== ApprovalStatus.APPROVED) {
      throw new ForbiddenException('Motorista nao aprovado para operar.');
    }

    return this.prisma.driver.update({
      where: { id: driver.id },
      data: { availability: nextAvailability },
      select: { id: true, availability: true }
    });
  }
}
