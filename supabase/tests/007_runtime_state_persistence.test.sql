begin;

select plan(13);

select has_function(
  'public',
  'persist_runtime_state_v1',
  array['jsonb'],
  'versioned live Runtime state persistence function exists'
);
select is(
  to_regprocedure('public.persist_runtime_snapshot(jsonb)'),
  null::regprocedure,
  'obsolete snapshot persistence function is removed'
);
select is(
  to_regprocedure('public.persist_runtime_snapshot_v1(jsonb)'),
  null::regprocedure,
  'obsolete versioned snapshot persistence function is removed'
);
select ok(
  not has_function_privilege('anon', 'public.persist_runtime_state_v1(jsonb)', 'execute'),
  'anon cannot execute Runtime persistence'
);
select ok(
  not has_function_privilege('authenticated', 'public.persist_runtime_state_v1(jsonb)', 'execute'),
  'authenticated clients cannot execute Runtime persistence directly'
);
select ok(
  has_function_privilege('service_role', 'public.persist_runtime_state_v1(jsonb)', 'execute'),
  'service role can execute Runtime persistence'
);

insert into auth.users (id, email, raw_user_meta_data)
values (
  '10000000-0000-0000-0000-000000000001',
  'runtime-stage3@example.test',
  '{}'::jsonb
);

create temporary table runtime_test_payload (payload jsonb not null) on commit drop;

insert into runtime_test_payload (payload)
select jsonb_build_object(
  'organizationId', profile.primary_organization_id,
  'sessionId', '20000000-0000-0000-0000-000000000001',
  'assessmentId', '30000000-0000-0000-0000-000000000001',
  'createdBy', profile.id,
  'state', jsonb_build_object(
    'assessmentId', '30000000-0000-0000-0000-000000000001',
    'sessionId', '20000000-0000-0000-0000-000000000001',
    'createdBy', profile.id,
    'createdAt', '2026-07-22T00:00:00.000Z',
    'measurement', jsonb_build_object(
      'raw', (
        select jsonb_object_agg(indicator.id, 3)
        from public.canonical_indicators indicator
      ),
      'normalized', (
        select jsonb_object_agg(indicator.id, 50)
        from public.canonical_indicators indicator
      ),
      'variables', jsonb_build_object('er', 50, 'pr', 50, 'ri', 50, 'a', 50),
      'measurementVersion', '1.0.0'
    ),
    'index', jsonb_build_object(
      'er', 50,
      'pr', 50,
      'ri', 50,
      'a', 50,
      'ssc', 50,
      'theossindex', 33.333333333333,
      'riskZone', 'Structural Instability',
      'alerts', '[]'::jsonb,
      'formulaVersion', '1.0.0',
      'engineVersion', '1.0.0',
      'calculatedAt', '2026-07-22T00:00:00.000Z'
    ),
    'trend', null,
    'canvas', (
      select jsonb_agg(
        jsonb_build_object(
          'id', grouped.dimension,
          'indicators', grouped.indicators
        )
        order by grouped.dimension_order
      )
      from (
        select
          indicator.dimension,
          min(indicator.sort_order) as dimension_order,
          jsonb_agg(jsonb_build_object('id', indicator.id) order by indicator.sort_order) as indicators
        from public.canonical_indicators indicator
        group by indicator.dimension
      ) grouped
    ),
    'strategy', jsonb_build_object('traditional', '[]'::jsonb, 'dualRhythm', '[]'::jsonb),
    'narrative', jsonb_build_object(
      'imbalance', 'RI is the weakest structural stability force.',
      'repair', 'Protect Recovery Integrity.',
      'stabilization', 'Track the next comparable assessment.'
    ),
    'layers', jsonb_build_array(
      'stability-triad-model',
      'dual-rhythm-architecture-canvas',
      'organizational-sync-stability-index',
      'rhythm-strategy-curve',
      'narrative-thread'
    ),
    'versions', jsonb_build_object(
      'canonical', '1.0.0',
      'measurement', '1.0.0',
      'formula', '1.0.0',
      'engine', '1.0.0',
      'runtime', '1.0.0'
    )
  )
)
from public.theossindex_users profile
where profile.id = '10000000-0000-0000-0000-000000000001';

select lives_ok(
  format(
    'select public.persist_runtime_state_v1(%L::jsonb)',
    (select payload::text from runtime_test_payload)
  ),
  'complete five-layer Runtime state persists atomically'
);

select is(
  (select count(*)::integer from public.theossindex_responses where session_id = '20000000-0000-0000-0000-000000000001'),
  20,
  'all twenty canonical responses persist'
);
select is(
  (select count(*)::integer from public.theossindex_scores where assessment_id = '30000000-0000-0000-0000-000000000001'),
  1,
  'exactly one score persists'
);
select is(
  (
    select runtime_snapshot->'layers'
    from public.theossindex_history
    where assessment_id = '30000000-0000-0000-0000-000000000001'
  ),
  jsonb_build_array(
    'stability-triad-model',
    'dual-rhythm-architecture-canvas',
    'organizational-sync-stability-index',
    'rhythm-strategy-curve',
    'narrative-thread'
  ),
  'immutable history archives the exact five-layer order'
);
select is(
  (
    select entitlement.assessments_remaining
    from public.org_entitlements entitlement
    join public.product_catalog product on product.id = entitlement.product_id
    where entitlement.organization_id = (
      select primary_organization_id
      from public.theossindex_users
      where id = '10000000-0000-0000-0000-000000000001'
    )
      and product.code = 'quick_score'
  ),
  0,
  'free assessment entitlement is consumed exactly once'
);
select throws_ok(
  $$
    update public.theossindex_history
    set runtime_snapshot = '{}'::jsonb
    where assessment_id = '30000000-0000-0000-0000-000000000001'
  $$,
  'immutable canonical history cannot be updated or deleted',
  'archived Runtime state rejects mutation'
);
select throws_ok(
  format(
    'select public.persist_runtime_state_v1(%L::jsonb)',
    jsonb_set(
      (select payload from runtime_test_payload),
      '{state,layers}',
      '["narrative-thread"]'::jsonb
    )::text
  ),
  'canonical five-layer order required',
  'invalid five-layer order is rejected before persistence'
);

select * from finish();
rollback;
