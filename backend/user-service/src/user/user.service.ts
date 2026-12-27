import { Injectable, HttpException, HttpStatus, NotFoundException, UnauthorizedException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from './user.entity';
import { CreateUserMobileDto } from './dto/create-user-mobile.dto';
import * as otpGenerator from 'otp-generator';
import * as twilio from 'twilio'; 
import { VerifyOtpDto } from './dto/verify-otp.dto';
import { UpdateUserDto } from './dto/user.dto';
import * as bcrypt from 'bcrypt';
import { JwtService } from '@nestjs/jwt';
import * as QRCode from 'qrcode';
import { LogClientService } from 'src/shared/log-client/log-client.service';
import { ConfigService } from '@nestjs/config';
import { NotificationClientService } from 'src/shared/notification-client/notification-client.service';
import { GiftcardClientService } from 'src/shared/giftcard-client/giftcard-client.service';

@Injectable()
export class UserService {
  private readonly baseUrl: string;

  constructor(
    @InjectRepository(User)
    private userRepo: Repository<User>,
    private readonly jwtService: JwtService,
    private readonly logClientService: LogClientService,
    private readonly notificationClientService: NotificationClientService,
    private readonly giftcardClientService: GiftcardClientService,
    private configService: ConfigService,
  ) {
    this.baseUrl = this.configService.get<string>('BASE_URL') || 'http://localhost:3001';
  }

  async registerWithMobile(dto: CreateUserMobileDto): Promise<{ message: string }> {
    let user = await this.userRepo.findOne({ where: { mobile_number: dto.mobile_number } });

    if (!user) {
      user = this.userRepo.create({ mobile_number: dto.mobile_number });
      await this.userRepo.save(user);
    }

    await this.generateAndSendOtp(user.mobile_number);

    try {
      await this.logClientService.log('register_with_mobile', user.id, {
        mobile_number: user.mobile_number,
      });
    } catch (err) {
      console.log('Log service unavailable:', err?.message || err);
    }

    return { message: 'OTP sent successfully' };
  }

  private async sendOtpToPhone(mobile_number: string, otp: string): Promise<void> {
    const accountSid = this.configService.get<string>('TWILIO_ACCOUNT_SID');
    const authToken = this.configService.get<string>('TWILIO_AUTH_TOKEN');
    const fromNumber = this.configService.get<string>('TWILIO_PHONE_NUMBER');
    
    if (!accountSid || !authToken || !fromNumber) {
      throw new Error('Twilio configuration is missing');
    }

    const client = twilio(accountSid, authToken);

    await client.messages.create({
      body: `Your OTP is: ${otp}`,
      from: fromNumber, 
      to: mobile_number,
    });
  }

  async generateAndSendOtp(mobile_number: string): Promise<boolean> {
    const otp = otpGenerator.generate(5, {
        upperCaseAlphabets: false,
        specialChars: false,
        lowerCaseAlphabets: false,
        digits: true,
      }); 
    
      try{
        await this.userRepo.update({ mobile_number }, { otp, otpExpiry: new Date(Date.now() + 1 * 60000) });

        const user = await this.userRepo.findOne({ where: { mobile_number } });
        if (user) {
          try {
            await this.logClientService.log('otp_generated', user.id, { otp });
          } catch (err) {
            console.log('Log service unavailable:', err?.message || err);
          }
        }
        return true;
      }catch(err){
        return false;
        throw err;
      };
    
    // await this.sendOtpToPhone(mobile_number, otp);
  }

  // Verify OTP
  async verifyOtp(verifyOtpDto: VerifyOtpDto): Promise<any> {
    const { mobile_number, otp } = verifyOtpDto;

    const user = await this.userRepo.findOne({ where: { mobile_number } });

    if (!user) {
      throw new HttpException({
        statusCode: HttpStatus.NOT_FOUND,
        message: 'User not found',
      }, HttpStatus.NOT_FOUND);
    }

    if (user.otp !== otp) {
      throw new HttpException({
        statusCode: HttpStatus.BAD_REQUEST,
        message: 'Invalid OTP',
      }, HttpStatus.BAD_REQUEST);
    }

    if (new Date() > user.otpExpiry) {
      throw new HttpException({
        statusCode: HttpStatus.BAD_REQUEST,
        message: 'OTP expired',
      }, HttpStatus.BAD_REQUEST);
    }

    // OTP is correct, mark as verified
    await this.userRepo.update({ mobile_number }, { otpVerified: 1 });

    try {
      await this.logClientService.log('otp_verified', user.id);
    } catch (err) {
      console.log('Log service unavailable:', err?.message || err);
    }

    return {
      statusCode: HttpStatus.OK,
      message: 'OTP verified successfully',
      user,
    };
  }

  async login(mobile_number: string, password: string) {
    const user = await this.userRepo.findOne({ where: { mobile_number: mobile_number } });
  
    if (!user) {
      throw new HttpException('User not found', 404);
    } else if (user.isRegistered == 0) {
      throw new HttpException('Inactive User', 404);
    }
  
    const isPasswordMatch = await bcrypt.compare(password, user.password);
    if (!isPasswordMatch) {
      throw new HttpException('Invalid credentials', 401);
    }
  
    const payload = { sub: user.id, phoneNumber: user.mobile_number };
    const token = this.jwtService.sign(payload);

    try {
      await this.logClientService.log('login_success', user.id);
    } catch (err) {
      console.log('Log service unavailable:', err?.message || err);
    }
  
    return { access_token: token };
  }  

  async updateUser(updateUserDto: UpdateUserDto, profileImageFilename?: string): Promise<any> {
    const { mobile_number, password, ...otherUpdateData } = updateUserDto;

    const user = await this.userRepo.findOne({ where: { mobile_number } });

    if (!user) {
      throw new Error('User not found');
    }

    if (password) {
      const saltRounds = 10;
      const hashedPassword = await bcrypt.hash(password, saltRounds);
      user.password = hashedPassword;
    }

    if (profileImageFilename) {
      user.profile_picture = profileImageFilename;
    }

    user.status = 'ACTIVE';
    user.isRegistered = 1;

    Object.assign(user, otherUpdateData);

    const qrData = `USER:${user.mobile_number}`;
    const qrCodeDataUrl = await QRCode.toDataURL(qrData);
    user.profile_qr = qrCodeDataUrl;

    const updatedUser = await this.userRepo.save(user);

    try {
      await this.logClientService.log('user_profile_setup', user.id, {
        updatedFields: Object.keys(otherUpdateData),
      });
    } catch (err) {
      console.log('Log service unavailable:', err?.message || err);
    }

    try {
      await this.notificationClientService.notification(
        user.mobile_number,
        'Great News!',
        'Your account has been successfully created. Start shopping for gift cards now!'
      );
    } catch (err) {
      console.log('Notification service unavailable:', err?.message || err);
    }

    return updatedUser;
  }

  async getUserDetails(phoneNumber: string): Promise<any | null> {
    const user = await this.userRepo.findOne({
      where: { mobile_number: phoneNumber },
    });

    if (!user) {
      return null;
    }

    const profilePictureUrl = user.profile_picture
      ? `${this.baseUrl}/uploads/users/${user.profile_picture}`
      : '';

    return {
      ...user,
      profile_picture: profilePictureUrl,
    };
  }

  async deleteUser(mobile_number: string, reason?: string): Promise<{ message: string }> {
    const user = await this.userRepo.findOne({ where: { mobile_number } });

    if (!user) {
      throw new HttpException('User not found', HttpStatus.NOT_FOUND);
    }

    user.status = 'INACTIVE';
    user.isRegistered = 0;
    user.deleted_reason = reason || '';
    user.deleted_at = new Date();

    await this.userRepo.save(user);

    try {
      await this.logClientService.log('user_deleted', user.id, { reason: reason || null });
    } catch (err) {
      console.log('Log service unavailable:', err?.message || err);
    }

    return { message: 'User account marked as inactive' };
  }

  async resetPassword(mobile_number: string, newPassword: string): Promise<boolean> {
    const user = await this.userRepo.findOne({ where: { mobile_number } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (newPassword) {
      const saltRounds = 10;
      const hashedPassword = await bcrypt.hash(newPassword, saltRounds);
      user.password = hashedPassword;
    }

    await this.userRepo.save(user);

    try {
      await this.logClientService.log('reset_password', user.id, {
        mobile_number,
        note: 'User password was reset'
      });
    } catch (err) {
      console.log('Log service unavailable:', err?.message || err);
    }

    try {
      await this.notificationClientService.notification(
        mobile_number,
        'Password Reset Successful',
        'Your account password has been successfully reset.'
      );
    } catch (err) {
      console.log('Notification service unavailable:', err?.message || err);
    }

    return true;
  }

  async getAllUsers(): Promise<any[]> {
    const users = await this.userRepo.find();

    return Promise.all(
      users.map(async (user) => {
        const profilePictureUrl = user.profile_picture
          ? `${this.baseUrl}/uploads/users/${user.profile_picture}`
          : '';

        const giftcards = await (async () => {
          try {
            return await this.giftcardClientService.findGiftcards(user.mobile_number);
          } catch (err) {
            console.log('Giftcard service unavailable for user:', user.mobile_number, err?.message || err);
            return [];
          }
        })();

        return {
          ...user,
          profile_picture: profilePictureUrl,
          giftcards,
        };
      })
    );
  }

  async updatePassword(mobile_number: string, old_password: string, new_password: string) {
    const user = await this.userRepo.findOne({ where: { mobile_number } });
    if (!user) {
      throw new HttpException('User not found', 404);
    }

    const isMatch = await bcrypt.compare(old_password, user.password);
    if (!isMatch) {
      throw new HttpException('Old password is incorrect', 401);
    }

    const hashedPassword = await bcrypt.hash(new_password, 10);
    user.password = hashedPassword;
    await this.userRepo.save(user);

    return { message: 'Password updated successfully' };
  }
  
}
