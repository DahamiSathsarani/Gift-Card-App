import { Controller, Post, Body } from '@nestjs/common';
import { UserService } from './user.service';
import { CreateAdminDto } from './dto/create-admin.dto';

@Controller('admin')
export class UserController {
  constructor(private readonly usersService: UserService) {}

  @Post('register')
  async register(@Body() dto: CreateAdminDto) {
    return this.usersService.create(dto);
  }

}
