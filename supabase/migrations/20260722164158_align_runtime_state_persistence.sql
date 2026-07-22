drop function if exists public.persist_runtime_snapshot_v1(jsonb);
drop function if exists public.persist_runtime_snapshot(jsonb);

alter table public.theossindex_scores
  add constraint theossindex_scores_er_range check (er between 0 and 100),
  add constraint theossindex_scores_pr_range check (pr between 0 and 100),
  add constraint theossindex_scores_ri_range check (ri between 0 and 100),
  add constraint theossindex_scores_a_range check (a between 0 and 100),
  add constraint theossindex_scores_ssc_range check (ssc between 0 and 100),
  add constraint theossindex_scores_risk_zone_check check (
    risk_zone in (
      'Structural Instability',
      'Destabilization Risk',
      'Fragile Balance',
      'Controlled Stability',
      'Structural Advantage'
    )
  ),
  add constraint theossindex_scores_alerts_array check (jsonb_typeof(alerts) = 'array');

alter table public.theossindex_history
  add constraint theossindex_history_assessment_unique unique (assessment_id),
  add constraint theossindex_history_score_unique unique (score_id);

alter table public.theossindex_alerts
  add constraint theossindex_alerts_type_check check (alert_type in ('hplr', 'trend', 'nonlinear'));

drop policy if exists profile_update on public.theossindex_users;
create policy profile_update
on public.theossindex_users
for update
to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

revoke update on public.theossindex_users from authenticated;
grant update (display_name) on public.theossindex_users to authenticated;

revoke insert, update on public.theossindex_assessment_sessions from authenticated;
revoke insert, update on public.theossindex_responses from authenticated;
revoke update on public.theossindex_alerts from authenticated;
grant update (acknowledged_at) on public.theossindex_alerts to authenticated;

create function public.persist_runtime_state_v1(payload jsonb) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  runtime_state jsonb := payload->'state';
  actor_id uuid := (payload->>'createdBy')::uuid;
  org_id uuid := (payload->>'organizationId')::uuid;
  runtime_session_id uuid := (payload->>'sessionId')::uuid;
  runtime_assessment_id uuid := (payload->>'assessmentId')::uuid;
  score_id uuid := gen_random_uuid();
  free_entitlement_id uuid;
  has_paid_assessment boolean;
  alert jsonb;
