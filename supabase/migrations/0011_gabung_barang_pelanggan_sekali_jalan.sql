-- 0011: gabung barang dobel & pelanggan dobel yang sudah pasti sama, rapikan ejaan (sekali jalan, 26 Des 2026).
-- Disetujui pemilik. Nama/harga/total di nota lama TIDAK berubah; barang & pelanggan dobel dinonaktifkan, tidak dihapus.
-- Cadangan lengkap ada di schema bak_gabung (tidak terbuka lewat API). Cara mengembalikan ada di bagian bawah file.

create schema bak_gabung;
revoke all on schema bak_gabung from public, anon, authenticated;

lock table products, product_units, customers, sales, sale_items, purchase_items, stock_movements, delivery_note_items in share row exclusive mode;

create table bak_gabung.products as select * from products;
create table bak_gabung.product_units as select * from product_units;
create table bak_gabung.customers as select * from customers;
create table bak_gabung.sales as select * from sales;
create table bak_gabung.sale_items as select * from sale_items;
create table bak_gabung.purchase_items as select * from purchase_items;
create table bak_gabung.stock_movements as select * from stock_movements;
create table bak_gabung.delivery_note_items as select * from delivery_note_items;

create table bak_gabung.t_barang (dari text, ke text);
insert into bak_gabung.t_barang values
  ('asem jawa', 'Asam Jawa'),
  ('bombay', 'Bawang Bombay'),
  ('bawang meras kupas', 'Bawang Merah Kupas'),
  ('Bawang Putih Kupasn', 'Bawang Putih Kupas'),
  ('Ketan Hitam', 'Beras Ketan Hitam'),
  ('Bumbu Kacang Pecel', 'bumbu pecel'),
  ('salam', 'Daun Salam'),
  ('gula pasir rb', 'Gula Pasir Rosebrand'),
  ('Jahe', 'jae'),
  ('Kacang Ijo', 'Kacang Hijau'),
  ('Kecap Asin ABC 620ml', 'Kecap Asin ABC (620ml)'),
  ('Kluwek', 'Keluwek'),
  ('Laos', 'Lengkuas'),
  ('Laos Giling', 'Lengkuas Giling'),
  ('Mayonaise Mestro', 'Mayonaise Maestro'),
  ('Minyak Tropical', 'Minyak Tropikal'),
  ('minyak wijen lee kumkee 115ml', 'Minyak wijen lee kum kee 115ml'),
  ('Minyak wijen lee kim kee', 'Minyak wijen lee kum kee 115ml'),
  ('Pisang Cavendis', 'Pisang Cavendish'),
  ('Cavendish', 'Pisang Cavendish'),
  ('royco ayam', 'Royco ayam (1kg)'),
  ('Royco Sapi', 'Royco Sapi 1kg'),
  ('Saos Lada Hitam Saori', 'Saori Lada Hitam'),
  ('Saos Cabai Delomte (jrigen)', 'Saos Cabai Delmonte (jirigen)'),
  ('Saos Cabai Delmonte', 'Saos Cabai Delmonte (kg)'),
  ('Saos Tomat Delonte (kg)', 'Saos Tomat Delonte (1kg)'),
  ('Saos Delmonte Tomat (kg)', 'Saos Tomat Delonte (1kg)'),
  ('Saos Tomat Delmonte', 'Saos Tomat Delonte (1kg)'),
  ('Saos Delmonte Tomat (sac dus)', 'Saos Delmonte Tomat (sac)'),
  ('Saus Keju Gourmet 500gram', 'Saos Keju Gourmet'),
  ('Sledri', 'Seledri'),
  ('Sereh', 'sere'),
  ('Susu Ultra Jaya (200ml dus)', 'Susu Ultra (200ml)'),
  ('Susu Ultra Mimi (pcs)', 'Susu Ultra Mimi'),
  ('Taoge', 'Kecambah Toge'),
  ('Touge', 'Kecambah Toge'),
  ('Telur Ayam (krat)', 'Telur Ayam'),
  ('Telur Krat', 'Telur Ayam'),
  ('Telur Ayam (tgl 11/09)', 'Telur Ayam'),
  ('Telur Ayam (tgl 14/09)', 'Telur Ayam'),
  ('Tepung Maizena Rosebrand (ball', 'Tepung Maizena Rosebrand'),
  ('tepung sajiku 900gram', 'Tepung Bumbu Sajiku (900gr)'),
  ('Tepung Serbaguna Sajiku', 'Tepung Bumbu Sajiku (900gr)'),
  ('tepung tapioka rb', 'Tepung Tapioka Rosebrand'),
  ('Tepung Trigu', 'Tepung Terigu'),
  ('Tepung Payung', 'Tepung Terigu  Payung'),
  ('Totole', 'Totole (1000)'),
  ('Totole 1kg', 'Totole (1000)'),
  ('totole 400gram', 'Totole (400)'),
  ('Totole dus 400', 'Totole (400)'),
  ('Totole dus (200gr)', 'Totole (200)');

