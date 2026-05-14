import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PaymentMethod, RideCategory } from '@prisma/client';
import { IsEnum, IsLatitude, IsLongitude, IsOptional, IsString, MaxLength } from 'class-validator';

export class CreateRideDto {
  @ApiProperty()
  @IsString()
  pickupAddress!: string;

  @ApiProperty()
  @IsLatitude()
  pickupLat!: number;

  @ApiProperty()
  @IsLongitude()
  pickupLng!: number;

  @ApiProperty()
  @IsString()
  destinationAddress!: string;

  @ApiProperty()
  @IsLatitude()
  destinationLat!: number;

  @ApiProperty()
  @IsLongitude()
  destinationLng!: number;

  @ApiProperty({ enum: RideCategory })
  @IsEnum(RideCategory)
  category!: RideCategory;

  @ApiProperty({ enum: PaymentMethod })
  @IsEnum(PaymentMethod)
  paymentMethod!: PaymentMethod;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(255)
  passengerNote?: string;
}
