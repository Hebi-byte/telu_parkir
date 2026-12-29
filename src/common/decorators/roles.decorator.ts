import { SetMetadata } from '@nestjs/common';
import { ProfileRole, UserType } from '../interfaces/authenticated-user.interface';

export const ROLES_KEY = 'allowedRoles';
export type AllowedRole = ProfileRole | UserType;

export const Roles = (...roles: AllowedRole[]) => SetMetadata(ROLES_KEY, roles);

/** Admin or Satpam (user_type=satpam). */
export const StaffOnly = () => Roles('admin', 'satpam');

/** Admin only. */
export const AdminOnly = () => Roles('admin');

/** Mahasiswa accounts only. */
export const StudentOnly = () => Roles('mahasiswa');
