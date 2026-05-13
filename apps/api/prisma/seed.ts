import { PrismaClient, RideCategory, ServiceType, VehicleOwnershipType, VehicleStatus, ApprovalStatus } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  await prisma.pricingRule.createMany({
    skipDuplicates: true,
    data: [
      { city: 'Luanda', serviceType: ServiceType.RIDE, category: RideCategory.ECONOMY, baseFare: 650, pricePerKm: 300, minimumFare: 1200, categoryMultiplier: 1.0 },
      { city: 'Luanda', serviceType: ServiceType.RIDE, category: RideCategory.COMFORT, baseFare: 650, pricePerKm: 300, minimumFare: 1500, categoryMultiplier: 1.25 },
      { city: 'Luanda', serviceType: ServiceType.RIDE, category: RideCategory.EXECUTIVE, baseFare: 900, pricePerKm: 420, minimumFare: 2200, categoryMultiplier: 1.6 }
    ]
  });

  await prisma.vehicle.createMany({
    skipDuplicates: true,
    data: [
      { brand: 'Toyota', model: 'Corolla', plateNumber: 'LD-00-01-PZ', color: 'Branco', year: 2024, category: RideCategory.COMFORT, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
      { brand: 'Toyota', model: 'Yaris', plateNumber: 'LD-00-02-PZ', color: 'Branco', year: 2024, category: RideCategory.ECONOMY, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
      { brand: 'Hyundai', model: 'Accent', plateNumber: 'LD-00-03-PZ', color: 'Cinza', year: 2024, category: RideCategory.ECONOMY, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
      { brand: 'Kia', model: 'Rio', plateNumber: 'LD-00-04-PZ', color: 'Preto', year: 2024, category: RideCategory.ECONOMY, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
      { brand: 'Toyota', model: 'Camry', plateNumber: 'LD-00-05-PZ', color: 'Preto', year: 2024, category: RideCategory.EXECUTIVE, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED }
    ]
  });

  await prisma.popularPlace.createMany({
    skipDuplicates: true,
    data: [
      { name: 'Kikuxi', city: 'Luanda', area: 'Viana', lat: -8.9049, lng: 13.3740 },
      { name: 'Camama', city: 'Luanda', area: 'Talatona', lat: -8.9115, lng: 13.2453 },
      { name: 'Kilamba', city: 'Luanda', area: 'Belas', lat: -8.9981, lng: 13.2832 },
      { name: 'Viana', city: 'Luanda', area: 'Viana', lat: -8.9027, lng: 13.3716 },
      { name: 'Aeroporto Internacional 4 de Fevereiro', city: 'Luanda', area: 'Maianga', lat: -8.8584, lng: 13.2312 },
      { name: 'Mutamba', city: 'Luanda', area: 'Ingombota', lat: -8.8149, lng: 13.2330 }
    ]
  });
}

main()
  .then(async () => prisma.$disconnect())
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });
