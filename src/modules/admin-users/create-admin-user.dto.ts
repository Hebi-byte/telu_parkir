export class CreateAdminUserDto {
  staff_id!: string;
  name!: string;
  email!: string;
  user_type!: 'staf' | 'satpam' | 'admin';
  password!: string;
  role?: 'admin' | 'staf';
}