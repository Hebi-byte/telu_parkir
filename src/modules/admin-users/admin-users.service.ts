import { Injectable, UnauthorizedException, ForbiddenException } from '@nestjs/common';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { CreateAdminUserDto } from './create-admin-user.dto';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class AdminUsersService {
  async create(dto: CreateAdminUserDto, currentUser: AuthenticatedUser) {
    // Hanya user dengan role admin yang boleh membuat user baru
    if (currentUser.role !== 'admin') {
      throw new ForbiddenException('Hanya admin yang bisa membuat user');
    }

    // Validasi staff_id unik
    // TODO: Implement actual Supabase check
    // For now, assume validation passes

    // Proteksi: tidak bisa buat user yang jadi admin terakhir (jika ada logic ini)
    // TODO: Check if this would be the last admin

    // TODO: Implement actual Supabase insert with service role
    return {
      id: 'temp-id',
      staff_id: dto.staff_id,
      name: dto.name,
      email: dto.email,
      user_type: dto.user_type,
      role: dto.role,
      created_at: new Date(),
    };
  }

  async update(id: string, dto: CreateAdminUserDto, currentUser: AuthenticatedUser) {
    if (currentUser.role !== 'admin') {
      throw new ForbiddenException('Hanya admin yang bisa update user');
    }

    // TODO: Implement actual Supabase update
    return { id, ...dto };
  }

  async resetPassword(id: string, newPassword: string, currentUser: AuthenticatedUser) {
    if (currentUser.role !== 'admin') {
      throw new ForbiddenException('Hanya admin yang bisa reset password');
    }

    // TODO: Implement actual Supabase password reset
    return { id, newPassword, resetBy: currentUser.id };
  }

  async banUser(id: string, currentUser: AuthenticatedUser) {
    if (currentUser.role !== 'admin') {
      throw new ForbiddenException('Hanya admin yang bisa ban user');
    }

    // Proteksi: tidak boleh ban admin terakhir
    // TODO: Check if this user is the last admin
    
    // TODO: Implement actual Supabase update is_ban status
    return { id, bannedBy: currentUser.id, bannedAt: new Date() };
  }
}