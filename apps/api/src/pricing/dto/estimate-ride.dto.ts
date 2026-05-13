import { ApiProperty } from '@nestjs/swagger';
import { PaymentMethod, RideCategory } from '@prisma/client';
import { IsEnum, IsLatitude, IsLongitude, IsOptional, IsString } from 'class-validator';

export class EstimateRideDto {
  @IsString()
  pickupAddress!: string;

  @IsLatitude()
  pickupLat!: number;

  @IsLongitude()
  pickupLng!: number;

  @IsString()
  destinationAddress!: string;

  @IsLatitude()
  destinationLat!: number;

  @IsLongitude()
  destinationLng!: number;

  @ApiProperty({ enum: RideCategory })
  @IsEnum(RideCategory)
  category!: RideCategory;

  @ApiProperty({ enum: PaymentMethod, default: PaymentMethod.CASH })
  @IsOptional()
  @IsEnum(PaymentMethod)
  paymentMethod?: PaymentMethod;
}
