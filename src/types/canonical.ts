export const CANONICAL_VARIABLES = ['er', 'pr', 'ri', 'a'] as const;
export type CanonicalVariable = (typeof CANONICAL_VARIABLES)[number];
export type CanonicalVariables = Record<CanonicalVariable, number>;

export const RISK_ZONES = ['Structural Instability','Destabilization Risk','Fragile Balance','Controlled Stability','Structural Advantage'] as const;
export type RiskZone = (typeof RISK_ZONES)[number];
export type AlertLevel = 'yellow' | 'red';
export interface GovernanceAlert { type: 'hplr' | 'trend' | 'nonlinear'; level: AlertLevel; message: string; }
