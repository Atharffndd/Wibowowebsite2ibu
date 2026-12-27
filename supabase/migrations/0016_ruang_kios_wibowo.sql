-- Ruang data "kios" untuk website Kios Wibowo (27 Des 2026, pilihan pemilik).
-- Salinan susunan schema public (tabel, relasi, fungsi, view, pemicu, akses), isi terpisah penuh.
-- Disalin: barang, satuan + harga jual, pelanggan, supplier yang aktif, gudang, pengaturan. HPP = 0.
-- Tidak disalin: stok, nota, barang masuk, pembayaran, retur, surat jalan, biaya, riwayat harga, nomor dokumen.
do $kios$
declare r record;
begin
  set local search_path = '';
  set local check_function_bodies = off;
  create schema kios;
  grant usage on schema kios to anon, authenticated, service_role;

  -- tabel (kolom, default, kunci, indeks, check)
  for r in select c.relname from pg_catalog.pg_class c
           where c.relnamespace = 'public'::pg_catalog.regnamespace and c.relkind = 'r' order by c.oid loop
    execute pg_catalog.format('create table kios.%I (like public.%I including all)', r.relname, r.relname);
    execute pg_catalog.format('alter table kios.%I enable row level security', r.relname);
  end loop;

  -- nomor urut milik sendiri
  for r in select sequencename s, pg_catalog.replace(sequencename, '_id_seq', '') t
           from pg_catalog.pg_sequences where schemaname = 'public' loop
    execute pg_catalog.format('create sequence kios.%I owned by kios.%I.id', r.s, r.t);
    execute pg_catalog.format('alter table kios.%I alter column id set default nextval(%L)', r.t, 'kios.' || r.s);
  end loop;

  -- fungsi & view
  for r in select pg_catalog.pg_get_functiondef(p.oid) d from pg_catalog.pg_proc p
           where p.pronamespace = 'public'::pg_catalog.regnamespace and p.proname <> 'rls_auto_enable' loop
    execute pg_catalog.replace(pg_catalog.replace(r.d, 'public.', 'kios.'), '''public''', '''kios''');
  end loop;
  for r in select c.relname, pg_catalog.pg_get_viewdef(c.oid) d from pg_catalog.pg_class c
           where c.relnamespace = 'public'::pg_catalog.regnamespace and c.relkind = 'v' order by c.oid loop
    execute pg_catalog.format('create view kios.%I with (security_invoker = true) as %s', r.relname, pg_catalog.replace(r.d, 'public.', 'kios.'));
  end loop;

  -- data awal (hanya yang aktif)
  insert into kios.unit_alias select * from public.unit_alias;
  insert into kios.warehouses select * from public.warehouses;
  insert into kios.customers select * from public.customers where active;
  insert into kios.suppliers select * from public.suppliers where active;
  insert into kios.products (id, sku, name, base_unit, avg_cost, min_stock, notes, active)
    select id, sku, name, base_unit, 0, min_stock, notes, true from public.products where active;
  insert into kios.product_units
    select u.* from public.product_units u join public.products p on p.id = u.product_id where p.active;
  insert into kios.settings select * from public.settings;
  update kios.settings set company_name = 'Kios Wibowo', address = 'Pasar Wage, Pintu Timur Blok C',
    phone = '0877-3720-7969 · 0878-3720-7969 · 0878-3720-7970', signature_url = null, updated_at = pg_catalog.now()
    where id = 1;

  -- relasi, pemicu, aturan akses (sama dengan public)
  for r in select pg_catalog.format('alter table kios.%I add constraint %I %s', t.relname, c.conname,
             pg_catalog.replace(pg_catalog.pg_get_constraintdef(c.oid), 'public.', 'kios.')) q
           from pg_catalog.pg_constraint c join pg_catalog.pg_class t on t.oid = c.conrelid
           where c.connamespace = 'public'::pg_catalog.regnamespace and c.contype = 'f' loop
    execute r.q;
  end loop;
  for r in select pg_catalog.replace(pg_catalog.pg_get_triggerdef(t.oid), 'public.', 'kios.') q
           from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
           where not t.tgisinternal and c.relnamespace = 'public'::pg_catalog.regnamespace loop
    execute r.q;
  end loop;
  for r in select tablename from pg_catalog.pg_policies where schemaname = 'public' and policyname = 'open_all' loop
    execute pg_catalog.format('create policy open_all on kios.%I for all to anon, authenticated using (true) with check (true)', r.tablename);
  end loop;

  grant all on all tables in schema kios to anon, authenticated, service_role;
  grant all on all sequences in schema kios to anon, authenticated, service_role;
  grant execute on all functions in schema kios to anon, authenticated, service_role;
  for r in select p.oid::pg_catalog.regprocedure::text f from pg_catalog.pg_proc p
           where p.pronamespace = 'kios'::pg_catalog.regnamespace
             and p.proname in ('next_doc_number', 'recompute_avg_cost', 'trg_payments_sync', 'trg_price_history') loop
    execute 'revoke execute on function ' || r.f || ' from public, anon, authenticated';
  end loop;
end $kios$;
