import { Controller, Get } from '@nestjs/common';
import { SupabaseService } from '../../supabase/supabase.service';

@Controller('dashboard')
export class DashboardController {
  constructor(private readonly supabaseService: SupabaseService) {}

  @Get('admin')
  async getAdminDashboard() {
    const client = this.supabaseService.admin;
    return client.rpc('get_admin_dashboard', { p_semester: '2026-1' });
  }

  @Get('satpam')
  async getSatpamDashboard() {
    const client = this.supabaseService.admin;
    return client.rpc('get_satpam_dashboard', {});
  }

  @Get('settings')
  async getAppSettings() {
    const client = this.supabaseService.admin;
    return client.from('app_settings').select('key, value').maybeSingle();
  }
}