import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Eye,
  EyeOff,
  Headphones,
  LogIn,
  Shield,
  ShieldCheck,
  UserRound,
  UserRoundCog,
} from 'lucide-react';
import AuthBrandPanel from '../components/AuthBrandPanel';

const roleContent = {
  satpam: {
    title: 'Login Satpam',
    description:
      'Selamat datang kembali! Masuk untuk mengelola akses kendaraan dan menjalankan tugas operasional parkir kampus.',
    idLabel: 'ID Satpam',
    idPlaceholder: 'SEC-2026-084',
    securityTitle: 'Akun kampus, akses lebih aman',
    securityDescription:
      'Mode Pos Jaga: Pastikan perangkat terhubung dengan koneksi stabil untuk sinkronisasi kamera dan pemindai gerbang otomatis.',
  },
  admin: {
    title: 'Login Admin',
    description:
      'Selamat datang kembali! Masuk untuk mengelola dan memantau sistem layanan parkir kampus.',
    idLabel: 'ID Admin',
    idPlaceholder: 'ADM-2026-001',
    securityTitle: 'Akses administrator',
    securityDescription:
      'Gunakan akun resmi administrator dan pastikan kerahasiaan informasi serta keamanan akses sistem.',
  },
};

export default function LoginPage() {
  const navigate = useNavigate();
  const [role, setRole] = useState('satpam');
  const [showPassword, setShowPassword] = useState(false);
  const [remember, setRemember] = useState(false);
  const [message, setMessage] = useState('');
  const [identity, setIdentity] = useState('');
  const [password, setPassword] = useState('');
  const content = roleContent[role];

  useEffect(() => {
    const previousTitle = document.title;
    document.title = `Login ${role === 'satpam' ? 'Satpam' : 'Admin'} | Tel-U Parkir`;
    return () => {
      document.title = previousTitle;
    };
  }, [role]);

  function selectRole(nextRole) {
    setRole(nextRole);
    setMessage('');
    setShowPassword(false);
  }

  function handleSubmit(event) {
    event.preventDefault();
    setMessage(
      `Form Login ${role === 'satpam' ? 'Satpam' : 'Admin'} siap dikirim. Autentikasi backend belum diaktifkan.`,
    );
  }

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

        <section className="mt-5 w-full max-w-[400px] md:mt-0 lg:pt-0">
          <div className="mb-5">
            <div className="flex items-center justify-between text-[10px] font-bold">
              <span className="text-[#737373]">PILIH PERAN</span>
              <span className="flex items-center gap-1.5 text-[#A91F2B]">
                <span className="h-1.5 w-1.5 rounded-full bg-[#A91F2B]" />
                Portal Akses
              </span>
            </div>
            <div className="mt-2 grid grid-cols-2 gap-2 rounded-xl bg-[#F2F2F5] p-1.5" role="tablist" aria-label="Pilih peran">
              <button
                type="button"
                role="tab"
                aria-selected={role === 'admin'}
                onClick={() => selectRole('admin')}
                className={`flex h-10 items-center justify-center gap-2 rounded-lg text-xs font-bold transition ${
                  role === 'admin'
                    ? 'bg-white text-[#A91F2B] shadow-[0_2px_8px_rgba(23,23,23,0.10)]'
                    : 'text-[#737373] hover:text-[#171717]'
                }`}
              >
                <UserRoundCog className="h-4 w-4" />
                Admin
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={role === 'satpam'}
                onClick={() => selectRole('satpam')}
                className={`flex h-10 items-center justify-center gap-2 rounded-lg text-xs font-bold transition ${
                  role === 'satpam'
                    ? 'bg-white text-[#A91F2B] shadow-[0_2px_8px_rgba(23,23,23,0.10)]'
                    : 'text-[#737373] hover:text-[#171717]'
                }`}
              >
                <ShieldCheck className="h-4 w-4" />
                Satpam
              </button>
            </div>
          </div>

          <form onSubmit={handleSubmit}>
            <div>
              <h1 className="text-[21px] font-extrabold leading-tight">{content.title}</h1>
              <p className="mt-2 max-w-[355px] text-[12px] leading-[1.65] text-[#737373]">
                {content.description}
              </p>
            </div>

            <div className="mt-5 space-y-4">
              <label className="block">
                <span className="mb-2 block text-[12px] font-bold">{content.idLabel}</span>
                <div className="relative">
                  <input
                    value={identity}
                    onChange={(event) => setIdentity(event.target.value)}
                    placeholder={content.idPlaceholder}
                    className="h-[48px] w-full rounded-[9px] border border-transparent bg-[#F7F7F9] py-2 pl-11 pr-3.5 text-[13px] outline-none transition placeholder:text-[#737373] focus:border-[#A91F2B]/30 focus:ring-2 focus:ring-[#A91F2B]/10"
                  />
                  <UserRound className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#737373]" />
                </div>
              </label>

              <label className="block">
                <span className="mb-2 block text-[12px] font-bold">Kata sandi</span>
                <div className="relative">
                  <input
                    type={showPassword ? 'text' : 'password'}
                    value={password}
                    onChange={(event) => setPassword(event.target.value)}
                    placeholder="••••••••••••"
                    className="h-[48px] w-full rounded-[9px] border border-transparent bg-[#F7F7F9] px-3.5 pr-11 text-[13px] outline-none transition placeholder:text-[#737373] focus:border-[#A91F2B]/30 focus:ring-2 focus:ring-[#A91F2B]/10"
                  />
                  <button
                    type="button"
                    aria-label={showPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi'}
                    onClick={() => setShowPassword((current) => !current)}
                    className="absolute right-3 top-1/2 flex h-7 w-7 -translate-y-1/2 items-center justify-center text-[#737373] hover:text-[#A91F2B]"
                  >
                    {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                </div>
              </label>
            </div>

            <div className="mt-4 flex items-center justify-between text-[11px]">
              <label className="flex cursor-pointer items-center gap-2 text-[#737373]">
                <input
                  type="checkbox"
                  checked={remember}
                  onChange={(event) => setRemember(event.target.checked)}
                  className="h-3.5 w-3.5 accent-[#A91F2B]"
                />
                Ingat saya
              </label>
              {role === 'satpam' && (
                <button
                  type="button"
                  onClick={() => navigate('/satpam/lupa-kata-sandi')}
                  className="font-bold text-[#A91F2B] hover:text-[#901B25]"
                >
                  Lupa kata sandi?
                </button>
              )}
            </div>

            {message && (
              <div className="mt-3 rounded-lg border border-[#E8DADD] bg-[#FFF8F7] px-3 py-2 text-[11px] leading-relaxed text-[#737373]" role="status">
                {message}
              </div>
            )}

            <button
              type="submit"
              className="mt-4 flex h-[42px] w-full items-center justify-center gap-2 rounded-[9px] bg-[#A91F2B] text-[12px] font-bold text-white shadow-[0_6px_14px_rgba(169,31,43,0.18)] transition hover:bg-[#901B25] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#A91F2B]"
            >
              Masuk
              <LogIn className="h-4 w-4" />
            </button>

            <aside className="mt-4 flex min-h-[86px] items-start gap-3 rounded-[9px] bg-[#FFF0EF] px-4 py-4">
              <Shield className="mt-0.5 h-4 w-4 shrink-0 fill-[#A91F2B] text-[#A91F2B]" />
              <div>
                <div className="text-[12px] font-extrabold">{content.securityTitle}</div>
                <p className="mt-1 text-[10px] leading-[1.55] text-[#737373]">
                  {content.securityDescription}
                </p>
              </div>
            </aside>
          </form>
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
