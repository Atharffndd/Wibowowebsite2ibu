"use client";

import { Suspense, useCallback, useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { sb, errMsg } from "@/lib/supabase";
import { loadProducts, loadStockAll, loadSuppliers, type StockAll } from "@/lib/hooks";
import { num, rp, today } from "@/lib/format";
import { NO_REF, type LineItem, type Product, type Purchase, type Supplier } from "@/lib/types";
import { useApp } from "@/components/AppContext";
import { MobileSaveBar } from "@/components/MobileSaveBar";
import { PaymentFields, newPay, payError, payPayload, type Pay } from "@/components/PaymentFields";
import { NameCombo } from "@/components/NameCombo";
import { ItemsEditor, addBack, itemsPayload, itemsSubtotal, newKey } from "@/components/ItemsEditor";
import { Button, Card, ErrorBox, Field, Input, Loading, NumInput, PageHeader, Select, Textarea } from "@/components/ui";

export default function Page() {
  return (
    <Suspense fallback={<Loading />}>
      <PurchaseForm />
    </Suspense>
  );
}

function PurchaseForm() {
  const router = useRouter();
  const editId = useSearchParams().get("id");
  const { warehouses } = useApp();

  const [products, setProducts] = useState<Product[]>([]);
  const [suppliers, setSuppliers] = useState<Supplier[]>([]);
  const [ready, setReady] = useState(false);
  const [number, setNumber] = useState<string | null>(null);

  const [date, setDate] = useState(today());
  const [supplierId, setSupplierId] = useState("");
  const [supplierName, setSupplierName] = useState("");
  const [supplierRef, setSupplierRef] = useState("");
  const [stockAll, setStockAll] = useState<StockAll>({});
  const [dueDate, setDueDate] = useState("");
  const [notes, setNotes] = useState("");
  const [items, setItems] = useState<LineItem[]>([]);
  const [discount, setDiscount] = useState(0);
  const [shipping, setShipping] = useState(0);
  const [pay, setPay] = useState<Pay>(newPay);
  /** Barang Masuk lama (sebelum aturan wajib isi) boleh dikoreksi tanpa melengkapi semuanya */
  const [strict, setStrict] = useState(!editId);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    (async () => {
      try {
        const [p, s, st] = await Promise.all([loadProducts(false, true), loadSuppliers(), loadStockAll()]);
        setProducts(p);
        setSuppliers(s);
        setStockAll(st);
        if (editId) {
          const [{ data: h, error: e1 }, { data: its, error: e2 }] = await Promise.all([
            sb().from("purchases").select("*").eq("id", editId).single(),
            sb().from("purchase_items").select("*").eq("purchase_id", editId).eq("active", true),
          ]);
          if (e1 || e2) throw e1 || e2;
          const pu = h as Purchase;
          setNumber(pu.number);
          setDate(pu.date);
          setSupplierId(pu.supplier_id ?? "");
          setSupplierName(pu.supplier_name ?? "");
          setSupplierRef(pu.supplier_ref ?? "");
          setDueDate(pu.due_date ?? "");
          setStrict(!!pu.payment_plan);
          setNotes(pu.notes ?? "");
          setDiscount(Number(pu.discount));
          setShipping(Number(pu.shipping));
          const rows = (its as (LineItem & { warehouse_id: string | null })[]).map((it) => ({
            key: newKey(),
            product_id: it.product_id,
            name: it.name,
            unit: it.unit,
            factor: Number(it.factor),
            qty: Number(it.qty),
            price: Number(it.price),
            warehouse_id: it.warehouse_id ?? pu.warehouse_id,
          }));
          setItems(rows);
          // tampilkan stok tanpa barang masuk ini (yang akan diganti oleh koreksi)
          setStockAll(addBack(st, rows, -1));
        }
        setReady(true);
      } catch (e) {
        setError(errMsg(e));
      }
    })();
  }, [editId]);

  // Harga beli default = HPP rata-rata saat ini x faktor satuan
  const priceFor = useCallback((p: Product, unit: string) => {
    const u = p.product_units?.find((x) => x.unit === unit);
    return Math.round(Number(p.avg_cost) * Number(u?.factor ?? 1));
  }, []);

  const subtotal = itemsSubtotal(items);
  const total = subtotal - discount + shipping;

  async function save() {
    setError(null);
    if (itemsPayload(items).length === 0) return setError("Tambahkan minimal 1 barang.");
    if (strict) {
      if (!supplierName.trim()) return setError("Isi nama supplier.");
      if (!supplierRef.trim()) return setError("Isi no. faktur, atau centang Tanpa faktur.");
      const kosong = items.find((it) => it.qty > 0 && it.price <= 0);
      if (kosong) return setError(`Isi harga beli ${kosong.name}.`);
    }
    const bayar = editId ? null : payError(pay, total, date);
    if (bayar) return setError(bayar);
    setBusy(true);
    const { data, error } = await sb().rpc("save_purchase_ex", {
      p: {
        id: editId,
        date,
        supplier_id: supplierId || null,
        supplier_name: supplierName.trim() || null,
        supplier_ref: supplierRef.trim() || null,
        notes: notes || null,
        discount,
        shipping,
        ...(editId ? { due_date: dueDate || null } : payPayload(pay, total)),
        items: itemsPayload(items),
      },
    });
    setBusy(false);
    if (error) return setError(error.message);
    router.push(`/barang-masuk/${data}`);
  }

  if (!ready) return error ? <ErrorBox error={error} /> : <Loading />;

  return (
    <>
      <PageHeader title={editId ? `Koreksi Barang Masuk ${number}` : "Barang Masuk Baru"} subtitle="Stok gudang bertambah & HPP rata-rata tertimbang diperbarui otomatis." />
      {editId && (
        <div className="mb-4 rounded-lg border border-amber-300 bg-amber-50 px-4 py-3 text-sm text-amber-900">
          <b>Perhatian:</b> koreksi ini <b>mengganti</b> jumlah & gudang pada {number}, bukan menambah. Jika barang datang lagi, batalkan koreksi ini dan buat{" "}
          <a href="/barang-masuk/baru" className="font-semibold underline">Barang Masuk baru</a>.
        </div>
      )}
      <div className="grid lg:grid-cols-3 gap-4">
        <div className="lg:col-span-2 space-y-4">
          <Card>
            <div className="grid sm:grid-cols-2 gap-3">
              <Field label="Supplier (pilih atau ketik nama baru)">
                <NameCombo
                  value={supplierName}
                  options={suppliers.map((s) => ({ id: s.id, name: s.name, sub: s.phone }))}
                  onChange={(name, id) => {
                    setSupplierName(name);
                    setSupplierId(id ?? "");
                  }}
                  placeholder="Ketik nama supplier…"
                  newLabel="Supplier baru"
                />
              </Field>
              <div>
                <Field label="No. faktur / nota supplier">
                  <Input value={supplierRef} disabled={supplierRef === NO_REF} onChange={(e) => setSupplierRef(e.target.value)} className="disabled:bg-slate-50 disabled:text-muted" />
                </Field>
                <label className="mt-1.5 flex items-center gap-2 text-sm">
                  <input type="checkbox" checked={supplierRef === NO_REF} onChange={(e) => setSupplierRef(e.target.checked ? NO_REF : "")} /> Tanpa faktur
                </label>
              </div>
              <Field label="Tanggal">
                <Input type="date" value={date} onChange={(e) => setDate(e.target.value)} />
              </Field>
            </div>
          </Card>
          <Card title="Barang">
            <ItemsEditor
              items={items}
              setItems={setItems}
              products={products}
              priceFor={priceFor}
              warehouses={warehouses}
              stockAll={stockAll}
              priceLabel="Harga beli"
              allowNew
              hint={(it) => {
                const p = products.find((x) => x.id === it.product_id);
                return p && Number(p.avg_cost) > 0 ? <span>HPP saat ini: {num(Number(p.avg_cost) * it.factor)}/{it.unit}</span> : null;
              }}
            />
          </Card>
          <Card>
            <Field label="Catatan">
              <Textarea rows={2} value={notes} onChange={(e) => setNotes(e.target.value)} />
            </Field>
          </Card>
        </div>
        <div>
          <Card title="Ringkasan" className="lg:sticky lg:top-6">
            <div className="space-y-3 text-sm">
              <div className="flex justify-between">
                <span className="text-muted">Subtotal</span>
                <span className="tabular-nums">{rp(subtotal)}</span>
              </div>
              <Field label="Diskon (Rp)">
                <NumInput value={discount} onChange={setDiscount} />
              </Field>
              <Field label="Ongkir / biaya lain (Rp)">
                <NumInput value={shipping} onChange={setShipping} />
              </Field>
              <div className="flex justify-between items-baseline border-t border-line pt-3">
                <span className="font-semibold">TOTAL</span>
                <span className="text-xl font-bold tabular-nums">{rp(total)}</span>
              </div>
              {editId ? (
                <Field label="Jatuh tempo (jika hutang)">
                  <Input type="date" value={dueDate} onChange={(e) => setDueDate(e.target.value)} />
                </Field>
              ) : (
                <PaymentFields value={pay} onChange={setPay} total={total} date={date} />
              )}
              <ErrorBox error={error} />
              <Button className="w-full" onClick={save} disabled={busy}>
                {busy ? "Menyimpan…" : "Simpan"}
              </Button>
              <Button className="w-full" variant="secondary" onClick={() => router.back()}>
                Batal
              </Button>
            </div>
          </Card>
        </div>
      </div>
      <MobileSaveBar total={total} label={"Simpan"} busy={busy} onSave={save} error={error} />
    </>
  );
}
