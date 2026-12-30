import { Injectable, ForbiddenException, NotFoundException } from '@nestjs/common';
import { ViolationAppeal } from './violation-appeal.interface';
import { ReviewAppealDto } from './review-appeal.dto';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class ViolationAppealsService {
  async findAll(currentUser: AuthenticatedUser): Promise<ViolationAppeal[]> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat melihat seluruh appeals');
    }
    // TODO: Supabase query with RLS
    return [];
  }

  async findOne(id: string, currentUser: AuthenticatedUser): Promise<ViolationAppeal> {
    // TODO: Fetch from Supabase with access check via RLS
    return {
      id,
      violation_report_id: 'rep-dummy',
      appellant_id: currentUser.id,
      reason: 'Sanggahan pelapor',
      evidence_photos: [],
      status: 'pending',
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };
  }

  async review(id: string, dto: ReviewAppealDto, currentUser: AuthenticatedUser): Promise<ViolationAppeal> {
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat meninjau appeals');
    }

    // TODO: Update appeal status in Supabase
    // Logic: if accepted -> update violation_report points_applied = 0, add point_mutations, activity_logs
    // if rejected -> just update status

    return {
      id,
      violation_report_id: 'rep-dummy',
      appellant_id: currentUser.id,
      reason: 'Sanggahan pelapor',
      evidence_photos: [],
      status: dto.status,
      reviewed_by: currentUser.id,
      reviewed_at: new Date().toISOString(),
      review_note: dto.review_note,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };
  }
}