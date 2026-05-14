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
        status: PaymentStatus.PENDING,
        externalReference: `PZ-${Date.now()}`
      }
    });
  }

  completeRidePayment(input: { rideId: string; method: PaymentMethod; externalReference?: string }) {
    const status =
      input.method === PaymentMethod.CASH ? PaymentStatus.PAID_CONFIRMED_BY_DRIVER : PaymentStatus.PENDING_CONFIRMATION;

    return this.prisma.payment.update({
      where: { rideId: input.rideId },
      data: {
        method: input.method,
        status,
        externalReference: input.externalReference,
        confirmedAt: input.method === PaymentMethod.CASH ? new Date() : null
      }
    });
  }

  cancelRidePayment(rideId: string) {
    return this.prisma.payment.update({
      where: { rideId },
      data: { status: PaymentStatus.CANCELLED }
    });
  }
}
