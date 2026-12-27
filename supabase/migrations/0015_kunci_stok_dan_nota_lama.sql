-- 0015: nota baru ditolak jika stok gudang kurang; nota lama (payment_plan kosong) tidak bisa diubah, hanya dibatalkan
-- (pilihan pemilik, 27 Des 2026).
create or replace function public.save_sale_ex(p jsonb)
 returns uuid
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_id uuid := nullif(p->>'id', '')::uuid;
  v_new boolean := v_id is null;
  d sales;
  k record;
  v_lain text;
begin
  if exists (select 1 from sales where id = v_id and payment_plan is null) then
    raise exception 'Nota lama tidak bisa diubah. Batalkan nota ini, lalu buat nota baru.';
  end if;
  v_id := save_sale(resolve_new(p, 'sale'));
  if v_new then
    update sales set payment_plan = coalesce(nullif(p->>'payment_plan', ''), nullif(p->>'payment_method', '')) where id = v_id;
  end if;
  select * into d from sales where id = v_id;
  if d.payment_plan is null then
    raise exception 'Pilih metode bayar.';
  end if;
  if d.due_date is null and d.total - d.paid_amount - d.return_amount > 0.5 then
    raise exception 'Nota belum lunas. Isi tanggal jatuh tempo.';
  end if;
  -- stok gudang untuk semua barang di nota ini tidak boleh minus
  for k in
    select pr.name, pr.base_unit, w.name as gudang, s.product_id, s.warehouse_id, s.qty
    from (select distinct product_id, warehouse_id from sale_items where sale_id = v_id and active) i
    join v_stock s using (product_id, warehouse_id)
    join products pr on pr.id = s.product_id
    join warehouses w on w.id = s.warehouse_id
    where s.qty < 0
    limit 1
  loop
    select string_agg(w.name || ': ' || trim_scale(s.qty) || ' ' || k.base_unit, ', ') into v_lain
    from v_stock s join warehouses w on w.id = s.warehouse_id
    where s.product_id = k.product_id and s.warehouse_id <> k.warehouse_id and s.qty > 0;
    raise exception 'Stok "%" di % tidak cukup (kurang % %). %',
      k.name, k.gudang, replace(trim_scale(-k.qty)::text, '.', ','), k.base_unit,
      coalesce('Stok ada di ' || replace(v_lain, '.', ',') || '. Pilih gudang itu.', 'Catat Barang Masuk / Stok awal dulu.');
  end loop;
  return v_id;
end $function$;
