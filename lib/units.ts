import { num, qty } from "./format";

/** Standarisasi satuan: huruf kecil, tanpa spasi, dan ejaan umum digabung (sama dengan fungsi norm_unit di database). */
const ALIAS: Record<string, string> = {
  ball: "bal",
  botol: "btl",
  btol: "btl",
  btir: "butir",
  btit: "butir",
  jrigen: "jirigen",
  jligen: "jirigen",
  ikat: "iket",
  lmbr: "lembar",
  rcg: "renceng",
  l: "liter",
  boks: "box",
};

export function normalizeUnit(u: string | null | undefined): string {
  const k = String(u ?? "").trim().replace(/\s+/g, "").toLowerCase();
  return ALIAS[k] ?? k;
}

type BerSatuan = { base_unit: string; product_units?: { unit: string; factor: number }[] };

/** Satuan "dus" yang berisi lebih dari 1 satuan dasar (mis. 1 dus = 40 pcs); undefined jika barang tidak punya dus */
export const dusOf = (p?: BerSatuan) => p?.product_units?.find((u) => u.unit === "dus" && Number(u.factor) > 1);

/** Pecah jumlah satuan dasar menjadi dus utuh + sisa */
export function pecahDus(n: number, isi: number): { dus: number; sisa: number } {
  const dus = Math.floor(n / isi + 1e-9);
  return { dus, sisa: Math.round((n - dus * isi) * 1000) / 1000 };
}

/** Teks stok: 3985 pcs (isi 40) -> "99 dus + 25 pcs" */
export function stokText(n: number | string | null | undefined, p: BerSatuan): string {
  const v = Number(n ?? 0);
  const isi = Number(dusOf(p)?.factor ?? 0);
  const { dus, sisa } = isi ? pecahDus(Math.abs(v), isi) : { dus: 0, sisa: 0 };
  if (!dus) return `${qty(v)} ${p.base_unit}`;
  const tanda = v < 0 ? "-" : "";
  return `${tanda}${qty(dus)} dus` + (sisa ? ` ${tanda || "+"} ${qty(sisa)} ${p.base_unit}` : "");
}

/** Satuan kecil seharusnya tidak lebih murah daripada satuan besar. Hasil: daftar peringatan. */
export function peringatanEceran(units: { unit: string; factor: number; price_wholesale: number }[]): string[] {
  const u = units.map((x) => ({ unit: x.unit, f: Number(x.factor), h: Number(x.price_wholesale) })).filter((x) => x.f > 0 && x.h > 0);
  return u.flatMap((k) =>
    u
      .filter((b) => b.f > k.f && Math.round((k.h * b.f) / k.f) < b.h)
      .map((b) => `${qty(b.f / k.f)} ${k.unit} = ${num((k.h * b.f) / k.f)}, lebih murah dari 1 ${b.unit} (${num(b.h)})`),
  );
}
