export class CreateKeyReportDto {
  code!: string; // code dari violation_types atau konstanta
  found!: boolean; // user menandai temuan publik
  notes?: string; // catatan pelapor (opsional)
  evidence_photos?: string[]; // foto bukti (signed URLs)
  zone_id?: string;
}