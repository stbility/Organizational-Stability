import type { IndicatorDirection, RawLikertValue } from '@/types';
export function normalizeIndicator(raw: RawLikertValue, direction: IndicatorDirection) { return direction === 'risk_negative' ? (5 - raw) * 25 : (raw - 1) * 25; }
