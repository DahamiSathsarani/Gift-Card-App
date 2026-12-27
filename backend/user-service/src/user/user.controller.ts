import { Controller, Post, Body, Put, Get, Param, Patch, UseInterceptors, UploadedFile } from '@nestjs/common';
import { UserService } from './user.service';
import { CreateUserMobileDto } from './dto/create-user-mobile.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';
import { UpdateUserDto } from './dto/user.dto';
import { ResetPasswordDto } from './dto/reset-password.dto';
import { MessagePattern } from '@nestjs/microservices';
import { FileInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { extname } from 'path';
import { UpdatePasswordDto } from './dto/update-password.dto';

@Controller('users')
export class UserController {
  constructor(private readonly userService: UserService) {}

  @Post('register-mobile')
  async registerWithMobile(@Body() dto: CreateUserMobileDto) {
    return this.userService.registerWithMobile(dto);
  }

  @Post('login')
  async login(@Body() body: { mobile_number: string; password: string }) {
    return this.userService.login(body.mobile_number, body.password);
  }

  @Post('generate-otp')
  async generateOtp(@Body() dto: CreateUserMobileDto) {
    return this.userService.generateAndSendOtp(dto.mobile_number);
  }

  @Post('verify-otp')
  async verifyOtp(@Body() verifyOtpDto: VerifyOtpDto) {
  return this.userService.verifyOtp(verifyOtpDto); 
  }

  @Put('update-user')
  @UseInterceptors(
    FileInterceptor('profile_picture', {
      storage: diskStorage({
        destination: './uploads/users',  
        filename: (req, file, cb) => {
          const uniqueName = Date.now() + '-' + Math.round(Math.random() * 1e9);
          cb(null, uniqueName + extname(file.originalname));
        },
      }),
    }),
  )
  async updateUser(
    @UploadedFile() profilePic: Express.Multer.File,
    @Body() updateUserDto: UpdateUserDto,
  ) {
    return await this.userService.updateUser(updateUserDto, profilePic?.filename);
  }

  @Get('get-user/:phoneNumber')
  async getUserDetails(@Param('phoneNumber') phoneNumber: string) {
    return this.userService.getUserDetails(phoneNumber);
  }

  @Patch('delete/:mobile_number')
  async deleteUser(
    @Param('mobile_number') mobile_number: string,
    @Body('reason') reason?: string
  ) {
    return this.userService.deleteUser(mobile_number, reason);
  }

  @Post('reset-password')
  async resetPassword(@Body() resetPasswordDto: ResetPasswordDto) {
    return this.userService.resetPassword(resetPasswordDto.mobile_number, resetPasswordDto.newPassword);
  }

  @Get('get-all')
  async getAllUsers() {
    return this.userService.getAllUsers();
  }

  @Put('update-password')
  async updatePassword(@Body() body: UpdatePasswordDto) {
    const { mobile_number, old_password, new_password } = body;
    return this.userService.updatePassword(mobile_number, old_password, new_password);
  }

  @MessagePattern('get_user')
  async getUser(data: { mobile_number: string }) {
    const { mobile_number } = data;
    return this.userService.getUserDetails(mobile_number);
  }

}
