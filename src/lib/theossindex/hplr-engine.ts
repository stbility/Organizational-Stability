import { HPLR_THRESHOLDS } from '@/data/canonical/thresholds';
import type { CanonicalVariables, GovernanceAlert } from '@/types';
export function detectHplr(v:CanonicalVariables):GovernanceAlert[]{ return v.er>HPLR_THRESHOLDS.er&&v.pr>HPLR_THRESHOLDS.pr&&v.ri<HPLR_THRESHOLDS.ri&&v.a>HPLR_THRESHOLDS.a?[{type:'hplr',level:'red',message:'High Performance / Low Recovery Trap detected. Mandatory structural review required.'}]:[]; }
