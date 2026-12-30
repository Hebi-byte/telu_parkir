export class CreateViolationReportDto {
  plate_number!: string;
  violation_type!: string;
  evidence_photos!: string[];
  reporter_note?: string;
  zone_id?: string;
}

export class VerifyViolationReportDto {
  officer_note?: string;
}

export class RejectViolationReportDto {
  explanation!: string;
}