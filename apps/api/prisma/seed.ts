import { PrismaClient, Prisma, RideCategory, ServiceType, VehicleOwnershipType, VehicleStatus, ApprovalStatus } from '@prisma/client';

const prisma = new PrismaClient();
const OFFICIAL_INITIAL_PLATES = ['PZ-00-01', 'PZ-00-02', 'PZ-00-03', 'PZ-00-04', 'PZ-00-05'] as const;
const OFFICIAL_INITIAL_PLATES_SET = new Set<string>(OFFICIAL_INITIAL_PLATES);

const officialInitialFleet = [
  { brand: 'Toyota', model: 'Corolla', plateNumber: 'PZ-00-01', color: 'Branco', year: 2024, category: RideCategory.ECONOMY, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
  { brand: 'Hyundai', model: 'Accent', plateNumber: 'PZ-00-02', color: 'Cinza', year: 2024, category: RideCategory.ECONOMY, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
  { brand: 'Kia', model: 'Rio', plateNumber: 'PZ-00-03', color: 'Branco', year: 2024, category: RideCategory.ECONOMY, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
  { brand: 'Toyota', model: 'RAV4', plateNumber: 'PZ-00-04', color: 'Preto', year: 2024, category: RideCategory.COMFORT, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED },
  { brand: 'Hyundai', model: 'Tucson', plateNumber: 'PZ-00-05', color: 'Branco', year: 2024, category: RideCategory.COMFORT, ownershipType: VehicleOwnershipType.COMPANY_OWNED, status: VehicleStatus.AVAILABLE, approvalStatus: ApprovalStatus.APPROVED }
] satisfies Prisma.VehicleCreateManyInput[];

function validateOfficialInitialFleet() {
  if (officialInitialFleet.length !== 5) {
    throw new Error('Seed inicial invalido: deve conter exatamente 5 viaturas oficiais.');
  }

  const seen = new Set<string>();

  for (const vehicle of officialInitialFleet) {
    if (!OFFICIAL_INITIAL_PLATES_SET.has(vehicle.plateNumber)) {
      throw new Error(`Seed inicial invalido: matricula fora do padrao oficial (${vehicle.plateNumber}).`);
    }
    if (vehicle.ownershipType !== VehicleOwnershipType.COMPANY_OWNED) {
      throw new Error(`Seed inicial invalido: ownershipType deve ser COMPANY_OWNED (${vehicle.plateNumber}).`);
    }
    if (vehicle.approvalStatus !== ApprovalStatus.APPROVED) {
      throw new Error(`Seed inicial invalido: approvalStatus deve ser APPROVED (${vehicle.plateNumber}).`);
    }
    if (vehicle.status !== VehicleStatus.AVAILABLE) {
      throw new Error(`Seed inicial invalido: status deve ser AVAILABLE (${vehicle.plateNumber}).`);
    }
    if (seen.has(vehicle.plateNumber)) {
      throw new Error(`Seed inicial invalido: matricula duplicada (${vehicle.plateNumber}).`);
    }
    seen.add(vehicle.plateNumber);
  }
}

async function main() {
  validateOfficialInitialFleet();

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
    data: officialInitialFleet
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
