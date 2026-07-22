begin;
select plan(2);
select is((select amount_cents from public.product_catalog where code='ceo_diagnostic'),29900,'CEO Diagnostic price is $299');
select is((select amount_cents from public.product_catalog where code='enterprise_platform'),250000,'Enterprise price is $2,500');
select * from finish();
rollback;
