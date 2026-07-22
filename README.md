# Organizational-Stability

Production implementation of **Dual-Rhythm Architecture™ — Total Visual System™** and **The Structural Leadership Control System (Paradigm Edition)**.

> AI provides computation. Humans provide rhythm. Stability is not a function of output volume. It is a function of rhythm integration.

## Infrastructure

- Supabase project: `gjcrufvbypakgayvsjrj`
- Vercel project: `Organizational-Stability`
- Production domain: `organizationalsyncstability.com`
- Transactional mail domain: `mail.organizationalsyncstability.com`

## Required delivery gate

Each phase must pass `pnpm check` before dependent work begins. Database work additionally requires a clean local Supabase reset and RLS tests. Production promotion requires all eight end-to-end flows.

Stage 1 is independently verified with `pnpm check:phase1`. Its signed-off scope is recorded in `docs/21_STAGE_1_DELIVERY.md`; later-stage implementation is not part of the Stage 1 delivery commit.

## Canonical authority

Read `skills/dra-canonical/SKILL.md` through `skills/dra-deployment/SKILL.md` in order. Formula, variable names, thresholds, attribution, namespaces, and five-layer order are immutable.
