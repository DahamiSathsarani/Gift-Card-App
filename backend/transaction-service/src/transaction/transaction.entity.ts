import { Entity, Column, PrimaryGeneratedColumn, CreateDateColumn } from 'typeorm';

@Entity()
export class Transaction {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  sender_mobile: string;

  @Column()
  merchant_id: number;

  @Column('decimal')
  amount: number;

  @CreateDateColumn()
  transaction_time: Date;

  @Column({ default: 'SUCCESS' })
  status: string;
}
