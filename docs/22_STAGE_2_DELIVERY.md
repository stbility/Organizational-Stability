# Stage 2 Delivery — Measurement, Engine, Runtime

## Delivery boundary

Stage 2 implements the deterministic calculation path only. It does not include persistence, APIs, billing, email, reports, portals, or deployment.

## Canonical execution path

1. The Measurement layer validates exactly 20 responses and maps five indicators to each of ER, PR, RI, and A.
2. SSC is calculated as `(ER × PR × RI)^(1/3)`.
3. The OSS Index™ is calculated as `SSC / (1 + A/100)`.
4. Risk zones are classified at the canonical boundaries 0, 35, 50, 65, and 80.
5. HPLR is evaluated independently using strict thresholds: `ER > 75 AND PR > 70 AND RI < 55 AND A > 70`.
6. Trend alerts use strict decline thresholds: Yellow above 8%; Red above 15%.
7. Runtime emits one synchronized live system state containing every dashboard layer. Each accepted input transition recomputes the complete state; UI code must not recompute canonical values.

## Runtime five-layer order

1. Stability Triad Model™ — conceptual formula and four-dimensional input state.
2. Dual-Rhythm Architecture™ Canvas™ — 20 Rhythm Modules mapped to ER, PR, RI, and A.
3. Organizational Sync-Stability™ Control System — The OSS Index™, risk state, trend, and alert state.
4. Rhythm Strategy Curve™ — versioned reference scenario comparing the traditional red curve with the Dual-Rhythm green curve; it is not a forecast.
5. Narrative Thread — System Imbalance → Repair → Stabilization.

## Gate

Run `pnpm check:phase2`. The Gate must pass canonical Stage 1 integrity checks, scoped strict TypeScript, scoped ESLint, and all Measurement / Engine / Runtime tests with zero errors.

The live dashboard state is distinct from immutable historical calculation records. Persistence may archive an execution record, but the operating control system itself is not presented as a static snapshot.

Stage 3 must not begin until this Gate passes against the exact Stage 2 commit.
