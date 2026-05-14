import { Body, Controller, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { RolesGuard } from '../common/guards/roles.guard';
import { RidesService } from './rides.service';
import { EstimateRideDto } from './dto/estimate-ride.dto';
import { CreateRideDto } from './dto/create-ride.dto';
import { CancelRideDto } from './dto/cancel-ride.dto';
import { CompleteRideDto } from './dto/complete-ride.dto';

@ApiTags('Rides')
@ApiBearerAuth('bearer')
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('rides')
export class RidesController {
  constructor(private readonly ridesService: RidesService) {}

  @Post('estimate')
  @Roles(UserRole.PASSENGER)
  @ApiOperation({ summary: 'Estimar preco de corrida' })
  estimate(@Body() dto: EstimateRideDto) {
    return this.ridesService.estimate(dto);
  }

  @Post()
  @Roles(UserRole.PASSENGER)
  @ApiOperation({ summary: 'Criar corrida' })
  create(@CurrentUser() user: AuthUser, @Body() dto: CreateRideDto) {
    return this.ridesService.create(user.sub, dto);
  }

  @Get('active')
  @Roles(UserRole.PASSENGER, UserRole.DRIVER)
  @ApiOperation({ summary: 'Obter corrida activa' })
  active(@CurrentUser() user: AuthUser) {
    return this.ridesService.active(user.sub, user.role);
  }

  @Get('history')
  @Roles(UserRole.PASSENGER, UserRole.DRIVER)
  @ApiOperation({ summary: 'Historico de corridas' })
  history(@CurrentUser() user: AuthUser) {
    return this.ridesService.history(user.sub, user.role);
  }

  @Patch(':id/cancel')
  @Roles(UserRole.PASSENGER)
  @ApiOperation({ summary: 'Cancelar corrida do passageiro' })
  cancel(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: CancelRideDto) {
    return this.ridesService.cancelByPassenger(user.sub, id, dto.reason);
  }

  @Patch(':id/accept')
  @Roles(UserRole.DRIVER)
  @ApiOperation({ summary: 'Aceitar corrida como motorista' })
  accept(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.accept(user.sub, id);
  }

  @Patch(':id/arrived')
  @Roles(UserRole.DRIVER)
  @ApiOperation({ summary: 'Marcar chegada do motorista' })
  arrived(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.driverArrived(user.sub, id);
  }

  @Patch(':id/start')
  @Roles(UserRole.DRIVER)
  @ApiOperation({ summary: 'Iniciar corrida' })
  start(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.ridesService.start(user.sub, id);
  }

  @Patch(':id/complete')
  @Roles(UserRole.DRIVER)
  @ApiOperation({ summary: 'Completar corrida' })
  complete(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: CompleteRideDto) {
    return this.ridesService.complete(user.sub, id, dto);
  }
}
