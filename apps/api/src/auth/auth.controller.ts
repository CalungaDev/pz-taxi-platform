import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { ApiBadRequestResponse, ApiBearerAuth, ApiBody, ApiOkResponse, ApiOperation, ApiTags, ApiUnauthorizedResponse } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthUser } from '../common/decorators/current-user.decorator';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('register')
  @ApiOperation({ summary: 'Regista um novo utilizador' })
  @ApiBody({ type: RegisterDto })
  @ApiOkResponse({ description: 'Utilizador registado com token de acesso.' })
  @ApiBadRequestResponse({ description: 'Dados invalidos ou utilizador ja existente.' })
  register(@Body() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  @Post('login')
  @ApiOperation({ summary: 'Autentica por telefone ou email' })
  @ApiBody({ type: LoginDto })
  @ApiOkResponse({ description: 'Login efetuado com sucesso.' })
  @ApiUnauthorizedResponse({ description: 'Credenciais invalidas.' })
  login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @ApiBearerAuth('bearer')
  @ApiOperation({ summary: 'Retorna o utilizador autenticado' })
  @ApiOkResponse({ description: 'Dados do utilizador autenticado.' })
  @ApiUnauthorizedResponse({ description: 'Token ausente ou invalido.' })
  @UseGuards(JwtAuthGuard)
  @Get('me')
  me(@CurrentUser() user: AuthUser) {
    return this.authService.me(user.sub);
  }
}
