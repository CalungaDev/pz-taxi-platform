import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma, UserRole } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateMeDto } from './dto/update-me.dto';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  private readonly publicUserSelect = {
    id: true,
    name: true,
    phone: true,
    email: true,
    role: true,
    status: true,
    createdAt: true,
    updatedAt: true
  } satisfies Prisma.UserSelect;

  async create(data: { name: string; phone: string; email?: string; passwordHash: string; role: UserRole }) {
    try {
      return await this.prisma.user.create({
        data,
        select: this.publicUserSelect
      });
    } catch (error) {
      this.handleUniqueViolation(error);
      throw error;
    }
  }

  async findById(id: string) {
    const user = await this.prisma.user.findUnique({
      where: { id },
      select: this.publicUserSelect
    });

    if (!user) {
      throw new NotFoundException('Utilizador nao encontrado.');
    }

    return user;
  }

  findByPhone(phone: string) {
    return this.prisma.user.findUnique({ where: { phone } });
  }

  findByEmail(email: string) {
    return this.prisma.user.findUnique({ where: { email } });
  }

  findByIdentifier(identifier: string) {
    if (identifier.includes('@')) {
      return this.findByEmail(identifier.toLowerCase());
    }
    return this.findByPhone(identifier);
  }

  async updateMe(userId: string, dto: UpdateMeDto) {
    try {
      return await this.prisma.user.update({
        where: { id: userId },
        data: {
          name: dto.name,
          email: dto.email?.toLowerCase()
        },
        select: this.publicUserSelect
      });
    } catch (error) {
      this.handleUniqueViolation(error);
      throw error;
    }
  }

  private handleUniqueViolation(error: unknown) {
    if (
      error instanceof Prisma.PrismaClientKnownRequestError &&
      error.code === 'P2002'
    ) {
      throw new BadRequestException('Telefone ou email ja cadastrado.');
    }
  }
}
