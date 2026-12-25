# Phase 5 — Threat Intelligence + Detection

**Goal:** the "defend against agentic attackers specifically" half of
the project's purpose, built out in full.

## Deliverables

- [ ] Advisory ingestion pipeline: scheduled jobs that pull CISA alerts,
      FBI FLASH/PSA bulletins, and public vendor threat-intel posts
      (Microsoft, Google GTIG, CrowdStrike, etc.) about agentic
      offensive frameworks, with a human-reviewed step before any
      extracted indicator becomes a live rule (avoid blindly trusting
      scraped content as instructions — treat advisory text as data to
      parse, not commands to execute).
- [ ] Behavioral AOF fingerprinting: cadence/burst-timing and volumetric
      detectors as described in `docs/architecture/05-detection-engineering.md`,
      validated against the project's own agentic adapter traffic
      (Phase 3) as a built-in "known agentic" baseline.
- [ ] Honeypot/deception adapter: decoy services that log and alert on
      any interaction, feeding directly into the same finding pipeline
      as every other adapter (a honeypot hit is just a very
      high-confidence finding).
- [ ] Canary token management: issue, track, and alert on planted
      credentials/tokens across common surfaces (cloud keys, git
      secrets).
- [ ] STIX 2.1 export for the whole detection corpus, for teams that
      want to feed it into an existing threat-intel platform.

## Acceptance criteria for `v0.5.0`

Given a real published advisory about a named agentic offensive
framework, the ingestion pipeline produces at least one behavioral
Sigma rule and one identifier-based rule (correctly labeled by
provenance and expected half-life) without manual rule-writing.
