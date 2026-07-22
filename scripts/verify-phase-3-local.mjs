import { execFileSync } from 'node:child_process';

const supabase = (...args) =>
  execFileSync('pnpm', ['exec', 'supabase', ...args], {
    cwd: process.cwd(),
    stdio: 'inherit',
  });

let started = false;
try {
  supabase('start', '-x', 'studio,imgproxy,edge-runtime,logflare,vector,supavisor');
  started = true;
  supabase('db', 'reset', '--local');
  supabase('test', 'db', '--local', 'supabase/tests');
  console.log('Stage 3 local Supabase reset and pgTAP gate passed.');
} finally {
  if (started) supabase('stop', '--no-backup');
}
