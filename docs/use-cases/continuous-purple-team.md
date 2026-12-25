# Use case: Continuous, closed-loop purple teaming

**Who this is for:** teams past the "occasional scan" stage who want
the full loop — simulate, detect, fix, re-verify — running continuously
against a defined scope, the scenario this whole project is designed
around.

## Flow

1. A standing, auto-renewed token (short-lived, reissued hourly by your
   token-issuance integration — see
   `docs/guides/authorization-tokens.md`) scopes a defined asset set,
   `allowed_adapters: [nuclei, zap, caldera]`, reporting-only.
2. The orchestrator runs adapters on a rolling schedule, prioritizing
   assets flagged by the asset graph's coverage query as "untested
   recently" or "changed since last test" (new deploy, new DNS record).
3. Every confirmed finding triggers both:
   - a remediation proposal (Phase 4+, `docs/architecture/04-remediation-loop.md`)
   - a detection rule (`docs/architecture/05-detection-engineering.md`)
4. Dashboards track: mean time-to-finding, mean time-to-remediation,
   detection-rule coverage growth, and — critically — whether your own
   SOC's existing tooling actually fired on the behavioral indicators
   Anthropocene generated. That last check is the real test of whether
   the loop is closing.

## This is the scenario that justifies the agentic-adapter risk

Everything in `docs/architecture/02-adapter-layer.md`'s sandboxing and
`docs/roadmap/phase-3-agentic-adapters.md`'s staged rollout exists so
that *this* use case — an agentic pentest adapter running continuously,
unattended, against your own infrastructure — is something you can
actually trust to run on a schedule rather than only under direct human
supervision for a one-off engagement.
