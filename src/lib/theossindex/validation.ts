import type { CanonicalVariables } from '@/types';
export class TheOSSIndexValidationError extends Error { constructor(public errors: string[]) { super(`TheOSSIndex Validation Error: ${errors.join(' ')}`); } }
export function validateVariables(input: unknown): asserts input is CanonicalVariables {
  if (!input || typeof input !== 'object' || Array.isArray(input)) throw new TheOSSIndexValidationError(['Variables must be an object.']);
  const values = input as Record<string, unknown>; const canonical = ['er','pr','ri','a']; const errors:string[]=[];
  for (const key of canonical) if (typeof values[key] !== 'number' || !Number.isFinite(values[key]) || Number(values[key]) < 0 || Number(values[key]) > 100) errors.push(`${key} must be a finite number from 0 to 100.`);
  const extras=Object.keys(values).filter((key)=>!canonical.includes(key)); if(extras.length) errors.push(`Unsupported variables: ${extras.sort().join(', ')}.`);
  if(errors.length) throw new TheOSSIndexValidationError(errors);
}
