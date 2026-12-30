# Catatan Lengkap — Nota Wibowo Supplier

> "Ingatan" proyek. Claude: baca seluruhnya sebelum mengubah apa pun.
> Pemilik: untuk sesi baru cukup tulis *"Baca catatan.md, lalu …"* di repo **Atharffndd/Wibowowebsite2ibu**.
> Bahasa komunikasi: **Bahasa Indonesia**, singkat, tanpa istilah teknis berlebihan.
> Proyek saudara: **Nota Tiga Putra** (repo `Atharffndd/Wibowowebsite`) — kode sama, database & data terpisah.

---

## 1. Ringkasan

Website internal **Wibowo Supplier** (Jl. Pertabatan) dan, dari kode yang sama, **Kios Wibowo** (Pasar Wage, lihat "Kios Wibowo" di bawah): nota penjualan + Surat Jalan (cetak/PDF/WhatsApp) dengan cap & tanda tangan, barang & harga, stok 2 gudang, pelanggan, supplier, piutang, hutang, retur, biaya, laporan.

| Hal | Nilai |
|---|---|
| Website live | https://notawibowosupplier.vercel.app |
| Repo GitHub | https://github.com/Atharffndd/Wibowowebsite2ibu (branch produksi `main`) |
| Supabase | project **`Wibowowebsite`**, id `taujhusvykjttgdippxj`, region `ap-southeast-1`, org "Atharffndd", paket free |
| Supabase URL | `https://taujhusvykjttgdippxj.supabase.co` |
| Publishable key | `sb_publishable_9X2Gqin4kPoEKz9GL_txVQ_oE4SDq8g` (aman di browser) |
| Vercel | project `wibowo-supplier`, auto-deploy dari `main` |

Catatan kuota: org Supabase "Atharffndd" paket free = maks 2 project aktif (tiga-putra + Wibowowebsite). Project ke-3 butuh upgrade/pause.

---

## 2. Data bisnis

- **Kop nota:** "Wibowo Supplier" (settings.company_name = `Wibowo`, kop menambahkan " Supplier")
- **Alamat:** "Jl Pertabatan 01, Nomor 09" (sejak 27 Des 2026; sebelumnya 2 baris: Pertabatan + Pasar Wage)
- **HP:** 0877-3720-7969 · 0878-3720-7969
- **Rekening A.N. Sugi Hastuti:** BNI 1909444267 · BRI 007701022050531 · BCA 3580291936 · MANDIRI 1800013878311 · BSI 7137081436 · Seabank 901280257070
- **Cap + tanda tangan:** `public/ttd.png` (kotak biru "Wibowo Supplier (Jl. Pertabatan 01 No. 09, Purwokerto) 0878-3720-7969 / 0878-3720-7970" + paraf). Wajib di setiap nota & Surat Jalan.
- **Gudang:** Gudang 1-P (default), Gudang 2-R — dipilih per barang.
- **Nomor:** `INV/YYYY/MM/NNNN` (reset tiap bulan), `BM/…`, `RJ/…`, `RB/…`. PPN tidak dipakai.
- **Kendaraan Surat Jalan:** Mobil / Pick-up · B 2914 WFK, R 8287 AM, Z 9016 HB.
- **Data awal (Excel `Wibowo_Master.xlsx`, 5 Okt 2026):** 605 barang (satu satuan per barang, harga eceran = grosir = "Harga Standar"), 89 pelanggan (tipe eceran), supplier kosong.
  - 46 barang harganya `#NUM!` di Excel → diimpor dengan harga 0 (perlu diisi pemilik).
  - Nama dobel: "Baking Soda" (25.000 & 28.000 → kedua jadi "Baking Soda - 2"), "Lada Putih Bubuk" (110.000 & 185.000 → "Lada Putih Bubuk - 2"), "Bawang Putih Bubuk" kg & pcs → "Bawang Putih Bubuk (pcs)".

---

## 3. Keputusan pemilik (JANGAN diubah tanpa diminta)

1. **Nota ditolak jika stok gudang kurang** (pilihan pemilik 27 Des 2026, menggantikan "nota boleh dibuat walaupun stok 0"). Diperiksa di `save_sale_ex`.
2. **Laba ditulis kondisi riil:** nota yang dibuat saat belum ada HPP tercatat modal 0; begitu ada Barang Masuk/Stok awal, modal nota-nota itu otomatis diisi HPP terbaru (laba langsung terhitung).
3. **Tanpa login sama sekali** (policy `open_all`, `is_staff()` = true, Vercel SSO mati). Tidak ingin mengganti password.
4. **Data tidak pernah dihapus** (void/active/status batal). Query item `active = true`, mutasi `void = false`.
5. Gudang per barang; satu barang dari 2 gudang = 2 baris; nota cetak tanpa gudang, baris sama digabung.
6. Website ini terpisah total dari Tiga Putra.

