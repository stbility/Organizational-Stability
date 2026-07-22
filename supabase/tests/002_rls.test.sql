begin;
select plan(2);
select is((select count(*)::integer from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r' and c.relrowsecurity),31,'all thirty-one platform tables have RLS enabled');
select is((select count(*)::integer from information_schema.role_table_grants where table_schema='public' and grantee='anon' and privilege_type in('INSERT','UPDATE','DELETE')),0,'anon has no write grants');
select * from finish();
rollback;
