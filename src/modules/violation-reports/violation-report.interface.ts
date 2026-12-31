
export interface ViolationReport {
  id: string;
  report_code: string;
  reporter_id: string;
  reported_plate: string;
  vehicle_id: string | null;
  offender_id: string | null;
  violation_type: string;
  category: string;
  location: string;
  zone: string;
  evidence_photos: string[];
  status: 'pending' | 'valid' | 'rejected';
  potential_points: number;
  points_applied: number;
  priority: boolean;
  semester: string;
  handled_by: string | null;
  handled_at: Date | null;
  rejection_reason: string | null;
  rejection_explanation: string | null;
  reporter_note?: string | null;
  officer_note?: string | null;
  created_at: Date;
  updated_at: Date;
}
