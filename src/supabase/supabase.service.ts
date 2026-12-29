import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

type SupabaseKeyName = 'SUPABASE_ANON_KEY' | 'SUPABASE_SERVICE_ROLE_KEY';

@Injectable()
export class SupabaseService {
  private readonly clients = new Map<SupabaseKeyName, SupabaseClient>();

  constructor(private readonly config: ConfigService) {}

  /** Client with the anon key. Use with the caller's JWT so RLS applies. */
  get anon(): SupabaseClient {
    return this.getClient('SUPABASE_ANON_KEY');
  }

  /** Create an isolated anon client carrying one request's JWT; RLS remains active. */
  forUser(accessToken: string): SupabaseClient {
    const url = this.config.get<string>('SUPABASE_URL');
    const anonKey = this.config.get<string>('SUPABASE_ANON_KEY');
    if (!url || !anonKey) {
      throw new Error(
        'Supabase belum dikonfigurasi: SUPABASE_URL dan SUPABASE_ANON_KEY wajib diisi di .env',
      );
    }

    return createClient(url, anonKey, {
      global: { headers: { Authorization: `Bearer ${accessToken}` } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
  }

  /** Service-role client. Server-only operations; never expose to clients. */
  get admin(): SupabaseClient {
    return this.getClient('SUPABASE_SERVICE_ROLE_KEY');
  }

  private getClient(keyName: SupabaseKeyName): SupabaseClient {
    const cached = this.clients.get(keyName);
    if (cached) return cached;

    const url = this.config.get<string>('SUPABASE_URL');
    const key = this.config.get<string>(keyName);
    if (!url || !key) {
      throw new Error(
        `Supabase belum dikonfigurasi: SUPABASE_URL dan ${keyName} wajib diisi di .env`,
      );
    }

    const client = createClient(url, key, {
      auth: {
        persistSession: false,
        autoRefreshToken: false,
      },
    });
    this.clients.set(keyName, client);
    return client;
  }
}
