create function public.persist_runtime_snapshot_v1(payload jsonb) returns uuid
language plpgsql security definer set search_path=''
as $$
declare
  corrected jsonb := payload;
  corrected_alerts jsonb;
  result_id uuid;
begin
  select coalesce(jsonb_agg(alert || jsonb_build_object('code',alert->>'type')),'[]'::jsonb)
  into corrected_alerts
  from jsonb_array_elements(payload->'snapshot'->'index'->'alerts') alert;
  corrected := jsonb_set(corrected,'{snapshot,index,riskZone}',jsonb_build_object('id',payload->'snapshot'->'index'->>'riskZone'));
  corrected := jsonb_set(corrected,'{snapshot,index,alerts}',corrected_alerts);
  result_id := public.persist_runtime_snapshot(corrected);
  update public.theossindex_history set runtime_snapshot=payload->'snapshot' where theossindex_history.assessment_id=result_id;
  return result_id;
end $$;
revoke all on function public.persist_runtime_snapshot_v1(jsonb) from public,anon,authenticated;
grant execute on function public.persist_runtime_snapshot_v1(jsonb) to service_role;