create table bak_gabung.t_nama (dari text, jadi text);
insert into bak_gabung.t_nama values
  ('bumbu pecel', 'Bumbu Pecel'),
  ('Daun Salam', 'Daun Salam (ikat)'),
  ('jae', 'Jahe'),
  ('Kecap Asin ABC (620ml)', 'Kecap Asin ABC 620ml'),
  ('Kikoman Yakiniku', 'Kikkoman Yakiniku'),
  ('Minyak Tropikal', 'Minyak Tropical'),
  ('Minyak wijen lee kum kee 115ml', 'Minyak Wijen Lee Kum Kee 115ml'),
  ('Royco ayam (1kg)', 'Royco Ayam 1kg'),
  ('Saos Cabai Delmonte (kg)', 'Saos Cabai Delmonte 1kg'),
  ('Saos Tomat Delonte (1kg)', 'Saos Tomat Delmonte 1kg'),
  ('Saos Delmonte Tomat (sac)', 'Saos Tomat Delmonte Sachet'),
  ('Saos Keju Gourmet', 'Saos Keju Gourmet 500gr'),
  ('sere', 'Sereh (ikat)'),
  ('Susu Ultra (200ml)', 'Susu Ultra 200ml'),
  ('Susu Ultra Mimi', 'Susu Ultra Mimi 125ml'),
  ('Kecambah Toge', 'Taoge'),
  ('Tepung Bumbu Sajiku (900gr)', 'Tepung Sajiku 900gr'),
  ('Tepung Terigu  Payung', 'Tepung Terigu Payung'),
  ('Totole (1000)', 'Totole 1kg'),
  ('Totole (400)', 'Totole 400gr'),
  ('Totole (200)', 'Totole 200gr'),
  ('Agar-Agar Swalow', 'Agar-Agar Swallow'),
  ('Kentang Cringkle', 'Kentang Crinkle'),
  ('Kentang Soestring', 'Kentang Shoestring'),
  ('Keju Chedar', 'Keju Cheddar'),
  ('Kikoman okonomiyaki', 'Kikkoman Okonomiyaki'),
  ('Knor Ayam', 'Knorr Ayam'),
  ('Knor Sapi', 'Knorr Sapi'),
  ('Lea And Parrins Sauce', 'Lea & Perrins Sauce'),
  ('Maggy Seasoning', 'Maggi Seasoning'),
  ('Mamasuka Hot Lava (Jligen)', 'Mamasuka Hot Lava (jirigen)'),
  ('Saos Bulgogi (Jligen)', 'Saos Bulgogi (jirigen)'),
  ('Mayonaise Maes Thousen', 'Mayonaise Maestro Thousand Island'),
  ('Outmeal Instan 800gram', 'Oatmeal Instan 800gr'),
  ('Perwarna Merah Kupu', 'Pewarna Merah Kupu'),
  ('Saos Black Papper Delmonte', 'Saos Black Pepper Delmonte'),
  ('Saos Mc Lewis Black Paper', 'Saos McLewis Black Pepper'),
  ('Vanilli Red Felfet', 'Vanili Red Velvet'),
  ('Udang Furay', 'Udang Furai'),
  ('Krupuk Padi Kapas', 'Kerupuk Padi Kapas'),
  ('Minyak WIjen Kcil', 'Minyak Wijen Kecil'),
  ('Sp Kue kcil', 'SP Kue Kecil'),
  ('Pasta Dark Coklat kcil', 'Pasta Dark Coklat Kecil'),
  ('minyak  sunco', 'Minyak Goreng Sunco'),
  ('Whip Cream Kiss  300gram', 'Whip Cream Kiss 300gr'),
  ('sambal delmonte jirigen', 'Sambal delmonte jirigen'),
  ('Bumbu kacang  Sate Tdk Pdas', 'Bumbu kacang Sate Tdk Pdas'),
  ('Bumbu Kacang  Gado-Gado', 'Bumbu Kacang Gado-Gado'),
  ('vanili bubuk', 'Vanili bubuk'),
  ('gula palm', 'Gula palm'),
  ('garam daun', 'Garam daun'),
  ('ayam sayap', 'Ayam sayap'),
  ('MInyak Goreng Kita L', 'Minyak Goreng Kita L'),
  ('oregano kupu 42 gram', 'Oregano kupu 42 gram'),
  ('PLastik Segitiga kecil', 'Plastik Segitiga kecil'),
  ('bakso ayam', 'Bakso ayam'),
  ('aluminium foil OX 100', 'Aluminium foil OX 100'),
  ('indomilk', 'Indomilk'),
  ('stik es krim', 'Stik es krim'),
  ('wijen butir', 'Wijen butir'),
  ('ajinomoto ayam', 'Ajinomoto ayam'),
  ('lada bubuk', 'Lada bubuk'),
  ('MInyak Goreng Sovia (2l)', 'Minyak Goreng Sovia (2l)'),
  ('tepung trigu dahlia', 'Tepung trigu dahlia'),
  ('keju parmesan', 'Keju parmesan'),
  ('minyak goreng fortune bantal 1liter', 'Minyak goreng fortune bantal 1liter'),
  ('PLastik OPP 18x25', 'Plastik OPP 18x25'),
  ('kulit dimsum D9', 'Kulit dimsum D9'),
  ('paprika', 'Paprika'),
  ('minyak wijen lee kumkee 207ml', 'Minyak wijen lee kumkee 207ml'),
  ('saos black mushroom 600ml', 'Saos black mushroom 600ml'),
  ('pewarna makanan redbell', 'Pewarna makanan redbell'),
  ('kemiri', 'Kemiri'),
  ('aluminium foil OX 250', 'Aluminium foil OX 250'),
  ('ampas parut', 'Ampas parut'),
  ('kecap bango 950ml', 'Kecap bango 950ml'),
  ('aluminium foil', 'Aluminium foil'),
  ('fiber cream', 'Fiber cream'),
  ('MInyak Goreng Sovia', 'Minyak Goreng Sovia');

