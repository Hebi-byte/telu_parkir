import { Injectable, BadRequestException, ForbiddenException } from '@nestjs/common';
import { SupabaseService } from '../../supabase/supabase.service';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class StorageService {
  constructor(private readonly supabaseService: SupabaseService) {}

  private validateBucket(bucket: string) {
    const allowedBuckets = ['avatars', 'violations', 'keys', 'vehicles'];
    if (!allowedBuckets.includes(bucket)) {
      throw new BadRequestException(`Bucket tidak valid: ${bucket}`);
    }
  }

  async getSignedUrl(bucket: string, path: string, expiresIn: number, user: AuthenticatedUser) {
    this.validateBucket(bucket);

    // Validasi path kepemilikan user jika bukan avatars publik atau staff
    if (bucket === 'avatars' || bucket === 'vehicles') {
      if (!path.includes(user.id) && user.role !== 'admin' && user.userType !== 'satpam') {
        throw new ForbiddenException('Akses ke file ini ditolak');
      }
    }

    // TODO: Pakai Supabase client untuk generate signed URL
    return {
      bucket,
      path,
      signedUrl: `https://dummy-supabase-url.co/storage/v1/object/sign/${bucket}/${path}?token=dummy`,
      expiresIn,
    };
  }

  async deleteFile(bucket: string, path: string, user: AuthenticatedUser) {
    this.validateBucket(bucket);

    // Pastikan user memiliki akses menghapus file miliknya atau admin
    if (!path.includes(user.id) && user.role !== 'admin') {
      throw new ForbiddenException('Tidak diizinkan menghapus file ini');
    }

    // TODO: Supabase storage delete
    return {
      success: true,
      message: `File ${path} di bucket ${bucket} berhasil dihapus`,
    };
  }
}