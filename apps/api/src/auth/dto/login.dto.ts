import { ApiProperty } from '@nestjs/swagger';
import { IsString, MinLength } from 'class-validator';

export class LoginDto {
  @ApiProperty({ example: '+244923000000 ou cliente@pztaxi.ao' })
  @IsString()
  identifier!: string;

  @ApiProperty()
  @IsString()
  @MinLength(8)
  password!: string;
}
