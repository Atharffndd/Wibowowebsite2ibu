"use client";

import Link from "next/link";
import { Fragment, useState } from "react";
import { sb } from "@/lib/supabase";
import { useAsync } from "@/lib/hooks";
import { addDays, num, qty, tglPendek, today } from "@/lib/format";
import { NO_REF, balance, type Purchase, type SaleItem } from "@/lib/types";
import { useApp } from "@/components/AppContext";
import { payStatus, SisaHP } from "@/components/status";
import { Button, Card, Empty, ErrorBox, Field, Input, Loading, PageHeader, Table } from "@/components/ui";

type Row = Purchase & { purchase_items: SaleItem[] };

export default function BarangMasukList() {
  const { warehouses } = useApp();
  const [from, setFrom] = useState(addDays(today(), -30));
  const [to, setTo] = useState(today());
  const [q, setQ] = useState("");
  const [open, setOpen] = useState<string[]>([]);

  const { data, error, loading } = useAsync(async () => {
    let query = sb().from("purchases").select("*, purchase_items(*)").eq("purchase_items.active", true).gte("date", from).lte("date", to).order("date", { ascending: false }).order("number", { ascending: false }).limit(500);
    if (q.trim()) query = query.or(`number.ilike.%${q.trim()}%,supplier_name.ilike.%${q.trim()}%,supplier_ref.ilike.%${q.trim()}%`);
    const { data, error } = await query;
    if (error) throw error;
    return (data as Row[]) ?? [];
  }, [from, to, q]);

  const wh = (id: string) => warehouses.find((w) => w.id === id)?.name ?? "-";
  const rows = data ?? [];

  return (
    <>
      <PageHeader
        title="Barang Masuk"
        subtitle="Pencatatan pembelian / barang masuk dari supplier beserta harga beli. HPP rata-rata dihitung otomatis."
        actions={
          <Link href="/barang-masuk/baru">
            <Button>+ Barang masuk</Button>
          </Link>
        }
      />
      <Card>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-4">
          <Field label="Dari">
            <Input type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
          </Field>
          <Field label="Sampai">
            <Input type="date" value={to} onChange={(e) => setTo(e.target.value)} />
          </Field>
          <Field label="Cari (no. / supplier / no. faktur)" className="col-span-2">
            <Input value={q} onChange={(e) => setQ(e.target.value)} />
          </Field>
        </div>
        <ErrorBox error={error} />
        {loading ? (
          <Loading />
        ) : rows.length === 0 ? (
          <Empty>Belum ada barang masuk pada periode ini.</Empty>
        ) : (
          <Table>
            <thead>
              <tr>
                <th>No.</th>
                <th className="hidden md:table-cell">Tanggal</th>
                <th className="hidden md:table-cell">Supplier</th>
                <th className="hidden xl:table-cell">Gudang</th>
                <th className="text-right">Total</th>
                <th className="hidden md:table-cell text-right">Sisa hutang</th>
                <th className="hidden md:table-cell">Status</th>
                <th />
              </tr>
            </thead>
            <tbody>
              {rows.map((p) => (
                <Fragment key={p.id}>
                <tr>
                  <td>
                    <Link href={`/barang-masuk/${p.id}`} className="text-brand font-medium hover:underline font-mono text-xs md:text-[13px]">
                      {p.number}
                    </Link>
                    <div className="md:hidden">{p.supplier_name || "-"}</div>
                    {p.supplier_ref && <div className="text-xs text-muted">{p.supplier_ref === NO_REF ? "tanpa faktur" : `faktur ${p.supplier_ref}`}</div>}
                    <div className="md:hidden text-xs text-muted">{tglPendek(p.date)}</div>
                  </td>
                  <td className="hidden md:table-cell">{tglPendek(p.date)}</td>
                  <td className="hidden md:table-cell">{p.supplier_name || "-"}</td>
                  <td className="hidden xl:table-cell">{wh(p.warehouse_id)}</td>
                  <td className="num">
                    <span className="max-md:font-semibold">{num(p.total)}</span>
                    <SisaHP doc={p} />
                  </td>
                  <td className="hidden md:table-cell num">{p.status === "aktif" ? num(Math.max(balance(p), 0)) : "-"}</td>
                  <td className="hidden md:table-cell">{payStatus(p)}</td>
                  <td className="sticky right-0 bg-white text-right">
                    <Button
                      variant="secondary"
                      size="sm"
                      className="max-md:!px-2"
                      aria-expanded={open.includes(p.id)}
                      onClick={() => setOpen((o) => (o.includes(p.id) ? o.filter((x) => x !== p.id) : [...o, p.id]))}
                    >
                      {open.includes(p.id) ? "Tutup ▴" : "Lihat ▾"}
                    </Button>
                  </td>
                </tr>
                {open.includes(p.id) && (
                  <tr>
                    <td colSpan={8} className="bg-slate-50">
                      <div className="sticky left-3 max-w-[calc(100vw-6rem)] lg:max-w-[calc(100vw-21rem)] space-y-2">
                        {p.purchase_items.map((it) => (
                          <div key={it.id} className="grid grid-cols-[minmax(0,1fr)_auto] gap-x-4 md:grid-cols-[minmax(0,1fr)_7rem_12rem_9rem]">
                            <span className="font-medium">{it.name}</span>
                            <span className="text-right tabular-nums">{qty(it.qty)} {it.unit}</span>
                            <span className="text-muted tabular-nums md:text-right">{num(it.price)} / {it.unit}</span>
                            <span className="text-right font-medium tabular-nums">{num(it.subtotal)}</span>
                          </div>
                        ))}
                      </div>
                    </td>
                  </tr>
                )}
                </Fragment>
              ))}
            </tbody>
          </Table>
        )}
      </Card>
    </>
  );
}
