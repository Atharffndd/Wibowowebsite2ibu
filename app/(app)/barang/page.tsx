"use client";

import { SearchSelect } from "@/components/SearchSelect";
import { SelectBar, toggle } from "@/components/SelectBar";
import { normalizeUnit, peringatanEceran, stokText } from "@/lib/units";
import Link from "next/link";
import { useMemo, useRef, useState } from "react";
import { sb, fetchAll, errMsg } from "@/lib/supabase";
import { loadProducts, useAsync } from "@/lib/hooks";
import { exportXlsx, pick, readXlsx } from "@/lib/excel";
import { num, qty } from "@/lib/format";
import type { Category, Product, ProductUnit } from "@/lib/types";
import { Badge, Button, Card, Empty, ErrorBox, Field, Input, Loading, Modal, NumInput, PageHeader, Select, Table, Textarea } from "@/components/ui";

export default function BarangPage() {
  const [q, setQ] = useState("");
  const [cat, setCat] = useState("");
  const [showInactive, setShowInactive] = useState(false);
  const [edit, setEdit] = useState<Product | "new" | null>(null);
  const [importMsg, setImportMsg] = useState<string | null>(null);
  const [picked, setPicked] = useState<Set<string>>(new Set());
  const [busy, setBusy] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);

  const { data, error, loading, reload } = useAsync(async () => {
    const [products, cats] = await Promise.all([
      loadProducts(true),
      fetchAll<Category>((f, t) => sb().from("categories").select("*").order("name").range(f, t)),
    ]);
    return { products, cats };
  }, []);

  const rows = useMemo(() => {
    const s = q.trim().toLowerCase();
    return (data?.products ?? []).filter(
      (p) =>
        (showInactive || p.active) &&
        (!cat || p.category_id === cat) &&
        (!s || p.name.toLowerCase().includes(s) || (p.sku ?? "").toLowerCase().includes(s)),
    );
  }, [data, q, cat, showInactive]);

  // hanya barang aktif yang sedang tampil yang terhitung terpilih
  const canPick = rows.filter((p) => p.active);
  const chosen = canPick.filter((p) => picked.has(p.id));

  /** "Hapus" = nonaktifkan: nota lama tetap, bisa diaktifkan lagi lewat Ubah */
  async function hapusTerpilih() {
    const names = chosen.slice(0, 10).map((p) => `• ${p.name}`);
    if (chosen.length > 10) names.push(`• dan ${chosen.length - 10} barang lainnya`);
    const stok = chosen.filter((p) => Number(p.stock_total) !== 0).length;
    const pesan = [`Hapus ${chosen.length} barang dari daftar?`, ...names, ""];
    if (stok) pesan.push(`PERHATIAN: ${stok} barang masih punya stok. Stoknya ikut hilang dari halaman stok.`);
    pesan.push("Nota lama tidak berubah. Barang bisa diaktifkan lagi lewat Tampilkan nonaktif.");
    if (!confirm(pesan.join("\n"))) return;
    setBusy(true);
    try {
      const ids = chosen.map((p) => p.id);
      for (let i = 0; i < ids.length; i += 100) {
        const { error } = await sb().from("products").update({ active: false, updated_at: new Date().toISOString() }).in("id", ids.slice(i, i + 100));
        if (error) throw error;
      }
      setPicked(new Set([...picked].filter((id) => !ids.includes(id))));
    } catch (e) {
      alert("Gagal menghapus: " + errMsg(e));
    } finally {
      await reload();
      setBusy(false);
    }
  }

  async function doExport() {
    const out: Record<string, unknown>[] = [];
    for (const p of rows)
      for (const u of p.product_units ?? [])
        out.push({
          kode: p.sku,
          nama: p.name,
          kategori: p.category_name,
          satuan: u.unit,
          isi: Number(u.factor),
          satuan_dasar: p.base_unit,
          harga_jual: Number(u.price_wholesale) || Number(u.price_retail),
          hpp: Math.round(Number(p.avg_cost) * Number(u.factor)),
          stok: Number(p.stock_total),
          stok_minimal: Number(p.min_stock),
        });
    await exportXlsx("daftar-barang", "Barang", [
      { header: "Kode", key: "kode", width: 12 },
      { header: "Nama Barang", key: "nama", width: 32 },
      { header: "Kategori", key: "kategori" },
      { header: "Satuan", key: "satuan", width: 10 },
      { header: "Isi (x satuan dasar)", key: "isi", width: 10 },
      { header: "Satuan Dasar", key: "satuan_dasar", width: 10 },
      { header: "Harga Jual", key: "harga_jual", numFmt: "#,##0" },
      { header: "HPP", key: "hpp", numFmt: "#,##0" },
      { header: "Stok (satuan dasar)", key: "stok" },
      { header: "Stok Minimal", key: "stok_minimal" },
    ], out);
  }

  async function doImport(file: File) {
    setImportMsg("Membaca file…");
    try {
      const raw = await readXlsx(file);
      const cats = new Map((data?.cats ?? []).map((c) => [c.name.toLowerCase(), c.id]));
      const existing = new Map((data?.products ?? []).map((p) => [p.name.toLowerCase(), p]));
      let created = 0,
        updated = 0;
      for (const r of raw) {
        const name = String(pick(r, "nama barang", "nama", "barang") ?? "").trim();
        if (!name) continue;
        const unit = normalizeUnit(String(pick(r, "satuan", "sat", "unit") ?? "pcs")) || "pcs";
        const factor = Number(pick(r, "isi", "isi (x satuan dasar)", "konversi") ?? 1) || 1;
        const harga = Number(pick(r, "harga jual", "harga grosir", "harga", "harga standar", "harga eceran") ?? 0) || 0;
        const catName = String(pick(r, "kategori") ?? "").trim();
        const sku = pick(r, "kode", "sku");
        const minStock = Number(pick(r, "stok minimal", "min stok") ?? 0) || 0;

        let catId: string | null = null;
        if (catName) {
          catId = cats.get(catName.toLowerCase()) ?? null;
          if (!catId) {
            const { data: c, error } = await sb().from("categories").insert({ name: catName }).select().single();
            if (error) throw error;
            catId = c.id;
            cats.set(catName.toLowerCase(), c.id);
          }
        }
        let p = existing.get(name.toLowerCase());
        if (!p) {
          const { data: np, error } = await sb()
            .from("products")
            .insert({ name, base_unit: factor === 1 ? unit : unit, sku: sku ? String(sku) : null, category_id: catId, min_stock: minStock })
            .select()
            .single();
          if (error) throw error;
          p = { ...(np as Product), product_units: [] };
          existing.set(name.toLowerCase(), p);
          created++;
        } else {
          const patch: Record<string, unknown> = {};
          if (catId) patch.category_id = catId;
          if (sku) patch.sku = String(sku);
          if (minStock) patch.min_stock = minStock;
          if (Object.keys(patch).length) await sb().from("products").update(patch).eq("id", p.id);
          updated++;
        }
        const { error: ue } = await sb()
          .from("product_units")
          .upsert({ product_id: p.id, unit, factor, price_retail: harga, price_wholesale: harga }, { onConflict: "product_id,unit" });
        if (ue) throw ue;
      }
      setImportMsg(`Import selesai: ${created} barang baru, ${updated} barang diperbarui.`);
      reload();
    } catch (e) {
      setImportMsg("Gagal import: " + errMsg(e));
    }
  }

  return (
    <>
      <PageHeader
        title="Barang & Harga"
        subtitle="Daftar barang, satuan (dus, pcs, kg, …), harga jual, dan HPP rata-rata."
        actions={
          <>
            <Button variant="secondary" onClick={() => fileRef.current?.click()}>
              Import Excel
            </Button>
            <Button variant="secondary" onClick={doExport}>
              Export Excel
            </Button>
            <Button onClick={() => setEdit("new")}>+ Barang</Button>
          </>
        }
      />
      <input
        ref={fileRef}
        type="file"
        accept=".xlsx"
        hidden
        onChange={(e) => {
          const f = e.target.files?.[0];
          if (f) doImport(f);
          e.target.value = "";
        }}
      />
      {importMsg && (
        <div className="mb-3 rounded-lg bg-brand-soft text-brand-dark text-sm px-3 py-2 flex justify-between">
          <span>{importMsg}</span>
          <button onClick={() => setImportMsg(null)}>×</button>
        </div>
      )}
      <Card>
        <div className="grid grid-cols-1 md:grid-cols-4 gap-3 mb-4 items-end">
          <Field label="Cari nama / kode" className="md:col-span-2">
            <Input value={q} onChange={(e) => setQ(e.target.value)} />
          </Field>
          <Field label="Kategori">
            <SearchSelect value={cat} onChange={setCat} options={data?.cats ?? []} allLabel="Semua" />
          </Field>
          <label className="flex items-center gap-2 text-sm pb-2">
            <input type="checkbox" checked={showInactive} onChange={(e) => setShowInactive(e.target.checked)} /> Tampilkan nonaktif
          </label>
        </div>
        <ErrorBox error={error} />
        {loading && !data ? (
          <Loading />
        ) : rows.length === 0 ? (
          <Empty>Belum ada barang.</Empty>
        ) : (
          <>
          <SelectBar
            count={chosen.length}
            total={canPick.length}
            hint="Pilih semua, atau centang barang yang mau dihapus"
            busy={busy}
            onAll={() => setPicked(new Set([...picked, ...canPick.map((p) => p.id)]))}
            onClear={() => setPicked(new Set())}
            onDelete={hapusTerpilih}
          />
          <Table className="mt-2">
            <thead>
              <tr>
                <th className="w-10" aria-label="Pilih" />
                <th>Barang</th>
                <th className="max-md:hidden">Satuan & harga jual</th>
                <th className="max-md:hidden text-right">HPP / sat. dasar</th>
                <th className="text-right">Stok</th>
                <th />
              </tr>
            </thead>
            <tbody>
              {rows.map((p) => {
                const low = Number(p.min_stock) > 0 && Number(p.stock_total) <= Number(p.min_stock);
                const harga = (
                  <>
                    {(p.product_units ?? [])
                      .slice()
                      .sort((a, b) => Number(a.factor) - Number(b.factor))
                      .map((u) => (
                        <div key={u.unit} className="md:whitespace-nowrap">
                          <span className="inline-block min-w-7 md:min-w-12 font-medium">{u.unit}</span>
                          {Number(u.factor) !== 1 && <span className="text-xs text-muted"> ({qty(u.factor)} {p.base_unit}) </span>}
                          <span className="tabular-nums">
                            {num(Number(u.price_wholesale) || Number(u.price_retail))}
                          </span>
                        </div>
                      ))}
                    {peringatanEceran(p.product_units ?? []).map((t) => (
                      <div key={t} className="text-xs text-amber-700">
                        {t}
                      </div>
                    ))}
                  </>
                );
                return (
                  <tr key={p.id} className={!p.active ? "opacity-50" : picked.has(p.id) ? "bg-red-50" : ""}>
                    <td className="!p-0">
                      <label className="flex items-center justify-center min-h-11 w-10 cursor-pointer">
                        <input type="checkbox" checked={p.active && picked.has(p.id)} disabled={busy || !p.active} onChange={() => setPicked((s) => toggle(s, p.id))} aria-label={`Pilih ${p.name}`} />
                      </label>
                    </td>
                    <td className="md:min-w-44">
                      <Link href={`/barang/${p.id}`} className="font-medium text-brand hover:underline">
                        {p.name}
                      </Link>
                      <div className="text-xs text-muted">
                        {[p.sku, p.category_name].filter(Boolean).join(" · ")}
                        {!p.active && " · nonaktif"}
                      </div>
                      <div className="md:hidden mt-0.5 text-xs">{harga}</div>
                    </td>
                    <td className="max-md:hidden">
                      {harga}
                    </td>
                    <td className="max-md:hidden num">{num(p.avg_cost)}</td>
                    <td className="num max-md:!whitespace-normal">
                      {stokText(p.stock_total, p)} {low && <Badge tone="warn">menipis</Badge>}
                      <div className="md:hidden text-xs text-muted">HPP {num(p.avg_cost)}</div>
                    </td>
                    <td className="text-right">
                      <Button size="sm" variant="ghost" onClick={() => setEdit(p)}>
                        Ubah
                      </Button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </Table>
          </>
        )}
        <p className="text-xs text-muted mt-4">
          Format import Excel: kolom <b>Nama Barang</b>, <b>Satuan</b>, <b>Harga Jual</b> (atau Harga), <b>Isi</b> (konversi ke satuan dasar), <b>Kategori</b>, <b>Kode</b>, <b>Stok Minimal</b>. Barang dengan nama sama akan diperbarui.
        </p>
      </Card>
      {edit && (
        <ProductModal
          product={edit === "new" ? null : edit}
          cats={data?.cats ?? []}
          onClose={() => setEdit(null)}
          onSaved={() => {
            setEdit(null);
            reload();
          }}
        />
      )}
    </>
  );
}

function ProductModal({ product, cats, onClose, onSaved }: { product: Product | null; cats: Category[]; onClose: () => void; onSaved: () => void }) {
  const [name, setName] = useState(product?.name ?? "");
  const [sku, setSku] = useState(product?.sku ?? "");
  const [categoryId, setCategoryId] = useState(product?.category_id ?? "");
  const [newCat, setNewCat] = useState("");
  const [baseUnit, setBaseUnit] = useState(product?.base_unit ?? "pcs");
  const [minStock, setMinStock] = useState(Number(product?.min_stock ?? 0));
  const [notes, setNotes] = useState(product?.notes ?? "");
  const [active, setActive] = useState(product?.active ?? true);
  const [units, setUnits] = useState<ProductUnit[]>(
    product?.product_units?.length
      ? product.product_units.map((u) => ({ ...u, factor: Number(u.factor), price_retail: Number(u.price_wholesale) || Number(u.price_retail), price_wholesale: Number(u.price_wholesale) || Number(u.price_retail) }))
      : [{ unit: product?.base_unit ?? "pcs", factor: 1, price_retail: 0, price_wholesale: 0 }],
  );
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const setU = (i: number, patch: Partial<ProductUnit>) => setUnits((us) => us.map((u, j) => (j === i ? { ...u, ...patch } : u)));

  async function save() {
    setError(null);
    if (!name.trim()) return setError("Nama barang wajib diisi.");
    const clean = units.filter((u) => normalizeUnit(u.unit));
    if (!clean.some((u) => normalizeUnit(u.unit) === normalizeUnit(baseUnit))) return setError(`Satuan dasar "${baseUnit}" harus ada di daftar satuan (isi = 1).`);
    if (new Set(clean.map((u) => normalizeUnit(u.unit))).size !== clean.length) return setError("Nama satuan tidak boleh dobel.");
    setBusy(true);
    try {
      let catId = categoryId || null;
      if (newCat.trim()) {
        const { data, error } = await sb().from("categories").upsert({ name: newCat.trim() }, { onConflict: "name" }).select().single();
        if (error) throw error;
        catId = data.id;
      }
      const row = { name: name.trim(), sku: sku.trim() || null, category_id: catId, base_unit: normalizeUnit(baseUnit), min_stock: minStock, notes: notes || null, active, updated_at: new Date().toISOString() };
      let id = product?.id;
      if (id) {
        const { error } = await sb().from("products").update(row).eq("id", id);
        if (error) throw error;
      } else {
        const { data, error } = await sb().from("products").insert(row).select().single();
        if (error) throw error;
        id = data.id;
      }
      const keep = clean.map((u) => normalizeUnit(u.unit));
      const removed = (product?.product_units ?? []).filter((u) => !keep.includes(normalizeUnit(u.unit)));
      if (removed.length) {
        const { error } = await sb().from("product_units").delete().in("id", removed.map((u) => u.id!));
        if (error) throw error;
      }
      const { error: ue } = await sb()
        .from("product_units")
        .upsert(
          clean.map((u) => ({
            product_id: id,
            unit: normalizeUnit(u.unit),
            factor: normalizeUnit(u.unit) === normalizeUnit(baseUnit) ? 1 : u.factor,
            price_retail: u.price_wholesale,
            price_wholesale: u.price_wholesale,
          })),
          { onConflict: "product_id,unit" },
        );
      if (ue) throw ue;
      onSaved();
    } catch (e) {
      setError(errMsg(e));
    } finally {
      setBusy(false);
    }
  }

  return (
    <Modal open onClose={onClose} title={product ? `Ubah: ${product.name}` : "Barang baru"} wide>
      <div className="space-y-4">
        <div className="grid sm:grid-cols-3 gap-3">
          <Field label="Nama barang" className="sm:col-span-2">
            <Input value={name} onChange={(e) => setName(e.target.value)} autoFocus />
          </Field>
          <Field label="Kode / SKU (opsional)">
            <Input value={sku} onChange={(e) => setSku(e.target.value)} />
          </Field>
          <Field label="Kategori">
            <SearchSelect value={categoryId} onChange={setCategoryId} options={cats} allLabel="— Tanpa kategori —" />
          </Field>
          <Field label="…atau kategori baru">
            <Input value={newCat} onChange={(e) => setNewCat(e.target.value)} placeholder="mis. Bumbu" />
          </Field>
          <Field label="Satuan dasar (untuk stok)" hint="Stok & HPP dihitung dalam satuan ini">
            <Input value={baseUnit} onChange={(e) => setBaseUnit(e.target.value)} onBlur={() => setBaseUnit(normalizeUnit(baseUnit))} />
          </Field>
          <Field label="Stok minimal (peringatan)">
            <NumInput value={minStock} onChange={setMinStock} />
          </Field>
          <Field label="Catatan" className="sm:col-span-2">
            <Textarea rows={1} value={notes} onChange={(e) => setNotes(e.target.value)} />
          </Field>
        </div>

        <div>
          <div className="text-sm font-semibold mb-2">Satuan & harga jual</div>
          <div className="overflow-x-auto">
            <table className="w-full text-sm data-table">
              <thead>
                <tr>
                  <th>Satuan</th>
                  <th className="text-right">Isi ({baseUnit})</th>
                  <th className="text-right">Harga jual</th>
                  <th />
                </tr>
              </thead>
              <tbody>
                {units.map((u, i) => {
                  const isBase = normalizeUnit(u.unit) === normalizeUnit(baseUnit);
                  return (
                    <tr key={i}>
                      <td>
                        <Input value={u.unit} onChange={(e) => setU(i, { unit: e.target.value })} onBlur={() => setU(i, { unit: normalizeUnit(u.unit) })} className="py-1.5 min-w-16 md:min-w-20" placeholder="dus" />
                      </td>
                      <td>
                        <NumInput value={isBase ? 1 : u.factor} disabled={isBase} onChange={(n) => setU(i, { factor: n })} className="py-1.5 min-w-16 md:min-w-20" />
                      </td>
                      <td>
                        <NumInput value={u.price_wholesale} onChange={(n) => setU(i, { price_wholesale: n, price_retail: n })} className="py-1.5 min-w-24 md:min-w-28" />
                      </td>
                      <td>
                        {!isBase && (
                          <Button variant="ghost" size="sm" onClick={() => setUnits((us) => us.filter((_, j) => j !== i))}>
                            ✕
                          </Button>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
          {peringatanEceran(units).map((t) => (
            <p key={t} className="mt-2 text-sm text-amber-700">
              {t}. Harga satuan kecil sebaiknya sedikit lebih mahal.
            </p>
          ))}
          <Button variant="ghost" size="sm" className="mt-2" onClick={() => setUnits((us) => [...us, { unit: "", factor: 1, price_retail: 0, price_wholesale: 0 }])}>
            + Tambah satuan (mis. dus isi 24)
          </Button>
        </div>

        <label className="flex items-center gap-2 text-sm">
          <input type="checkbox" checked={active} onChange={(e) => setActive(e.target.checked)} /> Barang aktif (muncul di nota)
        </label>
        <ErrorBox error={error} />
        <div className="flex justify-end gap-2">
          <Button variant="secondary" onClick={onClose}>
            Batal
          </Button>
          <Button onClick={save} disabled={busy}>
            {busy ? "Menyimpan…" : "Simpan"}
          </Button>
        </div>
      </div>
    </Modal>
  );
}
