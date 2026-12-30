"use client";

import { useMemo, useState } from "react";
import { sb, fetchAll, errMsg } from "@/lib/supabase";
import { useAsync } from "@/lib/hooks";
import { num, tglPendek } from "@/lib/format";
import { balance, type Purchase, type Supplier } from "@/lib/types";
import Link from "next/link";
import { payStatus, SisaHP } from "@/components/status";
import { Button, Card, Empty, ErrorBox, Field, Input, Loading, Modal, PageHeader, Table, Textarea } from "@/components/ui";

export default function SupplierPage() {
  const [q, setQ] = useState("");
  const [showInactive, setShowInactive] = useState(false);
  const [edit, setEdit] = useState<Supplier | "new" | null>(null);
  const [view, setView] = useState<Supplier | null>(null);

  const { data, error, loading, reload } = useAsync(async () => {
    const [suppliers, st] = await Promise.all([
      fetchAll<Supplier>((f, t) => sb().from("suppliers").select("*").order("name").range(f, t)),
      sb().rpc("supplier_stats"),
    ]);
    if (st.error) throw new Error(st.error.message);
    const stats: Record<string, { total: number; hutang: number; last?: string }> = {};
    for (const r of (st.data ?? []) as { supplier_id: string; total: number; hutang: number; last_date: string }[]) {
      stats[r.supplier_id] = { total: Number(r.total), hutang: Number(r.hutang), last: r.last_date };
    }
    return { suppliers, stats };
  }, []);

  // riwayat pembelian hanya diambil saat jendelanya dibuka
  const { data: history } = useAsync(
    async () =>
      view
        ? fetchAll<Purchase>((f, t) => sb().from("purchases").select("*").eq("status", "aktif").eq("supplier_id", view.id).order("date", { ascending: false }).range(f, t))
        : [],
    [view?.id],
  );

  const rows = useMemo(() => {
    const s = q.trim().toLowerCase();
    return (data?.suppliers ?? []).filter((c) => (showInactive || c.active) && (!s || c.name.toLowerCase().includes(s)));
  }, [data, q, showInactive]);

  return (
    <>
      <PageHeader title="Supplier" subtitle="Data supplier, kontak, rekening, total pembelian & hutang." actions={<Button onClick={() => setEdit("new")}>+ Supplier</Button>} />
      <Card>
        <div className="flex flex-wrap items-end gap-3 mb-4">
          <Field label="Cari" className="flex-1 min-w-52 max-w-md">
            <Input value={q} onChange={(e) => setQ(e.target.value)} />
          </Field>
          <label className="flex items-center gap-2 text-sm pb-2">
            <input type="checkbox" checked={showInactive} onChange={(e) => setShowInactive(e.target.checked)} /> Tampilkan nonaktif
          </label>
        </div>
        <ErrorBox error={error} />
        {loading && !data ? (
          <Loading />
        ) : rows.length === 0 ? (
          <Empty>Belum ada supplier. Klik &quot;+ Supplier&quot; untuk menambahkan.</Empty>
        ) : (
          <Table>
            <thead>
              <tr>
                <th>Nama</th>
                <th className="max-md:hidden">Kontak</th>
                <th className="max-md:hidden">Rekening</th>
                <th className="max-md:hidden text-right">Total pembelian</th>
                <th className="text-right">Hutang</th>
                <th className="max-md:hidden">Terakhir</th>
                <th />
              </tr>
            </thead>
            <tbody>
              {rows.map((s) => {
                const st = data?.stats[s.id];
                return (
                  <tr key={s.id} className={s.active ? "" : "opacity-50"}>
                    <td>
                      <button className="text-brand font-medium hover:underline text-left" onClick={() => setView(s)}>
                        {s.name}
                      </button>
                      {!s.active && <span className="text-xs text-muted"> · nonaktif</span>}
                      {s.address && <div className="text-xs text-muted">{s.address}</div>}
                      <div className="md:hidden text-xs text-muted">
                        {[s.contact_person, s.phone].filter(Boolean).length > 0 && <div>{[s.contact_person, s.phone].filter(Boolean).join(" · ")}</div>}
                        {s.bank_info && <div>{s.bank_info}</div>}
                        pembelian {num(st?.total ?? 0)}
                        {st?.last && ` · terakhir ${tglPendek(st.last)}`}
                      </div>
                    </td>
                    <td className="max-md:hidden">
                      {s.contact_person}
                      {s.phone && <div className="text-xs text-muted">{s.phone}</div>}
                    </td>
                    <td className="max-md:hidden text-xs">{s.bank_info}</td>
                    <td className="max-md:hidden num">{num(st?.total ?? 0)}</td>
                    <td className={"num " + ((st?.hutang ?? 0) > 0 ? "text-amber-700 font-medium" : "")}>{num(st?.hutang ?? 0)}</td>
                    <td className="max-md:hidden">{st?.last ? tglPendek(st.last) : "-"}</td>
                    <td className="text-right">
                      <Button variant="ghost" size="sm" onClick={() => setEdit(s)}>
                        Ubah
                      </Button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </Table>
        )}
      </Card>
      {edit && <SupplierModal supplier={edit === "new" ? null : edit} onClose={() => setEdit(null)} onSaved={() => (setEdit(null), reload())} />}
      {view && (
        <Modal open onClose={() => setView(null)} title={`Riwayat pembelian — ${view.name}`} wide>
          <Table>
            <thead>
              <tr>
                <th>No.</th>
                <th className="max-md:hidden">Tanggal</th>
                <th className="text-right">Total</th>
                <th className="max-md:hidden text-right">Sisa</th>
                <th className="max-md:hidden">Status</th>
              </tr>
            </thead>
            <tbody>
              {(history ?? []).map((p) => (
                <tr key={p.id}>
                  <td>
                    <Link href={`/barang-masuk/${p.id}`} className="text-brand hover:underline font-mono text-[13px]">
                      {p.number}
                    </Link>
                    <div className="md:hidden text-xs text-muted">{tglPendek(p.date)}</div>
                  </td>
                  <td className="max-md:hidden">{tglPendek(p.date)}</td>
                  <td className="num">
                    {num(p.total)}
                    <SisaHP doc={p} />
                  </td>
                  <td className="max-md:hidden num">{num(Math.max(balance(p), 0))}</td>
                  <td className="max-md:hidden">{payStatus(p)}</td>
                </tr>
              ))}
            </tbody>
          </Table>
        </Modal>
      )}
    </>
  );
}

function SupplierModal({ supplier, onClose, onSaved }: { supplier: Supplier | null; onClose: () => void; onSaved: () => void }) {
  const [f, setF] = useState({
    name: supplier?.name ?? "",
    contact_person: supplier?.contact_person ?? "",
    phone: supplier?.phone ?? "",
    address: supplier?.address ?? "",
    bank_info: supplier?.bank_info ?? "",
    notes: supplier?.notes ?? "",
    active: supplier?.active ?? true,
  });
  const [error, setError] = useState<string | null>(null);

  async function save() {
    if (!f.name.trim()) return setError("Nama wajib diisi.");
    try {
      const row = Object.fromEntries(Object.entries(f).map(([k, v]) => [k, typeof v === "string" ? v.trim() || null : v]));
      const { error } = supplier ? await sb().from("suppliers").update(row).eq("id", supplier.id) : await sb().from("suppliers").insert(row);
      if (error) throw error;
      onSaved();
    } catch (e) {
      setError(errMsg(e));
    }
  }

  return (
    <Modal open onClose={onClose} title={supplier ? "Ubah supplier" : "Supplier baru"}>
      <div className="space-y-3">
        <Field label="Nama supplier">
          <Input value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} autoFocus />
        </Field>
        <div className="grid grid-cols-2 gap-3">
          <Field label="Nama kontak">
            <Input value={f.contact_person} onChange={(e) => setF({ ...f, contact_person: e.target.value })} />
          </Field>
          <Field label="Telepon">
            <Input value={f.phone} onChange={(e) => setF({ ...f, phone: e.target.value })} />
          </Field>
        </div>
        <Field label="Alamat">
          <Textarea rows={2} value={f.address} onChange={(e) => setF({ ...f, address: e.target.value })} />
        </Field>
        <Field label="Rekening (bank, no., a.n.)">
          <Input value={f.bank_info} onChange={(e) => setF({ ...f, bank_info: e.target.value })} />
        </Field>
        <Field label="Catatan">
          <Input value={f.notes} onChange={(e) => setF({ ...f, notes: e.target.value })} />
        </Field>
        <label className="flex items-center gap-2 text-sm">
          <input type="checkbox" checked={f.active} onChange={(e) => setF({ ...f, active: e.target.checked })} /> Aktif
        </label>
        <ErrorBox error={error} />
        <div className="flex justify-end gap-2">
          <Button variant="secondary" onClick={onClose}>
            Batal
          </Button>
          <Button onClick={save}>Simpan</Button>
        </div>
      </div>
    </Modal>
  );
}
