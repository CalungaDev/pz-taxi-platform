import { Body, Controller, Get, Patch, UseGuards } from '@nestjs/common';
import { ApiBadRequestResponse, ApiBearerAuth, ApiOkResponse, ApiOperation, ApiUnauthorizedResponse, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';
import { UsersService } from './users.service';
import { UpdateMeDto } from './dto/update-me.dto';

@ApiTags('Users')
@ApiBearerAuth('bearer')
@UseGuards(JwtAuthGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  @ApiOperation({ summary: 'Retorna o perfil do utilizador autenticado' })
  @ApiOkResponse({ description: 'Perfil retornado com sucesso.' })
  @ApiUnauthorizedResponse({ description: 'Token ausente ou invalido.' })
  me(@CurrentUser() user: AuthUser) {
    return this.usersService.findById(user.sub);
  }

  @Patch('me')
  @ApiOperation({ summary: 'Atualiza nome e email do utilizador autenticado' })
  @ApiOkResponse({ description: 'Perfil atualizado com sucesso.' })
  @ApiBadRequestResponse({ description: 'Dados invalidos ou email duplicado.' })
  @ApiUnauthorizedResponse({ description: 'Token ausente ou invalido.' })
  updateMe(@CurrentUser() user: AuthUser, @Body() dto: UpdateMeDto) {
    return this.usersService.updateMe(user.sub, dto);
  }
}
