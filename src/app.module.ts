
import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule } from '@nestjs/config';

import { HealthModule } from './modules/health/health.module';
import { SupabaseModule } from './supabase/supabase.module';
import { SupabaseAuthGuard } from './common/guards/supabase-auth.guard';
import { RolesGuard } from './common/guards/roles.guard';

import { ProfilesModule } from './modules/profiles/profiles.module';
import { AdminUsersModule } from './modules/admin-users/admin-users.module';
import { ZonesModule } from './modules/zones/zones.module';
import { VehiclesModule } from './modules/vehicles/vehicles.module';
import { StorageModule } from './modules/storage/storage.module';
import { ViolationReportsModule } from './modules/violation-reports/violation-reports.module';
import { DashboardModule } from './modules/dashboard/dashboard.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    SupabaseModule,
    HealthModule,
    ProfilesModule,
    AdminUsersModule,
    ZonesModule,
    VehiclesModule,
    StorageModule,
    ViolationReportsModule,
    DashboardModule,
  ],
  providers: [
    {
      provide: APP_GUARD,
      useClass: SupabaseAuthGuard,
    },
    {
      provide: APP_GUARD,
      useClass: RolesGuard,
    },
  ],
})
export class AppModule {}
