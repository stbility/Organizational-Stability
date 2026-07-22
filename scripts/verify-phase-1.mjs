import { execFileSync } from 'node:child_process';
import { lstat, readFile, readdir, realpath } from 'node:fs/promises';
import path from 'node:path';

const expectedRootName = 'Organizational-Stability';
const expectedRemote = 'https://github.com/stbility/Organizational-Stability.git';
const expectedIdentity = new Map([
  ['NEXT_PUBLIC_APP_URL', 'https://organizationalsyncstability.com'],
  ['NEXT_PUBLIC_SUPABASE_URL', 'https://gjcrufvbypakgayvsjrj.supabase.co'],
  ['SUPABASE_PROJECT_REF', 'gjcrufvbypakgayvsjrj'],
  ['REPORT_EMAIL_FROM', 'reports@mail.organizationalsyncstability.com'],
  ['ALERT_EMAIL_FROM', 'alerts@mail.organizationalsyncstability.com'],
  ['CERTIFICATION_EMAIL_FROM', 'certification@mail.organizationalsyncstability.com'],
  ['DRA_EXTERNAL_SIDE_EFFECTS', 'false'],
]);
const secretKeys = [
  'NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY', 'SUPABASE_SECRET_KEY', 'STRIPE_SECRET_KEY',
  'STRIPE_WEBHOOK_SECRET', 'RESEND_API_KEY', 'RESEND_WEBHOOK_SECRET', 'CRON_SECRET',
  'PLATFORM_ADMIN_EMAIL',
];
const requiredFiles = [
  '.env.example', '.gitignore', 'AGENTS.md', 'README.md', 'SECURITY.md', 'package.json',
  'pnpm-lock.yaml', 'docs/00_PROJECT_INDEX.md', 'docs/01_PROJECT_CONSTITUTION.md',
  'docs/03_DEVELOPMENT_ROADMAP.md', 'docs/20_ACCEPTANCE_CRITERIA.md',
  'docs/evidence/canonical-checksums.sha256', '.github/workflows/ci.yml',
  '.github/workflows/security.yml', 'skills/dra-canonical/SKILL.md',
  'skills/dra-engine/SKILL.md', 'skills/dra-runtime/SKILL.md', 'skills/dra-api/SKILL.md',
  'skills/dra-data/SKILL.md', 'skills/dra-agent/SKILL.md', 'skills/dra-ui/SKILL.md',
  'skills/dra-deployment/SKILL.md',
];

const root = await realpath(process.cwd());
if (path.basename(root) !== expectedRootName) throw new Error(`Unexpected repository root: ${root}`);
const gitRoot = await realpath(execFileSync('git', ['rev-parse', '--show-toplevel'], { encoding: 'utf8' }).trim());
if (gitRoot !== root) throw new Error('Git root does not match the project directory.');
const remote = execFileSync('git', ['remote', 'get-url', 'origin'], { encoding: 'utf8' }).trim();
const normalizeGitHubRemote = (value) => value.replace(/\.git$/, '');
if (normalizeGitHubRemote(remote) !== normalizeGitHubRemote(expectedRemote)) {
  throw new Error(`Unauthorized Git remote: ${remote}`);
}

for (const file of requiredFiles) {
  if (!(await lstat(path.join(root, file))).isFile()) throw new Error(`Required Stage 1 file is missing: ${file}`);
}

const environment = new Map(
  (await readFile(path.join(root, '.env.example'), 'utf8')).split('\n').filter(Boolean).map((line) => {
    const separator = line.indexOf('=');
    return [line.slice(0, separator), line.slice(separator + 1)];
  }),
);
for (const [key, expected] of expectedIdentity) {
  if (environment.get(key) !== expected) throw new Error(`${key} violates the environment identity contract.`);
}
for (const key of secretKeys) {
  if (environment.get(key) !== '') throw new Error(`${key} must be empty in .env.example.`);
}

const excluded = new Set(['.git', '.next', 'node_modules', 'test-results', 'playwright-report']);
async function rejectSymlinks(directory) {
  for (const entry of await readdir(directory, { withFileTypes: true })) {
    if (excluded.has(entry.name)) continue;
    const target = path.join(directory, entry.name);
    const metadata = await lstat(target);
    if (metadata.isSymbolicLink()) throw new Error(`Stage 1 forbids repository symlinks: ${path.relative(root, target)}`);
    if (metadata.isDirectory()) await rejectSymlinks(target);
  }
}
await rejectSymlinks(root);

const fiveLayers = [
  'The Stability Triad Model™',
  'Dual-Rhythm Architecture™ Canvas™',
  'Organizational Sync-Stability Index™ (The OSS Index™)',
  'Rhythm Strategy Curve™',
  'Narrative Thread™',
];
function assertOrdered(body, label) {
  let position = -1;
  for (const layer of fiveLayers) {
    const next = body.indexOf(layer, position + 1);
    if (next < 0) throw new Error(`${label} is missing canonical layer: ${layer}`);
    if (next <= position) throw new Error(`${label} violates the canonical five-layer order.`);
    position = next;
  }
}
const canonicalSkill = await readFile(path.join(root, 'skills/dra-canonical/SKILL.md'), 'utf8');
const runtimeSkill = await readFile(path.join(root, 'skills/dra-runtime/SKILL.md'), 'utf8');
const uiSkill = await readFile(path.join(root, 'skills/dra-ui/SKILL.md'), 'utf8');
assertOrdered(canonicalSkill.slice(canonicalSkill.indexOf('CANONICAL FIVE-LAYER CLOSED LOOP')), 'Canonical skill');
const dashboardOrder = runtimeSkill.slice(runtimeSkill.indexOf('DASHBOARD RENDER ORDER'), runtimeSkill.indexOf('REPORT GENERATION FLOW'));
assertOrdered(dashboardOrder, 'Runtime dashboard order');
assertOrdered(uiSkill.slice(uiSkill.indexOf('FIVE-LAYER VISUALIZATION RULE')), 'UI skill');

console.log('Stage 1 repository, remote, environment, required-file, symlink and five-layer-order gates passed.');
