import { BrowserRouter, Navigate, Route, Routes, useParams } from 'react-router-dom';
import AdminLayout from './layouts/AdminLayout';
import SatpamLayout from './layouts/SatpamLayout';
import AdminDashboard from './pages/AdminDashboard';
import AdminAntreanVerifikasi from './pages/AdminAntreanVerifikasi';
import AdminDetailVerifikasi from './pages/AdminDetailVerifikasi';
import AdminKehilangan from './pages/AdminKehilangan';
import AdminModulePage from './pages/AdminModulePage';
import AdminPelanggaran from './pages/AdminPelanggaran';
import AdminProfilPengaturan from './pages/AdminProfilPengaturan';
import AntreanLaporanSatpam from './pages/AntreanLaporanSatpam';
import BuatLaporanKunciSatpam from './pages/BuatLaporanKunciSatpam';
import DashboardSatpam from './pages/DashboardSatpam';
import KehilanganSatpam from './pages/KehilanganSatpam';
import ProfilSatpam from './pages/ProfilSatpam';
import RiwayatLaporanSatpam from './pages/RiwayatLaporanSatpam';
import TolakLaporanSatpam from './pages/TolakLaporanSatpam';
import VerifikasiLaporan from './pages/VerifikasiLaporan';
import LoginPage from './pages/LoginPage';
import LupaKataSandiSatpam from './pages/LupaKataSandiSatpam';
import BuatKataSandiSatpam from './pages/BuatKataSandiSatpam';
import KataSandiBerhasilSatpam from './pages/KataSandiBerhasilSatpam';
import SatpamProfileProvider from './SatpamProfileProvider';

function ComingSoonPage() {
  const { section } = useParams();
  const title = {
    verifikasi: 'Verifikasi',
    kehilangan: 'Kehilangan',
    profil: 'Profil',
    riwayat: 'Riwayat Pelanggaran & Poin',
    koreksi: 'Ajukan Koreksi ke Admin',
  }[section] || 'Halaman';

  return (
    <section className="rounded-2xl border border-[#EDE4E2] bg-white p-8">
      <h1 className="text-2xl font-bold sm:text-3xl">{title}</h1>
      <p className="mt-2 text-sm text-[#8A7774]">
        Halaman ini belum tersedia dalam lingkup Portal Satpam saat ini.
      </p>
    </section>
  );
}

function App() {
  return (
    <BrowserRouter>
      <SatpamProfileProvider>
        <Routes>
          <Route path="/" element={<Navigate to="/satpam/login" replace />} />
          <Route path="/admin" element={<AdminLayout />}>
            <Route index element={<Navigate to="dashboard" replace />} />
            <Route path="dashboard" element={<AdminDashboard />} />
            <Route path="pelanggaran" element={<AdminPelanggaran />} />
            <Route path="verifikasi" element={<AdminAntreanVerifikasi />} />
            <Route path="verifikasi/:reportId" element={<AdminDetailVerifikasi />} />
            <Route path="verifikasi/:reportId/tolak" element={<TolakLaporanSatpam />} />
            <Route path="kehilangan" element={<AdminKehilangan />} />
            <Route path="pengaturan" element={<AdminProfilPengaturan />} />
            <Route path="*" element={<AdminModulePage title="Halaman tidak ditemukan" />} />
          </Route>
          <Route path="/satpam/login" element={<LoginPage />} />
          <Route path="/satpam/lupa-kata-sandi" element={<LupaKataSandiSatpam />} />
          <Route path="/satpam/buat-kata-sandi" element={<BuatKataSandiSatpam />} />
          <Route path="/satpam/kata-sandi-berhasil" element={<KataSandiBerhasilSatpam />} />
          <Route path="/satpam" element={<SatpamLayout />}>
            <Route index element={<Navigate to="dashboard" replace />} />
            <Route path="dashboard" element={<DashboardSatpam />} />
            <Route path="verifikasi" element={<AntreanLaporanSatpam />} />
            <Route path="verifikasi/:reportId" element={<VerifikasiLaporan />} />
            <Route path="verifikasi/:reportId/tolak" element={<TolakLaporanSatpam />} />
            <Route path="kehilangan" element={<KehilanganSatpam />} />
            <Route path="kehilangan/buat-laporan" element={<BuatLaporanKunciSatpam />} />
            <Route path="profil" element={<ProfilSatpam />} />
            <Route path="riwayat" element={<RiwayatLaporanSatpam />} />
            <Route path=":section" element={<ComingSoonPage />} />
            <Route path=":section/:itemId" element={<ComingSoonPage />} />
          </Route>
          <Route path="*" element={<Navigate to="/satpam/login" replace />} />
        </Routes>
      </SatpamProfileProvider>
    </BrowserRouter>
  );
}

export default App;
