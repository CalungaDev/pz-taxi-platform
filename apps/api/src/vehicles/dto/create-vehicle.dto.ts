import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { RideCategory, VehicleOwnershipType } from '@prisma/client';
import { IsEnum, IsInt, IsOptional, IsString, IsUUID, Max, Min } from 'class-validator';

export class CreateVehicleDto {
  @ApiProperty()
  @IsString()
  brand!: string;

  @ApiProperty()
  @IsString()
  model!: string;

  @ApiProperty()
  @IsString()
  plateNumber!: string;

  @ApiProperty()
  @IsString()
  color!: string;

  @ApiProperty({ minimum: 1990, maximum: 2100 })
  @IsInt()
  @Min(1990)
  @Max(2100)
  year!: number;

  @ApiProperty({ enum: RideCategory })
  @IsEnum(RideCategory)
  category!: RideCategory;

  @ApiProperty({ enum: VehicleOwnershipType })
  @IsEnum(VehicleOwnershipType)
  ownerType!: VehicleOwnershipType;

  @ApiPropertyOptional({ format: 'uuid' })
  @IsOptional()
  @IsUUID()
  driverId?: string;
}
