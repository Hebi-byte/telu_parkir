import { Module } from '@nestjs/common';
import { SupabaseService } from '../../supabase/supabase.service';
import { DashboardController } from './dashboard.controller';

@Module({
  controllers: [DashboardController],
  providers: [SupabaseService],
  exports: [DashboardController],
})
export class DashboardModule {}