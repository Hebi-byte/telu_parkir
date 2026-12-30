import { Injectable, ForbiddenException, NotFoundException } from '@nestjs/common';
import { CreateVehicleDto } from './create-vehicle.dto';
import { Vehicle } from './vehicle.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class VehiclesService {
  async findByUser(userId: string): Promise<Vehicle[]> {
    // TODO: Supabase query where user_id = userId
    return [
      {
        id: 'veh-1',
        user_id: userId,
        plat_nomor: 'D 1234 ABC',
        jenis: 'motor',
        merk: 'Honda',
        warna: 'Hitam',
        is_verified: false,
        created_at: new Date(),
        updated_at: new Date(),
      },
    ];
  }

  async create(dto: CreateVehicleDto, currentUser: AuthenticatedUser): Promise<Vehicle> {
    // Normalisasi plat nomor (uppercase, hapus spasi berlebih)
    const normalizedPlat = dto.plat_nomor.toUpperCase().trim();

    // Owner tidak bisa set is_verified secara mandiri (selalu false saat created)
    const newVehicle: Vehicle = {
      id: 'veh-new',
      user_id: currentUser.id,
      plat_nomor: normalizedPlat,
      jenis: dto.jenis,
      merk: dto.merk,
      warna: dto.warna,
      is_verified: false, // Guard: user tidak boleh set true
      created_at: new Date(),
      updated_at: new Date(),
    };

    // TODO: Supabase insert with unique plat_nomor check (409)
    return newVehicle;
  }

  async verify(id: string, currentUser: AuthenticatedUser): Promise<Vehicle> {
    // Hanya staff atau admin yang boleh verifikasi kendaraan
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau satpam yang dapat memverifikasi kendaraan');
    }

    // TODO: Supabase update is_verified = true
    return {
      id,
      user_id: 'user-dummy',
      plat_nomor: 'D 1234 ABC',
      jenis: 'motor',
      is_verified: true,
      created_at: new Date(),
      updated_at: new Date(),
    };
  }

  async delete(id: string, currentUser: AuthenticatedUser): Promise<void> {
    // TODO: Check if vehicle belongs to user or user is admin, then delete
  }
}