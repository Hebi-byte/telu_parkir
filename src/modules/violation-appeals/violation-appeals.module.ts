import { Module } from '@nestjs/common';
import { ViolationAppealsController } from './violation-appeals.controller';
import { ViolationAppealsService } from './violation-appeals.service';

@Module({
  controllers: [ViolationAppealsController],
  providers: [ViolationAppealsService],
})
export class ViolationAppealsModule {}