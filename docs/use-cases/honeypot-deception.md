# Use case: Deception as an early-warning system for agentic attackers

**Who this is for:** teams who want a high-confidence, low-noise signal
specifically for the agentic offensive frameworks named in the November
2026 CISA/Canadian Cyber Centre advisory, rather than relying only on
perimeter detection.

## Setup

1. Deploy the honeypot adapter (`docs/roadmap/phase-5-threat-intel.md`)
   as a set of decoy services on your network, modeled on the
   deliberately-vulnerable, monitored-environment pattern published
   security researchers have used to lure agentic pentest tools (e.g.,
   ArtexPot-style decoys).
2. Any interaction is, by construction, unauthorized — nothing
   legitimate should ever touch a honeypot — so it's treated as a
   confirmed, maximum-confidence finding immediately, skipping the
   usual confirm/triage step other adapters' findings go through.
3. The interaction's network and timing signature feeds directly into
   the behavioral-fingerprinting rules in
   `docs/architecture/05-detection-engineering.md`, so a hit against the
   honeypot can automatically sharpen detection rules for your *real*
   production assets.

## Why this complements, not replaces, the other adapters

Honeypots tell you when something is already probing you; the
simulate-and-remediate loop (`continuous-purple-team.md`) tells you
what an attacker *would* find if they got that far. Running both means
a honeypot hit can be cross-referenced against your own coverage data:
"did our own continuous scanning already flag and fix the real version
of whatever this decoy was pretending to be."
