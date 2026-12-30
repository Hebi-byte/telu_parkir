export interface Vehicle {
  id: string;
  user_id: string;
  plat_nomor: string;
  jenis: 'motor' | 'mobil';
  merk?: string;
  warna?: string;
  is_verified: boolean;
  created_at: Date;
  updated_at: Date;
}