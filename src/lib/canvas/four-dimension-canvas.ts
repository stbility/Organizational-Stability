import { DIMENSIONS } from '@/data/canonical/dimensions';
import { INDICATORS } from '@/data/canonical/indicators';
import type { MeasurementResult } from '@/types';
export function buildCanvas(measurement:MeasurementResult){ return DIMENSIONS.map((dimension)=>({ ...dimension, label:dimension.name, score:measurement.variables[dimension.id], indicators:INDICATORS.filter((indicator)=>indicator.dimension===dimension.id).map((indicator)=>({...indicator,raw:measurement.raw[indicator.id],normalized:measurement.normalized[indicator.id]})) })); }
