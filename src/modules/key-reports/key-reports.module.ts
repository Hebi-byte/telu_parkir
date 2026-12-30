import { Module } from '@nestjs/common';
import { KeyReportsController } from './key-reports.controller';
import { KeyReportsService } from './key-reports.service';

@Module({
  controllers: [KeyReportsController],
  providers: [KeyReportsService],
})
export class KeyReportsModule {}