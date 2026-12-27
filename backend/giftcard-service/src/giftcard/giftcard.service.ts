import { Injectable, InternalServerErrorException, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Giftcard } from './giftcard.entity';
import { Not, Repository } from 'typeorm';
import { v4 as uuidv4 } from 'uuid';
import { UserClientService } from 'src/shared/user-client/user-client.service';
import { MerchantClientService } from 'src/shared/merchant-client/merchant-client.service';
import { ConfigService } from '@nestjs/config';
import { LogClientService } from 'src/shared/log-client/log-client.service';
import { NotificationClientService } from 'src/shared/notification-client/notification-client.service';

@Injectable()
export class GiftcardService {
    private readonly baseUrl: string;
    constructor(
        @InjectRepository(Giftcard)
        private giftcardRepo: Repository<Giftcard>,
        private readonly userClientService: UserClientService,
        private readonly merchantClientService: MerchantClientService,
        private readonly logClientService: LogClientService, 
        private readonly notificationClientService: NotificationClientService,
        private configService: ConfigService,
    ) {
        this.baseUrl = this.configService.get<string>('BASE_URL') || 'http://localhost:3003';
    }

    async createWithSender(sender_mobile: string, field: string, value: string): Promise<Giftcard> {
        console.log("sender_mobile", sender_mobile)
        console.log("field", field)
        console.log("value", value)
        const giftcard = this.giftcardRepo.create({
            sender_mobile,
            status: 'PENDING',
            [field]: value, 
        });

        const savedGiftcard = await this.giftcardRepo.save(giftcard);
        let sender: { id: number } | null = null;
        try {
            sender = await this.userClientService.getUserByMobileNumber(giftcard.sender_mobile);
        } catch (e) {
            console.error('Failed to fetch sender:', e.message || e);
        }

        try {
            if (sender) {
                await this.logClientService.log(
                    'create_giftcard',
                    sender.id,
                    { sender_mobile, giftcard_id: savedGiftcard.id }
                );
            }
        } catch (e) {
            console.error('Log service failed:', e.message || e);
        }

        return savedGiftcard;
    }

    async updateField(
        id: number,
        field: string,
        value: any
    ): Promise<{ data: Giftcard; warnings?: string[] }> {
        const warnings: string[] = [];

        const allowedFields = ['receiver_mobile', 'merchant_id', 'amount', 'category_design_id', 'message', 'status'];

        if (!allowedFields.includes(field)) {
            console.error('Invalid field');
        }

        const giftcard = await this.giftcardRepo.findOneBy({ id });
        if (!giftcard) {
            throw new Error('Giftcard not found');
        }

        const updatePayload: any = { [field]: value };

        if (field === 'status' && value === 'SENT') {
            let merchant: any = null;
            try {
                merchant = await this.merchantClientService.getMerchantById(giftcard.merchant_id);
            } catch (e) {
                console.error('Failed to fetch merchant:', e.message || e);
            }

            if (merchant) {
                const today = new Date();
                const expireDate = new Date();
                expireDate.setDate(expireDate.getDate() + merchant.valid_period);

                updatePayload.expire_date = expireDate;
                updatePayload.sent_date = today;

                try {
                    const sender = await this.userClientService.getUserByMobileNumber(giftcard.sender_mobile);
                    await this.notificationClientService.notification(
                        giftcard.receiver_mobile,
                        'You’ve received a gift card!',
                        `${sender.first_name}, sent you a ${giftcard.amount}LKR ${merchant.name} gift card. Check it out now!`
                    );
                } catch (e) {
                    console.error('Notification service failed:', e.message || e);
                }
            } else {
                warnings.push('Merchant is not available now.');
            }
        }

        await this.giftcardRepo.update(id, updatePayload);

        const updatedGiftcard = await this.giftcardRepo.findOneBy({ id });
        if (!updatedGiftcard) {
            throw new Error('Giftcard not found after update');
        }

        try {
            const sender = await this.userClientService.getUserByMobileNumber(updatedGiftcard.sender_mobile);
            await this.logClientService.log(
                'update_giftcard_field',
                sender.id,
                { giftcard_id: id, field, value }
            );
        } catch (e) {
            console.error('Log service failed:', e.message || e);
        }

        return { data: updatedGiftcard, warnings };
    }

