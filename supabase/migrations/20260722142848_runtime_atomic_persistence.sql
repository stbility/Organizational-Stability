create function public.persist_runtime_snapshot(payload jsonb) returns uuid
language plpgsql security definer set search_path=''
as $$
declare
  actor_id uuid := (payload->>'createdBy')::uuid;
  org_id uuid := (payload->>'organizationId')::uuid;
  session_id uuid := (payload->>'sessionId')::uuid;
  assessment_id uuid := (payload->>'assessmentId')::uuid;
  score_id uuid := gen_random_uuid();
  item record;
  narrative jsonb := payload->'narrative';
begin
  if not exists(select 1 from public.org_memberships where organization_id=org_id and user_id=actor_id and active) then
    raise exception 'actor is not an active organization member';
  end if;
  if jsonb_object_length(payload->'snapshot'->'measurement'->'raw') <> 20 then raise exception 'exactly 20 responses required'; end if;

  insert into public.theossindex_assessment_sessions(id,organization_id,measurement_version,status,created_by)
  values(session_id,org_id,payload->'snapshot'->'versions'->>'measurement','completed',actor_id);

  insert into public.theossindex_responses(session_id,organization_id,indicator_id,raw_value,normalized_value,measurement_version,created_by)
  select session_id,org_id,r.key,(r.value#>>'{}')::smallint,(payload->'snapshot'->'measurement'->'normalized'->>r.key)::numeric,payload->'snapshot'->'versions'->>'measurement',actor_id
  from jsonb_each(payload->'snapshot'->'measurement'->'raw') r;

  insert into public.theossindex_assessments(id,session_id,organization_id,er,pr,ri,a,canonical_version,measurement_version,created_by)
  values(assessment_id,session_id,org_id,(payload->'snapshot'->'index'->>'er')::numeric,(payload->'snapshot'->'index'->>'pr')::numeric,(payload->'snapshot'->'index'->>'ri')::numeric,(payload->'snapshot'->'index'->>'a')::numeric,payload->'snapshot'->'versions'->>'canonical',payload->'snapshot'->'versions'->>'measurement',actor_id);

  insert into public.theossindex_scores(id,assessment_id,organization_id,er,pr,ri,a,ssc,theossindex,risk_zone,alerts,formula_version,engine_version,runtime_version,created_by)
  values(score_id,assessment_id,org_id,(payload->'snapshot'->'index'->>'er')::numeric,(payload->'snapshot'->'index'->>'pr')::numeric,(payload->'snapshot'->'index'->>'ri')::numeric,(payload->'snapshot'->'index'->>'a')::numeric,(payload->'snapshot'->'index'->>'ssc')::numeric,(payload->'snapshot'->'index'->>'theossindex')::numeric,payload->'snapshot'->'index'->'riskZone'->>'id',payload->'snapshot'->'index'->'alerts',payload->'snapshot'->'versions'->>'formula',payload->'snapshot'->'versions'->>'engine',payload->'snapshot'->'versions'->>'runtime',actor_id);
  insert into public.theossindex_history(assessment_id,score_id,organization_id,runtime_snapshot,runtime_version,created_by) values(assessment_id,score_id,org_id,payload->'snapshot',payload->'snapshot'->'versions'->>'runtime',actor_id);

  insert into public.nt_entries(organization_id,assessment_id,category,title,body,rule_id,template_version,created_by) values
  (org_id,assessment_id,'imbalance','System Imbalance',narrative->>'imbalance','runtime-weakest-force','1.0.0',actor_id),
  (org_id,assessment_id,'repair','Structural Repair',narrative->>'repair','runtime-repair','1.0.0',actor_id),
  (org_id,assessment_id,'stabilization','Stabilization Process',narrative->>'stabilization','runtime-stabilization','1.0.0',actor_id);

  for item in select * from jsonb_array_elements(payload->'snapshot'->'index'->'alerts') loop
    insert into public.theossindex_alerts(organization_id,assessment_id,alert_type,alert_level,message,created_by)
    values(org_id,assessment_id,item.value->>'code',(item.value->>'level')::public.alert_level,item.value->>'message',actor_id);
  end loop;
  insert into public.theossindex_audit(organization_id,actor_id,action,target_entity,target_id,result,canonical_version,runtime_version)
  values(org_id,actor_id,'assessment.completed','theossindex_assessment',assessment_id::text,jsonb_build_object('score',payload->'snapshot'->'index'->'theossindex'),payload->'snapshot'->'versions'->>'canonical',payload->'snapshot'->'versions'->>'runtime');
  return assessment_id;
end $$;
revoke all on function public.persist_runtime_snapshot(jsonb) from public,anon,authenticated;
grant execute on function public.persist_runtime_snapshot(jsonb) to service_role;
