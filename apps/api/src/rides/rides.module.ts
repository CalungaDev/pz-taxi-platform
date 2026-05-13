import { Module } from '@nestjs/common';
import { RidesController } from './rides.controller';
import { RidesService } from './rides.service';
import { PricingModule } from '../pricing/pricing.module';
import { PaymentsModule } from '../payments/payments.module';
import { DispatchModule } from '../dispatch/dispatch.module';

@Module({ imports: [PricingModule, PaymentsModule, DispatchModule], controllers: [RidesController], providers: [RidesService], exports: [RidesService] })
export class RidesModule {}
