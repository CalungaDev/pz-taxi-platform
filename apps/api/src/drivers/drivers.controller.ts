import { Body, Controller, Get, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiForbiddenResponse, ApiOkResponse, ApiOperation, ApiTags, ApiUnauthorizedResponse } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { RolesGuard } from '../common/guards/roles.guard';
import { DriversService } from './drivers.service';
import { CreateDriverProfileDto } from './dto/create-driver-profile.dto';
import { UpdateAvailabilityDto } from './dto/update-availability.dto';

@ApiTags('Drivers')
@ApiBearerAuth('bearer')
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('drivers')
export class DriversController {
  constructor(private readonly driversService: DriversService) {}

  @Post('profile')
  @Roles(UserRole.DRIVER)
  @ApiOperation({ summary: 'Criar perfil de motorista autenticado' })
  @ApiOkResponse({ description: 'Perfil criado com sucesso.' })
  @ApiForbiddenResponse({ description: 'Role sem permissao para criar perfil.' })
  createProfile(@CurrentUser() user: AuthUser, @Body() dto: CreateDriverProfileDto) {
    return this.driversService.createProfile(user.sub, user.role, dto);
  }

  @Get('me')
  @Roles(UserRole.DRIVER, UserRole.ADMIN, UserRole.DISPATCHER)
  @ApiOperation({ summary: 'Ver perfil de motorista autenticado' })
  @ApiUnauthorizedResponse({ description: 'Token ausente ou invalido.' })
  me(@CurrentUser() user: AuthUser) {
    return this.driversService.findByUserId(user.sub);
  }

  @Patch('availability')
  @Roles(UserRole.DRIVER)
  @ApiOperation({ summary: 'Atualizar disponibilidade do motorista (ONLINE ou OFFLINE)' })
  @ApiForbiddenResponse({ description: 'Motorista nao aprovado para operar.' })
  updateAvailability(@CurrentUser() user: AuthUser, @Body() dto: UpdateAvailabilityDto) {
    return this.driversService.updateAvailability(user.sub, dto);
  }
}
