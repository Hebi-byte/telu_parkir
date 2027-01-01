
import {
  Injectable,
  ForbiddenException,
  NotFoundException,
  ConflictException,
  BadRequestException,
} from '@nestjs/common';

import { SupabaseService } from '../../supabase/supabase.service';
import {
  CreateViolationReportDto,
  VerifyViolationReportDto,
  RejectViolationReportDto,
} from './violation-report.dto';
import { ViolationReport } from './violation-report.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class ViolationReportsService {
  constructor(private readonly supabase: SupabaseService) {}

  async findAll(
    status: string | undefined,
    currentUser: AuthenticatedUser,
  ): Promise<ViolationReport[]> {
    this.ensureStaff(currentUser);

    let query = this.supabase
      .forUser(currentUser.accessToken)
      .from('violation_reports')
      .select('*')
      .order('created_at', { ascending: false });

    if (status) {
      query = query.eq('status', status);
    }

    const { data, error } = await query;

    if (error) {
      throw new BadRequestException(error.message);
    }

    return (data ?? []) as ViolationReport[];
  }

  async findByUser(
    currentUser: AuthenticatedUser,
  ): Promise<ViolationReport[]> {
    const { data, error } = await this.supabase
      .forUser(currentUser.accessToken)
      .from('violation_reports')
      .select('*')
      .eq('reporter_id', currentUser.id)
      .order('created_at', { ascending: false });

    if (error) {
      throw new BadRequestException(error.message);
    }

    return (data ?? []) as ViolationReport[];
  }

  async findOne(
    id: string,
    currentUser: AuthenticatedUser,
  ): Promise<ViolationReport> {
    const { data, error } = await this.supabase
      .forUser(currentUser.accessToken)
      .from('violation_reports')
      .select('*')
      .eq('id', id)
      .maybeSingle();

    if (error) {
      throw new BadRequestException(error.message);
    }

    if (!data) {
      throw new NotFoundException('Laporan pelanggaran tidak ditemukan');
    }

    return data as ViolationReport;
  }

  async create(
  dto: CreateViolationReportDto,
  currentUser: AuthenticatedUser,
): Promise<ViolationReport> {
  const pointRules: Record<string, number> = {
    'Parkir tidak sesuai marka': 1,
    'Menghalangi akses jalan': 4,
    'Parkir di area terlarang': 7,
  };

  const potentialPoints = pointRules[dto.violation_type];

  if (potentialPoints === undefined) {
    throw new BadRequestException('Jenis pelanggaran tidak valid');
  }

  const { data, error } = await this.supabase
    .forUser(currentUser.accessToken)
    .from('violation_reports')
    .insert({
      reporter_id: currentUser.id,
      reported_plate: dto.plate_number
      .toUpperCase()
      .replace(/\s+/g, ''),
      violation_type: dto.violation_type,
      category: dto.violation_type,
      location: dto.location,
      zone: dto.location,
      evidence_photos: dto.evidence_photos,
      reporter_note: dto.reporter_note ?? null,
      potential_points: potentialPoints,
      points_applied: 0,
      status: 'pending',
    })
    .select('*')
    .single();

  if (error) {
    throw new BadRequestException(error.message);
  }

  return data as ViolationReport;
}
  async verify(
    id: string,
    dto: VerifyViolationReportDto,
    currentUser: AuthenticatedUser,
  ): Promise<ViolationReport> {
    this.ensureStaff(currentUser);

    const { data, error } = await this.supabase
      .forUser(currentUser.accessToken)
      .rpc('verify_violation_report', {
        p_report_id: id,
        p_points_applied: dto.points_applied ?? null,
      })
      .single();

    if (error) {
      this.handleRpcError(error.message);
    }

    return data as ViolationReport;
  }

  async reject(
    id: string,
    dto: RejectViolationReportDto,
    currentUser: AuthenticatedUser,
  ): Promise<ViolationReport> {
    this.ensureStaff(currentUser);

    const { data, error } = await this.supabase
      .forUser(currentUser.accessToken)
      .rpc('reject_violation_report', {
        p_report_id: id,
        p_reason: dto.reason,
        p_explanation: dto.explanation ?? null,
      })
      .single();

    if (error) {
      this.handleRpcError(error.message);
    }

    return data as ViolationReport;
  }

  private ensureStaff(user: AuthenticatedUser): void {
    if (user.role !== 'admin' && user.userType !== 'satpam') {
      throw new ForbiddenException(
        'Hanya petugas atau admin yang dapat melakukan tindakan ini',
      );
    }
  }

  private handleRpcError(message: string): never {
    const normalized = message.toLowerCase();

    if (normalized.includes('unauthorized')) {
      throw new ForbiddenException(message);
    }

    if (normalized.includes('already been processed')) {
      throw new ConflictException(message);
    }

    if (
      normalized.includes('must be between') ||
      normalized.includes('rejection reason is required')
    ) {
      throw new BadRequestException(message);
    }

    if (normalized.includes('not found')) {
      throw new NotFoundException(message);
    }

    throw new BadRequestException(message);
  }
}
