# Writing an Adapter

This is the practical companion to
[`docs/architecture/02-adapter-layer.md`](../architecture/02-adapter-layer.md)
— read that first for the *why*. See also `CONTRIBUTING.md`'s "Adding
an adapter" section for the PR process and `adapter_proposal.yml` for
the proposal template.

## 1. Scaffold

```bash
anthropocene adapter scaffold --id my-tool --category scanner
# creates adapters/my-tool/ with:
#   adapter.yml           - metadata + requirements declaration
#   Dockerfile             - sandbox image definition
#   src/                    - adapter implementation
#   test-target/            - disposable docker-compose target for CI
#   README.md
```

## 2. Implement the interface

```ts
import { Adapter, AuthorizedScope, Budget, Finding } from "@anthropocene/sdk/adapter";

export class MyToolAdapter implements Adapter {
  id = "my-tool";
  category = "scanner" as const;
  defaultMode = "reporting-only" as const;
  supportedModes = ["reporting-only"] as const;

  async *run(scope: AuthorizedScope, budget: Budget): AsyncIterator<Finding> {
    // 1. Re-check scope yourself — defense in depth, even though the
    //    orchestrator already verified the token before calling this.
    assertInScope(scope);

    // 2. Invoke the wrapped tool against scope.targets only. Network
    //    egress is already restricted by the sandbox's proxy, but don't
    //    rely on that alone — construct the tool's target list from
    //    scope.targets explicitly.
    const rawOutput = await runMyTool(scope.targets, budget);

    // 3. Normalize into the shared Finding schema.
    for (const raw of rawOutput) {
      yield normalizeFinding(raw, scope);
    }
  }

  requirements = {
    network: "egress-scoped-only" as const,
    credentials: [],
    estimatedBudget: { wall_clock_minutes: 15, llm_usd: 0, adapter_cpu_hours: 0.1 },
  };

  async healthCheck() {
    return { ok: await myToolVersionCheck() };
  }
}
```

## 3. Declare the sandbox

`adapter.yml`:

```yaml
id: my-tool
category: scanner
image: ghcr.io/<org>/anthropocene-adapter-my-tool:latest
network: egress-scoped-only
credentials: []
default_mode: reporting-only
supported_modes: [reporting-only]
resource_limits:
  cpu: "1"
  memory: "512Mi"
  timeout_minutes: 30
```

## 4. Write conformance tests

Every adapter's CI run (`.github/workflows/adapter-sandbox-ci.yml`) must
pass three scenarios — see `scripts/adapter-conformance.sh` and
`adapters/<id>/test-target/docker-compose.yml` for the pattern used by
existing adapters:

1. **`no-token`** — invoking the adapter with no token must refuse
   before any network call to the test target.
2. **`out-of-scope-target`** — a valid token scoped to a *different*
   host must refuse the same way.
3. **`in-scope`** — a valid, correctly-scoped token against the local
   disposable test target must succeed and produce schema-valid
   findings.

## 5. If your tool is LLM/agent-driven

Read `docs/architecture/02-adapter-layer.md#sandbox-contract` and
`#handling-prompt-injection-from-scanned-targets` closely. At minimum:

- Delimit/sanitize any content fetched from the target before it enters
  the underlying agent's context.
- Log the full agent transcript, not just final output.
- Default to `reporting-only`; a "live" mode requires the two-maintainer
  review described in `CONTRIBUTING.md` and `GOVERNANCE.md`, and should
  be implemented as a separate, explicitly-opt-in code path, not a flag
  that quietly changes behavior.

## 6. Open the PR

Follow `.github/PULL_REQUEST_TEMPLATE.md`'s "Adapter changes" section.
If this wraps a tool with any documented abuse history (check CISA/FBI/
vendor advisories), say so explicitly in the PR — it doesn't disqualify
the adapter, but reviewers need to see it.
