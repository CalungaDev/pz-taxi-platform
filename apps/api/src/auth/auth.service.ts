import { BadRequestException, Injectable, UnauthorizedException } from '@nestjs/common';
import { AccountStatus, UserRole } from '@prisma/client';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { UsersService } from '../users/users.service';

@Injectable()
export class AuthService {
  constructor(private readonly usersService: UsersService, private readonly jwt: JwtService) {}

  async register(dto: RegisterDto) {
    const phoneExists = await this.usersService.findByPhone(dto.phone);
    const emailExists = dto.email ? await this.usersService.findByEmail(dto.email.toLowerCase()) : null;

    if (phoneExists || emailExists) {
      throw new BadRequestException('Utilizador ja existe.');
    }

    const passwordHash = await bcrypt.hash(dto.password, 12);
    const user = await this.usersService.create({
      name: dto.name,
      phone: dto.phone,
      email: dto.email?.toLowerCase(),
      passwordHash,
      role: dto.role ?? UserRole.PASSENGER
    });

    return {
      accessToken: this.generateAccessToken(user.id, user.phone, user.role, user.email),
      user: this.sanitizeUser(user)
    };
  }

  async login(dto: LoginDto) {
    const user = await this.validateUser(dto.identifier, dto.password);

    return {
      accessToken: this.generateAccessToken(user.id, user.phone, user.role, user.email),
      user: this.sanitizeUser(user)
    };
  }

  async me(userId: string) {
    const user = await this.usersService.findById(userId);
    return this.sanitizeUser(user);
  }

  async validateUser(identifier: string, password: string) {
    const user = await this.usersService.findByIdentifier(identifier);
    if (!user) {
      throw new UnauthorizedException('Credenciais invalidas.');
    }

    const validPassword = await bcrypt.compare(password, user.passwordHash);
    if (!validPassword) {
      throw new UnauthorizedException('Credenciais invalidas.');
    }

    if (user.status !== AccountStatus.ACTIVE) {
      throw new UnauthorizedException('Conta inativa.');
    }

    return user;
  }

  generateAccessToken(sub: string, phone: string, role: UserRole, email: string | null) {
    const payload = { sub, role, phone, email };
    return this.jwt.sign(payload, {
      secret: process.env.JWT_ACCESS_SECRET ?? 'dev_access',
      expiresIn: process.env.JWT_ACCESS_EXPIRES_IN ?? '15m'
    });
  }

  sanitizeUser(user: { id: string; name: string; phone: string; email: string | null; role: UserRole }) {
    return {
      id: user.id,
      name: user.name,
      phone: user.phone,
      email: user.email,
      role: user.role
    };
  }
}
