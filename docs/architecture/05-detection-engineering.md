# Detection Engineering

Every confirmed finding should leave behind something permanent even
before it's patched: a way to recognize the technique again. This is
the module that turns red-team output into blue-team assets, and the
module specifically responsible for recognizing *agentic attackers*
using the same frameworks this project orchestrates defensively.

## Two input streams

### 1. From Anthropocene's own engagements

When a finding is confirmed, the detection-engineering module generates:

- A **Sigma rule** describing the log pattern that would indicate this
  technique being used against this asset class (Sigma is
  backend-agnostic and converts to most major SIEM query languages).
- A **canary artifact** where relevant (e.g., a planted credential or
  token shaped like the one that was found exposed), so a real attacker
  reusing the same path trips an alert.
- A note in the exploration graph linking the detection rule back to
  the finding that produced it, so "detections per finding" is a
  trackable metric.

### 2. From published threat intelligence (the "know your attacker" feed)

A scheduled ingestion job pulls public advisories — CISA alerts, FBI
FLASH/PSA bulletins, and vendor threat-intel posts (Microsoft, Google
GTIG, CrowdStrike) — specifically about agentic offensive frameworks,
and converts documented indicators into live rules:

- **Network indicators**: known user-agent strings (e.g., frameworks
  have shipped literal, trivially-renamed identifiers like
  `artex-pentest/1.0` or `HexStrike-HTTP-Framework/1.0` in real
  intrusions), known C2/staging infrastructure patterns.
- **Behavioral indicators**: the burst-timing pattern GTIG and
  independent researchers have both noted — agentic frameworks acting
  in rapid bursts (reported as low as two-to-25-second intervals)
  because they don't pace themselves like a human operator would. This
  is far more durable than a user-agent string, which a fork can change
  trivially.
- **Volumetric indicators**: unusually high request/API-call volume in
  a short window against a single target, consistent with the "machine
  speed" operating mode these advisories describe.

A rule's provenance (which advisory it came from, published date, and
whether it's identifier-based or behavior-based) is always retained —
identifier-based rules decay fast as frameworks are renamed/forked;
behavior-based rules are the ones worth investing detection-engineering
time in.

## Why behavioral detection matters more than IOC matching here

Static IOCs (user agents, hashes, IPs) from any single framework have a
short half-life — forks rename things trivially, and the underlying
frameworks themselves get replaced. The GTIG assessment is that these
tools currently **trade stealth for velocity**: they generate forensic
noise that is detectable *because* of how they operate, not just what
they're branded as. Anthropocene's detection module should weight
behavioral/volumetric rules (cadence, parallelism, blast radius per unit
time) over brittle identifier matching, and should flag when a rule is
identifier-only so teams know it needs a companion behavioral rule.

## Deception integration

Honeypot adapters (decoy services modeled on published examples of
researchers luring agentic pentest tools into a monitored environment)
are a first-class adapter category, not a bolt-on. Confirmed interaction
with a honeypot is treated as a high-confidence finding in its own
right and feeds directly into both the network/behavioral indicator
feed above and an incident-response alert.

## Output formats

- Sigma rules (`.yml`), convertible via `sigma-cli`/`pySigma` to Splunk,
  Elastic, Microsoft Sentinel, and others.
- Raw ES|QL / SPL / KQL snippets for teams who want to skip the Sigma
  conversion step.
- STIX 2.1 bundles for threat-intel platform ingestion.

## Feedback loop closure

Every detection rule is itself tagged with the engagement or advisory
that produced it, and dashboarded against real alert volume once
deployed — a rule that never fires in a year is a candidate for review
or retirement, and a rule that fires constantly with no true positives
needs tuning. This keeps the detection corpus from growing stale, which
is the most common failure mode of detection-engineering programs.
