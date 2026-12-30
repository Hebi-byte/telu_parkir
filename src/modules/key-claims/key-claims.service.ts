import { Injectable, ForbiddenException, NotFoundException, ConflictException } from '@nestjs/common';
import { CreateKeyClaimDto } from './create-key-claim.dto';
import { ReviewKeyClaimDto } from './review-key-claim.dto';
import { KeyClaim } from './key-claim.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Injectable()
export class KeyClaimsService {
  async create(dto: CreateKeyClaimDto, currentUser: AuthenticatedUser): Promise<KeyClaim> {
    // Cek key report ada dan status-nya pending
    // TODO: Fetch from Supabase

    // Cek duplikat pending per claimant per key_report
    // TODO: Check existing claims

    // Buat klaim request baru
    const newClaim: KeyClaim = {
      id: 'kc-new',
      key_report_id: dto.key_report_id,
      claimant_id: currentUser.id,
      proof_note: dto.proof_note,
      proof_photo: dto.proof_photo,
      status: 'pending',
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };

    return newClaim;
  }

  async review(id: string, dto: ReviewKeyClaimDto, currentUser: AuthenticatedUser): Promise<KeyClaim> {
    // Staff-only validation
    if (currentUser.role !== 'admin' && currentUser.userType !== 'satpam') {
      throw new ForbiddenException('Hanya staff atau admin yang dapat meninjau klaim');
    }

    // TODO: Update claim status di Supabase
    // Logic: approved -> set key_reports.owner_id = claimant_id
    //        rejected -> status ditolak

    return {
      id,
      key_report_id: 'kr-dummy',
      claimant_id: currentUser.id,
      status: dto.status,
      reviewed_by: currentUser.id,
      reviewed_at: new Date().toISOString(),
      review_note: dto.review_note,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };
  }
}