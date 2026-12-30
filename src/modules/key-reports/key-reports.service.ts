import { Injectable, ForbiddenException, NotFoundException, ConflictException, BadRequestException } from '@nestjs/common';
import { CreateKeyReportDto } from './create-key-report.dto';
import { KeyReport } from './key-report.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class KeyReportsService {
  async findAll(status: string, currentUser: AuthenticatedUser): Promise<KeyReport[]> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat melihat seluruh key reports');
    }
    // TODO: Supabase query filtered by status
    return [];
  }

  async findByUser(userId: string): Promise<KeyReport[]> {
    // TODO: Supabase query where reporter_id = userId
    return [];
  }

  async findOne(id: string, currentUser: AuthenticatedUser): Promise<KeyReport> {
    // TODO: Fetch from Supabase with access check
    // Check: non-staff tidak boleh set owner/key_code; return dua kali 409
    return {
      id,
      reporter_id: currentUser.id,
      zone_id: 'zone-dummy',
      code: 'KEY_FOUND',
      found: true,
      notes: 'Temuan publik',
      evidence_photos: [],
      status: 'pending',
      points_applied: 0,
      reported_at: new Date(),
      created_at: new Date(),
      updated_at: new Date(),
    };
  }

  async create(dto: CreateKeyReportDto, currentUser: AuthenticatedUser): Promise<KeyReport> {
    // Validasi code dan menghitung potential_points (akan dikonfirmasi sesudah decision BK-19)
    // User tidak boleh spoof offender/vehicle/status/poin
    // verify dua kali 409; reject tanpa alasan 422; poin > potential 422; lintas user 404

    // Normalisasi code (uppercase, trim)
    const normalizedCode = dto.code.toUpperCase().trim();

    // Default potential points (akan diambil dari violation_types setelah decision BK-19)
    const defaultPotentialPoints = 10;

    const newReport: KeyReport = {
      id: 'kr-new',
      reporter_id: currentUser.id,
      zone_id: dto.zone_id,
      code: normalizedCode,
      found: dto.found,
      notes: dto.notes,
      evidence_photos: dto.evidence_photos || [],
      status: 'pending',
      points_applied: 0,
      reported_at: new Date(),
      created_at: new Date(),
      updated_at: new Date(),
    };

    return newReport;
  }

  async verify(id: string, currentUser: AuthenticatedUser): Promise<KeyReport> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat mengverify key report');
    }

    // TODO: Update status menjadi 'verified' di Supabase
    // Check: return dua kali 409
    return {
      id,
      reporter_id: 'user-dummy',
      zone_id: 'zone-dummy',
      code: 'KEY_FOUND',
      found: true,
      notes: 'Divalidasi oleh staff',
      evidence_photos: [],
      status: 'verified',
      points_applied: 10,
      reported_at: new Date(),
      verified_at: new Date(),
      verified_by: currentUser.id,
      created_at: new Date(),
      updated_at: new Date(),
    };
  }

  async reject(id: string, currentUser: AuthenticatedUser): Promise<KeyReport> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat menolak key report');
    }

    // TODO: Update status menjadi 'rejected' dengan alasan
    return {
      id,
      reporter_id: 'user-dummy',
      zone_id: 'zone-dummy',
      code: 'KEY_FOUND',
      found: false,
      notes: 'Ditolak oleh staff',
      evidence_photos: [],
      status: 'rejected',
      points_applied: 0,
      reported_at: new Date(),
      verified_at: new Date(),
      verified_by: currentUser.id,
      created_at: new Date(),
      updated_at: new Date(),
    };
  }
}