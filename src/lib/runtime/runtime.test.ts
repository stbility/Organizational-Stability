import { describe, expect, it, vi } from 'vitest';
import { INDICATORS } from '@/data/canonical/indicators';
import { executeRuntime, FIVE_LAYER_ORDER } from './index';
import type { RawIndicatorResponses } from '@/types';

const responses = Object.fromEntries(
  INDICATORS.map((indicator) => [indicator.id, 3]),
) as RawIndicatorResponses;

describe('runtime closed loop', () => {
  it('creates one synchronized five-layer live system state', () => {
    const result = executeRuntime({
      assessmentId: 'a',
      sessionId: 's',
      createdBy: 'u',
      responses,
      now: () => new Date('2026-07-22T00:00:00Z'),
    });
    expect(Object.keys(result)).toEqual(['state']);
    expect(result.state.layers).toEqual(FIVE_LAYER_ORDER);
    expect(result.state.canvas).toHaveLength(4);
    expect(result.state.canvas.flatMap((dimension) => dimension.indicators)).toHaveLength(20);
    expect(result.state.strategy.traditional).toHaveLength(6);
    expect(result.state.narrative.imbalance).toContain('weakest');
  });

  it('uses one timestamp across the synchronized runtime state', () => {
    const now = vi.fn(() => new Date('2026-07-22T00:00:00Z'));
    const { state } = executeRuntime({
      assessmentId: 'a',
      sessionId: 's',
      createdBy: 'u',
      responses,
      now,
    });
    expect(now).toHaveBeenCalledTimes(1);
    expect(state.createdAt).toBe(state.index.calculatedAt);
  });

  it('appends trend governance alerts inside the same live state', () => {
    const { state } = executeRuntime({
      assessmentId: 'a',
      sessionId: 's',
      createdBy: 'u',
      responses,
      previousTheOSSIndex: 80,
      now: () => new Date('2026-07-22T00:00:00Z'),
    });
    expect(state.trend).not.toBeNull();
    expect(state.index.alerts.some((alert) => alert.type === 'trend')).toBe(true);
  });
});
