import { ApiProperty } from '@nestjs/swagger';
import { IsPhoneNumber, IsString } from 'class-validator';

export class LoginDto {
  @ApiProperty({ example: '+244923000000' })
  @IsPhoneNumber('AO')
  phone!: string;

  @ApiProperty()
  @IsString()
  password!: string;
}
