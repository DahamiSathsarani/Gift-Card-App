import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Notification } from './notification.entity';

@Injectable()
export class NotificationService {
  constructor(@InjectRepository(Notification) private notificationRepo: Repository<Notification>) {}

  async createNotification(data: {
    user_mobile: string;
    title: string;
    message: string;
  }) {
    const log = this.notificationRepo.create({
      ...data,
      isRead: false,
    });
    return this.notificationRepo.save(log);
  }

  async findNotifications(user_mobile: string): Promise<any[]> {
    const notifications = await this.notificationRepo.find({
      where: {
        user_mobile,
      },
    });

    return notifications;
  }

  async markAsRead(id: number): Promise<void> {
    await this.notificationRepo.update(id, { isRead: true });
  }

}
