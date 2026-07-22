# Stage 3 Delivery — Supabase, RLS, Persistence

## Production identity

- Supabase project: `Organizational-Stability`
- Project Ref: `gjcrufvbypakgayvsjrj`
- PostgreSQL: 17
- Remote security advisor: zero findings after the Stage 3 migration

## Migration integrity

The ten migration filenames match the remote `supabase_migrations.schema_migrations` versions. The first nine local SQL files are byte-identical to the statements already applied remotely. The tenth migration was generated with the Supabase CLI, transaction-tested against the remote PostgreSQL 17 database, and then applied as `20260722164158_align_runtime_state_persistence`.

## Runtime persistence contract

`persist_runtime_state_v1(jsonb)` is the only supported assessment persistence RPC. It:

1. accepts the synchronized five-layer Runtime `state`, not a static dashboard snapshot;
2. validates identity, active organization membership, canonical five-layer order, four Canvas dimensions, and exactly 20 canonical responses;
3. locks and consumes a free entitlement exactly once when no paid assessment entitlement exists;
4. writes the session, responses, assessment, score, immutable historical record, Narrative Thread, alerts, and audit event atomically;
5. is executable only by `service_role`;
6. removes the obsolete snapshot RPCs that could not complete successfully.

Historical rows and reports archive the selected Runtime state. The live control system remains a synchronized operating state and is not represented as a static snapshot.

## RLS and grants

- All 31 exposed application tables have RLS enabled.
- `anon` has no write grants.
- Authenticated browser clients cannot write assessment sessions or responses directly.
- Authenticated profile updates are column-limited to `display_name`.
- Alert updates are column-limited to `acknowledged_at`.
- Runtime persistence requires the server-only Supabase secret key through `service_role`.

## Verification evidence

- Remote transaction rehearsal: 13/13 Runtime persistence assertions passed and rolled back.
- Remote complete database suite: 7/7 files, 31/31 assertions, zero failures.
- Remote Security Advisor: zero findings.
- Post-test production data: zero users, organizations, assessments, scores, history, reports, Stripe events, and Resend events.
- Performance Advisor reports only unused-index informational notices because the production database has no customer traffic yet. Required foreign-key and access-path indexes are retained.

## Gate commands

- `pnpm check:phase3:static` — Stage 1 and Stage 2 regression, migration versions and hashes, final RPC contract, and test inventory.
- `pnpm check:phase3:local` — starts an isolated Supabase stack, runs `db reset`, executes all pgTAP tests, and removes the temporary local stack.
- `pnpm check:phase3` — complete Stage 3 local Gate.

The current macOS host has no Docker-compatible runtime installed. Therefore the strict local reset Gate is executed in the repository's GitHub Actions Linux Docker environment; it must pass before Stage 3 is marked complete.
