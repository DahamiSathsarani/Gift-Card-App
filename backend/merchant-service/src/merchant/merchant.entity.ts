import { Entity, Column, PrimaryGeneratedColumn, OneToMany } from 'typeorm';
import { MerchantCategory } from '../merchant-category/merchant-category.entity';

@Entity()
export class Merchant {
  @PrimaryGeneratedColumn()
  id: number;

  @Column({ unique: true })
  brc_number: string;

  @Column()
  name: string;

  @Column()
  branch: string;

  @Column()
  contact_number: string;

  @Column({ nullable: true })
  image: string;

  @Column({ nullable: true })
  logo: string;

  @Column()
  valid_period: number;
  
  @Column()
  acc_number: string;

  @Column()
  acc_owner: string;

  @Column()
  acc_type: string;

  @Column()
  bank_name: string;

  @Column()  
  bank_branch: string;

  @Column()
  address_number: string;

  @Column()
  street_name: string;

  @Column()
  city: string;

  @Column()
  district: string;

  @Column()
  province: string;

  @Column()
  country: string;

  @Column()
  status: string;

  @OneToMany(() => MerchantCategory, (mc) => mc.merchant, { cascade: true })
  merchantCategories: MerchantCategory[];
}
