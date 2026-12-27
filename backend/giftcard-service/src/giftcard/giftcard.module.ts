import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { GiftcardService } from './giftcard.service';
import { GiftcardController } from './giftcard.controller';
import { Giftcard } from './giftcard.entity';
import { UserClientService } from 'src/shared/user-client/user-client.service';
import { MerchantClientService } from 'src/shared/merchant-client/merchant-client.service';
import { MicroservicesModule } from 'src/shared/microservices/microservices.module';
import { LogClientService } from 'src/shared/log-client/log-client.service';
import { NotificationClientService } from 'src/shared/notification-client/notification-client.service';

@Module({
  imports: [
    TypeOrmModule.forFeature([Giftcard]),
    MicroservicesModule,
  ],
  providers: [
    GiftcardService,
    UserClientService,
    MerchantClientService,
    LogClientService,
    NotificationClientService,
  ],
  controllers: [GiftcardController],
  exports: [GiftcardService],
})
export class GiftcardModule {}
