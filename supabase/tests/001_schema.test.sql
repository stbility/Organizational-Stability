begin;
select plan(4);
select has_table('public','canonical_indicators','canonical indicator table exists');
select is((select count(*)::integer from public.canonical_indicators),20,'exactly twenty canonical indicators');
select is((select count(*)::integer from public.product_catalog),6,'exactly six commercial products');
select is((select count(distinct dimension)::integer from public.canonical_indicators),4,'exactly four canonical dimensions');
select * from finish();
rollback;
