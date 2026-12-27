export class CreateTransactionDto {
  sender_mobile: string;
  merchant_id: number;
  amount: number;
  giftcard_ids: number[]; 
}
