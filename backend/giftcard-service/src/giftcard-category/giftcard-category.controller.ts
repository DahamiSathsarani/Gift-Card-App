import { Controller, Post, Body, UploadedFiles, UseInterceptors, Get, Delete, ParseIntPipe, Param, HttpException, HttpStatus, Patch } from '@nestjs/common';
import { GiftcardCategoryService } from './giftcard-category.service';
import { CreateCategoryDto } from './dto/create-category.dto';
import { FileFieldsInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { extname } from 'path';
import { existsSync, mkdirSync } from 'fs';

@Controller('giftcard-categories')
export class GiftcardCategoryController {
  constructor(private readonly categoryService: GiftcardCategoryService) {}

  @Post('create')
  @UseInterceptors(
    FileFieldsInterceptor(
      [
        { name: 'icon', maxCount: 1 },
        { name: 'designs', maxCount: 10 },
      ],
      {
        storage: diskStorage({
          destination: (req, file, cb) => {
            const folder =
              file.fieldname === 'icon' ? './uploads/icons' : './uploads/designs';

            if (!existsSync(folder)) {
              mkdirSync(folder, { recursive: true });
            }

            cb(null, folder);
          },
          filename: (req, file, cb) => {
            const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
            cb(null, uniqueSuffix + extname(file.originalname));
          },
        }),
      },
    ),
  )
  async createCategory(
    @Body() dto: CreateCategoryDto,
    @UploadedFiles()
    files: {
      icon?: Express.Multer.File[];
      designs?: Express.Multer.File[];
    },
  ) {
    return this.categoryService.createCategory(dto, files.icon?.[0], files.designs || []);
  }

  @Get('get')
  async getAll() {
    return this.categoryService.getAllCategories();
  }

  @Delete('delete/:id')
  async deleteCategory(@Param('id', ParseIntPipe) id: number) {
    try {
      const deletedCategory = await this.categoryService.deleteCategory(id);
      return {
        message: 'Category marked as inactive successfully',
        category: deletedCategory,
      };
    } catch (error) {
      throw new HttpException(error.message || 'Error deleting category', HttpStatus.NOT_FOUND);
    }
  }

  @Patch('activate/:id')
  async activateCategory(@Param('id', ParseIntPipe) id: number) {
    try {
      const activatedCategory = await this.categoryService.activateCategory(id);
      return {
        message: 'Category marked as active successfully',
        category: activatedCategory,
      };
    } catch (error) {
      throw new HttpException(error.message || 'Error activating category', HttpStatus.NOT_FOUND);
    }
  }
}
