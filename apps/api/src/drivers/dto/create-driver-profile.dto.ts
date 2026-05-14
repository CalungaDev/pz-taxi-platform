import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { DriverType } from '@prisma/client';
import { IsEnum, IsNumber, IsOptional, Max, Min } from 'class-validator';

export class CreateDriverProfileDto {
  @ApiProperty({ enum: DriverType, default: DriverType.INTERNAL })
  @IsEnum(DriverType)
  @IsOptional()
  driverType?: DriverType;

  @ApiPropertyOptional({ minimum: 0, maximum: 100, default: 0 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(100)
  commissionRate?: number;
}
