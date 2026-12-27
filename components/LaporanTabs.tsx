"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { cx } from "./ui";

export function LaporanTabs() {
  const path = usePathname();
  return (
    <div className="flex gap-1 mb-4 no-print">
      {[
        { href: "/laporan", label: "Penjualan & laba" },
        { href: "/biaya", label: "Biaya operasional" },
      ].map((t) => (
        <Link key={t.href} href={t.href} className={cx("px-4 py-2 rounded-lg text-sm font-medium", path === t.href ? "bg-brand text-white" : "bg-white border border-line")}>
          {t.label}
        </Link>
      ))}
    </div>
  );
}
