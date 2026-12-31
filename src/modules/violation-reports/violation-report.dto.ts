import {
  IsArray,
  IsNotEmpty,
  IsOptional,
  IsString,
  MaxLength,
  ArrayMaxSize,
  IsInt,
  Min,
  Max,
} from 'class-validator';

export class CreateViolationReportDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(30)
  plate_number!: string;

  @IsString()
  @IsNotEmpty()
  category!: string;

  @IsString()
  @IsNotEmpty()
  violation_type!: string;

  @IsString()
  @IsNotEmpty()
  location!: string;

  @IsArray()
  @IsString({ each: true })
  @ArrayMaxSize(10)
  evidence_photos!: string[];

  @IsOptional()
  @IsString()
  reporter_note?: string;
}

export class VerifyViolationReportDto {
  @IsOptional()
  @IsString()
  officer_note?: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(20)
  points_applied?: number;
}


export class RejectViolationReportDto {
  @IsString()
  @IsNotEmpty()
  reason!: string;

  @IsOptional()
  @IsString()
  explanation?: string;
}
