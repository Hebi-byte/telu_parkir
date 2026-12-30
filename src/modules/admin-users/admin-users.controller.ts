import { Controller, Post, Put, Param, Body, UseGuards, Delete, HttpCode, HttpStatus } from '@nestjs/common';
import { AdminUsersService } from './admin-users.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { CreateAdminUserDto } from './create-admin-user.dto';

@Controller('admin/users')
export class AdminUsersController {
  constructor(private readonly adminUsersService: AdminUsersService) {}

  @Post()
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  create(@Body() dto: CreateAdminUserDto, @CurrentUser() user: import('../../common/interfaces/authenticated-user.interface').AuthenticatedUser) {
    return this.adminUsersService.create(dto, user);
  }

  @Put(':id')
  @UseGuards(SupabaseAuthGuard)
  update(@Param('id') id: string, @Body() dto: CreateAdminUserDto, @CurrentUser() user: import('../../common/interfaces/authenticated-user.interface').AuthenticatedUser) {
    return this.adminUsersService.update(id, dto, user);
  }

  @Put(':id/password')
  @UseGuards(SupabaseAuthGuard)
  resetPassword(@Param('id') id: string, @Body() dto: { newPassword: string }, @CurrentUser() user: import('../../common/interfaces/authenticated-user.interface').AuthenticatedUser) {
    return this.adminUsersService.resetPassword(id, dto.newPassword, user);
  }

  @Put(':id/ban')
  @UseGuards(SupabaseAuthGuard)
  banUser(@Param('id') id: string, @CurrentUser() user: import('../../common/interfaces/authenticated-user.interface').AuthenticatedUser) {
    return this.adminUsersService.banUser(id, user);
  }
}