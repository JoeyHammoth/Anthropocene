# Hard example: From ATT&CK emulation to live Sentinel detections

**Scenario:** A security team runs quarterly ATT&CK-mapped purple-team
exercises and wants every exercise to leave behind live Microsoft
Sentinel analytics rules, not just a PDF report.

## Walkthrough

1. **Inventory.** The Azure connector (`docs/integrations/azure.md`)
   pulls subscription-wide resource inventory via Azure Resource Graph,
   seeding the asset graph.
2. **Emulate.** The Caldera adapter (`docs/roadmap/phase-2-emulation-integration.md`)
   runs a defined ATT&CK operation against enrolled hosts in scope,
   under a token restricted to `allowed_modes: ["reporting-only"]` and
   a defined maintenance window (`rules_of_engagement.business_hours_only`).
3. **Generate detections.** Each technique Caldera successfully executed
   without being detected by existing tooling triggers the
   detection-engineering module (`docs/architecture/05-detection-engineering.md`)
   to emit a Sigma rule tagged with that technique's ATT&CK ID.
4. **Sync, don't just export.** The Azure connector converts each new
   Sigma rule to a Sentinel analytics rule via a standard Sigma-to-KQL
   backend and creates it directly in the team's Sentinel workspace —
   so "ran a purple-team exercise" measurably changes what the SOC's
   SIEM actually watches for, the same day.
5. **Close the loop.** The next quarter's exercise re-runs the same
   techniques; the coverage report
   (`docs/compliance/mitre-attack-mapping.md`) shows which previously
   "undetected" techniques are now caught — a real before/after metric.

## What this demonstrates for the GitHub Pages demo

This is the use case to show as the **detection-engineering payoff** —
most purple-team tooling stops at a report; this shows the same
exercise directly producing a new, live Sentinel rule, with a visible
before/after detection-coverage number.
