import { BadRequestException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';

@Injectable()
export class AuthService {
  constructor(private readonly prisma: PrismaService, private readonly jwt: JwtService) {}

  async register(dto: RegisterDto) {
    const exists = await this.prisma.user.findFirst({ where: { OR: [{ phone: dto.phone }, ...(dto.email ? [{ email: dto.email }] : [])] } });
    if (exists) throw new BadRequestException('Utilizador já existe.');

    const passwordHash = await bcrypt.hash(dto.password, 12);
    const user = await this.prisma.user.create({
      data: { name: dto.name, phone: dto.phone, email: dto.email, passwordHash, role: dto.role },
      select: { id: true, name: true, phone: true, email: true, role: true, status: true, createdAt: true }
    });

    return { user, tokens: this.signTokens(user.id, user.phone, user.role) };
  }

  async login(dto: LoginDto) {
    const user = await this.prisma.user.findUnique({ where: { phone: dto.phone } });
    if (!user) throw new UnauthorizedException('Credenciais inválidas.');
    const valid = await bcrypt.compare(dto.password, user.passwordHash);
    if (!valid) throw new UnauthorizedException('Credenciais inválidas.');

    return {
      user: { id: user.id, name: user.name, phone: user.phone, email: user.email, role: user.role, status: user.status },
      tokens: this.signTokens(user.id, user.phone, user.role)
    };
  }

  async me(userId: string) {
    return this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, name: true, phone: true, email: true, role: true, status: true, createdAt: true }
    });
  }

  private signTokens(sub: string, phone: string, role: string) {
    const payload = { sub, phone, role };
    return {
      accessToken: this.jwt.sign(payload, { secret: process.env.JWT_ACCESS_SECRET ?? 'dev_access', expiresIn: process.env.JWT_ACCESS_EXPIRES_IN ?? '15m' }),
      refreshToken: this.jwt.sign(payload, { secret: process.env.JWT_REFRESH_SECRET ?? 'dev_refresh', expiresIn: process.env.JWT_REFRESH_EXPIRES_IN ?? '7d' })
    };
  }
}
