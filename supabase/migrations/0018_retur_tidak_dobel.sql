-- 0018: stok retur tidak boleh terhitung dua kali (permintaan pemilik, 30 Des 2026).
-- 1) Nota / Barang Masuk yang masih punya retur aktif tidak bisa dibatalkan: batalkan returnya dulu.
-- 2) Dokumen yang sudah batal tidak bisa diretur.
-- 3) Total retur per barang tidak boleh melebihi isi dokumen (retur berulang, atau dokumen diubah setelah diretur).
-- Hanya fungsi yang berubah, data tidak disentuh.
do $mig$
declare
  sch text;
  f record;
  d text;
  b text;
begin
  foreach sch in array array['public', 'kios'] loop
    execute replace($f$
create or replace function SKEMA.cek_retur(p_sale uuid, p_purchase uuid)
 returns void
 language plpgsql
 security definer
 set search_path to 'SKEMA'
as $function$
declare v_name text;
begin
  select min(ri.name) into v_name
  from returns r join return_items ri on ri.return_id = r.id
  where r.status = 'aktif' and (r.sale_id = p_sale or r.purchase_id = p_purchase)
  group by ri.product_id
  having sum(ri.qty * ri.factor) >
    coalesce((select sum(qty * factor) from sale_items where sale_id = p_sale and active and product_id = ri.product_id), 0)
    + coalesce((select sum(qty * factor) from purchase_items where purchase_id = p_purchase and active and product_id = ri.product_id), 0)
    + 0.001
  limit 1;
  if found then
    raise exception 'Total retur "%" melebihi jumlah di dokumen. Cek retur yang sudah ada di menu Retur.', v_name;
  end if;
end $function$ $f$, 'SKEMA', sch);

    execute replace($f$
create or replace function SKEMA.cancel_document(p_kind text, p_id uuid)
 returns void
 language plpgsql
 security definer
 set search_path to 'SKEMA'
as $function$
declare
  pid uuid;
  v_retur text;
begin
  select string_agg(number, ', ' order by number) into v_retur from returns
  where status = 'aktif' and ((p_kind = 'sale' and sale_id = p_id) or (p_kind = 'purchase' and purchase_id = p_id));
  if v_retur is not null then
    raise exception 'Masih ada retur %. Batalkan returnya dulu di menu Retur.', v_retur;
  end if;
  if p_kind = 'sale' then
    update sales set status = 'batal', updated_at = now() where id = p_id;
    update stock_movements set void = true where ref_type = 'sale' and ref_id = p_id and not void;
  elsif p_kind = 'purchase' then
    update purchases set status = 'batal' where id = p_id;
    update stock_movements set void = true where ref_type = 'purchase' and ref_id = p_id and not void;
    for pid in select distinct product_id from purchase_items where purchase_id = p_id loop
      perform recompute_avg_cost(pid);
    end loop;
  end if;
end $function$ $f$, 'SKEMA', sch);

    -- sisipkan pemeriksaan ke fungsi simpan yang sudah ada
    for f in select * from (values
      ('save_return', 'v_sale, v_purchase'), ('save_sale_ex', 'v_id, null'), ('save_purchase_ex', 'null, v_id')) x(nama, arg)
    loop
      d := pg_get_functiondef(format('%I.%I(jsonb)', sch, f.nama)::regprocedure);
      b := replace(d, 'return v_id;', format('perform cek_retur(%s);', f.arg) || E'\n  return v_id;');
      if length(b) - length(d) <> length(format('perform cek_retur(%s);', f.arg)) + 3 then raise exception '% berbeda', f.nama; end if;
      if f.nama = 'save_return' then
        d := b;
        b := replace(d, E'''Jenis retur tidak valid''; end if;\n', E'''Jenis retur tidak valid''; end if;\n'
          || E'  if exists (select 1 from sales where id = v_sale and status <> ''aktif'')\n'
          || E'     or exists (select 1 from purchases where id = v_purchase and status <> ''aktif'') then\n'
          || E'    raise exception ''Dokumen ini sudah dibatalkan, tidak bisa diretur.'';\n  end if;\n');
        if b = d then raise exception 'save_return berbeda'; end if;
      end if;
      execute b;
    end loop;
  end loop;
end $mig$;
