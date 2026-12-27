"use client";

import { rp } from "@/lib/format";
import { Field, Input, NumInput, Select, cx } from "./ui";

/** Pembayaran wajib di Nota & Barang Masuk baru: Lunas (metode) atau Jatuh tempo (tanggal + rencana metode, DP opsional) */
export type Pay = { mode: "lunas" | "tempo"; method: string; dueDate: string; dp: number; dpMethod: string };
export const newPay: Pay = { mode: "lunas", method: "", dueDate: "", dp: 0, dpMethod: "" };

export function payError(p: Pay, total: number, date: string): string | null {
  if (p.mode === "tempo") {
    if (!p.dueDate) return "Isi tanggal jatuh tempo.";
    if (p.dueDate < date) return "Jatuh tempo tidak boleh sebelum tanggal dokumen.";
    if (!p.method) return "Pilih rencana metode bayar.";
    if (p.dp > 0 && p.dp >= total) return "DP sudah menutup total. Pilih Lunas.";
    if (p.dp > 0 && !p.dpMethod) return "Pilih metode bayar DP.";
    return null;
  }
  return p.method ? null : "Pilih metode bayar.";
}

export const payPayload = (p: Pay, total: number) =>
  p.mode === "lunas"
    ? { due_date: null, paid_now: total, payment_method: p.method, payment_plan: p.method }
    : { due_date: p.dueDate, paid_now: p.dp, payment_method: p.dpMethod || p.method, payment_plan: p.method };

function Method({ label, value, onChange }: { label: string; value: string; onChange: (v: string) => void }) {
  return (
    <Field label={label}>
      <Select value={value} onChange={(e) => onChange(e.target.value)}>
        <option value="">Pilih…</option>
        <option value="transfer">Transfer</option>
        <option value="tunai">Tunai</option>
        <option value="lainnya">Lainnya</option>
      </Select>
    </Field>
  );
}

export function PaymentFields({ value: p, onChange, total, date }: { value: Pay; onChange: (p: Pay) => void; total: number; date: string }) {
  return (
    <div className="space-y-3">
      <div>
        <span className="block text-xs font-medium text-muted mb-1">Pembayaran (wajib)</span>
        <div className="grid grid-cols-2 gap-2">
          {(["lunas", "tempo"] as const).map((m) => (
            <button
              key={m}
              type="button"
              aria-pressed={p.mode === m}
              onClick={() => onChange({ ...p, mode: m })}
              className={cx("rounded-lg border px-3 py-2.5 text-sm font-medium", p.mode === m ? "border-brand bg-brand text-white" : "border-line bg-white hover:bg-slate-50")}
            >
              {m === "lunas" ? "Lunas" : "Jatuh tempo"}
            </button>
          ))}
        </div>
      </div>
      {p.mode === "lunas" ? (
        <Method label="Metode bayar (wajib)" value={p.method} onChange={(method) => onChange({ ...p, method })} />
      ) : (
        <>
          <Field label="Tanggal jatuh tempo (wajib)">
            <Input type="date" min={date} value={p.dueDate} onChange={(e) => onChange({ ...p, dueDate: e.target.value })} />
          </Field>
          <Method label="Rencana metode bayar (wajib)" value={p.method} onChange={(method) => onChange({ ...p, method })} />
          <Field label="DP (Rp), kosongkan jika tidak ada">
            <NumInput value={p.dp} onChange={(dp) => onChange({ ...p, dp })} />
          </Field>
          {p.dp > 0 && <Method label="Metode bayar DP (wajib)" value={p.dpMethod} onChange={(dpMethod) => onChange({ ...p, dpMethod })} />}
          <div className="flex justify-between">
            <span className="text-muted">Sisa tagihan</span>
            <span className="tabular-nums font-medium">{rp(Math.max(total - p.dp, 0))}</span>
          </div>
        </>
      )}
    </div>
  );
}