---

## 4. Persiapan sesi baru
- Akun: Claude (claude.ai/code), GitHub (`Atharffndd`), Supabase (org "Atharffndd"), Vercel (`athaberdikari-1355`).
- Connector claude.ai: GitHub, Supabase, Vercel.
- Mulai: claude.ai/code → repo **Atharffndd/Wibowowebsite2ibu** → "Baca catatan.md dan CLAUDE.md. Lalu: …".
- Opsional: izinkan domain `notawibowosupplier.vercel.app` dan `taujhusvykjttgdippxj.supabase.co` di Network access environment agar Claude bisa mengecek langsung.

---

## 5. Arsitektur teknis

- **Frontend:** Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS 4. Semua halaman *client component* (`"use client"`) yang memanggil Supabase langsung dari browser.
- **Library:** `@supabase/supabase-js`, `recharts` (grafik), `exceljs` (import/export Excel).
- **Backend:** Supabase Postgres. Logika transaksi ada di **fungsi Postgres (RPC)** agar atomik.
- **Hosting:** Vercel (auto-deploy dari `main`). Env: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` (juga ada default di `lib/supabase.ts`).

### Struktur folder
```
app/
  layout.tsx            root (font Inter + JetBrains Mono)
  globals.css           tema (warna brand #0a5fe8), gaya tabel, CSS cetak (@media print, .no-print)
  login/page.tsx        redirect ke "/" (tidak ada login)
  (app)/layout.tsx      Shell (sidebar menu)
  (app)/page.tsx        Dashboard
  (app)/nota/           daftar, baru (?id= untuk ubah), [id] (detail/cetak/bayar/WA/batal)
  (app)/barang-masuk/   daftar, baru (?id= = koreksi), [id]
  (app)/retur/          daftar + modal (?sale= / ?purchase= untuk retur dari dokumen)
  (app)/barang/         daftar + modal edit + import/export Excel, [id] (stok, mutasi, riwayat harga)
  (app)/stok/           posisi stok per gudang, riwayat mutasi, stok awal/opname/transfer
  (app)/pelanggan/      daftar, [id] (riwayat, harga khusus)
  (app)/supplier/       daftar + riwayat pembelian
  (app)/piutang, hutang (komponen Outstanding), biaya, laporan, pengaturan
components/
  Shell.tsx             sidebar + AppProvider
  AppContext.tsx        settings + warehouses global (useApp())
  ItemsEditor.tsx       tabel input barang (gudang per baris, stok semua gudang, ProductSearch, addBack, itemsPayload)
  Invoice.tsx           tampilan nota (cetak) + gabung baris
  Payments.tsx, Outstanding.tsx, status.tsx, CustomerModal.tsx, BarChartRp.tsx, ui.tsx
lib/
  supabase.ts           client + fetchAll (lewati limit 1000 baris)
  hooks.ts              useAsync, loadProducts/Customers/Suppliers, loadStockAll
  types.ts, format.ts (rp, tanggal Indonesia), excel.ts
supabase/migrations/    0001,0002,0004,0005 (dari Tiga Putra) + 0006_wibowo_perbedaan + 0007_ketik_baru_sj_mandiri + 0008 satuan standar + 0009_dashboard_report + 0010_statistik_dan_indeks + 0011_gabung_barang_pelanggan_sekali_jalan + 0012_standarisasi_nama_satuan_stok_sekali_jalan + 0015_kunci_stok_dan_nota_lama + 0014_aturan_nota_barang_masuk + 0013_laporan_nama_baku (Dashboard & Laporan memakai nama baku) (diterapkan lewat MCP)
public/ttd.png          cap Kios Wibowo + tanda tangan
```

### Tabel database (schema `public`)
| Tabel | Isi penting |
|---|---|
| `settings` (1 baris, id=1) | company_name, address, phone, account_name, banks (jsonb `[{bank,number}]`), invoice_prefix, tax_enabled, tax_percent, footer_note, signature_url |
| `warehouses` | code, name, active |
| `categories` | name |
| `products` | sku, name, category_id, base_unit, **avg_cost** (HPP/satuan dasar), min_stock, active |
| `product_units` | product_id, unit, factor, price_retail, price_wholesale (trigger → `price_history`) |
| `customers` | name, price_type (tidak dipakai lagi, selalu grosir), phone, address, term_days |
| `customer_prices` | harga khusus per pelanggan/produk/satuan |
| `suppliers` | name, contact, phone, address, bank_info |
| `sales` / `sale_items` | header nota / item (`warehouse_id`, `cost_per_base` = HPP saat transaksi, `active`) |
| `purchases` / `purchase_items` | barang masuk / item (`warehouse_id`, `active`) |
| `returns` / `return_items` | retur (kind sale/purchase, `status`, item `warehouse_id`) |
| `payments` | pembayaran nota/barang masuk (trigger sinkron `paid_amount`) |
| `expenses` | biaya operasional |
| `stock_movements` | **sumber kebenaran stok**: product, warehouse, type, qty_base (+/-), unit_cost/unit_price, ref_type/ref_id, `void` |
| `doc_counters` | penomoran per prefix/tahun/bulan |
| `staff` | (tidak dipakai lagi sejak tanpa login) |

**View:** `v_stock` (stok per produk per gudang, non-void), `v_products` (produk + `stock_total`).
Tipe mutasi: `opening, purchase, sale, sale_return, purchase_return, adjust, transfer_in, transfer_out`.

### Fungsi Postgres (RPC)
| Fungsi | Guna |
|---|---|
| `resolve_new(p, kind)` | sale/purchase/return/delivery: cari/buat pelanggan, supplier & barang berdasar nama. Barang baru: satuan diketik, isi 1, harga jual = harga nota. Wibowo tidak memberi stok awal otomatis (`c_auto_stock = false`) |
| `save_sale_ex` / `save_purchase_ex` / `save_return_ex` | `resolve_new` + fungsi asli (dipakai UI) |
| `save_delivery_note(p jsonb)` | Surat Jalan tanpa nota, nomor otomatis `SJ/…`, tidak mengurangi stok |
| `save_sale(p jsonb)` | buat/ubah nota. `p.id` kosong = baru. Item: `{product_id,name,qty,unit,factor,price,warehouse_id}`. Juga `discount, shipping, tax_percent, paid_now, payment_method, due_date, notes, customer_id, customer_name, date` |
| `save_purchase(p jsonb)` | buat/koreksi barang masuk, lalu `recompute_avg_cost` |
| `cancel_document(kind, id)` | batal nota (`sale`) / barang masuk (`purchase`) |
| `save_return(p jsonb)` / `void_return(id)` | retur / batalkan retur |
| `save_adjustment(p jsonb)` | `type`: `opening` (stok awal + harga), `adjust` (opname, qty = selisih), `transfer` (`warehouse_id` → `to_warehouse_id`) |
| `recompute_avg_cost(product)` | putar ulang mutasi untuk HPP rata-rata tertimbang; **Wibowo:** item nota aktif dengan modal 0 ikut memakai HPP baru + `sales.cogs` dihitung ulang |
| `customer_stats()` / `supplier_stats()` | omzet, piutang, jumlah nota per pelanggan / total, hutang, tanggal terakhir per supplier (nota aktif saja); dipakai halaman Pelanggan & Supplier |
| `report_sales(from, to, group)` | group: day, month, product, category, customer, warehouse |
| `dashboard_stats()` | angka dashboard |
| `next_doc_number(prefix, date)` | nomor dokumen |
| `default_warehouse()` | gudang kode terkecil |

Ambil definisi terbaru: `select pg_get_functiondef('public.save_sale(jsonb)'::regprocedure);`

---

## 6. Cara kerja Claude di proyek ini (alur standar)

1. Baca `catatan.md` + `CLAUDE.md`. Jika permintaan ambigu → tanya dulu (pakai pilihan berganda, beri rekomendasi).
2. Cek data nyata bila soal bug: `execute_sql` (baca saja) ke project `taujhusvykjttgdippxj`.
3. Perubahan database: `apply_migration` **kecil-kecil** (satu atau beberapa fungsi per panggilan), lalu catat di `supabase/migrations/000N_*.sql`.
4. Uji di database tanpa menyimpan data:
   ```sql
   begin;
   set local role anon;
   set constraints all immediate;   -- agar trigger stok langsung dicek
   ... panggil save_sale / save_purchase dll ...
   select ... hasil ...;
   -- (tanpa commit; transaksi otomatis dibatalkan)
   ```
   Lalu pastikan data uji tidak tersimpan.
5. Frontend: `npx tsc --noEmit && npm run build` harus lulus.
6. Commit → push ke branch kerja → buat PR ke `main` → merge (pemilik sudah mengizinkan deploy langsung) → cek status deploy Vercel sampai `READY` dan alias `notatigaputra.vercel.app` terpasang.
7. Laporkan ke pemilik dalam Bahasa Indonesia: apa yang berubah, cara mencoba, dan apa yang belum bisa diverifikasi.
8. Perbarui `catatan.md` (bagian 9 & 11) dan `CLAUDE.md` bila ada keputusan baru.

---

## 7. Hal teknis yang perlu diingat (gotcha)

- **Supabase MCP menahan SQL berisi `delete`** (menunggu konfirmasi lalu timeout 60 detik). Karena itu desainnya memakai flag `void`/`active`, bukan delete. Hapus baris lewat REST dari aplikasi (mis. pembayaran, satuan) tetap berjalan.
- **Migrasi besar timeout** → pecah menjadi beberapa `apply_migration`.
- **Sandbox Claude tidak bisa membuka** `*.vercel.app` dan `*.supabase.co` (proxy 403), kecuali network environment diatur (bagian 4). Verifikasi lewat MCP Supabase & status deploy Vercel; tampilan dicek oleh pemilik.
- **`web_fetch_vercel_url` Vercel** mengembalikan 403 untuk akun ini; jangan diandalkan.
- **Vercel API** untuk project ini dipanggil **tanpa** `teamId` (dengan teamId → 403).
- Next.js 16: halaman yang memakai `useSearchParams` dibungkus `<Suspense>`; file `page.tsx` hanya boleh export default (komponen bersama taruh di `components/`).
- Batas 1000 baris PostgREST → gunakan `fetchAll`.
- **Pengaman stok Wibowo hanya di nota** (`save_sale_ex`), bukan trigger seperti Tiga Putra: koreksi/batal Barang Masuk dan retur pembelian masih bisa membuat stok minus. Jangan pasang trigger `stock_nonnegative` tanpa diminta.
- Pemilik bisa sedang memakai website saat Claude bekerja → **cek ulang data terbaru sebelum memperbaiki data**.
- Perbaikan data dilakukan lewat fungsi resmi (`save_purchase`, `save_sale`, `save_adjustment`) agar HPP & stok konsisten — bukan UPDATE langsung ke mutasi.

- Cetak: `@page { margin: 0 }` + padding 12mm di `.print-area` agar browser tidak mencetak header/footer (URL, tanggal, nomor halaman). Jangan kembalikan margin @page. PDF memotong halaman di `tbody tr`, `.pdf-keep`, `.sj-sign`; tabel barang wajib class `items-table`.

---

## 8. Riwayat
- 5 Okt 2026 — Website dibuat dari Nota Tiga Putra (setelah fitur Surat Jalan, PR #7 di repo Tiga Putra). Perbedaan: stok boleh minus, laba menyusul, data Wibowo.

---

- 5 Okt 2026 — Tampilan ramah iPad (sama dengan PR #8 Tiga Putra): menu ☰ di bawah 1024px, isian barang berbentuk kartu, bar Simpan bawah, kolom isian 16px/44px untuk layar sentuh.
- 5 Okt 2026 — WhatsApp Nota & Surat Jalan kirim file PDF (menu Bagikan), Unduh PDF langsung, hapus header/footer cetak & baris "Nota: …" di Surat Jalan (sama dengan PR #9 Tiga Putra).
- 5 Okt 2026 — Cap & paraf digambar langsung ke kanvas PDF (hilang di Safari iPad).
- 7 Okt 2026 — Opsi grosir/eceran dihapus (1 harga jual); pelanggan/supplier/barang baru bisa diketik langsung; setelah pilih barang kursor ke Jumlah → Enter Harga → Enter cari barang; Surat Jalan tanpa nota. (Sama dengan PR #12 Tiga Putra.)
- 17 Okt 2026 — Detail nota: tombol **‹ Sebelumnya / Berikutnya ›** + "Nota X dari Y" mengikuti daftar nota yang sedang dibuka (filter disimpan di sessionStorage; `lib/notaNav.ts`, `components/NotaNav.tsx`). Berikutnya = baris di bawahnya di daftar; berputar di ujung. Sama dengan Tiga Putra.
- 5 Nov 2026 — Optimalisasi kecepatan (sama dengan Tiga Putra): halaman Pelanggan & Supplier memakai `customer_stats()` / `supplier_stats()` di database (migrasi `0010_statistik_dan_indeks`, juga menambah indeks relasi; angka sudah dibuktikan sama dengan hitungan lama untuk 106 pelanggan) dan riwayat supplier dimuat saat dibuka; daftar barang/pelanggan/supplier untuk formulir disimpan sementara 30 detik (`cached()` di `lib/supabase.ts`, `loadProducts(false, true)`) dan otomatis dikosongkan setiap ada penulisan, sedangkan halaman Stok/Barang tetap segar; `loadStockAll` tidak mengunduh baris stok 0 (1.636 baris/190 kB menjadi 93 baris/11 kB); grafik dimuat belakangan (JS Dashboard sebelum siap 1.063 KB menjadi 718 KB); kotak angka menerima desimal dengan koma/titik (0,5) di HP/iPad. Catatan: database Wibowo di paket gratis Supabase bisa "tertidur" bila lama tidak dipakai (diaktifkan kembali 5 Nov 2026).
- 12 Nov 2026 — Tombol **+ Tambah Barang** di bawah daftar barang (`ItemsEditor`, dipakai Nota, Barang Masuk, Retur, Surat Jalan tanpa nota; sama dengan Tiga Putra): muncul setelah ada minimal 1 barang; ditekan memunculkan kotak pencarian yang sama persis dengan yang di atas (barang baru boleh diketik), daftar pilihannya membuka ke atas supaya tidak tertutup keyboard iPad, dan setelah Harga + Enter kursor kembali ke kotak yang terakhir dipakai (atas/bawah) sehingga layar tidak melompat ke atas. Kotak pencarian punya `scroll-mb-28` agar tidak tertutup bar Simpan HP/iPad.
- 21 Nov 2026 — WhatsApp Nota: teks yang menyertai PDF kini dua baris — "Nota INV/… (Nama Pelanggan)" lalu "Wibowo Supplier · Total Rp …" (`waSummary` di `app/(app)/nota/[id]/page.tsx`; tanpa kurung bila nota tanpa nama pelanggan). **Android**: WhatsApp Android membuang teks yang dikirim bersama file (diamati pemilik; iPad tidak), jadi di Android (`navigator.userAgent` berisi "Android") `ShareDoc` memakai alur dua langkah: "1. Bagikan PDF" (tanpa teks) lalu "2. Kirim rangkuman" yang membuka chat nomor pelanggan lewat wa.me dengan dua baris itu (+ tombol "Salin rangkuman"); jendela tetap terbuka setelah dibagikan. Sejak 21 Nov 2026 rangkuman juga **otomatis tersalin ke papan klip di ketukan yang sama dengan "Bagikan PDF"** (Android saja; pemilik tinggal Tempel di kolom pesan WhatsApp). iPad/laptop tidak menyentuh papan klip. iPad/iPhone/laptop tetap satu langkah. Hanya aktif bila prop `summary` diisi (hanya Nota); Surat Jalan tidak berubah. Belum diuji di WhatsApp Android/iPad asli (hanya peniruan browser). Sama dengan Tiga Putra.
- 26 Des 2026 — **Standarisasi data tahap 1** (disetujui pemilik; migrasi `0011_gabung_barang_pelanggan_sekali_jalan`): 51 barang dobel digabung ke barang utamanya (916 → 865 aktif), 11 pelanggan dobel digabung (180 → 169 aktif), ejaan 79 nama barang & 6 nama pelanggan dirapikan. Yang pindah hanya `product_id` / `customer_id`; nama, harga, total, dan modal di nota lama tidak berubah. Barang/pelanggan dobel = `active=false` dengan catatan "Digabung ke …". Harga barang utama dipertahankan, kecuali Tepung Maizena Rosebrand per bal (10.000 → 95.000, dari kembarannya); Saos Tomat Delmonte 1kg memakai harga kg 20.000 (bukan 120.000). Cadangan lengkap + peta penggabungan di schema `bak_gabung` (tertutup dari API; cara mengembalikan ada di bawah file migrasi). Halaman Pelanggan kini menyembunyikan yang nonaktif (centang **Tampilkan nonaktif**).
- 26 Des 2026 — **Standarisasi data tahap 2** (disetujui pemilik; migrasi `0012_standarisasi_nama_satuan_stok`): (1) nama baku **Jenis + Merek + Varian + Ukuran** (merek seperti Desaku, Daun, Kupu ditulis setelah jenis; satuan tidak ditulis di nama); (2) 95 barang dobel digabung + 6 catatan salah ketik dinonaktifkan (865 → 764 aktif); Gula Merah = Gula Jawa, sedangkan Beras Sak Biru ≠ Rawon, Ketumbar 100gr ≠ Desaku, Garam Daun ≠ Garam; (3) isi satuan diisi (telur krat/peti 10 kg, Rosebrand 2 liter 6/dus, minyak 1 liter 12/dus, susu 125/115ml 40/dus, dst.; dikonfirmasi pemilik: krat 10 kg & Rosebrand 2 liter isi 6; lainnya disimpulkan dari perbandingan harga); 35 baris nota yang satuannya salah tulis dibetulkan **isinya saja**, tulisan nota tetap; (4) HPP dihitung ulang: modal nota 1,396 M → 1,989 M (sebelumnya 1 dus dihitung semodal 1 pcs); (5) stok = hitungan 20 Des dikurangi penjualan sesudahnya, barang yang belum dihitung = 0 (dicatat sebagai mutasi `adjust`); (6) supplier yang berupa jenis barang → "Stok Awal", Rita Desaku/Rita Kupu → "Rita"; (7) semua nota terhubung ke pelanggan. Nama, satuan, harga, total, pembayaran di nota lama tidak berubah. Cadangan + daftar kerja di schema `bak_satuan` (tertutup dari API). Halaman Supplier kini menyembunyikan yang nonaktif.
- 27 Des 2026 — **Menu baru, syarat nota, isi Barang Masuk** (migrasi `0014_aturan_nota_barang_masuk`). Menu kiri (selalu terbuka): **Nota** (Nota Penjualan, Surat Jalan) · **Gudang** (Ketersediaan Stok, Barang Masuk, Retur) · **Keuangan** (Tagihan Pelanggan, Hutang ke Supplier, Laporan & Biaya) · **Data** (Pelanggan, Supplier, Barang & Harga, Pengaturan). Biaya Operasional menjadi tab di Laporan (`LaporanTabs`; alamat `/biaya` tetap). "Piutang" di layar diganti "Tagihan". Daftar Barang Masuk: tombol **Lihat** membuka barang, jumlah, harga beli tanpa pindah halaman. Status dokumen belum lunas yang punya tanggal = "Tempo dd/mm". Aturan wajib isi: lihat CLAUDE.md "Syarat nota baru".
- 27 Des 2026 — **Stok dikunci di nota, nota lama terkunci** (migrasi `0015_kunci_stok_dan_nota_lama`): stok kurang = nota ditolak; nota lama hanya bisa dibatalkan (bayar/retur/Surat Jalan tetap bisa). Saat dipasang baru 95 dari 764 barang punya stok: pemilik perlu mengisi stok awal/opname.
- 27 Des 2026 — Tombol catat pembayaran pelanggan (Tagihan Pelanggan & halaman nota) bernama **"Tandai Lunas"** (pilihan pemilik); jumlah terisi penuh, cicilan tinggal ubah jumlah. Hutang ke Supplier tetap "Bayar".
- 27 Des 2026 — **Nota/BM batal = uangnya ikut batal** (pilihan pemilik): halaman dokumen menampilkan Dibayar 0, Sisa 0, pembayaran dicoret "Batal". Baris `payments` tidak diubah; semua hitungan sudah memakai `status = 'aktif'`, jadi query uang baru wajib ikut memfilter status dokumen. Tombol "Hapus" pembayaran sengaja tetap ada (pemilik menolak diganti).

---

## 9. Masalah terbuka
- 49 barang masih berharga 0 — perlu diisi di menu Barang & Harga.
- Sebagian besar hitungan stok 20 Des belum berisi harga beli (HPP 0); 57% omzet berasal dari baris tanpa harga beli, sehingga laba barang itu masih terlihat terlalu besar.
- Isi satuan yang belum pasti (dibiarkan 1): Agar-Agar Plain box, Telur Puyuh kg↔butir, Tempe papan, Lada Putih Bubuk Ladaku Sachet (renceng/pax/dus), Bun Burger pax, Pala Butir, Ampas Kelapa, Daun Pandan. Disimpulkan dari harga, mohon dicek: Tepung Panir Crumble & Bubble Crumb sak 10 kg.
- Perlu dicek fisik: Minyak Kita (300 liter), Beras SPHP (100 sak), Gula Jawa (374 kg) — catatan jual & hitungannya tidak cocok.
- HPP Susu Ultra 125ml dikosongkan (asalnya dari Barang Masuk yang sudah batal dan keliru).
- 502 nota tercatat belum lunas (Rp1,83 miliar): belum dibayar atau belum dicatat? Nota kembar **tidak** dibatalkan (keputusan pemilik).

---

## Pembaruan 1 Nov 2026 — Dashboard performa, Export Excel akuntan, standarisasi satuan
- **Dashboard** (`app/(app)/page.tsx`): filter tanggal (pintasan Hari ini / 7 hari / Bulan ini / Bulan lalu) + satu pelanggan; kartu jumlah nota, omzet, barang terjual, laba kotor; **Top produk per satuan** (urut jumlah atau omzet) dan Top pelanggan; kotak peringatan kualitas data (barang tanpa harga beli, harga Rp 0, nota tanpa pelanggan). Laba tetap tampil tetapi diberi tanda "belum lengkap" bila ≥ 20% baris tanpa harga beli. Data dari fungsi database `dashboard_report(p_from, p_to, p_customer)` (migrasi `0009`). Ringkasan operasional (piutang, hutang, stok menipis, nota terbaru) tetap ada di bawah.
- **Export Excel** (tombol di halaman Nota → `components/ExportNotaDialog.tsx`, `lib/exportNota.ts`): wajib pilih rentang tanggal + **satu** pelanggan; nota batal tidak ikut. Isi file: sheet **Rekap** (satu baris per nota), sheet **Semua Item** (gabungan, kolom No. Nota), dan **satu sheet per nomor nota**. Kolom per barang: nama, jumlah, satuan, harga, harga total, **harga supplier** (= harga beli/HPP per satuan jual), **selisih per satuan**, **total selisih**. Barang tanpa harga beli ditulis "belum ada harga beli" dan tidak dihitung dalam total selisih.
- **Satuan standar**: bentuk standar = huruf kecil tanpa spasi; ejaan umum digabung lewat tabel `unit_alias` (ball→bal, botol/btol→btl, btir/btit→butir, jrigen/jligen→jirigen, ikat→iket, lmbr→lembar, rcg→renceng, L→liter, boks→box). Fungsi `norm_unit()` + pemicu `norm_unit_trg` di semua tabel bersatuan (jalan saat insert / saat kolom satuan diubah); di layar, `lib/units.ts` memperbaiki satuan begitu kolomnya ditinggalkan. Migrasi `0008` (fungsi, pemicu) dan `0008b` (perapian data lama, sekali jalan; cadangan nilai asli di schema `bak_units`).
- Tiga Putra: satuan kembar `Dus`/`KG` sudah diselesaikan (26 Des 2026).
- Wibowo: data nota dari situs lama (notawibowo) sudah dipindah (700 nota, 6 Agu–3 Nov 2026), stok mulai nol, semua nota tercatat lunas. Laba Wibowo belum bermakna sampai harga beli diisi lewat Barang Masuk.

## Pembaruan 27 Des 2026: Kios Wibowo (website ketiga) & alamat/cap Wibowo Supplier (pilihan pemilik)

- **Kios Wibowo:** https://notakioswibowo.vercel.app, Vercel project `notakioswibowo`, repo & kode ini juga, env `NEXT_PUBLIC_USAHA=kios`. Perbedaan hanya di `lib/usaha.ts` (nama, cap, schema).
- **Data Kios** di schema `kios` pada Supabase yang sama (paket free maks 2 project aktif). Terpisah penuh: tidak ada relasi atau fungsi yang menyentuh `public`. Migrasi `0016` (buat + isi awal) dan `0017` (buka API).
- **Isi awal Kios:** 753 barang + satuan + harga jual, 170 pelanggan, 12 supplier (yang aktif), 2 gudang, rekening sama. HPP 0, stok 0, tanpa nota/BM/pembayaran/retur/Surat Jalan/riwayat harga; nomor dokumen mulai 0001.
- **Kop Kios:** Pasar Wage, Pintu Timur Blok C; HP 0877-3720-7969 · 0878-3720-7969 · 0878-3720-7970; cap lama `public/ttd-kios.png`.
- **Wibowo Supplier:** alamat nota hanya Pertabatan; cap baru `public/ttd.png` (tulisan digambar ulang, paraf dari cap asli). Nota lama yang dicetak ulang ikut alamat & cap baru; angka tidak berubah.
- **Migrasi berikutnya wajib dijalankan untuk `public` dan `kios`.** Unggahan TTD dua website memakai bucket `branding` yang sama (nama file unik).

## Pembaruan 27 Des 2026: aturan dus & pcs, HPP di nota (pilihan pemilik)
- **Satu barang = satu stok dalam satuan dasar (pcs).** Dus hanya kelipatan (isi). Tampilan stok dipecah lewat `stokText` di `lib/units.ts`: "99 dus + 25 pcs". Stok opname, stok awal, dan transfer diisi dus + pcs (`QtyDus` di halaman Stok). Export Excel tetap angka satuan dasar.
- **Satuan awal** saat memilih barang (`ItemsEditor`): barang yang punya dus langsung **dus**; pcs tinggal dipilih. Sak/bal/krat tidak ikut, tetap satuan dasar.
- **HPP** tampil di bawah kolom Harga jual di form nota, mengikuti satuan (`avg_cost` x isi). Hanya patokan di layar, tidak tercetak.
- **Harga pcs seharusnya lebih mahal** dari harga dus dibagi isi: peringatan (`peringatanEceran`) di Barang & Harga; tidak menolak simpan dan tidak mengubah harga.
- 56 barang punya dua satuan dengan isi sama (mis. box = pcs); 41 barang hanya punya dus. Daftar isian sudah diberikan ke pemilik, menunggu angka isi. HPP & stok barang itu belum bisa dipercaya untuk satuan besarnya.

## Pembaruan 30 Des 2026: pilih beberapa lalu hapus (permintaan pemilik)
- **Daftar Nota** (`app/(app)/nota/page.tsx`): centang beberapa nota (atau semua di halaman itu, maks 50) lalu **Hapus**. Artinya sama dengan **Batalkan**: memanggil `cancel_document` per nota, stok kembali, pembayaran ikut batal, catatan tetap ada. Nota batal dan nota yang sudah ada retur (`return_amount` > 0) tidak bisa dicentang, karena stok returnya sudah kembali. Surat Jalan tidak ikut batal; konfirmasi memberi tahu. Data dibaca ulang sebelum konfirmasi.
- **Barang di form** (`ItemsEditor`: Nota, Barang Masuk, Retur, Surat Jalan tanpa nota): centang beberapa barang lalu **Hapus**; baru berlaku saat dokumen disimpan. Nota lama tetap terkunci.
- Bilah bersama: `components/SelectBar.tsx`. Tanpa migrasi.

## Pembaruan 30 Des 2026: stok retur tidak terhitung dua kali (permintaan pemilik)
- Migrasi `0018_retur_tidak_dobel` (dijalankan untuk `public` dan `kios`); hanya fungsi, data tidak disentuh. Berlaku untuk nota (retur penjualan) dan Barang Masuk (retur pembelian).
- `cancel_document` **menolak** dokumen yang masih punya retur aktif: batalkan returnya dulu di menu Retur. Tombol Batalkan memberi tahu sebelum konfirmasi.
- `save_return` menolak dokumen yang sudah batal.
- `cek_retur` (dipanggil `save_return`, `save_sale_ex`, `save_purchase_ex`): total retur per barang tidak boleh melebihi isi dokumen, baik karena retur berulang maupun karena dokumen diubah setelah diretur.

## Pembaruan 30 Des 2026: pilih beberapa barang lalu hapus di Barang & Harga (permintaan pemilik)
- `app/(app)/barang/page.tsx` memakai `SelectBar`. **Hapus** = `active=false` (sama dengan melepas centang "Barang aktif"): nota lama tetap, stok tidak diubah, bisa diaktifkan lagi lewat Tampilkan nonaktif → Ubah.
- Hanya barang yang sedang tampil yang ikut terhapus. Konfirmasi menyebut nama barang dan memberi tahu kalau ada yang masih punya stok. Tanpa migrasi.

## Pembaruan 30 Des 2026: tampilan rapi di HP, iPad, laptop (pilihan pemilik)
- **HP (< 768px):** daftar tidak digeser ke samping. Kolom rincian disembunyikan (`max-md:hidden`) dan isinya pindah ke bawah nama/nomor (`md:hidden`), pola yang sama dengan Tagihan Pelanggan. Status + sisa di bawah total: `SisaHP` di `components/status.tsx`. Kolom baru di tabel daftar harus mengikuti pola ini.
- **iPad (< 1280px):** jarak kolom lebih rapat dan judul kolom boleh dua baris (`app/globals.css`). Riwayat pelanggan & barang baru berdampingan di layar ≥ 1536px.
- **Semua layar:** judul kolom angka rata kanan; angka di kartu `Stat` mengecil mengikuti lebar kartu supaya tetap satu baris.
- `.data-table` di `globals.css` tidak berada di layer Tailwind, jadi mengalahkan utility biasa: untuk padding/white-space/text-align pakai `!`.
- Nota & Surat Jalan cetak tidak diubah. Tanpa migrasi.
