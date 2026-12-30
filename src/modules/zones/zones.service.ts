import { Injectable, UnauthorizedException, ForbiddenException } from '@nestjs/common';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { CreateZoneDto } from './create-zone.dto';
import { Zone } from './zone.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class ZonesService {
  async findAllActive(): Promise<Zone[]> {
    // TODO: Implement actual Supabase query with is_active = true filter
    // For now return dummy active zones
    return [
      { id: 'zone-1', kode: 'UTD', nama: 'Universitas Telkom', is_active: true, created_at: new Date(), updated_at: new Date() },
      { id: 'zone-2', kode: 'DEPO', nama: 'Depok', is_active: true, created_at: new Date(), updated_at: new Date() },
    ];
  }

  async create(dto: CreateZoneDto, currentUser: AuthenticatedUser) {
    if (currentUser.role !== 'admin') {
      throw new ForbiddenException('Hanya admin yang bisa membuat zona');
    }

    // TODO: Implement actual Supabase insert with duplicate kode check (409)
    // For now, just return created zone
    const newZone: Zone = {
      id: 'zone-new',
      kode: dto.kode,
      nama: dto.nama,
      is_active: true,
      created_at: new Date(),
      updated_at: new Date(),
    };
    return newZone;
  }

  async update(id: string, dto: CreateZoneDto, currentUser: AuthenticatedUser) {
    if (currentUser.role !== 'admin') {
      throw new ForbiddenException('Hanya admin yang bisa update zona');
    }

    // TODO: Implement actual Supabase update with duplicate kode check
    return { id, ...dto, updated_at: new Date() };
  }
}