import { ApiProperty } from '@nestjs/swagger';
import { DriverAvailability } from '@prisma/client';
import { IsEnum, IsLatitude, IsLongitude, IsOptional } from 'class-validator';

export class UpdateAvailabilityDto {
  @ApiProperty({ enum: DriverAvailability })
  @IsEnum(DriverAvailability)
  availability!: DriverAvailability;

  @IsOptional()
  @IsLatitude()
  lat?: number;

  @IsOptional()
  @IsLongitude()
  lng?: number;
}
