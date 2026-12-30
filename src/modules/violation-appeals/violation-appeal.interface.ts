export interface ViolationAppeal {
  id: string;
  violation_report_id: string;
  appellant_id: string;
  reason: string;
  evidence_photos: string[];
  status: 'pending' | 'accepted' | 'rejected';
  reviewed_by?: string;
  reviewed_at?: string;
  review_note?: string;
  created_at: string;
  updated_at: string;
}