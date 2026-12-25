# Use case: Scheduled full-repository and infrastructure audit

**Who this is for:** security teams who want a weekly deep pass beyond
what a per-PR diff scan catches — full-repo static analysis plus a
scoped scan of staging infrastructure.

## Setup

1. Issue a weekly-rotated token scoped to your staging environment's
   hostnames/CIDRs plus the repository, `allowed_adapters: [nuclei, zap]`,
   `max_budget.wall_clock_minutes: 180`.
2. Schedule via GitHub Actions `on: schedule` (cron) calling
   `anthropocene scan run` for each adapter, aggregating results into one
   report.
3. Route findings into your ticketing system via
   `anthropocene findings export --format ocsf | your-ticketing-importer`.

## Why weekly, not per-PR

Full-repo and infrastructure scans cost more time and budget than a
diff-scoped PR check (see `docs/architecture/03-shared-state-graph.md`
on coverage queries — this is exactly the "which assets have never been
tested" gap a per-PR scan can't close). Running it on a schedule, with
its own token and budget, keeps the two use cases from competing for
the same resources or scope.

## Extending to Caldera-based emulation

Once Phase 2 ships (`docs/roadmap/phase-2-emulation-integration.md`),
add `caldera` to `allowed_adapters` and this same scheduled job
becomes a recurring ATT&CK-mapped purple-team exercise, with coverage
tracked in `docs/compliance/mitre-attack-mapping.md`'s format.
