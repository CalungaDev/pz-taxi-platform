import { Body, Controller, Get, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';
import { DriversService } from './drivers.service';
import { CreateDriverProfileDto } from './dto/create-driver-profile.dto';
import { UpdateAvailabilityDto } from './dto/update-availability.dto';

@ApiTags('Drivers')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('drivers')
export class DriversController {
  constructor(private readonly driversService: DriversService) {}

  @Post('profile')
  createProfile(@CurrentUser() user: AuthUser, @Body() dto: CreateDriverProfileDto) {
    return this.driversService.createProfile(user.sub, dto);
  }

  @Get('me')
  me(@CurrentUser() user: AuthUser) {
    return this.driversService.findByUserId(user.sub);
  }

  @Patch('availability')
  updateAvailability(@CurrentUser() user: AuthUser, @Body() dto: UpdateAvailabilityDto) {
    return this.driversService.updateAvailability(user.sub, dto);
  }
}
