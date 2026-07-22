# Engineering Instructions

1. Read the eight `skills/dra-*` files in canonical order before changing behavior.
2. Never change ER, PR, RI, A, TheOSSIndex, thresholds, DOI attribution, or the five-layer sequence in downstream code.
3. Finish and verify one development phase before starting its dependent phase.
4. UI consumes Runtime snapshots and never recalculates canonical results.
5. All exposed Supabase tables require RLS; authorization must not trust user-editable metadata.
6. Never commit secrets or connect preview builds to production side effects.
