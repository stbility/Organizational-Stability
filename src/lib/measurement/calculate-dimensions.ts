import { INDICATORS, INDICATOR_IDS } from '@/data/canonical/indicators';
import type { CanonicalVariables, MeasurementResult, NormalizedIndicatorResponses, RawIndicatorResponses } from '@/types';
import { normalizeIndicator } from './normalize';

export class MeasurementValidationError extends Error { constructor(public errors: string[]) { super(`Measurement Validation Error: ${errors.join(' ')}`); } }
export function validateResponses(input: unknown): asserts input is RawIndicatorResponses {
  if (!input || typeof input !== 'object' || Array.isArray(input)) throw new MeasurementValidationError(['Responses must be an object.']);
  const values = input as Record<string, unknown>; const errors: string[] = [];
  for (const id of INDICATOR_IDS) if (!Number.isInteger(values[id]) || Number(values[id]) < 1 || Number(values[id]) > 5) errors.push(`${id} must be an integer from 1 to 5.`);
  const extras = Object.keys(values).filter((id) => !INDICATOR_IDS.includes(id as never));
  if (extras.length) errors.push(`Unsupported indicators: ${extras.sort().join(', ')}.`);
  if (errors.length) throw new MeasurementValidationError(errors);
}
export function measure(input: unknown): MeasurementResult {
  validateResponses(input); const normalized = {} as NormalizedIndicatorResponses; const variables: CanonicalVariables = { er:0, pr:0, ri:0, a:0 };
  for (const indicator of INDICATORS) { const value = normalizeIndicator(input[indicator.id], indicator.direction); normalized[indicator.id] = value; variables[indicator.dimension] += value * indicator.weight; }
  return { raw:{...input}, normalized, variables, measurementVersion:'1.0.0' };
}
