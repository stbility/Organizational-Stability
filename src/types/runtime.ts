import type { IndicatorDefinition, MeasurementResult, RawLikertValue } from './measurement';
import type { TheOSSIndexOutput, TrendResult } from './theossindex';
import type { CanonicalVariable } from './canonical';

export interface RuntimeCanvasDimension {
  id: CanonicalVariable;
  name: string;
  label: string;
  description: string;
  score: number;
  indicators: Array<IndicatorDefinition & { raw: RawLikertValue; normalized: number }>;
}
export interface RuntimeStrategyPoint {
  intensity: number;
  stability: number;
}
export interface RuntimeStrategyComparison {
  traditional: RuntimeStrategyPoint[];
  dualRhythm: RuntimeStrategyPoint[];
}
export interface RuntimeNarrative {
  imbalance: string;
  repair: string;
  stabilization: string;
}
export interface RuntimeState {
  assessmentId: string;
  sessionId: string;
  createdBy: string;
  createdAt: string;
  measurement: MeasurementResult;
  index: TheOSSIndexOutput;
  trend: TrendResult | null;
  canvas: RuntimeCanvasDimension[];
  strategy: RuntimeStrategyComparison;
  narrative: RuntimeNarrative;
  layers: readonly [
    'stability-triad-model',
    'dual-rhythm-architecture-canvas',
    'organizational-sync-stability-index',
    'rhythm-strategy-curve',
    'narrative-thread',
  ];
  versions: {
    canonical: '1.0.0';
    measurement: '1.0.0';
    formula: '1.0.0';
    engine: '1.0.0';
    runtime: '1.0.0';
  };
}
