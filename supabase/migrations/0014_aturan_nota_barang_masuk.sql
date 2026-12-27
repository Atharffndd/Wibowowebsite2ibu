-- Aturan nota & Barang Masuk (berlaku untuk dokumen baru; dokumen lama = payment_plan kosong, tidak kena aturan)
alter table public.sales add column if not exists payment_plan text;
alter table public.purchases add column if not exists payment_plan text;

create or replace function public.save_sale_ex(p jsonb)
 returns uuid
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_id uuid;
  d sales;
begin
  v_id := save_sale(resolve_new(p, 'sale'));
  if nullif(p->>'id', '') is null then
    update sales set payment_plan = coalesce(nullif(p->>'payment_plan', ''), nullif(p->>'payment_method', '')) where id = v_id;
  end if;
  select * into d from sales where id = v_id;
  if nullif(p->>'id', '') is null and d.payment_plan is null then
    raise exception 'Pilih metode bayar.';
  end if;
  if d.payment_plan is not null and d.due_date is null and d.total - d.paid_amount - d.return_amount > 0.5 then
    raise exception 'Nota belum lunas. Isi tanggal jatuh tempo.';
  end if;
  return v_id;
end $function$;

create or replace function public.save_purchase_ex(p jsonb)
 returns uuid
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_id uuid;
  d purchases;
begin
  v_id := save_purchase(resolve_new(p, 'purchase'));
  if nullif(p->>'id', '') is null then
    update purchases set payment_plan = coalesce(nullif(p->>'payment_plan', ''), nullif(p->>'payment_method', '')) where id = v_id;
  end if;
  select * into d from purchases where id = v_id;
  if nullif(p->>'id', '') is null and d.payment_plan is null then
    raise exception 'Pilih metode bayar.';
  end if;
  if d.payment_plan is not null then
    if btrim(coalesce(d.supplier_name, '')) = '' then raise exception 'Isi nama supplier.'; end if;
    if btrim(coalesce(d.supplier_ref, '')) = '' then raise exception 'Isi no. faktur, atau tulis "Tanpa faktur".'; end if;
    if exists (select 1 from purchase_items where purchase_id = v_id and active and price <= 0) then
      raise exception 'Isi harga beli semua barang.';
    end if;
    if d.due_date is null and d.total - d.paid_amount - d.return_amount > 0.5 then
      raise exception 'Belum lunas. Isi tanggal jatuh tempo.';
    end if;
  end if;
  return v_id;
end $function$;