    async addToCart(
        id: number,
        amount: number,
        category_design_id: number,
        message?: string
        ): Promise<Giftcard> {
        const giftcard = await this.giftcardRepo.findOneBy({ id });

        if (!giftcard) {
            throw new Error('Giftcard not found');
        }

        giftcard.amount = amount;
        giftcard.category_design_id = category_design_id;
        giftcard.message = message || '';
        giftcard.status = 'CART';

        const updatedGiftcard = await this.giftcardRepo.save(giftcard);

        try {
            const sender = await this.userClientService.getUserByMobileNumber(updatedGiftcard.sender_mobile);
            await this.logClientService.log('add_to_cart', sender.id, {
                giftcard_id: id,
                amount,
                category_design_id,
                message,
            });
        } catch (e) {
            console.error('Log service failed:', e.message || e);
        }

        return updatedGiftcard;
    }

    async findCartGiftcards(sender_mobile: string): Promise<any[]> {
        try {
            const giftcards = await this.giftcardRepo.find({
                where: {
                    sender_mobile,
                    status: 'CART',
                },
            });

            const enrichedGiftcards = await Promise.all(
                giftcards.map(async (giftcard) => {
                    let receiver = null;
                    let merchant = null;

                    try {
                        receiver = await this.userClientService.getUserByMobileNumber(giftcard.receiver_mobile);
                    } catch (e) {
                        receiver = null;
                        giftcard['receiver_error'] = `Receiver fetch failed: ${e.message || e.toString()}`;
                    }

                    try {
                        merchant = await this.merchantClientService.getMerchantById(giftcard.merchant_id);
                    } catch (e) {
                        merchant = null;
                        giftcard['merchant_error'] = `Merchant fetch failed: ${e.message || e.toString()}`;
                    }

                    return {
                        ...giftcard,
                        receiver,
                        merchant,
                    };
                })
            );

            return enrichedGiftcards;
        } catch (error) {
            throw new Error(`Error in findCartGiftcards(): ${error.message || error.toString()}`);
        }
    }

    async generateUniqueQrCode(): Promise<string> {
        let qrCode: string;
        let isUnique = false;

        while (!isUnique) {
            qrCode = uuidv4();

            const existing = await this.giftcardRepo.findOneBy({
                qr_code: qrCode,
                is_redeemed: 0,
            });

            if (!existing) {
                isUnique = true;
            }
        }

        return qrCode!;
    }

    async updateGiftcardsTransactionId(
        giftcard_ids: number[],
        transaction_id: number
    ): Promise<Giftcard[]> {
        const updatedGiftcards: Giftcard[] = [];
        const today = new Date();

        for (const id of giftcard_ids) {
            const qrCode = await this.generateUniqueQrCode();

            await this.giftcardRepo.update(id, {
                transaction_id: transaction_id,
                status: 'PURCHASED',
                qr_code: qrCode,
                purchased_date: today,
            });

            const updated = await this.giftcardRepo.findOneBy({ id });
            if (updated) {
                updatedGiftcards.push(updated);
            }
        }

        const sender = await this.userClientService.getUserByMobileNumber(updatedGiftcards[0].sender_mobile);

        try {
            await this.logClientService.log('purchase_giftcards', sender.id, {
                giftcard_ids,
                transaction_id,
            });
        } catch (err) {
            console.error('Log service failed:', err.message || err);
        }

        try {
            await this.notificationClientService.notification(
                sender.mobile_number,
                'Purchase Successful!',
                'Your gift card is ready to use. Check your receiver tab for details.'
            );
        } catch (err) {
            console.error('Notification service failed:', err.message || err);
        }

        return updatedGiftcards;
    }

    async findAll(): Promise<Giftcard[]> {
        const giftcards = await this.giftcardRepo.find({
            relations: ['category_design', 'category_design.category'],
        });

        const enrichedGiftcards = await Promise.all(
            giftcards.map(async (giftcard) => {
            let sender = null, receiver = null, merchant = null;

            try {
                sender = await this.userClientService.getUserByMobileNumber(giftcard.sender_mobile);
            } catch (e) {
                console.error('Sender fetch failed:', e.message || e);
            }

            try {
                receiver = await this.userClientService.getUserByMobileNumber(giftcard.receiver_mobile);
            } catch (e) {
                console.error('Receiver fetch failed:', e.message || e);
            }

            try {
                merchant = await this.merchantClientService.getMerchantById(giftcard.merchant_id);
            } catch (e) {
                console.error('Merchant fetch failed:', e.message || e);
            }

            const categoryDesign = giftcard.category_design;
            const category = categoryDesign?.category;

            return {
                ...giftcard,
                sender,
                receiver,
                merchant,
                category_design: {
                ...categoryDesign,
                design: categoryDesign?.design
                    ? `${this.baseUrl}/uploads/designs/${categoryDesign.design}`
                    : '',
                category: {
                    ...category,
                    icon: category?.icon
                    ? `${this.baseUrl}/uploads/icons/${category.icon}`
                    : '',
                },
                },
            };
            })
        );

        return enrichedGiftcards;
    }

