import { useEffect, useState } from 'react';
import {
  ArrowLeft,
  CheckCircle2,
  Eye,
  EyeOff,
  Headphones,
  KeyRound,
  LockKeyhole,
  Shield,
  UserRound,
} from 'lucide-react';
import { useLocation, useNavigate } from 'react-router-dom';
import AuthBrandPanel from '../components/AuthBrandPanel';

export default function BuatKataSandiSatpam() {
  const navigate = useNavigate();
  const location = useLocation();
  const [identity, setIdentity] = useState(location.state?.identity || '');
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmation, setShowConfirmation] = useState(false);
  const [feedback, setFeedback] = useState('');

  useEffect(() => {
    const previousTitle = document.title;
    document.title = 'Buat Kata Sandi Baru | Tel-U Parkir';
    return () => {
      document.title = previousTitle;
    };
  }, []);

  function handleSubmit(event) {
    event.preventDefault();

    if (!identity.trim() || !password || !confirmation) {
      setFeedback('Lengkapi ID Satpam, kata sandi baru, dan konfirmasi kata sandi.');
      return;
    }
    if (password.length < 8 || !/[A-Za-z]/.test(password) || !/\d/.test(password)) {
      setFeedback('Kata sandi harus minimal 8 karakter dan mengandung huruf serta angka.');
      return;
    }
    if (password !== confirmation) {
      setFeedback('Konfirmasi kata sandi tidak sama dengan kata sandi baru.');
      return;
    }

    navigate('/satpam/kata-sandi-berhasil', { state: { identity: identity.trim() } });
  }

  function clearFeedback() {
    setFeedback('');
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

        <section className="mt-5 w-full max-w-[400px] md:mt-0">
          <div className="mb-3 flex items-center justify-between">
            <button
              type="button"
              onClick={() => navigate('/satpam/lupa-kata-sandi', { state: { identity } })}
              className="flex h-9 items-center justify-center rounded-lg px-2 text-[#737373] transition hover:bg-[#F7F7F9] hover:text-[#A92727]"
              aria-label="Kembali ke lupa kata sandi"
            >
              <ArrowLeft className="h-4 w-4" />
            </button>
          </div>

          <form onSubmit={handleSubmit} noValidate>
            <div className="text-center">
              <div className="mx-auto flex h-[54px] w-[54px] items-center justify-center rounded-full bg-[#FFF0EF]">
                <KeyRound className="h-7 w-7 text-[#A92727]" />
              </div>
              <h1 className="mt-3 text-[19px] font-extrabold leading-tight">Selamat datang kembali!</h1>
              <p className="mx-auto mt-1.5 max-w-[330px] text-[11px] leading-[1.55] text-[#737373]">
                Masuk untuk mengelola akses kendaraan dan menjalankan tugas operasional parkir kampus.
              </p>
            </div>

            <div className="mt-4 space-y-3">
              <label className="block">
                <span className="mb-1.5 block text-[11px] font-bold">ID Satpam</span>
                <div className="relative">
                  <input
                    value={identity}
                    onChange={(event) => {
                      setIdentity(event.target.value);
                      clearFeedback();
                    }}
                    placeholder="Masukkan ID terdaftar"
                    className="h-[42px] w-full rounded-[8px] border border-transparent bg-[#F7F7F9] py-2 pl-10 pr-3 text-[12px] outline-none transition placeholder:text-[#737373] focus:border-[#A92727]/30 focus:ring-2 focus:ring-[#A92727]/10"
                  />
                  <UserRound className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#737373]" />
                </div>
              </label>

              <label className="block">
                <span className="mb-1.5 block text-[11px] font-bold">Kata Sandi Baru</span>
                <div className="relative">
                  <input
                    type={showPassword ? 'text' : 'password'}
                    value={password}
                    onChange={(event) => {
                      setPassword(event.target.value);
                      clearFeedback();
                    }}
                    placeholder="Masukkan kata sandi baru"
                    className="h-[42px] w-full rounded-[8px] border border-transparent bg-[#F7F7F9] py-2 pl-10 pr-10 text-[12px] outline-none transition placeholder:text-[#737373] focus:border-[#A92727]/30 focus:ring-2 focus:ring-[#A92727]/10"
                  />
                  <LockKeyhole className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#737373]" />
                  <button
                    type="button"
                    onClick={() => setShowPassword((visible) => !visible)}
                    aria-label={showPassword ? 'Sembunyikan kata sandi baru' : 'Tampilkan kata sandi baru'}
                    className="absolute right-2 top-1/2 flex h-7 w-7 -translate-y-1/2 items-center justify-center text-[#737373] hover:text-[#A92727]"
                  >
                    {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                </div>
              </label>

              <label className="block">
                <span className="mb-1.5 block text-[11px] font-bold">Konfirmasi Kata Sandi Baru</span>
                <div className="relative">
                  <input
                    type={showConfirmation ? 'text' : 'password'}
                    value={confirmation}
                    onChange={(event) => {
                      setConfirmation(event.target.value);
                      clearFeedback();
                    }}
                    placeholder="Masukkan ulang kata sandi baru"
                    className="h-[42px] w-full rounded-[8px] border border-transparent bg-[#F7F7F9] py-2 pl-10 pr-10 text-[12px] outline-none transition placeholder:text-[#737373] focus:border-[#A92727]/30 focus:ring-2 focus:ring-[#A92727]/10"
                  />
                  <LockKeyhole className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#737373]" />
                  <button
                    type="button"
                    onClick={() => setShowConfirmation((visible) => !visible)}
                    aria-label={showConfirmation ? 'Sembunyikan konfirmasi kata sandi' : 'Tampilkan konfirmasi kata sandi'}
                    className="absolute right-2 top-1/2 flex h-7 w-7 -translate-y-1/2 items-center justify-center text-[#737373] hover:text-[#A92727]"
                  >
                    {showConfirmation ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                </div>
              </label>
            </div>

            <div className="mt-2 flex items-center gap-1.5 text-[10px] text-[#737373]">
              <span className="h-1.5 w-1.5 rounded-full bg-[#17824A]" />
              Minimal 8 karakter kombinasi huruf &amp; angka
            </div>

            {feedback && (
              <div
                className="mt-2 rounded-lg border border-[#F1CACA] bg-[#FFF0EF] px-3 py-2 text-[10px] leading-relaxed text-[#8C252D]"
                role="status"
              >
                {feedback}
              </div>
            )}

            <button
              type="submit"
              className="mt-3 flex h-[40px] w-full items-center justify-center gap-2 rounded-[9px] bg-[#A91F2B] text-[11px] font-bold text-white shadow-[0_6px_14px_rgba(169,31,43,0.18)] transition hover:bg-[#901B25]"
            >
              <CheckCircle2 className="h-4 w-4" />
              Simpan Kata Sandi Baru
            </button>

            <aside className="mt-3 flex items-start gap-2 rounded-[9px] bg-[#FFF0EF] px-3 py-3">
              <Shield className="mt-0.5 h-4 w-4 shrink-0 fill-[#A92727] text-[#A92727]" />
              <div>
                <div className="text-[11px] font-extrabold text-[#A92727]">Butuh Bantuan?</div>
                <p className="mt-0.5 text-[10px] leading-[1.45] text-[#737373]">
                  Hubungi administrator Tel-U Parkir untuk bantuan pemulihan akun.
                </p>
              </div>
            </aside>
          </form>
        </section>

        <div className="absolute bottom-5 left-5 right-5 hidden items-center justify-between text-[9px] font-medium text-[#737373] md:flex lg:left-10 lg:right-10">
          <span>© 2026 Tel-U Parkir</span>
          <span className="flex items-center gap-1.5">
            <Shield className="h-3 w-3" />
            Security Protocol v2.4
          </span>
        </div>
      </main>
    </div>
  );
}
