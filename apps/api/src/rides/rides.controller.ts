import { Body, Controller, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';
import { RidesService } from './rides.service';
import { EstimateRideDto } from '../pricing/dto/estimate-ride.dto';
import { CreateRideDto } from './dto/create-ride.dto';
import { CancelRideDto } from './dto/cancel-ride.dto';

@ApiTags('Rides')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('rides')
export class RidesController {
  constructor(private readonly ridesService: RidesService) {}

  @Post('estimate')
  estimate(@Body() dto: EstimateRideDto) {
    return this.ridesService.estimate(dto);
  }

  @Post()
  create(@CurrentUser() user: AuthUser, @Body() dto: CreateRideDto) {
    return this.ridesService.create(user.sub, dto);
  }

  @Get('active')
  active(@CurrentUser() user: AuthUser) {
    return this.ridesService.active(user.sub, user.role);
  }

  @Get('history')
  history(@CurrentUser() user: AuthUser) {
    return this.ridesService.history(user.sub, user.role);
  }

  @Patch(':id/cancel')
  cancel(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: CancelRideDto) {
    return this.ridesService.cancel(user.sub, id, dto.reason);
  }

  @Patch(':id/accept')
  accept(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.accept(user.sub, id);
  }

  @Patch(':id/arrived')
  arrived(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.driverArrived(user.sub, id);
  }

  @Patch(':id/start')
  start(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.start(user.sub, id);
  }

  @Patch(':id/complete')
  complete(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.complete(user.sub, id);
  }
}
