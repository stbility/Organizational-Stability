begin;
select plan(2);
select col_is_unique('public','org_stripe_events','stripe_event_id','Stripe event ID is unique');
select col_is_unique('public','resend_events','svix_id','Resend svix ID is unique');
select * from finish();
rollback;
