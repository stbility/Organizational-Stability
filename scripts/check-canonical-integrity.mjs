import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';

const files = [
  'skills/dra-canonical/SKILL.md',
  'skills/dra-engine/SKILL.md',
  'skills/dra-runtime/SKILL.md',
  'skills/dra-api/SKILL.md',
  'skills/dra-data/SKILL.md',
  'skills/dra-agent/SKILL.md',
  'skills/dra-ui/SKILL.md',
  'skills/dra-deployment/SKILL.md',
];

const expectedLines = (await readFile('docs/evidence/canonical-checksums.sha256', 'utf8')).trim().split('\n');
const expected = new Map(expectedLines.map((line) => { const [digest, file] = line.split(/\s+/); return [file, digest]; }));

for (const file of files) {
  const body = await readFile(file);
  const digest = createHash('sha256').update(body).digest('hex');
  if (!body.length) throw new Error(`${file} is empty`);
  if (expected.get(file) !== digest) throw new Error(`${file} failed canonical checksum verification`);
  console.log(`${digest}  ${file}`);
}
