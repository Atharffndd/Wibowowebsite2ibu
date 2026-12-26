-- Laporan & Dashboard memakai nama baku barang dan pelanggan (bukan tulisan lama di nota). Hanya tampilan; angka tidak berubah.
do $$
declare d text; b text;
begin
  d := pg_get_functiondef('public.dashboard_report(date,date,uuid)'::regprocedure);
  b := replace(d, 'si.product_id, si.name, si.qty', 'si.product_id, p.name, si.qty');
  b := replace(b, 'select max(customer_name) as name, count(*)', 'select max(coalesce((select c.name from customers c where c.id = s.customer_id), customer_name)) as name, count(*)');
  if length(b) <> length(d) + 70 then raise exception 'dashboard_report berbeda: %', length(b) - length(d); end if;
  execute b;
  d := pg_get_functiondef('public.report_sales(date,date,text)'::regprocedure);
  b := replace(d, 'when ''product'' then l.name', 'when ''product'' then p.name');
  b := replace(b, 'when ''customer'' then l.customer_name', 'when ''customer'' then coalesce(cu.name, l.customer_name)');
  b := replace(b, 'join warehouses w on w.id = l.warehouse_id', E'join warehouses w on w.id = l.warehouse_id\n  left join customers cu on cu.id = l.customer_id');
  if position('cu.name' in b) = 0 or position('then p.name' in b) = 0 or position('join customers cu' in b) = 0 then raise exception 'report_sales berbeda'; end if;
  execute b;
end $$;
