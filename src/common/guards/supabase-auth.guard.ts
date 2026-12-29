import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
  ForbiddenException,
  InternalServerErrorException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Request } from 'express';
import { SupabaseService } from '../../supabase/supabase.service';
import { IS_PUBLIC_KEY } from '../decorators/public.decorator';
import {
  AuthenticatedUser,
  ProfileRole,
  UserType,
} from '../interfaces/authenticated-user.interface';

interface AuthenticatedRequest extends Request {
  user: AuthenticatedUser;
}

interface ProfileRow {
  id: string;
  role: ProfileRole;
  user_type: UserType;
  staff_id: string | null;
}

@Injectable()
export class SupabaseAuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly supabase: SupabaseService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authorization = request.headers.authorization;
    const match = authorization?.match(/^Bearer\s+(.+)$/i);
    if (!match?.[1]) {
      throw new UnauthorizedException('Bearer access token wajib disertakan.');
    }

    const accessToken = match[1].trim();
    if (!accessToken) {
      throw new UnauthorizedException('Access token tidak valid.');
    }

    const userClient = this.supabase.forUser(accessToken);
    const {
      data: { user },
      error: authError,
    } = await userClient.auth.getUser(accessToken);

    if (authError || !user) {
      throw new UnauthorizedException('Sesi tidak valid atau sudah kedaluwarsa.');
    }

    const { data: profile, error: profileError } = await userClient
      .from('profiles')
      .select('id, role, user_type, staff_id')
      .eq('id', user.id)
      .maybeSingle<ProfileRow>();

    if (profileError) {
      throw new InternalServerErrorException(
        'Gagal memuat profil pengguna dari Supabase.',
      );
    }
    if (!profile) {
      throw new ForbiddenException('Profil pengguna belum tersedia.');
    }

    if (
      !['user', 'admin'].includes(profile.role) ||
      !['mahasiswa', 'dosen', 'staf', 'satpam'].includes(profile.user_type)
    ) {
      throw new ForbiddenException('Role atau tipe pengguna tidak dikenal.');
    }

    request.user = {
      id: user.id,
      email: user.email ?? null,
      role: profile.role,
      userType: profile.user_type,
      staffId: profile.staff_id,
      accessToken,
    };

    return true;
  }
}
