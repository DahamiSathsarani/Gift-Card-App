import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Transaction } from './transaction.entity';
import { Repository } from 'typeorm';
import { CreateTransactionDto } from './dto/create-transaction.dto';
import { LogClientService } from 'src/shared/log-client/log-client.service';
import { GiftcardClientService } from 'src/shared/giftcard-client/giftcard-client.service';
import { UserClientService } from 'src/shared/user-client/user-client.service';
import { MerchantClientService } from 'src/shared/merchant-client/merchant-client.service';

@Injectable()
export class TransactionService {
  constructor(
    @InjectRepository(Transaction)
    private transactionRepo: Repository<Transaction>,
    private readonly logClientService: LogClientService,
    private readonly giftcardClientService: GiftcardClientService,
    private readonly userClientService: UserClientService,
    private readonly merchantClientService: MerchantClientService,
  ) {}

    async createTransaction(dto: CreateTransactionDto) {
        try {
            const transaction = this.transactionRepo.create({
                sender_mobile: dto.sender_mobile,
                merchant_id: dto.merchant_id,
                amount: dto.amount,
            });
            const saved = await this.transactionRepo.save(transaction);

            try {
                await this.giftcardClientService.updateTransactionId(dto.giftcard_ids, saved.id);
            } catch (error) {
                console.warn('Failed to update giftcard transaction ID:', error?.message || error);
            }

            let receiver: any = null;
            try {
                receiver = await this.userClientService.getUserByMobileNumber(dto.sender_mobile);
            } catch (error) {
                console.warn('Failed to fetch receiver:', error?.message || error);
            }

            try {
            if (receiver) {
                await this.logClientService.log('create_transaction', receiver.id, {
                    transaction_id: saved.id,
                    amount: dto.amount,
                    giftcard_ids: dto.giftcard_ids,
                });
            }
            } catch (error) {
            console.warn('Failed to log transaction:', error?.message || error);
            }

            return saved;
        } catch (error) {
            console.error('Failed to create transaction:', error?.message || error);
            return null;
        }
    }

    async findAll(): Promise<any[]> {
        try {
            const transactions = await this.transactionRepo.find();

            const enrichedTransactions = await Promise.all(
                transactions.map(async (tx) => {
                    let user = null;
                    let merchant = null;

                    try {
                        user = await this.userClientService.getUserByMobileNumber(tx.sender_mobile);
                    } catch (err) {
                        console.warn(`Failed to fetch user for mobile: ${tx.sender_mobile}`, err?.message || err);
                    }

                    try {
                        merchant = await this.merchantClientService.getMerchantById(tx.merchant_id);
                    } catch (err) {
                        console.warn(`Failed to fetch merchant for id: ${tx.merchant_id}`, err?.message || err);
                    }

                    return {
                        ...tx,
                        user,
                        merchant,
                    };
                })
            );

            return enrichedTransactions;
        } catch (error) {
            console.error('Failed to fetch transactions:', error?.message || error);
            return [];
        }
    }

}
