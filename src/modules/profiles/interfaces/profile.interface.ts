export interface Profile {
  id: string;
  userId: string;
  nama?: string;
  alamat?: string;
  no_telp?: string;
  foto_profil?: string;
  created_at: Date;
  updated_at: Date;
}