import { Controller, Post, Body, Param, Patch, Get } from '@nestjs/common';
import { GiftcardService } from './giftcard.service';
import { MessagePattern } from '@nestjs/microservices';
import { Giftcard } from './giftcard.entity';

@Controller('giftcards')
export class GiftcardController {
    constructor(private readonly giftcardService: GiftcardService) {}

    @Post('create')
    async create(@Body() body: { sender_mobile: string, field: string, value: string }) {
        const { sender_mobile, field, value } = body;
        return this.giftcardService.createWithSender(sender_mobile, field, value);
    }

    @Get('get-all')
    async findAll(): Promise<Giftcard[]> {
      return this.giftcardService.findAll();
    }

    @Patch(':id/update')
    async updateAnyField(
        @Param('id') id: number,
        @Body('field') field: string,
        @Body('value') value: any
        ) {
        return this.giftcardService.updateField(id, field, value);
    }

    @Patch(':id/add-to-cart')
    async addToCart(
        @Param('id') id: number,
        @Body()
        body: {
        amount: number;
        category_design_id: number;
        message?: string;
        }
    ) {
        return this.giftcardService.addToCart(
        id,
        body.amount,
        body.category_design_id,
        body.message
        );
    }

    @Get('get-cart/:sender_mobile')
    async getCartGiftcards(@Param('sender_mobile') sender_mobile: string) {
        try {
            const result = await this.giftcardService.findCartGiftcards(sender_mobile);
            return {
                success: true,
                data: result,
            };
        } catch (error) {
            return {
                success: false,
                message: 'Failed to fetch cart giftcards',
                error: error.message || error.toString(),
                stack: error.stack,
            };
        }
    }

    @Get('get/:sender_mobile')
    async getGiftcards(@Param('sender_mobile') sender_mobile: string) {
        return this.giftcardService.findGiftcards(sender_mobile);
    }

    @Get('get-received/:receiver_mobile')
    async getReceivedGiftcards(@Param('receiver_mobile') receiver_mobile: string) {
        return this.giftcardService.findReceivedGiftcards(receiver_mobile);
    }

    @Get('get-one/:id')
    async getGiftcardById(@Param('id') id: string) {
        return await this.giftcardService.findGiftcard(id);
    }

    @MessagePattern('update_giftcards_transaction_id')
    async handleUpdateTransactionId(payload: { giftcard_ids: number[], transaction_id: number }) {
        const { giftcard_ids, transaction_id } = payload;
        return this.giftcardService.updateGiftcardsTransactionId(giftcard_ids, transaction_id);
    }

    @MessagePattern('getGiftcardsGroupedByMerchant')
    async getGiftcardsGroupedByMerchant() {
        return this.giftcardService.getGiftcardsGroupedByMerchant();
    }

    @MessagePattern({ cmd: 'find_giftcards_by_sender' })
        async findGiftcardsBySender(sender_mobile: string): Promise<any[]> {
        return this.giftcardService.findGiftcards(sender_mobile);
    }

}
