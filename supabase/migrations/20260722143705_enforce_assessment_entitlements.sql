create or replace function public.persist_runtime_snapshot_v1(payload jsonb) returns uuid
language plpgsql security definer set search_path=''
as $$
declare
  corrected jsonb := payload;
  corrected_alerts jsonb;
  result_id uuid;
  org_id uuid := (payload->>'organizationId')::uuid;
  free_entitlement_id uuid;
  has_paid_assessment boolean;
begin
  select exists(
    select 1 from public.org_entitlements e join public.product_catalog p on p.id=e.product_id
    where e.organization_id=org_id and e.entitlement_status='active' and (e.ends_at is null or e.ends_at>now())
      and p.code in('ceo_diagnostic','consultant_license','quarterly_track','enterprise_platform')
  ) into has_paid_assessment;
  if not has_paid_assessment then
    select e.id into free_entitlement_id from public.org_entitlements e join public.product_catalog p on p.id=e.product_id
    where e.organization_id=org_id and e.entitlement_status='active' and p.code='quick_score' and e.assessments_remaining>0
    order by e.created_at desc limit 1 for update of e;
    if free_entitlement_id is null then raise exception 'assessment entitlement required'; end if;
  end if;
  select coalesce(jsonb_agg(alert || jsonb_build_object('code',alert->>'type')),'[]'::jsonb) into corrected_alerts
  from jsonb_array_elements(payload->'snapshot'->'index'->'alerts') alert;
  corrected := jsonb_set(corrected,'{snapshot,index,riskZone}',jsonb_build_object('id',payload->'snapshot'->'index'->>'riskZone'));
  corrected := jsonb_set(corrected,'{snapshot,index,alerts}',corrected_alerts);
  result_id := public.persist_runtime_snapshot(corrected);
  update public.theossindex_history set runtime_snapshot=payload->'snapshot' where assessment_id=result_id;
  if free_entitlement_id is not null then update public.org_entitlements set assessments_remaining=assessments_remaining-1,updated_at=now() where id=free_entitlement_id; end if;
  return result_id;
end $$;
revoke all on function public.persist_runtime_snapshot_v1(jsonb) from public,anon,authenticated;
grant execute on function public.persist_runtime_snapshot_v1(jsonb) to service_role;
