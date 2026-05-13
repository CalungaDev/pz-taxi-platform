import { Injectable, NotFoundException } from '@nestjs/common';
import { RideCategory, ServiceType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

export type RideEstimateInput = {
  pickupLat: number;
  pickupLng: number;
  destinationLat: number;
  destinationLng: number;
  category: RideCategory;
};

@Injectable()
export class PricingService {
  constructor(private readonly prisma: PrismaService) {}

  async estimate(input: RideEstimateInput) {
    const rule = await this.prisma.pricingRule.findFirst({
      where: { city: 'Luanda', serviceType: ServiceType.RIDE, category: input.category, isActive: true }
    });
    if (!rule) throw new NotFoundException('Regra de preço não configurada.');

    const distanceKm = this.haversineKm(input.pickupLat, input.pickupLng, input.destinationLat, input.destinationLng) * 1.28;
    const durationMinutes = Math.ceil(distanceKm * 3.2);
    const raw = Number(rule.baseFare) + distanceKm * Number(rule.pricePerKm) + durationMinutes * Number(rule.pricePerMinute);
    const withMultiplier = raw * Number(rule.categoryMultiplier);
    const price = Math.max(Number(rule.minimumFare), withMultiplier);
    const roundedPrice = Math.ceil(price / 50) * 50;

    return {
      distanceKm: Number(distanceKm.toFixed(2)),
      durationMinutes,
      estimatedPrice: roundedPrice,
      currency: 'AOA',
      category: input.category,
      provider: 'POSTGIS_APPROXIMATION',
      confidence: 'MEDIUM'
    };
  }

  private haversineKm(lat1: number, lon1: number, lat2: number, lon2: number) {
    const R = 6371;
    const dLat = this.toRad(lat2 - lat1);
    const dLon = this.toRad(lon2 - lon1);
    const a = Math.sin(dLat / 2) ** 2 + Math.cos(this.toRad(lat1)) * Math.cos(this.toRad(lat2)) * Math.sin(dLon / 2) ** 2;
    return 2 * R * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  }

  private toRad(value: number) {
    return (value * Math.PI) / 180;
  }
}
