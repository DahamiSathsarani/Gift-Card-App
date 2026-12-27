import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreateReportDto } from './dto/create-report.dto';
import { Complaint } from './complaint.entity';
import { LogClientService } from 'src/shared/log-client/log-client.service';
import { UserClientService } from 'src/shared/user-client/user-client.service';

@Injectable()
export class ComplaintService {
  constructor(
    @InjectRepository(Complaint)
    private readonly complaintRepository: Repository<Complaint>,
    private readonly logClientService: LogClientService, 
    private readonly userClientService: UserClientService,
  ) {}

  async create(createReportDto: CreateReportDto, screenshotFilename?: string): Promise<Complaint> {
    const complaint = this.complaintRepository.create({
      ...createReportDto,
      attachmentUrl: screenshotFilename,
      status: 'PENDING',
    });

    const savedComplaint = await this.complaintRepository.save(complaint);

    let sender: any = null;
    try {
      sender = await this.userClientService.getUserByMobileNumber(savedComplaint.user_mobile);
    } catch (error) {
      console.warn('Failed to fetch sender:', error?.message || error);
    }

    try {
      if (sender) {
        await this.logClientService.log(
          'create_complaint',
          sender.id,
          {
            complaintId: savedComplaint.id,
            type: savedComplaint.type,
            description: savedComplaint.description,
          }
        );
      }
    } catch (error) {
      console.warn('Failed to log complaint creation:', error?.message || error);
    }

    return savedComplaint;
  }

  async findAll(): Promise<Complaint[]> {
    return this.complaintRepository.find();
  }
}
