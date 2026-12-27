import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { CategoryDesign } from './category-design.entity';
import { Repository } from 'typeorm';
import { GiftcardCategory } from '../giftcard-category/giftcard-category.entity';

@Injectable()
export class CategoryDesignService {
  constructor(
    @InjectRepository(CategoryDesign)
    private designRepo: Repository<CategoryDesign>,
  ) {}

  async createDesigns(
    category: GiftcardCategory,
    files: Express.Multer.File[],
  ): Promise<void> {
    const designs = files.map(file => {
      const design = new CategoryDesign();
      design.design = file.filename;
      design.category = category;
      return design;
    });

    await this.designRepo.save(designs);
  }
}
