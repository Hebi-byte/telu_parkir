import { Controller, Get, Post, Param, Body, UseGuards, Query, HttpCode, HttpStatus } from '@nestjs/common';
import { ViolationReportsService } from './violation-reports.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';
import { CreateViolationReportDto, VerifyViolationReportDto, RejectViolationReportDto } from './violation-report.dto';
import { ViolationReport } from './violation-report.interface';

@Controller('violation-reports')
export class ViolationReportsController {
  constructor(private readonly violationReportsService: ViolationReportsService) {}

  @Get()
  @UseGuards(SupabaseAuthGuard)
  async findAll(
    @Query('status') status: string,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<ViolationReport[]> {
    return this.violationReportsService.findAll(status, user);
  }

  @Get('me')
  @UseGuards(SupabaseAuthGuard)
  async findMyReports(@CurrentUser() user: AuthenticatedUser): Promise<ViolationReport[]> {
    return this.violationReportsService.findByUser(user.id);
  }

  @Get(':id')
  @UseGuards(SupabaseAuthGuard)
  async findOne(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser): Promise<ViolationReport> {
    return this.violationReportsService.findOne(id, user);
  }

  @Post()
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  async create(
    @Body() dto: CreateViolationReportDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<ViolationReport> {
    return this.violationReportsService.create(dto, user);
  }

  @Post(':id/verify')
  @UseGuards(SupabaseAuthGuard)
  async verify(
    @Param('id') id: string,
    @Body() dto: VerifyViolationReportDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<ViolationReport> {
    return this.violationReportsService.verify(id, dto, user);
  }

  @Post(':id/reject')
  @UseGuards(SupabaseAuthGuard)
  async reject(
    @Param('id') id: string,
    @Body() dto: RejectViolationReportDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<ViolationReport> {
    return this.violationReportsService.reject(id, dto, user);
  }
}