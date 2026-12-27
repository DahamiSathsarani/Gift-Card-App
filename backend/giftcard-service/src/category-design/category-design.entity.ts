import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn, OneToMany } from 'typeorm';
import { GiftcardCategory } from '../giftcard-category/giftcard-category.entity';
import { Giftcard } from 'src/giftcard/giftcard.entity';

@Entity('giftcard_category_design')
export class CategoryDesign {
  @PrimaryGeneratedColumn()
  id: number;

  @Column()
  design: string;

  @OneToMany(() => Giftcard, (giftcard) => giftcard.category_design)
  giftcards: Giftcard[];

  @ManyToOne(() => GiftcardCategory, (category) => category.category_designs)
  @JoinColumn({ name: 'category_id' }) 
  category: GiftcardCategory;
}
