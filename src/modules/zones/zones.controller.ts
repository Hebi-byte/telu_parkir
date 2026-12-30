import { Controller, Get, Post, Put, Param, Body, UseGuards, HttpCode, HttpStatus } from '@nestjs/common';
import { ZonesService } from './zones.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { CreateZoneDto } from './create-zone.dto';
import { Zone } from './zone.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Controller('zones')
export class ZonesController {
  constructor(private readonly zonesService: ZonesService) {}

  @Get()
  @UseGuards(SupabaseAuthGuard)
  async getAll(): Promise<Zone[]> {
    return this.zonesService.findAllActive();
  }

  @Post()
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  create(@Body() dto: CreateZoneDto, @CurrentUser() user: AuthenticatedUser) {
    return this.zonesService.create(dto, user);
  }

  @Put(':id')
  @UseGuards(SupabaseAuthGuard)
  update(@Param('id') id: string, @Body() dto: CreateZoneDto, @CurrentUser() user: AuthenticatedUser) {
    return this.zonesService.update(id, dto, user);
  }
}