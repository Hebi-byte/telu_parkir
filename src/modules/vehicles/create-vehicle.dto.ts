export class CreateVehicleDto {
  plat_nomor!: string;
  jenis!: 'motor' | 'mobil';
  merk?: string;
  warna?: string;
}