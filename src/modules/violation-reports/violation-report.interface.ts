export interface ViolationReport {
  id: string;
  offender_id?: string;
  vehicle_id?: string;
  reported_by: string;
  violation_type: string;
  potential_points: number;
  evidence_photos: string[];
  status: 'pending' | 'valid' | 'rejected';
  reporter_note?: string;
  officer_note?: string;
  points_applied: number;
  priority: boolean;
  semester: string;
  zone_id?: string;
  created_at: Date;
  updated_at: Date;
}