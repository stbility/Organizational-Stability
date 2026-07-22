begin;
select plan(1);
select throws_ok($$update public.canonical_indicators set label='changed' where sort_order=1$$,'immutable canonical history cannot be updated or deleted','canonical indicators reject mutation');
select * from finish();
rollback;