create table bak_gabung.t_pelanggan (dari text, ke text);
-- (daftar nama pelanggan sengaja tidak ditulis di repo publik; isinya tersimpan di tabel bak_gabung.t_pelanggan)

create table bak_gabung.t_nama_pelanggan (dari text, jadi text);
-- (daftar nama pelanggan sengaja tidak ditulis di repo publik; isinya tersimpan di tabel bak_gabung.t_nama_pelanggan)

create table bak_gabung.map_barang as
select a.id as dari, b.id as ke, t.dari as nama_dari
from bak_gabung.t_barang t join bak_gabung.products a on a.name = t.dari and a.active join bak_gabung.products b on b.name = t.ke and b.active;

create table bak_gabung.map_pelanggan as
select a.id as dari, b.id as ke
from bak_gabung.t_pelanggan t join bak_gabung.customers a on a.name = t.dari and a.active join bak_gabung.customers b on b.name = t.ke and b.active;

do $$
begin
  if (select count(*) from bak_gabung.map_barang) <> 51 or (select count(distinct dari) from bak_gabung.map_barang) <> 51
     or (select count(*) from bak_gabung.map_pelanggan) <> 11
     or exists (select 1 from bak_gabung.map_barang x join bak_gabung.map_barang y on x.ke = y.dari) then
    raise exception 'Daftar penggabungan tidak cocok dengan data';
  end if;
end $$;

-- 1. Semua catatan pindah ke barang utama (termasuk baris lama yang nonaktif/void, supaya riwayat ikut)
update sale_items t set product_id = m.ke from bak_gabung.map_barang m where t.product_id = m.dari;
update purchase_items t set product_id = m.ke from bak_gabung.map_barang m where t.product_id = m.dari;
update stock_movements t set product_id = m.ke from bak_gabung.map_barang m where t.product_id = m.dari;
update delivery_note_items t set product_id = m.ke from bak_gabung.map_barang m where t.product_id = m.dari;

-- 2. Satuan yang belum dimiliki barang utama ikut dibawa (yang harganya terisi). Harga barang utama tidak ditimpa.
insert into product_units (product_id, unit, factor, price_retail, price_wholesale)
select distinct on (m.ke, u.unit) m.ke, u.unit, u.factor, u.price_retail, u.price_wholesale
from bak_gabung.map_barang m join bak_gabung.product_units u on u.product_id = m.dari
where u.price_wholesale > 0
order by m.ke, u.unit, u.price_wholesale desc
on conflict (product_id, unit) do nothing;

-- 2b. Satu harga utama yang jelas salah (bal Rp 10.000) memakai harga dari kembarannya (Rp 95.000)
update product_units u set price_retail = 95000, price_wholesale = 95000
from bak_gabung.products p where p.id = u.product_id and p.name = 'Tepung Maizena Rosebrand' and u.unit = 'bal' and u.price_wholesale = 10000;

