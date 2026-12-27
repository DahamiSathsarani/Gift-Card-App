import { Injectable, Inject, OnModuleInit } from '@nestjs/common';
import { ClientProxy } from '@nestjs/microservices';
import { firstValueFrom, throwError } from 'rxjs';
import { retry, catchError } from 'rxjs/operators';

@Injectable()
export class UserClientService implements OnModuleInit {
  constructor(
    @Inject('USER_SERVICE') private readonly userClient: ClientProxy,
  ) {}

  async onModuleInit() {
    try {
      await this.userClient.connect();
      console.log('Connected to User Microservice');
    } catch (error) {
      console.error('Failed to connect to User Microservice:', error.message);
    }
  }

  async getUserByMobileNumber(mobile_number: string) {
    try {
      return await firstValueFrom(
        this.userClient.send('get_user', { mobile_number }).pipe(
          retry(3),
          catchError(err => {
            console.error(`Error getting user (${mobile_number}):`, err.message);
            return throwError(() => err);
          })
        )
      );
    } catch (error) {
      console.error(`Failed to get user (${mobile_number}):`, error.message);
      return null;
    }
  }
}
