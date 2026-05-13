import { Injectable } from '@nestjs/common';
import { ApprovalStatus, DriverAvailability, RideCategory } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class DispatchService {
  constructor(private readonly prisma: PrismaService) {}

  async findCandidate(category: RideCategory, pickupLat: number, pickupLng: number) {
    const candidates = await this.prisma.driver.findMany({
      where: {
        approvalStatus: ApprovalStatus.APPROVED,
        availability: DriverAvailability.ONLINE,
        currentLat: { not: null },
        currentLng: { not: null },
        vehicles: { some: { category, status: 'AVAILABLE', approvalStatus: ApprovalStatus.APPROVED } }
      },
      include: { vehicles: { where: { category, status: 'AVAILABLE', approvalStatus: ApprovalStatus.APPROVED' }, take: 1 }, user: true },
      take: 20
    });

    return candidates
      .map((driver) => ({ driver, score: this.distanceKm(pickupLat, pickupLng, Number(driver.currentLat), Number(driver.currentLng)) }))
      .sort((a, b) => a.score - b.score)[0]?.driver ?? null;
  }

  private distanceKm(lat1: number, lon1: number, lat2: number, lon2: number) {
    const R = 6371;
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;
    const a = Math.sin(dLat / 2) ** 2 + Math.cos((lat1 * Math.PI) / 180) * Math.cos((lat2 * Math.PI) / 180) * Math.sin(dLon / 2) ** 2;
    return 2 * R * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  }
}
