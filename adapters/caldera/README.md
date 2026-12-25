# Adapter: caldera

> Status: planned — see `docs/roadmap/` for which phase ships this.
> This directory holds the interface stub, Dockerfile, and conformance
> test target once implementation begins. Not yet implemented.

## What this wraps

Fill in once implementation starts: upstream project link, license,
version pinned, and a one-paragraph description of what it adds to
Anthropocene's adapter set.

## Conformance test target

`test-target/docker-compose.yml` will define a disposable, intentionally
vulnerable local target used by `.github/workflows/adapter-sandbox-ci.yml`.
Never points at a real or public host.

## Mode support

- [ ] `reporting-only` (required before merge)
- [ ] `live` (requires two-maintainer security review per `GOVERNANCE.md`)
