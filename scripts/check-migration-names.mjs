import { createHash } from 'node:crypto';
import { lstat, readFile, readdir } from 'node:fs/promises';
import path from 'node:path';

const root = process.cwd();
const migrationDirectory = path.join(root, 'supabase/migrations');
const expectedMigrations = new Map([
  [
    '20260722141635_foundation_and_canonical.sql',
    'fbe164075aeebc2023543215165fd3585c354010538840fb99a65d288cfbc39f',
  ],
  [
    '20260722141642_identity_and_entitlements.sql',
    'fa46fc2823545a52c91fcb4a0a05969ff23626a0e8d12d963f396a3b11c084d0',
  ],
  [
    '20260722141650_assessments_runtime_and_reports.sql',
    'e045ec82aada6a249abaeacdbe075f95eb70bcf96c8776ecd8a46932c14a060e',
  ],
  [
    '20260722141657_enterprise_consultant_certification_jobs.sql',
    'b9b1c8a9c9f5a40983535ee9531052864b955863d5593735f9ba8e9324feabfa',
  ],
  [
    '20260722141705_rls_grants_indexes_and_immutability.sql',
    'c61e717124bf7b82587134ce0d25059cb73c336737d3a14257e0a8ea555dd1f5',
  ],
  [
    '20260722142155_advisor_remediation.sql',
    '5b945862aa74e906eda2231076b3f159772f1c16ab63fd065f769c23a88f491e',
  ],
  [
    '20260722142848_runtime_atomic_persistence.sql',
    'd989130786334538dabb777c847235525036ec734917eba7f32d4f01acd7b279',
  ],
  [
    '20260722143352_correct_runtime_payload_contract.sql',
    '09150dded799ce3e7719cb3bc95267cda1618fb4c0f1d9d9e5a917c13c38e761',
  ],
  [
    '20260722143705_enforce_assessment_entitlements.sql',
    '3a3448044fca77a1af7329d28f6819d649831aea0f1b021d07d20cb75f2961a1',
  ],
  [
    '20260722164158_align_runtime_state_persistence.sql',
    '84a48ce9b25b75b9bdd54b2555729d830e4b9642b79dc0710e8f642372101c9a',
  ],
]);

const actual = (await readdir(migrationDirectory)).filter((name) => name.endsWith('.sql')).sort();
const expected = [...expectedMigrations.keys()];
if (JSON.stringify(actual) !== JSON.stringify(expected)) {
  throw new Error(
    `Migration history differs from the verified remote history.\nExpected: ${expected.join(', ')}\nActual: ${actual.join(', ')}`,
  );
}

for (const [name, expectedHash] of expectedMigrations) {
  const target = path.join(migrationDirectory, name);
  if ((await lstat(target)).isSymbolicLink())
    throw new Error(`Migration must not be a symlink: ${name}`);
  const body = await readFile(target);
  const actualHash = createHash('sha256').update(body).digest('hex');
  if (actualHash !== expectedHash) throw new Error(`Migration checksum mismatch: ${name}`);
}

const config = await readFile(path.join(root, 'supabase/config.toml'), 'utf8');
if (!config.includes('project_id = "Organizational-Stability"'))
  throw new Error('Unexpected local Supabase project identity.');
if (!config.includes('major_version = 17'))
  throw new Error('Local PostgreSQL major version must match remote PostgreSQL 17.');

const finalMigration = await readFile(path.join(migrationDirectory, expected.at(-1)), 'utf8');
for (const required of [
  'drop function if exists public.persist_runtime_snapshot_v1(jsonb)',
  'create function public.persist_runtime_state_v1(payload jsonb)',
  "runtime_state->'layers' is distinct from jsonb_build_array",
  "'dual-rhythm-architecture-canvas'",
  'revoke insert, update on public.theossindex_responses from authenticated',
  'grant execute on function public.persist_runtime_state_v1(jsonb) to service_role',
]) {
  if (!finalMigration.includes(required))
    throw new Error(`Final persistence migration is missing: ${required}`);
}

const tests = (await readdir(path.join(root, 'supabase/tests')))
  .filter((name) => name.endsWith('.test.sql'))
  .sort();
if (tests.length !== 7 || tests.at(-1) !== '007_runtime_state_persistence.test.sql') {
  throw new Error('Stage 3 requires all seven database test files.');
}

console.log(
  'Stage 3 migration identity, checksums, PostgreSQL version, Runtime state RPC and test inventory passed.',
);
