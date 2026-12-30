"use client";

import { Button, cx } from "./ui";

/** Bilah "pilih beberapa lalu hapus" (Daftar Nota & daftar barang di form). Selalu tampil agar isi di bawahnya tidak melompat. */
export function SelectBar({ count, total, info, hint, busy, onAll, onClear, onDelete }: { count: number; total: number; info?: string; hint: string; busy?: boolean; onAll: () => void; onClear: () => void; onDelete: () => void }) {
  const all = total > 0 && count === total;
  return (
    <div className={cx("sticky top-[58px] lg:top-0 z-10 flex flex-wrap items-center justify-between gap-x-3 gap-y-2 rounded-lg border px-3 py-2 text-sm min-h-12", count ? "border-red-200 bg-red-50" : "border-line bg-slate-50")}>
      <label className="flex min-w-0 items-center gap-2 cursor-pointer">
        <input
          type="checkbox"
          checked={all}
          ref={(el) => {
            if (el) el.indeterminate = count > 0 && !all;
          }}
          disabled={!total || busy}
          onChange={all ? onClear : onAll}
          aria-label="Pilih semua"
        />
        <span>{count ? <b>{count} dipilih{info && ` · ${info}`}</b> : <span className="text-muted">{hint}</span>}</span>
      </label>
      {count > 0 && (
        <div className="flex gap-2">
          <Button type="button" size="sm" variant="danger" disabled={busy} onClick={onDelete}>
            {busy ? "Menghapus…" : `Hapus ${count}`}
          </Button>
          <Button type="button" size="sm" variant="secondary" disabled={busy} onClick={onClear}>
            Batal pilih
          </Button>
        </div>
      )}
    </div>
  );
}

/** Tambah / buang satu kunci dari pilihan */
export function toggle(set: Set<string>, key: string) {
  const s = new Set(set);
  if (!s.delete(key)) s.add(key);
  return s;
}
