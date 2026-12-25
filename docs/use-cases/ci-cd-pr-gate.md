# Use case: Gate pull requests with authorized scanning

**Who this is for:** engineering teams who want every PR checked for
new vulnerabilities before merge, without standing up a full
engagement workflow per PR.

## Setup

1. Issue a long-lived-but-narrow token scoped to `repo:<your-repo>` only
   (no network targets), `allowed_adapters: [nuclei]` (or your
   static/dependency scanner of choice), stored as a repo secret.
2. Add the workflow from [`examples/ci-pr-gate/`](../../examples/ci-pr-gate/):

```yaml
name: Anthropocene PR gate
on: [pull_request]
permissions:
  contents: read
  security-events: write
jobs:
  scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - run: npm install -g @anthropocene/cli
      - run: |
          anthropocene scan run \
            --adapter nuclei \
            --token "${{ secrets.ANTHROPOCENE_REPO_TOKEN }}" \
            --output sarif > findings.sarif
      - uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: findings.sarif
      - name: Fail on new critical/high findings
        run: anthropocene findings check --fail-on critical,high --baseline main
```

3. Findings surface directly in GitHub's code scanning UI via the SARIF
   upload, and the job fails the check if new critical/high findings
   appear relative to `main`.

## Why this is safe to run on every PR

The token is scoped to `repo:<your-repo>` with no network targets and no
exploitation mode — this use case only ever needs a static/dependency
scanner adapter, which carries none of the risk profile discussed in
`docs/architecture/02-adapter-layer.md` for agentic or network-facing
adapters.
