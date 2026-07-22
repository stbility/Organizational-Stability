create table public.theossindex_organizations (
  id uuid primary key default gen_random_uuid(), name text not null check (char_length(name) between 1 and 160),
  status public.record_status not null default 'completed', version text not null default '1.0.0',
  created_by uuid references auth.users(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.theossindex_users (
  id uuid primary key references auth.users(id) on delete cascade, primary_organization_id uuid not null references public.theossindex_organizations(id),
  email text not null, display_name text, platform_admin boolean not null default false,
  status public.record_status not null default 'completed', version text not null default '1.0.0',
  created_by uuid references auth.users(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.org_memberships (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.theossindex_organizations(id), user_id uuid not null references public.theossindex_users(id),
  role public.member_role not null default 'member', active boolean not null default true, status public.record_status not null default 'completed', version text not null default '1.0.0',
  created_by uuid references auth.users(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(organization_id,user_id)
);
create table public.user_consents (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references public.theossindex_users(id), consent_type text not null check(consent_type in ('terms','privacy','marketing')),
  granted boolean not null, source text not null, policy_version text not null, ip_hash text, created_by uuid not null references auth.users(id), created_at timestamptz not null default now(), unique(user_id,consent_type,policy_version)
);
create table public.product_catalog (
  id uuid primary key default gen_random_uuid(), code public.product_code not null unique, name text not null, amount_cents integer not null check(amount_cents>=0), currency text not null default 'usd',
  billing_interval text check(billing_interval in ('one_time','month','three_months','year')), stripe_product_id text unique, stripe_price_id text unique,
  active boolean not null default true, entitlement_rules jsonb not null default '{}'::jsonb, version text not null default '1.0.0', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
insert into public.product_catalog(code,name,amount_cents,billing_interval,entitlement_rules) values
('quick_score','The OSS Index™ Quick Score',0,'month','{"assessments":1,"score":true,"risk_zone":true}'),
('ceo_diagnostic','CEO Diagnostic',29900,'one_time','{"assessments":1,"pdf":true,"personal_dashboard":true}'),
('consultant_license','Consultant License',49900,'month','{"client_assessments_per_period":10,"white_label":true,"badge":true}'),
('quarterly_track','Quarterly Track',69900,'three_months','{"assessments":"unlimited","history":true,"alerts":true,"five_layers":true,"pdf":true}'),
('enterprise_platform','Enterprise Platform',250000,'month','{"teams":"agreement","api":true,"custom_branding":true}'),
('certification_program','Certification Program',500000,'year','{"training":true,"manual_review":true,"certificate":true}');
create table public.org_entitlements (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.theossindex_organizations(id), product_id uuid not null references public.product_catalog(id),
  entitlement_status public.entitlement_status not null, assessments_remaining integer check(assessments_remaining is null or assessments_remaining>=0), starts_at timestamptz not null, ends_at timestamptz,
  source text not null check(source in ('free','stripe','admin')), source_reference text, version text not null default '1.0.0', created_by uuid references auth.users(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.org_stripe_customers (id uuid primary key default gen_random_uuid(), organization_id uuid not null unique references public.theossindex_organizations(id), stripe_customer_id text not null unique, created_at timestamptz not null default now());
create table public.org_stripe_subscriptions (id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.theossindex_organizations(id), product_id uuid not null references public.product_catalog(id), stripe_subscription_id text unique, billing_status text not null, current_period_end timestamptz, cancel_at_period_end boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table public.org_stripe_events (id uuid primary key default gen_random_uuid(), stripe_event_id text not null unique, event_type text not null, payload jsonb not null, status public.record_status not null default 'submitted', processed_at timestamptz, processing_error text, created_at timestamptz not null default now());

create function private.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
declare organization_id uuid; quick_product_id uuid;
begin
  insert into public.theossindex_organizations(name,created_by) values(coalesce(nullif(new.raw_user_meta_data->>'organization_name',''),split_part(coalesce(new.email,'Personal'),'@',1)||'''s organization'),new.id) returning id into organization_id;
  insert into public.theossindex_users(id,primary_organization_id,email,display_name,created_by) values(new.id,organization_id,coalesce(new.email,new.id::text),nullif(new.raw_user_meta_data->>'display_name',''),new.id);
  insert into public.org_memberships(organization_id,user_id,role,created_by) values(organization_id,new.id,'owner',new.id);
  select id into quick_product_id from public.product_catalog where code='quick_score';
  insert into public.org_entitlements(organization_id,product_id,entitlement_status,assessments_remaining,starts_at,source,created_by) values(organization_id,quick_product_id,'active',1,now(),'free',new.id);
  return new;
end $$;
revoke all on function private.handle_new_user() from public,anon,authenticated;
create trigger on_auth_user_created after insert on auth.users for each row execute function private.handle_new_user();
