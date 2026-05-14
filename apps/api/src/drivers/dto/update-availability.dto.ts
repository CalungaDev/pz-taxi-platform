import { ApiProperty } from '@nestjs/swagger';
import { IsEnum } from 'class-validator';

export const PUBLIC_DRIVER_AVAILABILITY = ['ONLINE', 'OFFLINE'] as const;
export type PublicDriverAvailability = (typeof PUBLIC_DRIVER_AVAILABILITY)[number];

export class UpdateAvailabilityDto {
  @ApiProperty({ enum: PUBLIC_DRIVER_AVAILABILITY })
  @IsEnum(PUBLIC_DRIVER_AVAILABILITY)
  availability!: PublicDriverAvailability;
}
