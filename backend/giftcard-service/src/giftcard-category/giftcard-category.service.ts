import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { GiftcardCategory } from './giftcard-category.entity';
import { CreateCategoryDto } from './dto/create-category.dto';
import { CategoryDesignService } from '../category-design/category-design.service';
import { ConfigService } from '@nestjs/config';
import { LogClientService } from 'src/shared/log-client/log-client.service';

@Injectable()
export class GiftcardCategoryService {
  private readonly baseUrl: string;
  constructor(
    @InjectRepository(GiftcardCategory)
    private categoryRepo: Repository<GiftcardCategory>,
    private designService: CategoryDesignService,
    private readonly logClientService: LogClientService, 
    private configService: ConfigService,
  ) {
    this.baseUrl = this.configService.get<string>('BASE_URL') || 'http://localhost:3003';
  }

  async createCategory(
    dto: CreateCategoryDto,
    icon: Express.Multer.File | undefined,
    designFiles: Express.Multer.File[],
  ): Promise<GiftcardCategory> {
    const category = this.categoryRepo.create({
      category_name: dto.category_name,
      status: 'ACTIVE',
      icon: icon?.filename, 
    });

    const savedCategory = await this.categoryRepo.save(category);

    await this.designService.createDesigns(savedCategory, designFiles);

    await this.logClientService.log('create_category', 0, {
      category_id: savedCategory.id,
      category_name: dto.category_name,
      icon: icon?.filename,
      design_files_count: designFiles.length,
    });

    return savedCategory;
  }

  async getAllCategories(): Promise<GiftcardCategory[]> {
    const categories = await this.categoryRepo.find({
      relations: ['category_designs'],
    });

    return categories.map(category => ({
      ...category,
      icon: category.icon ? `${this.baseUrl}/uploads/icons/${category.icon}` : '',
      category_designs: category.category_designs?.map(design => ({
        ...design,
        design: design.design ? `${this.baseUrl}/uploads/designs/${design.design}` : '',
      })),
    }));
  }

  async deleteCategory(id: number): Promise<GiftcardCategory> {
    const category = await this.categoryRepo.findOne({ where: { id } });
    if (!category) {
      throw new Error('Category not found');
    }

    category.status = 'INACTIVE';
    return await this.categoryRepo.save(category);
  }

  async activateCategory(id: number): Promise<GiftcardCategory> {
    const category = await this.categoryRepo.findOne({ where: { id } });
    if (!category) {
      throw new Error('Category not found');
    }

    category.status = 'ACTIVE';
    return await this.categoryRepo.save(category);
  }

}