import { Controller, Get, Post, Put, Delete, Param, Body, UseGuards, HttpCode, HttpStatus } from '@nestjs/common';
import { VehiclesService } from './vehicles.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { CreateVehicleDto } from './create-vehicle.dto';
import { Vehicle } from './vehicle.interface';
import { AuthenticatedUser } from '../../common/interfaces/authenticated-user.interface';

@Controller('vehicles')
export class VehiclesController {
  constructor(private readonly vehiclesService: VehiclesService) {}

  @Get('me')
  @UseGuards(SupabaseAuthGuard)
  async getMyVehicles(@CurrentUser() user: AuthenticatedUser): Promise<Vehicle[]> {
    return this.vehiclesService.findByUser(user.id);
  }

  @Post()
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  async create(@Body() dto: CreateVehicleDto, @CurrentUser() user: AuthenticatedUser): Promise<Vehicle> {
    return this.vehiclesService.create(dto, user);
  }

  @Put(':id/verify')
  @UseGuards(SupabaseAuthGuard)
  async verifyVehicle(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser): Promise<Vehicle> {
    return this.vehiclesService.verify(id, user);
  }

  @Delete(':id')
  @UseGuards(SupabaseAuthGuard)
  @HttpCode(HttpStatus.NO_CONTENT)
  async delete(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser): Promise<void> {
    return this.vehiclesService.delete(id, user);
  }
}