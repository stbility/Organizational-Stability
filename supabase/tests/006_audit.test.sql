begin;
select plan(1);
select has_trigger('public','theossindex_audit','audit_immutable','audit records are immutable');
select * from finish();
rollback;
