import { Controller, Post, Param, Body, UseGuards } from '@nestjs/common';
import { KeyClaimsService } from './key-claims.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';
import { CreateKeyClaimDto } from './create-key-claim.dto';
import { ReviewKeyClaimDto } from './review-key-claim.dto';
import { KeyClaim } from './key-claim.interface';

@Controller('key-claims')
export class KeyClaimsController {
  constructor(private readonly keyClaimsService: KeyClaimsService) {}

  @Post()
  @UseGuards(SupabaseAuthGuard)
  async create(
    @Body() dto: CreateKeyClaimDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<KeyClaim> {
    return this.keyClaimsService.create(dto, user);
  }

  @Post(':id/review')
  @UseGuards(SupabaseAuthGuard)
  async review(
    @Param('id') id: string,
    @Body() dto: ReviewKeyClaimDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<KeyClaim> {
    return this.keyClaimsService.review(id, dto, user);
  }
}