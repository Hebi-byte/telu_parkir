import { Controller, Get, Param, Post, Body, UseGuards } from '@nestjs/common';
import { ViolationAppealsService } from './violation-appeals.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';
import { ReviewAppealDto } from './review-appeal.dto';
import { ViolationAppeal } from './violation-appeal.interface';

@Controller('violation-appeals')
export class ViolationAppealsController {
  constructor(private readonly violationAppealsService: ViolationAppealsService) {}

  @Get()
  @UseGuards(SupabaseAuthGuard)
  async findAll(@CurrentUser() user: AuthenticatedUser): Promise<ViolationAppeal[]> {
    return this.violationAppealsService.findAll(user);
  }

  @Get(':id')
  @UseGuards(SupabaseAuthGuard)
  async findOne(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser): Promise<ViolationAppeal> {
    return this.violationAppealsService.findOne(id, user);
  }

  @Post(':id/review')
  @UseGuards(SupabaseAuthGuard)
  async review(
    @Param('id') id: string,
    @Body() dto: ReviewAppealDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<ViolationAppeal> {
    return this.violationAppealsService.review(id, dto, user);
  }
}