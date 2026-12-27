import type { Settings } from "./types";

// Satu kode untuk dua website. Vercel project Kios memakai NEXT_PUBLIC_USAHA=kios.
export const USAHA =
  process.env.NEXT_PUBLIC_USAHA === "kios"
    ? { nama: "Kios Wibowo", logo: ["KIOS", "WIBOWO"], akhiran: "", lokasi: "Pasar Wage, Purwokerto", ttd: "/ttd-kios.png", schema: "kios" }
    : { nama: "Wibowo Supplier", logo: ["WIBOWO", "SUPPLIER"], akhiran: " Supplier", lokasi: "Jl. Pertabatan, Purwokerto", ttd: "/ttd.png", schema: "public" };

/** Nama usaha di kop nota, Surat Jalan, dan pesan WhatsApp. */
export const namaUsaha = (s: Pick<Settings, "company_name">) => s.company_name + USAHA.akhiran;
