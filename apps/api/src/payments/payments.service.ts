import { Injectable } from '@nestjs/common';
import { PaymentMethod, PaymentReceiverType, PaymentStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class PaymentsService {
  constructor(private readonly prisma: PrismaService) {}

  createPendingPayment(input: {
    rideId: string;
    method: PaymentMethod;
    amount: number;
    payerUserId: string;
    receiverDriverId?: string;
  }) {
    return this.prisma.payment.create({
      data: {
        rideId: input.rideId,
        method: input.method,
        amount: input.amount,
        payerUserId: input.payerUserId,
        receiverType: input.receiverDriverId ? PaymentReceiverType.DRIVER : PaymentReceiverType.COMPANY,
        receiverDriverId: input.receiverDriverId,
        status: input.method === PaymentMethod.CASH ? PaymentStatus.PENDING : PaymentStatus.PENDING_CONFIRMATION,
        externalReference: `PZ-${Date.now()}`
      }
    });
  }
}
