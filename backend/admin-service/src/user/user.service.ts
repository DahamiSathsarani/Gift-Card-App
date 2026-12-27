import { HttpException, HttpStatus, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from './user.entity';
import { CreateAdminDto } from './dto/create-admin.dto';

@Injectable()
export class UserService {
    constructor(
        @InjectRepository(User)
        private readonly userRepository: Repository<User>,
    ) {}

    async findByEmail(email: string): Promise<User | null> {
        return this.userRepository.findOne({ where: { email } });
    }

    async create(dto: CreateAdminDto): Promise<User> {
        const hashedPassword = await bcrypt.hash(dto.password, 10);
        const user = this.userRepository.create({
            ...dto,
            password: hashedPassword,
        });
        return this.userRepository.save(user);
    }

    async storeOtp(email: string, otp: string): Promise<boolean> {
        const result = await this.userRepository.update(
            { email },
            {
            otp,
            otpExpiry: new Date(Date.now() + 1 * 60000), 
            }
        );

        return result.affected !== 0;
    }

    async verifyStoredOtp(email: string, otp: string): Promise<any> {
        const user = await this.findByEmail(email);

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
        
         return {
            statusCode: HttpStatus.OK,
            message: 'OTP verified successfully',
            user,
        };
    }

}
