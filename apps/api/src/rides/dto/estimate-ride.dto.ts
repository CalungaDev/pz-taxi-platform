import { ApiProperty } from '@nestjs/swagger';
import { RideCategory } from '@prisma/client';
import { IsEnum, IsLatitude, IsLongitude } from 'class-validator';

export class EstimateRideDto {
  @ApiProperty({ example: -8.9049 })
  @IsLatitude()
  pickupLat!: number;

  @ApiProperty({ example: 13.374 })
  @IsLongitude()
  pickupLng!: number;

  @ApiProperty({ example: -8.9115 })
  @IsLatitude()
  destinationLat!: number;

  @ApiProperty({ example: 13.2453 })
  @IsLongitude()
  destinationLng!: number;

  @ApiProperty({ enum: RideCategory })
  @IsEnum(RideCategory)
  category!: RideCategory;
}
