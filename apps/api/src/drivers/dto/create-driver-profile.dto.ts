import { ApiProperty } from '@nestjs/swagger';
import { DriverType } from '@prisma/client';
import { IsEnum, IsOptional } from 'class-validator';

export class CreateDriverProfileDto {
  @ApiProperty({ enum: DriverType, default: DriverType.INTERNAL })
  @IsEnum(DriverType)
  @IsOptional()
  driverType?: DriverType;
}
