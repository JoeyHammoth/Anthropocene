# Hard example: Label-scoped engagement on Google Cloud

**Scenario:** A platform team wants to authorize scanning of
*only* resources labeled `env:staging` within a specific GCP folder —
nothing in `env:prod`, even by accident.

## Walkthrough

1. **Query, don't trust.** Before signing a token, the organization's
   token-issuance integration queries Cloud Asset Inventory
   (`docs/integrations/gcp.md`) for every resource matching
   `labels.env=staging` under the target folder, and resolves that to a
   concrete list of resource identifiers at signing time.
2. **Bind the token to that resolved list**, not to the label itself —
   this matters: if someone relabels a prod resource to `env:staging`
   *after* the token is issued, the token (already signed against a
   point-in-time resolved list) does not automatically expand to cover
   it. Re-resolution requires re-issuing a token, which is intentional
   per the authorization layer's "no mid-run scope widening" principle
   (`docs/architecture/01-authorization-layer.md`).
3. **Run.** Nuclei/ZAP adapters execute against exactly the resolved
   target list, with the network egress proxy enforcing that list
   regardless of what DNS or labels claim at scan time.
4. **Push findings to SCC**, scoped to the same folder, so the platform
   team's existing SCC filters (already folder-scoped) show
   Anthropocene's findings without any new configuration.

## What this demonstrates for the GitHub Pages demo

This is the use case to show as the **authorization-layer gap, closed**
— the clearest illustration of
`docs/architecture/01-authorization-layer.md`'s admitted limitation
("cannot verify real-world ownership... on its own") being addressed in
practice by tying token issuance to a cloud provider's own asset
metadata, with a concrete "what if someone relabels mid-engagement"
edge case walked through explicitly.
