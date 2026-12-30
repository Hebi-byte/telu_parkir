export interface KeyClaim {
  id: string;
  key_report_id: string;
  claimant_id: string;
  proof_note?: string;
  proof_photo?: string;
  status: 'pending' | 'approved' | 'rejected';
  reviewed_by?: string;
  reviewed_at?: string;
  review_note?: string;
  created_at: string;
  updated_at: string;
}