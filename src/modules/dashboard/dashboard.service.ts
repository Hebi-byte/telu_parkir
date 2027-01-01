import { Injectable } from '@nestjs/common';
import { SupabaseService } from '../../supabase/supabase.service';

@Injectable()
export class DashboardService {
  constructor(private readonly supabaseService: SupabaseService) {}

  async getAdminDashboard() {
    const client = this.supabaseService.admin;
    return client.rpc('get_admin_dashboard', { p_semester: '2026-1' });
  }

  async getSatpamDashboard() {
    const client = this.supabaseService.admin;
    return client.rpc('get_satpam_dashboard', {});
  }

  async getAppSettings() {
    const client = this.supabaseService.admin;
    return client.from('app_settings').select('key, value').maybeSingle();
  }
}