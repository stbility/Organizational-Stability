import { riskZoneFor } from '@/data/canonical/risk-zones';
import type { TheOSSIndexOutput } from '@/types';
import { calculateTheOSSIndex, structuralStabilityCore } from './formula';
import { detectHplr } from './hplr-engine';
import { validateVariables } from './validation';
export function runTheOSSIndex(input:unknown, now=()=>new Date()):TheOSSIndexOutput { validateVariables(input); const ssc=structuralStabilityCore(input); const theossindex=calculateTheOSSIndex(input); return {...input,ssc,theossindex,riskZone:riskZoneFor(theossindex),alerts:detectHplr(input),formulaVersion:'1.0.0',engineVersion:'1.0.0',calculatedAt:now().toISOString()}; }
