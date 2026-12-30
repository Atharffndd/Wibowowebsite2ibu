"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { sb } from "@/lib/supabase";
import { useAsync } from "@/lib/hooks";
import { saveNotaCtx } from "@/lib/notaNav";
import { addDays, num, rp, tglPendek, today } from "@/lib/format";
import { balance, type Sale } from "@/lib/types";
import { payStatus, SisaHP } from "@/components/status";
import { SelectBar, toggle } from "@/components/SelectBar";
import { ExportNotaDialog } from "@/components/ExportNotaDialog";
import { Button, Card, Empty, ErrorBox, Field, Input, Loading, PageHeader, Select, Table } from "@/components/ui";

const PAGE = 50;

/** Nota yang sudah ada returnya tidak ikut: stok returnya sudah kembali, bisa terhitung dua kali */
const bisaDihapus = (s: Pick<Sale, "status" | "return_amount">) => s.status === "aktif" && Number(s.return_amount) === 0;

export default function NotaList() {
  const [from, setFrom] = useState(addDays(today(), -30));
  const [to, setTo] = useState(today());
  const [q, setQ] = useState("");
  const [status, setStatus] = useState("aktif");
  const [page, setPage] = useState(0);
  const [exportOpen, setExportOpen] = useState(false);
  const [picked, setPicked] = useState<Set<string>>(new Set());
  const [busy, setBusy] = useState(false);

  // Simpan filter daftar agar tombol Sebelumnya/Berikutnya di detail nota mengikuti daftar ini
  useEffect(() => {
    saveNotaCtx({ from, to, q, status });
  }, [from, to, q, status]);

  const { data, error, loading, reload } = useAsync(async () => {
    let query = sb()
      .from("sales")
      .select("*", { count: "exact" })
      .gte("date", from)
      .lte("date", to)
      .order("date", { ascending: false })
      .order("number", { ascending: false })
      .range(page * PAGE, page * PAGE + PAGE - 1);
    if (status) query = query.eq("status", status);
    if (q.trim()) query = query.or(`number.ilike.%${q.trim()}%,customer_name.ilike.%${q.trim()}%`);
    const { data, error, count } = await query;
    if (error) throw error;
    return { rows: (data as Sale[]) ?? [], count: count ?? 0 };
  }, [from, to, q, status, page]);

  const rows = data?.rows ?? [];
  const total = rows.reduce((s, r) => s + Number(r.total), 0);
  // hanya yang tampil di halaman ini yang terhitung terpilih (ganti filter/halaman = pilihan lama tidak ikut)
  const canPick = rows.filter(bisaDihapus);
  const chosen = canPick.filter((r) => picked.has(r.id));

  /** "Hapus" = batalkan: stok kembali, uang ikut batal, catatan tetap ada */
  async function hapusTerpilih() {
    setBusy(true);
    try {
      // baca ulang: nota bisa berubah di perangkat lain sejak daftar dibuka
      const { data: fresh, error } = await sb()
        .from("sales")
        .select("id, number, status, total, paid_amount, return_amount, delivery_notes(status)")
        .in("id", chosen.map((r) => r.id))
        .order("number");
      if (error) throw error;
      const list = ((fresh ?? []) as unknown as (Sale & { delivery_notes: { status: string }[] })[]).filter(bisaDihapus);
      const sum = (k: "total" | "paid_amount") => list.reduce((s, r) => s + Number(r[k]), 0);
      const sj = list.filter((r) => r.delivery_notes.some((d) => d.status === "aktif")).length;
      const skipped = chosen.length - list.length;
      const pesan = [
        `Hapus ${list.length} nota? Total ${rp(sum("total"))}.`,
        "",
        "• Stok barangnya dikembalikan.",
        sum("paid_amount") > 0 && `• Pembayaran ${rp(sum("paid_amount"))} ikut batal.`,
        sj > 0 && `• ${sj} nota punya Surat Jalan. Surat Jalannya tidak ikut batal.`,
        skipped > 0 && `• ${skipped} nota dilewati karena baru saja dibatalkan atau diretur.`,
        "",
        "Nota pindah ke status Batal dan tidak bisa diaktifkan lagi.",
      ];
      if (list.length === 0) alert("Nota yang dipilih baru saja dibatalkan atau diretur. Tidak ada yang dihapus.");
      else if (!confirm(pesan.filter((l) => l !== false).join("\n"))) return;
      const gagal: string[] = [];
      for (const r of list) {
        const { error } = await sb().rpc("cancel_document", { p_kind: "sale", p_id: r.id });
        if (error) gagal.push(`${r.number}: ${error.message}`);
      }
      if (gagal.length) alert(`${list.length - gagal.length} nota terhapus, ${gagal.length} gagal:\n${gagal.join("\n")}`);
      setPicked(new Set());
      reload();
    } catch (e) {
      alert((e as { message?: string }).message ?? "Gagal menghapus nota");
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <PageHeader
        title="Nota Penjualan"
        subtitle="Daftar semua nota. Nomor nota bertambah otomatis setiap nota baru disimpan."
        actions={
          <>
            <Button variant="secondary" onClick={() => setExportOpen(true)}>
              Export Excel
            </Button>
            <Link href="/nota/baru">
              <Button>+ Nota baru</Button>
            </Link>
          </>
        }
      />
      <ExportNotaDialog open={exportOpen} onClose={() => setExportOpen(false)} defaultFrom={from} defaultTo={to} />
      <Card>
        <div className="grid grid-cols-2 md:grid-cols-5 gap-3 mb-4">
          <Field label="Dari">
            <Input type="date" value={from} onChange={(e) => (setFrom(e.target.value), setPage(0))} />
          </Field>
          <Field label="Sampai">
            <Input type="date" value={to} onChange={(e) => (setTo(e.target.value), setPage(0))} />
          </Field>
          <Field label="Status">
            <Select value={status} onChange={(e) => (setStatus(e.target.value), setPage(0))}>
              <option value="aktif">Aktif</option>
              <option value="batal">Batal</option>
              <option value="">Semua</option>
            </Select>
          </Field>
          <Field label="Cari (no. nota / pelanggan)" className="col-span-2">
            <Input value={q} onChange={(e) => (setQ(e.target.value), setPage(0))} placeholder="INV/2026/10/0001 atau nama…" />
          </Field>
        </div>
        <ErrorBox error={error} />
        {loading ? (
          <Loading />
        ) : rows.length === 0 ? (
          <Empty>Tidak ada nota pada periode ini.</Empty>
        ) : (
          <>
          <SelectBar
            count={chosen.length}
            total={canPick.length}
            info={rp(chosen.reduce((s, r) => s + Number(r.total), 0))}
            hint="Pilih semua, atau centang nota yang mau dihapus"
            busy={busy}
            onAll={() => setPicked(new Set(canPick.map((r) => r.id)))}
            onClear={() => setPicked(new Set())}
            onDelete={hapusTerpilih}
          />
          <Table className="mt-2">
            <thead>
              <tr>
                <th className="w-10" aria-label="Pilih" />
                <th>No. Nota</th>
                <th className="max-md:hidden">Tanggal</th>
                <th className="max-md:hidden">Pelanggan</th>
                <th className="text-right">Total</th>
                <th className="max-md:hidden text-right">Sisa tagihan</th>
                <th className="max-md:hidden">Status</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((s) => (
                <tr key={s.id} className={chosen.includes(s) ? "bg-red-50" : undefined}>
                  <td className="!p-0">
                    <label className="flex items-center justify-center min-h-11 w-10 cursor-pointer" title={s.status === "aktif" && !bisaDihapus(s) ? "Ada retur, tidak bisa dihapus dari daftar" : undefined}>
                      <input type="checkbox" checked={chosen.includes(s)} disabled={busy || !bisaDihapus(s)} onChange={() => setPicked((p) => toggle(p, s.id))} aria-label={`Pilih ${s.number}`} />
                    </label>
                  </td>
                  <td>
                    <Link href={`/nota/${s.id}`} className="text-brand font-medium hover:underline font-mono text-[13px]">
                      {s.number}
                    </Link>
                    <div className="md:hidden">
                      <div>{s.customer_name}</div>
                      <div className="text-xs text-muted">{tglPendek(s.date)}</div>
                    </div>
                  </td>
                  <td className="max-md:hidden">{tglPendek(s.date)}</td>
                  <td className="max-md:hidden">{s.customer_name}</td>
                  <td className="num">
                    <span className="max-md:font-semibold">{num(s.total)}</span>
                    <SisaHP doc={s} />
                  </td>
                  <td className="max-md:hidden num">{s.status === "aktif" ? num(Math.max(balance(s), 0)) : "-"}</td>
                  <td className="max-md:hidden">{payStatus(s)}</td>
                </tr>
              ))}
            </tbody>
            <tfoot>
              <tr className="font-semibold">
                <td colSpan={2}>Total halaman ini ({rows.length} nota)</td>
                <td colSpan={2} className="max-md:hidden" />
                <td className="num">{num(total)}</td>
                <td colSpan={2} className="max-md:hidden" />
              </tr>
            </tfoot>
          </Table>
          </>
        )}
        {data && data.count > PAGE && (
          <div className="flex items-center justify-between mt-4 text-sm">
            <span className="text-muted">
              {page * PAGE + 1}–{Math.min((page + 1) * PAGE, data.count)} dari {data.count}
            </span>
            <div className="flex gap-2">
              <Button variant="secondary" size="sm" disabled={page === 0} onClick={() => setPage(page - 1)}>
                ‹ Sebelumnya
              </Button>
              <Button variant="secondary" size="sm" disabled={(page + 1) * PAGE >= data.count} onClick={() => setPage(page + 1)}>
                Berikutnya ›
              </Button>
            </div>
          </div>
        )}
      </Card>
    </>
  );
}
