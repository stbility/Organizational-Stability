import { describe, expect, it } from 'vitest';
import { INDICATORS } from '@/data/canonical/indicators';
import { measure, normalizeIndicator } from './index';

const responses = Object.fromEntries(INDICATORS.map((indicator) => [indicator.id, 3]));

describe('measurement v1', () => {
  it('has exactly five weighted indicators per canonical dimension', () => {
    for (const dimension of ['er', 'pr', 'ri', 'a']) {
      const list = INDICATORS.filter((item) => item.dimension === dimension);
      expect(list).toHaveLength(5);
      expect(list.reduce((sum, item) => sum + item.weight, 0)).toBeCloseTo(1);
    }
  });
  it('normalizes direction correctly', () => {
    expect(normalizeIndicator(5, 'stability_positive')).toBe(100);
    expect(normalizeIndicator(5, 'risk_negative')).toBe(0);
    expect(normalizeIndicator(5, 'acceleration_intensity')).toBe(100);
  });
  it('produces four 50 scores for neutral responses', () =>
    expect(measure(responses).variables).toEqual({ er: 50, pr: 50, ri: 50, a: 50 }));
  it.each([
    {},
    { ...responses, unexpected: 3 },
    { ...responses, [INDICATORS[0].id]: 0 },
    { ...responses, [INDICATORS[0].id]: 2.5 },
  ])('rejects incomplete, extra or non-Likert responses %#', (input) =>
    expect(() => measure(input)).toThrow(/Measurement Validation Error/),
  );
});
