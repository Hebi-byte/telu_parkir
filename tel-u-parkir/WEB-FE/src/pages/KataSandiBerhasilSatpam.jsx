import { useEffect } from 'react';
import {
  ArrowLeft,
  Check,
  Headphones,
  Info,
  LogIn,
  ShieldCheck,
} from 'lucide-react';
import { useLocation, useNavigate } from 'react-router-dom';
import AuthBrandPanel from '../components/AuthBrandPanel';

export default function KataSandiBerhasilSatpam() {
  const navigate = useNavigate();
  const location = useLocation();
  const identity = location.state?.identity || '';

  useEffect(() => {
    const previousTitle = document.title;
    document.title = 'Kata Sandi Berhasil Diubah | Tel-U Parkir';
    return () => {
      document.title = previousTitle;
    };
  }, []);

  return (
    <div className="min-h-screen bg-white text-[#171717] md:grid md:grid-cols-[45%_55%] lg:grid-cols-[60%_40%]">
      <AuthBrandPanel />

      <main className="relative flex min-h-screen flex-col items-center justify-center bg-white px-5 py-6 sm:px-8 lg:px-10 xl:px-14">
        <div className="absolute left-5 right-5 top-5 flex items-center justify-between lg:left-10 lg:right-10 lg:top-7">
          <div className="flex items-center gap-2 lg:hidden">
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-[#A92727] text-sm font-extrabold text-white">P</div>
            <div className="leading-tight">
              <div className="text-[13px] font-extrabold">Tel-U Parkir</div>
              <div className="text-[9px] text-[#737373]">Telkom University</div>
            </div>
          </div>
          <div className="ml-auto flex items-center gap-1.5 text-[10px] font-semibold text-[#A92727] sm:text-[11px]">
            <Headphones className="h-3.5 w-3.5" />
            <span>Helpdesk: Ext. 1192</span>
          </div>
        </div>

        <div className="mt-12 w-full max-w-[400px] rounded-[14px] bg-[#A92727] px-5 py-4 text-white md:hidden">
          <div className="flex items-center gap-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-white text-sm font-extrabold text-[#A92727]">P</div>
            <div>
              <div className="text-[13px] font-extrabold">Parkir Tertib, Kampus Aman.</div>
              <div className="mt-0.5 text-[9px] text-white/75">Telkom University Purwokerto</div>
            </div>
          </div>
        </div>

        <section className="mt-5 w-full max-w-[400px] rounded-[16px] border border-[#F0F0F2] bg-white px-5 py-5 shadow-[0_12px_30px_rgba(35,25,40,0.08)] sm:px-6 md:mt-0">
          <div className="mb-5 flex items-center justify-between">
            <button
              type="button"
              onClick={() => navigate('/satpam/buat-kata-sandi', { state: { identity } })}
              className="flex h-8 w-8 items-center justify-center rounded-full bg-[#F2F2FF] text-[#737373] transition hover:text-[#A92727]"
              aria-label="Kembali ke buat kata sandi baru"
            >
              <ArrowLeft className="h-4 w-4" />
            </button>
            <span className="flex items-center gap-1.5 rounded-full bg-[#F2F2FF] px-2.5 py-1 text-[9px] font-extrabold tracking-wide text-[#5F5A60]">
              <span className="h-1.5 w-1.5 rounded-full bg-[#17824A]" />
              SELESAI
            </span>
          </div>

          <div className="text-center">
            <div className="mx-auto flex h-[68px] w-[68px] items-center justify-center rounded-full bg-[#F0F1FF]">
              <div className="flex h-10 w-10 items-center justify-center rounded-full bg-[#087A36] text-white shadow-[0_4px_12px_rgba(8,122,54,0.22)]">
                <Check className="h-6 w-6 stroke-[3]" />
              </div>
            </div>
            <h1 className="mt-4 text-[19px] font-extrabold leading-tight">Kata Sandi Berhasil Diubah</h1>
            <p className="mx-auto mt-2 max-w-[300px] text-[11px] leading-[1.65] text-[#737373]">
              Kata sandi Anda telah berhasil. Silakan masuk menggunakan kata sandi baru.
            </p>
          </div>

          <aside className="mt-5 flex items-center gap-3 rounded-[10px] bg-[#F2F2FF] px-3.5 py-3.5">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-white text-[#087A36]">
              <ShieldCheck className="h-5 w-5" />
            </div>
            <div>
              <div className="text-[11px] font-extrabold">Keamanan Akun Terverifikasi</div>
              <p className="mt-0.5 text-[10px] leading-relaxed text-[#737373]">Sesi lama dinonaktifkan otomatis</p>
              <p className="text-[9px] text-[#8A8A8A]">Informasi simulasi frontend.</p>
            </div>
          </aside>

          <button
            type="button"
            onClick={() => navigate('/satpam/login')}
            className="mt-5 flex h-[40px] w-full items-center justify-center gap-2 rounded-[9px] bg-[#A91F2B] text-[11px] font-bold text-white shadow-[0_6px_14px_rgba(169,31,43,0.18)] transition hover:bg-[#901B25]"
          >
            Kembali Menu Login
            <LogIn className="h-4 w-4" />
          </button>

          <div className="mt-4 flex items-center justify-center gap-1.5 text-center text-[9px] font-semibold text-[#737373]">
            <Info className="h-3 w-3 shrink-0" />
            <span>Butuh bantuan akun? Hubungi Admin IT Kampus</span>
          </div>
        </section>

        <div className="absolute bottom-5 left-5 right-5 hidden items-center justify-between text-[9px] font-medium text-[#737373] md:flex lg:left-10 lg:right-10">
          <span>© 2026 Tel-U Parkir</span>
          <span className="flex items-center gap-1.5">
            <ShieldCheck className="h-3 w-3" />
            Security Protocol v2.4
          </span>
        </div>
      </main>
    </div>
  );
}
