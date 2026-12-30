import { Injectable, ForbiddenException, NotFoundException, ConflictException } from '@nestjs/common';
import { CreateViolationReportDto, VerifyViolationReportDto, RejectViolationReportDto } from './violation-report.dto';
import { ViolationReport } from './violation-report.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class ViolationReportsService {
  async findAll(status: string, currentUser: AuthenticatedUser): Promise<ViolationReport[]> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat melihat daftar seluruh laporan');
    }
    // TODO: Supabase query filtered by status
    return [];
  }

  async findByUser(userId: string): Promise<ViolationReport[]> {
    // TODO: Supabase query where reported_by = userId
    return [];
  }

  async findOne(id: string, currentUser: AuthenticatedUser): Promise<ViolationReport> {
    // TODO: Fetch from Supabase with access check
    return {
      id,
      reported_by: currentUser.id,
      violation_type: 'parkir_sembarangan',
      potential_points: 10,
      evidence_photos: [],
      status: 'pending',
      points_applied: 0,
      priority: false,
      semester: '2026-1',
      created_at: new Date(),
      updated_at: new Date(),
    };
  }

  async create(dto: CreateViolationReportDto, currentUser: AuthenticatedUser): Promise<ViolationReport> {
    const isStaff = currentUser.role === 'admin' || currentUser.userType === 'satpam';

    const newReport: ViolationReport = {
      id: 'rep-new',
      reported_by: currentUser.id,
      violation_type: dto.violation_type,
      potential_points: 10,
      evidence_photos: dto.evidence_photos,
      status: isStaff ? 'valid' : 'pending',
      reporter_note: dto.reporter_note,
      points_applied: isStaff ? 10 : 0,
      priority: false,
      semester: '2026-1',
      zone_id: dto.zone_id,
      created_at: new Date(),
      updated_at: new Date(),
    };

    return newReport;
  }

  async verify(id: string, dto: VerifyViolationReportDto, currentUser: AuthenticatedUser): Promise<ViolationReport> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat memverifikasi laporan');
    }

    return {
      id,
      reported_by: 'user-dummy',
      violation_type: 'parkir_sembarangan',
      potential_points: 10,
      evidence_photos: [],
      status: 'valid',
      officer_note: dto.officer_note,
      points_applied: 10,
      priority: false,
      semester: '2026-1',
      created_at: new Date(),
      updated_at: new Date(),
    };
  }

  async reject(id: string, dto: RejectViolationReportDto, currentUser: AuthenticatedUser): Promise<ViolationReport> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat menolak laporan');
    }

    return {
      id,
      reported_by: 'user-dummy',
      violation_type: 'parkir_sembarangan',
      potential_points: 10,
      evidence_photos: [],
      status: 'rejected',
      officer_note: dto.explanation,
      points_applied: 0,
      priority: false,
      semester: '2026-1',
      created_at: new Date(),
      updated_at: new Date(),
    };
  }
}