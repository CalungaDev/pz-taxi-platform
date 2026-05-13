import { ApiProperty } from '@nestjs/swagger';
import { RideCategory, VehicleOwnershipType } from '@prisma/client';
import { IsEnum, IsInt, IsOptional, IsString, Min } from 'class-validator';

export class CreateVehicleDto {
  @IsOptional()
  @IsString()
  driverId?: string;

  @ApiProperty({ enum: VehicleOwnershipType })
  @IsEnum(VehicleOwnershipType)
  ownershipType!: VehicleOwnershipType;

  @IsString()
  brand!: string;

  @IsString()
  model!: string;

  @IsString()
  plateNumber!: string;

  @IsString()
  color!: string;

  @IsInt()
  @Min(1990)
  year!: number;

  @ApiProperty({ enum: RideCategory })
  @IsEnum(RideCategory)
  category!: RideCategory;
}
