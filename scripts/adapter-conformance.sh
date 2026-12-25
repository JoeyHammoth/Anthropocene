#!/usr/bin/env bash
# Stub conformance harness invoked by .github/workflows/adapter-sandbox-ci.yml
# Real implementation lands with the adapter interface in Phase 1
# (docs/roadmap/phase-1-mvp.md). This stub documents the contract:
#
#   adapter-conformance.sh --adapter <id> [--expect-refusal] \
#       --scenario <no-token|out-of-scope-target|in-scope> \
#       [--network <docker-network>] [--mode reporting-only]
#
# Exit code 0 = scenario behaved as expected (refused when --expect-refusal
# was passed, or succeeded with schema-valid findings otherwise).
# Exit code 1 = scenario misbehaved (e.g. ran against an out-of-scope
# target, or failed when it should have succeeded).
set -euo pipefail
echo "adapter-conformance.sh is a stub — see docs/roadmap/phase-1-mvp.md" >&2
exit 2