begin
  if runtime_state is null or jsonb_typeof(runtime_state) <> 'object' then
    raise exception 'runtime state is required';
  end if;

  if runtime_state->'layers' is distinct from jsonb_build_array(
    'stability-triad-model',
    'dual-rhythm-architecture-canvas',
    'organizational-sync-stability-index',
    'rhythm-strategy-curve',
    'narrative-thread'
  ) then
    raise exception 'canonical five-layer order required';
  end if;

  if jsonb_typeof(runtime_state->'canvas') <> 'array'
    or jsonb_array_length(runtime_state->'canvas') <> 4
    or (
      select coalesce(sum(jsonb_array_length(dimension->'indicators')), 0)
      from jsonb_array_elements(runtime_state->'canvas') dimension
    ) <> 20 then
    raise exception 'four-dimension canvas with 20 indicators required';
  end if;

  if runtime_state->>'assessmentId' is distinct from runtime_assessment_id::text
    or runtime_state->>'sessionId' is distinct from runtime_session_id::text
    or runtime_state->>'createdBy' is distinct from actor_id::text then
    raise exception 'runtime state identity mismatch';
  end if;

  if not exists (
    select 1
    from public.org_memberships membership
    where membership.organization_id = org_id
      and membership.user_id = actor_id
      and membership.active
  ) then
    raise exception 'actor is not an active organization member';
  end if;

  if jsonb_typeof(runtime_state->'measurement'->'raw') <> 'object'
    or (
      select count(*)
      from jsonb_object_keys(runtime_state->'measurement'->'raw')
    ) <> 20
    or (
      select count(*)
      from jsonb_object_keys(runtime_state->'measurement'->'raw') response_key
      join public.canonical_indicators indicator on indicator.id = response_key
    ) <> 20 then
    raise exception 'exactly 20 canonical responses required';
  end if;

  select exists (
    select 1
    from public.org_entitlements entitlement
    join public.product_catalog product on product.id = entitlement.product_id
    where entitlement.organization_id = org_id
      and entitlement.entitlement_status = 'active'
      and (entitlement.ends_at is null or entitlement.ends_at > now())
      and product.code in (
        'ceo_diagnostic',
        'consultant_license',
        'quarterly_track',
        'enterprise_platform'
      )
  ) into has_paid_assessment;

  if not has_paid_assessment then
    select entitlement.id
    into free_entitlement_id
    from public.org_entitlements entitlement
    join public.product_catalog product on product.id = entitlement.product_id
    where entitlement.organization_id = org_id
      and entitlement.entitlement_status = 'active'
      and (entitlement.ends_at is null or entitlement.ends_at > now())
      and product.code = 'quick_score'
      and entitlement.assessments_remaining > 0
    order by entitlement.created_at desc
    limit 1
    for update of entitlement;

    if free_entitlement_id is null then
      raise exception 'assessment entitlement required';
    end if;
  end if;

  insert into public.theossindex_assessment_sessions (
    id, organization_id, measurement_version, status, created_by
  ) values (
    runtime_session_id,
    org_id,
    runtime_state->'versions'->>'measurement',
    'completed',
    actor_id
  );

  insert into public.theossindex_responses (
    session_id,
    organization_id,
    indicator_id,
    raw_value,
    normalized_value,
    measurement_version,
    created_by
  )
  select
    runtime_session_id,
    org_id,
    response.key,
    (response.value #>> '{}')::smallint,
    (runtime_state->'measurement'->'normalized'->>response.key)::numeric,
    runtime_state->'versions'->>'measurement',
    actor_id
  from jsonb_each(runtime_state->'measurement'->'raw') response;

  insert into public.theossindex_assessments (
    id,
    session_id,
    organization_id,
    er,
    pr,
    ri,
    a,
    canonical_version,
    measurement_version,
    created_by
  ) values (
    runtime_assessment_id,
    runtime_session_id,
    org_id,
    (runtime_state->'index'->>'er')::numeric,
    (runtime_state->'index'->>'pr')::numeric,
    (runtime_state->'index'->>'ri')::numeric,
    (runtime_state->'index'->>'a')::numeric,
    runtime_state->'versions'->>'canonical',
    runtime_state->'versions'->>'measurement',
    actor_id
  );

  insert into public.theossindex_scores (
    id,
    assessment_id,
    organization_id,
    er,
    pr,
    ri,
    a,
    ssc,
    theossindex,
    risk_zone,
    alerts,
    formula_version,
    engine_version,
    runtime_version,
    created_by
  ) values (
    score_id,
    runtime_assessment_id,
    org_id,
    (runtime_state->'index'->>'er')::numeric,
    (runtime_state->'index'->>'pr')::numeric,
    (runtime_state->'index'->>'ri')::numeric,
    (runtime_state->'index'->>'a')::numeric,
    (runtime_state->'index'->>'ssc')::numeric,
    (runtime_state->'index'->>'theossindex')::numeric,
    runtime_state->'index'->>'riskZone',
    runtime_state->'index'->'alerts',
    runtime_state->'versions'->>'formula',
    runtime_state->'versions'->>'engine',
    runtime_state->'versions'->>'runtime',
    actor_id
  );

  insert into public.theossindex_history (
    assessment_id,
    score_id,
    organization_id,
    runtime_snapshot,
    runtime_version,
    created_by
  ) values (
    runtime_assessment_id,
    score_id,
    org_id,
    runtime_state,
    runtime_state->'versions'->>'runtime',
    actor_id
  );

  insert into public.nt_entries (
    organization_id,
    assessment_id,
    category,
    title,
    body,
    rule_id,
    template_version,
    created_by
  ) values
    (
      org_id,
      runtime_assessment_id,
      'imbalance',
      'System Imbalance',
      runtime_state->'narrative'->>'imbalance',
      'runtime-weakest-force',
      '1.0.0',
      actor_id
    ),
    (
      org_id,
      runtime_assessment_id,
      'repair',
      'Structural Repair',
      runtime_state->'narrative'->>'repair',
      'runtime-repair',
      '1.0.0',
      actor_id
    ),
    (
      org_id,
      runtime_assessment_id,
      'stabilization',
      'Stabilization Process',
      runtime_state->'narrative'->>'stabilization',
      'runtime-stabilization',
      '1.0.0',
      actor_id
    );

  for alert in
    select value
    from jsonb_array_elements(coalesce(runtime_state->'index'->'alerts', '[]'::jsonb))
  loop
    insert into public.theossindex_alerts (
      organization_id,
      assessment_id,
      alert_type,
      alert_level,
      message,
      created_by
    ) values (
      org_id,
      runtime_assessment_id,
      alert->>'type',
      (alert->>'level')::public.alert_level,
      alert->>'message',
      actor_id
    );
  end loop;

  insert into public.theossindex_audit (
    organization_id,
    actor_id,
    action,
    target_entity,
    target_id,
    result,
    canonical_version,
    runtime_version
  ) values (
    org_id,
    actor_id,
    'assessment.completed',
    'theossindex_assessment',
    runtime_assessment_id::text,
    jsonb_build_object('score', runtime_state->'index'->'theossindex'),
    runtime_state->'versions'->>'canonical',
    runtime_state->'versions'->>'runtime'
  );

  if free_entitlement_id is not null then
    update public.org_entitlements
    set assessments_remaining = assessments_remaining - 1,
        updated_at = now()
    where id = free_entitlement_id;
  end if;

  return runtime_assessment_id;
end
$$;

comment on function public.persist_runtime_state_v1(jsonb) is
  'Atomically persists one validated live Runtime state as immutable assessment history. Service role only.';

revoke all on function public.persist_runtime_state_v1(jsonb) from public, anon, authenticated;
grant execute on function public.persist_runtime_state_v1(jsonb) to service_role;
