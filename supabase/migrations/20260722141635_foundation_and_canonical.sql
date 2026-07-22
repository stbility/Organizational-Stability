create extension if not exists pgcrypto;
create extension if not exists pgtap with schema extensions;
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create type public.record_status as enum ('draft','submitted','completed','failed','archived');
create type public.member_role as enum ('owner','admin','member');
create type public.product_code as enum ('quick_score','ceo_diagnostic','consultant_license','quarterly_track','enterprise_platform','certification_program');
create type public.entitlement_status as enum ('active','past_due','canceled','expired','revoked');
create type public.report_status as enum ('pending','generating','ready','failed');
create type public.job_status as enum ('pending','processing','completed','failed');
create type public.alert_level as enum ('yellow','red');

create table public.canonical_indicators (
  id text primary key,
  label text not null,
  dimension text not null check (dimension in ('er','pr','ri','a')),
  direction text not null check (direction in ('stability_positive','risk_negative','acceleration_intensity')),
  weight numeric(5,4) not null check (weight > 0 and weight <= 1),
  sort_order smallint not null unique check (sort_order between 1 and 20),
  version text not null default '1.0.0',
  status public.record_status not null default 'completed',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

insert into public.canonical_indicators (id,label,dimension,direction,weight,sort_order) values
('er_initiative_load_density','Initiative load density','er','risk_negative',.20,1),
('er_cross_functional_synchronization','Cross-functional synchronization rate','er','stability_positive',.25,2),
('er_decision_cycle_compression','Decision cycle compression level','er','risk_negative',.15,3),
('er_strategy_execution_alignment','Strategy-to-execution alignment ratio','er','stability_positive',.25,4),
('er_initiative_abandonment','Initiative abandonment rate','er','risk_negative',.15,5),
('pr_resource_elasticity','Resource elasticity ratio','pr','stability_positive',.25,6),
('pr_leadership_escalation','Leadership escalation frequency','pr','risk_negative',.20,7),
('pr_decision_bottleneck','Decision bottleneck concentration','pr','risk_negative',.20,8),
('pr_workload_volatility','Workload volatility index','pr','risk_negative',.20,9),
('pr_priority_fluctuation','Strategic priority fluctuation rate','pr','risk_negative',.15,10),
('ri_burnout_risk','Burnout risk index','ri','risk_negative',.25,11),
('ri_recovery_cycle','Recovery cycle duration','ri','risk_negative',.20,12),
('ri_executive_turnover_probability','Executive turnover probability','ri','risk_negative',.15,13),
('ri_cognitive_overload','Cognitive overload signals','ri','risk_negative',.20,14),
('ri_fatigue_accumulation','Organizational fatigue accumulation rate','ri','risk_negative',.20,15),
('a_revenue_growth_velocity','Revenue growth velocity','a','acceleration_intensity',.15,16),
('a_ai_integration_velocity','AI integration velocity','a','acceleration_intensity',.25,17),
('a_initiative_expansion','Initiative expansion rate','a','acceleration_intensity',.20,18),
('a_market_volatility_exposure','Market volatility exposure','a','acceleration_intensity',.15,19),
('a_decision_density_growth','Decision density growth rate','a','acceleration_intensity',.25,20);