-- 3. HPP barang utama yang masih 0 diisi dari kembarannya kalau satuan dasarnya sama
update products p set avg_cost = x.avg_cost
from (select distinct on (m.ke) m.ke, a.avg_cost from bak_gabung.map_barang m
      join bak_gabung.products a on a.id = m.dari join bak_gabung.products b on b.id = m.ke
      where a.avg_cost > 0 and b.avg_cost = 0 and a.base_unit = b.base_unit order by m.ke, a.avg_cost desc) x
where p.id = x.ke;

-- 4. Nama baku
update products p set name = t.jadi, updated_at = now()
from bak_gabung.t_nama t join bak_gabung.products b on b.name = t.dari where p.id = b.id;

-- 5. Barang dobel dinonaktifkan
update products p set active = false, updated_at = now(),
  notes = concat_ws(' | ', nullif(p.notes, ''), 'Digabung ke "' || k.name || '" (26 Des 2026)')
from bak_gabung.map_barang m join products k on k.id = m.ke where p.id = m.dari;

-- 6. Pelanggan: nota pindah ke pelanggan utama, nama tertulis di nota tetap
update sales s set customer_id = m.ke from bak_gabung.map_pelanggan m where s.customer_id = m.dari;
update customers c set name = t.jadi
from bak_gabung.t_nama_pelanggan t join bak_gabung.customers b on b.name = t.dari where c.id = b.id;
update customers c set active = false,
  notes = concat_ws(' | ', nullif(c.notes, ''), 'Digabung ke "' || k.name || '" (26 Des 2026)')
from bak_gabung.map_pelanggan m join customers k on k.id = m.ke where c.id = m.dari;

-- 7. Pengaman: kalau ada satu saja yang tidak cocok, semuanya dibatalkan
do $$
begin
  if exists (select 1 from sales s full join bak_gabung.sales b using (id)
             where (to_jsonb(s) - 'customer_id') is distinct from (to_jsonb(b) - 'customer_id')) then raise exception 'Isi nota berubah'; end if;
  if exists (select 1 from sale_items s full join bak_gabung.sale_items b using (id)
             where (to_jsonb(s) - 'product_id') is distinct from (to_jsonb(b) - 'product_id')) then raise exception 'Baris nota berubah'; end if;
  if exists (select 1 from purchase_items s full join bak_gabung.purchase_items b using (id)
             where (to_jsonb(s) - 'product_id') is distinct from (to_jsonb(b) - 'product_id')) then raise exception 'Barang masuk berubah'; end if;
  if exists (select 1 from stock_movements s full join bak_gabung.stock_movements b using (id)
             where (to_jsonb(s) - 'product_id') is distinct from (to_jsonb(b) - 'product_id')) then raise exception 'Mutasi stok berubah'; end if;
  if exists (select 1 from (select coalesce(m.ke, b.product_id) pid, sum(b.qty_base) q from bak_gabung.stock_movements b left join bak_gabung.map_barang m on m.dari = b.product_id where not b.void group by 1) a
             full join (select product_id pid, sum(qty_base) q from stock_movements where not void group by 1) c using (pid)
             where a.q is distinct from c.q) then raise exception 'Jumlah stok tidak cocok'; end if;
  if exists (select 1 from products p join sale_items i on i.product_id = p.id join bak_gabung.map_barang m on m.dari = p.id) then raise exception 'Masih ada nota di barang dobel'; end if;
  if exists (select 1 from products where active group by lower(btrim(name)) having count(*) > 1 and lower(btrim(name)) <> 'bawang putih') then raise exception 'Ada nama barang aktif yang kembar'; end if;
  if exists (select 1 from customers where active group by lower(btrim(name)) having count(*) > 1) then raise exception 'Ada nama pelanggan aktif yang kembar'; end if;
end $$;

-- CARA MENGEMBALIKAN (jangan dijalankan tanpa persetujuan pemilik):
--   update sale_items t set product_id = b.product_id from bak_gabung.sale_items b where b.id = t.id and t.product_id <> b.product_id;
--   (sama untuk purchase_items, stock_movements, delivery_note_items)
--   update sales t set customer_id = b.customer_id from bak_gabung.sales b where b.id = t.id;
--   update products t set name = b.name, active = b.active, notes = b.notes, avg_cost = b.avg_cost from bak_gabung.products b where b.id = t.id;
--   update customers t set name = b.name, active = b.active, notes = b.notes from bak_gabung.customers b where b.id = t.id;
