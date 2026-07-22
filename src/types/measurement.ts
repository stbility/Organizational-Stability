import type { CanonicalVariable, CanonicalVariables } from './canonical';

export type RawLikertValue = 1 | 2 | 3 | 4 | 5;
export type IndicatorDirection = 'stability_positive' | 'risk_negative' | 'acceleration_intensity';
export type IndicatorId =
  | 'er_initiative_load_density' | 'er_cross_functional_synchronization' | 'er_decision_cycle_compression' | 'er_strategy_execution_alignment' | 'er_initiative_abandonment'
  | 'pr_resource_elasticity' | 'pr_leadership_escalation' | 'pr_decision_bottleneck' | 'pr_workload_volatility' | 'pr_priority_fluctuation'
  | 'ri_burnout_risk' | 'ri_recovery_cycle' | 'ri_executive_turnover_probability' | 'ri_cognitive_overload' | 'ri_fatigue_accumulation'
  | 'a_revenue_growth_velocity' | 'a_ai_integration_velocity' | 'a_initiative_expansion' | 'a_market_volatility_exposure' | 'a_decision_density_growth';
export interface IndicatorDefinition { id: IndicatorId; label: string; dimension: CanonicalVariable; direction: IndicatorDirection; weight: number; order: number; }
export type RawIndicatorResponses = Record<IndicatorId, RawLikertValue>;
export type NormalizedIndicatorResponses = Record<IndicatorId, number>;
export interface MeasurementResult { raw: RawIndicatorResponses; normalized: NormalizedIndicatorResponses; variables: CanonicalVariables; measurementVersion: '1.0.0'; }
