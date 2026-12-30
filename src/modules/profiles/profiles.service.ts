import { Injectable, UnauthorizedException } from '@nestjs/common';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';
import { Profile } from './interfaces/profile.interface';
import { UpdateProfileDto } from './update-profile.dto';

@Injectable()
export class ProfilesService {
  async getMe(user: AuthenticatedUser) {
    // TODO: Implement actual Supabase query
    // For now return dummy profile
    return {
      id: user.id,
      userId: user.id,
      nama: user.email?.split('@')[0] || 'User',
      alamat: '',
      no_telp: '',
      foto_profil: '',
      created_at: new Date(),
      updated_at: new Date(),
    } as Profile;
  }

  async updateMe(user: AuthenticatedUser, dto: UpdateProfileDto) {
    // Hanya izinkan field berikut yang bisa diubah user
    const allowedFields = ['nama', 'alamat', 'no_telp', 'foto_profil'];
    const updateData: any = {};

    for (const [key, value] of Object.entries(dto)) {
      if (allowedFields.includes(key) && value !== undefined) {
        updateData[key] = value;
      }
    }

    // TODO: Implement actual Supabase update
    // For now return updated profile
    return this.getMe(user);
  }
}