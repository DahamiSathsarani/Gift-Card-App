import { Module } from '@nestjs/common';
import { TransactionController } from './transaction.controller';
import { TransactionService } from './transaction.service';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Transaction } from './transaction.entity';
import { MicroservicesModule } from 'src/shared/microservices/microservices.module';
import { GiftcardClientService } from 'src/shared/giftcard-client/giftcard-client.service';
import { LogClientService } from 'src/shared/log-client/log-client.service';
import { UserClientService } from 'src/shared/user-client/user-client.service';
import { MerchantClientService } from 'src/shared/merchant-client/merchant-client.service';

@Module({
  imports: [
    TypeOrmModule.forFeature([Transaction]),
    MicroservicesModule,
  ],
  controllers: [TransactionController],
  providers: [
    TransactionService,
    GiftcardClientService,
    LogClientService,
    UserClientService,
    MerchantClientService,
  ]
})
export class TransactionModule {}
