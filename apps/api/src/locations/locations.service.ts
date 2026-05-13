import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateDriverLocationDto } from './dto/update-driver-location.dto';

@Injectable()
export class LocationsService {
  constructor(private readonly prisma: PrismaService) {}

  async updateDriverLocation(driverUserId: string, dto: UpdateDriverLocationDto) {
    const driver = await this.prisma.driver.findUnique({ where: { userId: driverUserId } });
    if (!driver) throw new NotFoundException('Motorista não encontrado.');

    await this.prisma.driver.update({ where: { id: driver.id }, data: { currentLat: dto.lat, currentLng: dto.lng } });
    return this.prisma.rideLocation.create({ data: { rideId: dto.rideId, driverId: driver.id, lat: dto.lat, lng: dto.lng, heading: dto.heading, speedKmh: dto.speedKmh } });
  }
}
