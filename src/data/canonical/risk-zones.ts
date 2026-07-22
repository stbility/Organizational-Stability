import type { RiskZone } from '@/types';
export function riskZoneFor(score: number): RiskZone {
  if (score >= 80) return 'Structural Advantage';
  if (score >= 65) return 'Controlled Stability';
  if (score >= 50) return 'Fragile Balance';
  if (score >= 35) return 'Destabilization Risk';
  return 'Structural Instability';
}
