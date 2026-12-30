import { Controller, Get, Post, Param, Body, UseGuards, Query, HttpCode, HttpStatus } from '@nestjs/common';
import { KeyReportsService } from './key-reports.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';
import { CreateKeyReportDto } from './create-key-report.dto';
import { KeyReport } from './key-report.interface';

@Controller('key-reports')
export class KeyReportsController {
  constructor(private readonly keyReportsService: KeyReportsService) {}

  @Get()
  @UseGuards(SupabaseAuthGuard)
  async findAll(
    @Query('status') status: string,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<KeyReport[]> {
    return this.keyReportsService.findAll(status, user);
  }

  @Get('me')
  @UseGuards(SupabaseAuthGuard)
  async findMyReports(@CurrentUser() user: AuthenticatedUser): Promise<KeyReport[]> {
    return this.keyReportsService.findByUser(user.id);
  }

  @Get(':id')
  @UseGuards(SupabaseAuthGuard)
  async findOne(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser): Promise<KeyReport> {
    return this.keyReportsService.findOne(id, user);
  }

  @Post()
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  async create(
    @Body() dto: CreateKeyReportDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<KeyReport> {
    return this.keyReportsService.create(dto, user);
  }

  @Post(':id/verify')
  @UseGuards(SupabaseAuthGuard)
  async verify(
    @Param('id') id: string,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<KeyReport> {
    return this.keyReportsService.verify(id, user);
  }

  @Post(':id/reject')
  @UseGuards(SupabaseAuthGuard)
  async reject(
    @Param('id') id: string,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<KeyReport> {
    return this.keyReportsService.reject(id, user);
  }
}