"use client";

import { num, tglPendek, today } from "@/lib/format";
import { balance } from "@/lib/types";
import { Badge } from "./ui";

type Doc = { status: string; total: number; paid_amount: number; return_amount: number; due_date: string | null };

export function payStatus(s: Doc) {
  if (s.status === "batal") return <Badge tone="bad">Batal</Badge>;
  const b = balance(s);
  if (b <= 0) return <Badge tone="good">Lunas</Badge>;
  if (s.due_date && s.due_date < today()) return <Badge tone="bad">Lewat tempo</Badge>;
  if (Number(s.paid_amount) > 0) return <Badge tone="warn">Sebagian</Badge>;
  if (s.due_date) return <Badge tone="warn">Tempo {tglPendek(s.due_date).slice(0, 5)}</Badge>;
  return <Badge tone="warn">Belum bayar</Badge>;
}

/** Daftar di HP: status + sisa (jika baru dibayar sebagian) di bawah angka total */
export function SisaHP({ doc }: { doc: Doc }) {
  const b = balance(doc);
  return (
    <div className="md:hidden mt-1 space-y-0.5 whitespace-normal">
      {payStatus(doc)}
      {doc.status === "aktif" && b > 0 && b < Number(doc.total) && <div className="text-xs text-muted">sisa {num(b)}</div>}
    </div>
  );
}
