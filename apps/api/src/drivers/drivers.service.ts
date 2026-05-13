import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { ApprovalStatus, DriverAvailability } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateDriverProfileDto } from './dto/create-driver-profile.dto';
import { UpdateAvailabilityDto } from './dto/update-availability.dto';

@Injectable()
export class DriversService {
  constructor(private readonly prisma: PrismaService) {}

  async createProfile(userId: string, dto: CreateDriverProfileDto) {
    const existing = await this.prisma.driver.findUnique({ where: { userId } });
    if (existing) throw new BadRequestException('Perfil de motorista já existe.');
    return this.prisma.driver.create({
      data: {
        userId,
        driverType: dto.driverType,
        approvalStatus: dto.driverType === 'EXTERNAL' ? ApprovalStatus.PENDING : ApprovalStatus.APPROVED
      }
    });
  }

  findByUserId(userId: string) {
    return this.prisma.driver.findUnique({ where: { userId }, include: { vehicles: true } });
  }

  async updateAvailability(userId: string, dto: UpdateAvailabilityDto) {
    const driver = await this.prisma.driver.findUnique({ where: { userId } });
    if (!driver) throw new NotFoundException('Motorista não encontrado.');
    if (driver.approvalStatus !== ApprovalStatus.APPROVED && dto.availability === DriverAvailability.ONLINE) {
      throw new BadRequestException('Motorista ainda não aprovado.');
    }
    return this.prisma.driver.update({
      where: { id: driver.id },
      data: { availability: dto.availability, currentLat: dto.lat, currentLng: dto.lng }
    });
  }
}
