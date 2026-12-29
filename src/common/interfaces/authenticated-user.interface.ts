export type ProfileRole = 'user' | 'admin';
export type UserType = 'mahasiswa' | 'dosen' | 'staf' | 'satpam';

/** Identity and profile resolved from Supabase for the current request. */
export interface AuthenticatedUser {
  id: string;
  email: string | null;
  role: ProfileRole;
  userType: UserType;
  staffId: string | null;
  accessToken: string;
}
