export interface KeyReport {
  id: string;
  reporter_id: string; // user yang melaporkan
  zone_id?: string;
  code: string; // code pelanggaran
  found: boolean;
  notes?: string; // catatan pelapor
  evidence_photos: string[]; // foto bukti (signed URLs)
  status: 'pending' | 'verified' | 'rejected';
  points_applied: number;
  reported_at: Date;
  verified_at?: Date;
  verified_by?: string;
  created_at: Date;
  updated_at: Date;
}