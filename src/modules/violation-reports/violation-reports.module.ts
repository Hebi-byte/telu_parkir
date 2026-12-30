import { Module } from '@nestjs/common';
import { ViolationReportsController } from './violation-reports.controller';
import { ViolationReportsService } from './violation-reports.service';

@Module({
  controllers: [ViolationReportsController],
  providers: [ViolationReportsService],
})
export class ViolationReportsModule {}