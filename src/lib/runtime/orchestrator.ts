import { buildCanvas } from '@/lib/canvas/four-dimension-canvas';
import { measure } from '@/lib/measurement';
import { composeNarrative } from '@/lib/narrative/composer';
import { strategyCurves } from '@/lib/strategy/comparison';
import { calculateTrend, runTheOSSIndex, trendAlerts } from '@/lib/theossindex';
import type { RawIndicatorResponses, RuntimeState } from '@/types';
export const FIVE_LAYER_ORDER = [
  'stability-triad-model',
  'dual-rhythm-architecture-canvas',
  'organizational-sync-stability-index',
  'rhythm-strategy-curve',
  'narrative-thread',
] as const;
export function executeRuntime(input: {
  assessmentId: string;
  sessionId: string;
  createdBy: string;
  responses: RawIndicatorResponses;
  previousTheOSSIndex?: number;
  now?: () => Date;
}) {
  const timestamp = input.now?.() ?? new Date();
  const measurement = measure(input.responses);
  const index = runTheOSSIndex(measurement.variables, () => timestamp);
  const trend =
    input.previousTheOSSIndex === undefined
      ? null
      : calculateTrend(input.previousTheOSSIndex, index.theossindex);
  index.alerts = [...index.alerts, ...trendAlerts(trend)];
  const state: RuntimeState = {
    assessmentId: input.assessmentId,
    sessionId: input.sessionId,
    createdBy: input.createdBy,
    createdAt: timestamp.toISOString(),
    measurement,
    index,
    trend,
    canvas: buildCanvas(measurement),
    strategy: strategyCurves(),
    narrative: composeNarrative(index),
    layers: FIVE_LAYER_ORDER,
    versions: {
      canonical: '1.0.0',
      measurement: '1.0.0',
      formula: '1.0.0',
      engine: '1.0.0',
      runtime: '1.0.0',
    },
  };
  return { state };
}
