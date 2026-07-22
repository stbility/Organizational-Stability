import type { CanonicalVariables, GovernanceAlert, RiskZone } from './canonical';
export interface TheOSSIndexOutput extends CanonicalVariables { ssc: number; theossindex: number; riskZone: RiskZone; alerts: GovernanceAlert[]; formulaVersion: '1.0.0'; engineVersion: '1.0.0'; calculatedAt: string; }
export interface TrendResult { previous: number; current: number; relativeDeclinePercent: number; alertLevel: 'yellow' | 'red' | null; }
