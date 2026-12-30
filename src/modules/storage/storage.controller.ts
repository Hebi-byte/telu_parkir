import { Controller, Post, Delete, Param, Body, UseGuards, HttpCode, HttpStatus, Query } from '@nestjs/common';
import { StorageService } from './storage.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Controller('storage')
export class StorageController {
  constructor(private readonly storageService: StorageService) {}

  @Post('signed-url')
  @UseGuards(SupabaseAuthGuard)
  async getSignedUrl(
    @Body() body: { bucket: string; path: string; expiresIn?: number },
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.storageService.getSignedUrl(body.bucket, body.path, body.expiresIn || 60, user);
  }

  @Delete()
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.OK)
  async deleteFile(
    @Query('bucket') bucket: string,
    @Query('path') path: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.storageService.deleteFile(bucket, path, user);
  }
}