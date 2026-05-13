import { IsLatitude, IsLongitude, IsNumber, IsOptional, IsString } from 'class-validator';

export class UpdateDriverLocationDto {
  @IsString()
  rideId!: string;

  @IsLatitude()
  lat!: number;

  @IsLongitude()
  lng!: number;

  @IsOptional()
  @IsNumber()
  heading?: number;

  @IsOptional()
  @IsNumber()
  speedKmh?: number;
}