    async findGiftcards(sender_mobile: string): Promise<any[]> {
        const giftcards = await this.giftcardRepo.find({
            where: {
            sender_mobile,
            status: Not('PENDING'),
            },
            relations: ['category_design', 'category_design.category'],
        });

        const enrichedGiftcards = await Promise.all(
            giftcards.map(async (giftcard) => {
            let receiver = null;
            let merchant = null;

            try {
                receiver = await this.userClientService.getUserByMobileNumber(giftcard.receiver_mobile);
            } catch (e) {
                console.error('Failed to fetch receiver:', e.message || e);
            }

            try {
                merchant = await this.merchantClientService.getMerchantById(giftcard.merchant_id);
            } catch (e) {
                console.error('Failed to fetch merchant:', e.message || e);
            }

            const categoryDesign = giftcard.category_design;
            const category = categoryDesign?.category;

            return {
                ...giftcard,
                receiver,
                merchant,
                category_design: {
                ...categoryDesign,
                design: categoryDesign?.design
                    ? `${this.baseUrl}/uploads/designs/${categoryDesign.design}`
                    : '',
                category: {
                    ...category,
                    icon: category?.icon
                    ? `${this.baseUrl}/uploads/icons/${category.icon}`
                    : '',
                },
                },
            };
            })
        );

        return enrichedGiftcards;
    }

    async findReceivedGiftcards(receiver_mobile: string): Promise<any[]> {
        try {
            const giftcards = await this.giftcardRepo.find({
                where: {
                    receiver_mobile,
                    status: 'SENT',
                },
                relations: ['category_design', 'category_design.category'],
            });

            const enrichedGiftcards = await Promise.all(
                giftcards.map(async (giftcard) => {
                    let sender = null;
                    let merchant = null;

                    try {
                        sender = await this.userClientService.getUserByMobileNumber(giftcard.sender_mobile);
                    } catch (e) {
                        console.error('Failed to fetch sender:', e.message || e);
                    }

                    try {
                        merchant = await this.merchantClientService.getMerchantById(giftcard.merchant_id);
                    } catch (e) {
                        console.error('Failed to fetch merchant:', e.message || e);
                    }

                    return {
                        ...giftcard,
                        sender,
                        merchant,
                        category_design: {
                            ...giftcard.category_design,
                            category: giftcard.category_design?.category,
                        },
                    };
                })
            );

            return enrichedGiftcards;

        } catch (error) {
            console.error('Error in findReceivedGiftcards:', error);
            throw new InternalServerErrorException('Failed to retrieve giftcards');
        }
    }


    async findGiftcard(id: string): Promise<any> {
        const giftcard = await this.giftcardRepo.findOne({
            where: {
                id: Number(id), 
                status: Not('PENDING'),
            },
            relations: ['category_design', 'category_design.category'],
        });

        if (!giftcard) {
            throw new NotFoundException(`Giftcard with ID ${id} not found.`);
        }

        let sender = null;
        let receiver = null;
        let merchant = null;

        try {
            sender = await this.userClientService.getUserByMobileNumber(giftcard.sender_mobile);
        } catch (e) {
            console.error('Failed to fetch sender:', e.message || e);
        }

        try {
            receiver = await this.userClientService.getUserByMobileNumber(giftcard.receiver_mobile);
        } catch (e) {
            console.error('Failed to fetch receiver:', e.message || e);
        }

        try {
            merchant = await this.merchantClientService.getMerchantById(giftcard.merchant_id);
        } catch (e) {
            console.error('Failed to fetch merchant:', e.message || e);
        }

        const categoryDesign = giftcard.category_design;
        const category = categoryDesign?.category;

        return {
            ...giftcard,
            sender,
            receiver,
            merchant,
            category_design: {
                ...categoryDesign,
                design: categoryDesign?.design
                    ? `${this.baseUrl}/uploads/designs/${categoryDesign.design}`
                    : '',
                category: {
                    ...category,
                    icon: category?.icon
                        ? `${this.baseUrl}/uploads/icons/${category.icon}`
                        : '',
                },
            },
        };
    }

    async getGiftcardsGroupedByMerchant(): Promise<{ merchant_id: number; giftcards: Giftcard[] }[]> {
        const giftcards = await this.giftcardRepo.find({
            where: { status: Not('PENDING') },
        });

        const grouped = new Map<number, Giftcard[]>();

        for (const card of giftcards) {
            const key = card.merchant_id;
            if (!grouped.has(key)) {
            grouped.set(key, []);
            }
            grouped.get(key)!.push(card);
        }

        return Array.from(grouped.entries()).map(([merchant_id, giftcards]) => ({
            merchant_id,
            giftcards,
        }));
    }

}
