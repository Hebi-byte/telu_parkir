import { Controller, Get, Patch, Body, UseGuards } from '@nestjs/common';
import { ProfilesService } from './profiles.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { UpdateProfileDto } from './update-profile.dto';

@Controller('profiles')
export class ProfilesController {
  constructor(private readonly profilesService: ProfilesService) {}

  @Get('me')
  @UseGuards(SupabaseAuthGuard)
  getMe(@CurrentUser() user: import('../../common/interfaces/authenticated-user.interface').AuthenticatedUser) {
    return this.profilesService.getMe(user);
  }

  @Patch('me')
  @UseGuards(SupabaseAuthGuard)
  updateMe(@CurrentUser() user: import('../../common/interfaces/authenticated-user.interface').AuthenticatedUser, @Body() dto: UpdateProfileDto) {
    return this.profilesService.updateMe(user, dto);
  }
}