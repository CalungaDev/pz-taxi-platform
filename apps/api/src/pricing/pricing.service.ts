import { BadRequestException, Injectable } from '@nestjs/common';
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

    if (!rule) {
      throw new BadRequestException('Regra de preco nao configurada para esta categoria.');
    }

    const distanceKm = this.haversineKm(input.pickupLat, input.pickupLng, input.destinationLat, input.destinationLng);
    const durationMinutes = Math.max(1, Math.round((distanceKm / 25) * 60));

    const rawPrice = Number(rule.baseFare) + distanceKm * Number(rule.pricePerKm);
    const priceWithCategory = rawPrice * Number(rule.categoryMultiplier);
    const estimatedPrice = Math.max(Number(rule.minimumFare), priceWithCategory);
    const roundedPrice = Math.round(estimatedPrice / 50) * 50;

    return {
      city: rule.city,
      category: input.category,
      distanceKm: Number(distanceKm.toFixed(2)),
      durationMinutes,
      estimatedPrice: roundedPrice,
      currency: 'AOA',
      pricing: {
        baseFare: Number(rule.baseFare),
        pricePerKm: Number(rule.pricePerKm),
        minimumFare: Number(rule.minimumFare),
        categoryMultiplier: Number(rule.categoryMultiplier)
      }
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
