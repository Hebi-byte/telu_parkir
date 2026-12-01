import { useEffect, useState } from 'react';
import { ArrowLeft, Headphones, KeyRound, Send, Shield, UserRound } from 'lucide-react';
import { useLocation, useNavigate } from 'react-router-dom';
import AuthBrandPanel from '../components/AuthBrandPanel';

export default function LupaKataSandiSatpam() {
  const navigate = useNavigate();
  const location = useLocation();
  const [identity, setIdentity] = useState(location.state?.identity || '');
  const [feedback, setFeedback] = useState('');

  useEffect(() => {
    const previousTitle = document.title;
    document.title = 'Lupa Kata Sandi Satpam | Tel-U Parkir';
    return () => {
      document.title = previousTitle;
    };
  }, []);

  function handleSubmit(event) {
    event.preventDefault();
    if (!identity.trim()) {
      setFeedback('Masukkan ID Satpam terdaftar sebelum mengirim permintaan reset.');
      return;
    }
    navigate('/satpam/buat-kata-sandi', { state: { identity: identity.trim() } });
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
          <div className="mb-5 flex items-center justify-between">
            <button
              type="button"
              onClick={() => navigate('/satpam/login')}
              className="flex h-9 items-center gap-2 rounded-lg px-1 text-[11px] font-bold text-[#737373] transition hover:text-[#A92727]"
            >
              <ArrowLeft className="h-4 w-4" />
              Kembali ke Login
            </button>
            <span className="flex items-center gap-1.5 text-[10px] font-extrabold text-[#A92727]">
              <span className="h-1.5 w-1.5 rounded-full bg-[#A92727]" />
              PEMULIHAN
            </span>
          </div>

          <form onSubmit={handleSubmit} noValidate>
            <div className="text-center">
              <div className="relative mx-auto flex h-[68px] w-[68px] items-center justify-center rounded-full bg-[#FFF0EF]">
                <KeyRound className="h-8 w-8 text-[#A92727]" />
              </div>
              <h1 className="mt-5 text-[21px] font-extrabold leading-tight">Selamat datang kembali!</h1>
              <p className="mx-auto mt-2 max-w-[320px] text-[12px] leading-[1.65] text-[#737373]">
                Masuk untuk mengelola akses kendaraan dan menjalankan tugas operasional parkir kampus.
              </p>
            </div>

            <div className="mt-5">
              <div className="mb-2 flex items-center justify-between">
                <label htmlFor="satpam-reset-id" className="text-[12px] font-bold">ID Satpam</label>
                <span className="text-[10px] text-[#737373]">Format: STP-XXXX</span>
              </div>
              <div className="relative">
                <input
                  id="satpam-reset-id"
                  value={identity}
                  onChange={(event) => {
                    setIdentity(event.target.value);
                    setFeedback('');
                  }}
                  placeholder="Masukkan ID terdaftar"
                  className="h-[48px] w-full rounded-[9px] border border-transparent bg-[#F7F7F9] px-11 text-[13px] outline-none transition placeholder:text-[#737373] focus:border-[#A92727]/30 focus:ring-2 focus:ring-[#A92727]/10"
                />
                <UserRound className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#737373]" />
              </div>
            </div>

            {feedback && (
              <div
                className={`mt-3 rounded-lg border px-3 py-2 text-[11px] leading-relaxed ${
                  identity.trim()
                    ? 'border-[#E8DADD] bg-[#FFF8F7] text-[#737373]'
                    : 'border-[#F1CACA] bg-[#FFF0EF] text-[#8C252D]'
                }`}
                role="status"
              >
                {feedback}
              </div>
            )}

            <button
              type="submit"
              className="mt-4 flex h-[42px] w-full items-center justify-center gap-2 rounded-[9px] bg-[#A91F2B] text-[12px] font-bold text-white shadow-[0_6px_14px_rgba(169,31,43,0.18)] transition hover:bg-[#901B25]"
            >
              <Send className="h-3.5 w-3.5" />
              Kirim Permintaan Reset
            </button>

            <aside className="mt-4 flex min-h-[72px] items-start gap-3 rounded-[9px] bg-[#FFF8F7] px-4 py-4">
              <Shield className="mt-0.5 h-4 w-4 shrink-0 fill-[#A92727] text-[#A92727]" />
              <div>
                <div className="text-[12px] font-extrabold">Butuh Bantuan?</div>
                <p className="mt-1 text-[10px] leading-[1.55] text-[#737373]">
                  Hubungi administrator Tel-U Parkir untuk bantuan pemulihan akun.
                </p>
              </div>
            </aside>

            <div className="mt-6 flex items-center justify-center gap-2 text-[9px] font-extrabold text-[#737373]">
              <Shield className="h-3 w-3" />
              PORTAL PENGAMANAN KAMPUS TERPADU
            </div>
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
