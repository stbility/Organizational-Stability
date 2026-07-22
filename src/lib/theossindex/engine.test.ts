import { describe, expect, it } from 'vitest';
import { calculateTrend, detectHplr, riskZoneFor, runTheOSSIndex } from './index';

const now = () => new Date('2026-07-22T00:00:00.000Z');

describe('TheOSSIndex engine v1', () => {
  it('executes the only canonical formula', () => {
    const output = runTheOSSIndex({ er: 80, pr: 80, ri: 80, a: 0 }, now);
    expect(output.ssc).toBeCloseTo(80);
    expect(output.theossindex).toBeCloseTo(80);
    expect(output.riskZone).toBe('Structural Advantage');
  });
  it('applies the acceleration denominator', () =>
    expect(runTheOSSIndex({ er: 80, pr: 80, ri: 80, a: 100 }, now).theossindex).toBeCloseTo(40));
  it.each([
    [0, 'Structural Instability'],
    [35, 'Destabilization Risk'],
    [50, 'Fragile Balance'],
    [65, 'Controlled Stability'],
    [80, 'Structural Advantage'],
    [100, 'Structural Advantage'],
  ] as const)('maps risk boundary %s to %s', (score, zone) =>
    expect(riskZoneFor(score)).toBe(zone),
  );
  it('detects HPLR only beyond every strict threshold', () => {
    expect(detectHplr({ er: 76, pr: 71, ri: 54, a: 71 })).toHaveLength(1);
    expect(detectHplr({ er: 75, pr: 71, ri: 54, a: 71 })).toHaveLength(0);
    expect(detectHplr({ er: 76, pr: 70, ri: 54, a: 71 })).toHaveLength(0);
    expect(detectHplr({ er: 76, pr: 71, ri: 55, a: 71 })).toHaveLength(0);
    expect(detectHplr({ er: 76, pr: 71, ri: 54, a: 70 })).toHaveLength(0);
  });
  it('uses strict trend thresholds', () => {
    expect(calculateTrend(100, 92).alertLevel).toBeNull();
    expect(calculateTrend(100, 91).alertLevel).toBe('yellow');
    expect(calculateTrend(100, 85).alertLevel).toBe('yellow');
    expect(calculateTrend(100, 84).alertLevel).toBe('red');
  });
  it('handles a zero baseline without division by zero', () =>
    expect(calculateTrend(0, 0).relativeDeclinePercent).toBe(0));
  it.each([
    null,
    { er: 80, pr: 80, ri: 80, a: Number.NaN },
    { er: -1, pr: 80, ri: 80, a: 20 },
    { er: 80, pr: 80, ri: 80, a: 101 },
    { er: 80, pr: 80, ri: 80, a: 20, foo: 1 },
  ])('rejects invalid or noncanonical input %#', (input) =>
    expect(() => runTheOSSIndex(input, now)).toThrow(/Validation Error|Unsupported variables/),
  );
});
