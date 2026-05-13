import { Body, Controller, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';
import { LocationsService } from './locations.service';
import { UpdateDriverLocationDto } from './dto/update-driver-location.dto';

@ApiTags('Locations')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('locations')
export class LocationsController {
  constructor(private readonly locationsService: LocationsService) {}

  @Post('driver')
  updateDriverLocation(@CurrentUser() user: AuthUser, @Body() dto: UpdateDriverLocationDto) {
    return this.locationsService.updateDriverLocation(user.sub, dto);
  }
}
