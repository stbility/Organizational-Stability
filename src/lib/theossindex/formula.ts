import type { CanonicalVariables } from '@/types';
export function structuralStabilityCore({er,pr,ri}:CanonicalVariables){ return Math.cbrt(er*pr*ri); }
export function calculateTheOSSIndex(variables:CanonicalVariables){ return structuralStabilityCore(variables)/(1+variables.a/100); }
