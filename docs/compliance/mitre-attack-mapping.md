# MITRE ATT&CK Mapping

Anthropocene findings carry an optional `attack_technique` field (see
`docs/architecture/schemas/finding.schema.json`) populated whenever an
adapter can confidently map its output to a technique or sub-technique
ID. This is populated natively by the Caldera adapter
(`docs/roadmap/phase-2-emulation-integration.md`) and inferred
heuristically by other adapters where possible.

## Why this matters for this project specifically

Two uses, not one:

1. **Coverage reporting** — "which ATT&CK techniques have we actually
   tested against, across which assets, and when." This is the basis
   for `docs/compliance/soc2-evidence.md`-style exports.
2. **Recognizing agentic attackers in your own telemetry** — CISA and
   Google GTIG's reporting on ARTEX, CAIRN, PentAGI, HexStrike, and
   CyberStrikeAI describes known technique chains (initial access via
   exposed credentials/n-day exploitation, automated reconnaissance,
   LLM-generated single-use payloads, rapid lateral movement). Mapping
   your own detection rules (`docs/architecture/05-detection-engineering.md`)
   to the same technique IDs those frameworks exercise lets you
   directly compare "what an agentic attacker would do here" against
   "what Anthropocene's own emulation covered here."

## Example coverage table (illustrative — generated per deployment)

| Tactic | Representative technique | Tested by | Detection rule(s) |
|---|---|---|---|
| Reconnaissance | T1595 — Active Scanning | Nuclei, PentAGI adapter | `sigma/recon-burst-scan.yml` |
| Initial Access | T1190 — Exploit Public-Facing Application | ZAP, Caldera | `sigma/exploit-attempt-webapp.yml` |
| Execution | T1059 — Command and Scripting Interpreter | Caldera | `sigma/unusual-process-burst.yml` |
| Credential Access | T1552 — Unsecured Credentials | Nuclei (secret-scan templates) | `sigma/exposed-secret-access.yml` |
| Exfiltration | T1567 — Exfiltration Over Web Service | PentAGI adapter (reporting-only simulation) | `sigma/large-outbound-transfer.yml` |

This table is meant to be generated from real engagement data
(`anthropocene findings export --format ocsf` aggregated by technique),
not maintained by hand — treat this as the target shape.

## Caveats

- Technique mapping quality depends entirely on adapter quality; an
  adapter that doesn't natively report technique IDs gets a best-effort
  heuristic tag, and that should be visible in the exported report, not
  silently presented with the same confidence as Caldera's native
  mapping.
- ATT&CK coverage is a useful proxy for thoroughness, not a guarantee of
  security — a clean coverage table does not mean no vulnerabilities
  exist, only that the tested techniques didn't find any.
