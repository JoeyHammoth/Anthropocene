# Remediation Loop

The capability OSS-CRS proved out for fuzzing-discovered memory-safety
bugs, generalized to every finding type Anthropocene's adapters produce —
and, critically, gated by human review at the one step that matters.

## Pipeline

```
confirmed finding
      │
      ▼
┌─────────────────┐   code-level finding (SARIF, has a repo+commit ref)
│ route by type    ├──────────────────────────────┐
└─────────────────┘                               ▼
      │ infra/config finding                 ┌───────────────────┐
      ▼                                       │ Code patch agent  │
┌───────────────────┐                         │ (OSS-CRS-style:   │
│ Config/IaC patch   │                        │  generate diff,    │
│ agent (e.g. fix a  │                        │  apply, rebuild,   │
│ Terraform/K8s      │                        │  rerun tests)      │
│ misconfiguration)  │                        └─────────┬─────────┘
└─────────┬──────────┘                                  │
          │                                              │
          ▼                                              ▼
┌─────────────────────────────────────────────────────────────────┐
│ PATCH VALIDATION                                                  │
│ Apply the candidate patch in an isolated build; confirm the       │
│ original proof-of-vulnerability (PoV) no longer triggers; confirm │
│ existing tests still pass. Reject the patch if either fails.      │
└───────────────────────────┬───────────────────────────────────────┘
                            ▼
                 ┌─────────────────────┐
                 │ Open PR for human    │   ← nothing merges automatically,
                 │ review, with PoV,    │     ever, regardless of finding
                 │ patch rationale, and │     severity.
                 │ validation evidence  │
                 │ attached             │
                 └──────────┬───────────┘
                            ▼
                 ┌─────────────────────┐
                 │ On merge: re-run the │
                 │ originating adapter  │
                 │ scoped to just this  │
                 │ finding, to confirm  │
                 │ it's actually fixed  │
                 └─────────────────────┘
```

## Why nothing auto-merges

Three independent reasons, each sufficient on its own:

1. **Generated patches can be wrong in ways tests don't catch** — a
   patch that suppresses a symptom rather than fixing a cause, or that
   introduces a regression outside the test suite's coverage.
2. **A spoofed or adapter-forged "finding" must not be able to touch
   production code.** The sandbox contract (§`02-adapter-layer.md`)
   limits what a compromised adapter can report, but defense in depth
   means a human still looks at every diff before it lands.
3. **Change management and compliance** in most organizations require a
   human approver of record for production changes regardless of how
   the change was generated — see `docs/compliance/`.

## Patch validation detail

Reuses the validate-don't-trust pattern from OSS-CRS's patch pipeline:
apply the candidate patch to a disposable copy of the target, rebuild,
re-run the specific proof-of-vulnerability that confirmed the finding,
and re-run the existing test suite. A patch only reaches the PR stage
if both checks pass. The PR description includes the PoV, the diff, and
the validation run's output, so the human reviewer isn't starting from
scratch.

## Non-code findings

Not every finding is "add this line to this file." Infra/config
findings (an open S3 bucket, an overprivileged IAM role, a missing
WAF rule) get adapter-specific remediation proposals — typically a
Terraform/Pulumi/IaC diff, or a runbook step when there's no safe way to
automate the fix. These still go through PR review (for IaC) or a
ticket with a documented runbook (for manual steps); the loop's shape
is the same even when the artifact isn't literally source code.

## Metrics worth tracking from day one

- Mean time from finding → PR opened.
- Mean time from PR opened → merged (this is organizationally owned,
  not something Anthropocene should try to force down).
- Patch validation pass rate (how often a generated patch survives
  re-running the PoV and tests) — a core quality signal for the project.
- Re-introduction rate (how often a "remediated" finding reappears) —
  feeds back into the detection-engineering loop, §`05`.
