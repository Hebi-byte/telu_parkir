import { BadgeCheck, ShieldCheck } from 'lucide-react';

export default function AuthBrandPanel() {
  return (
    <aside className="relative isolate hidden min-h-screen overflow-hidden bg-[#A92727] px-8 py-8 text-white md:flex md:flex-col xl:px-[72px]">
      <div className="absolute -right-28 -top-32 h-[390px] w-[390px] rounded-full border-[72px] border-white/[0.045]" />
      <div className="absolute -bottom-44 -left-36 h-[430px] w-[430px] rounded-full border-[64px] border-white/[0.055]" />
      <div className="absolute bottom-[15%] right-[8%] h-24 w-24 rounded-full bg-white/[0.035]" />

      <div className="relative z-10 flex items-center gap-3">
        <div className="flex h-12 w-12 items-center justify-center rounded-[10px] bg-white text-xl font-extrabold text-[#A92727] shadow-[0_8px_24px_rgba(72,12,18,0.18)]">
          P
        </div>
        <div className="leading-tight">
          <div className="text-[17px] font-extrabold">Tel-U Parkir</div>
          <div className="mt-1 text-[12px] font-medium text-white/75">Telkom University Purwokerto</div>
        </div>
      </div>

      <div className="relative z-10 my-auto max-w-[590px] pb-3">
        <h2 className="text-[34px] font-extrabold leading-[1.12] tracking-[-0.02em] xl:text-[52px]">
          Parkir Tertib,
          <br />
          Kampus Aman.
        </h2>
        <p className="mt-6 max-w-[520px] text-[15px] leading-[1.8] text-white/82">
          Sistem pengelolaan parkir kampus untuk mendukung akses kendaraan yang tertib,
          terdata, dan aman bagi seluruh civitas akademika.
        </p>

        <div className="mt-9 grid max-w-[530px] grid-cols-2 gap-3">
          <div className="rounded-xl border border-white/12 bg-white/[0.08] px-4 py-4 backdrop-blur-sm">
            <ShieldCheck className="h-5 w-5 text-white" />
            <div className="mt-3 text-[12px] font-bold">Keamanan Terpantau</div>
            <div className="mt-1 text-[11px] leading-relaxed text-white/65">Akses pos jaga dan gerbang terintegrasi</div>
          </div>
          <div className="rounded-xl border border-white/12 bg-white/[0.08] px-4 py-4 backdrop-blur-sm">
            <BadgeCheck className="h-5 w-5 text-white" />
            <div className="mt-3 text-[12px] font-bold">Layanan Teratur</div>
            <div className="mt-1 text-[11px] leading-relaxed text-white/65">Pengelolaan laporan kendaraan responsif</div>
          </div>
        </div>
      </div>

      <div className="relative z-10 text-[10px] font-medium text-white/58">
        © 2026 Tel-U Parkir • Telkom University Purwokerto
      </div>
    </aside>
  );
}
