# Third-Party Notices

Anthropocene is an **orchestrator**: by design, most of its real-world
capability comes from wrapping other open-source tools as adapters.
Those tools keep their own licenses, and Anthropocene never vendors
their source — adapters invoke them as subprocesses, containers, or
APIs and depend on them at runtime.

| Tool | License | Role in Anthropocene |
|---|---|---|
| [Nuclei](https://github.com/projectdiscovery/nuclei) | MIT | Template-based vulnerability scanning adapter |
| [OWASP ZAP](https://github.com/zaproxy/zaproxy) | Apache-2.0 | Web application scanning adapter |
| [Apache Caldera](https://github.com/mitre/caldera) | Apache-2.0 | ATT&CK-mapped adversary emulation adapter |
| [PentAGI](https://github.com/vxcontrol/pentagi) | varies — verify per-release | Agentic pentest adapter (sandboxed, opt-in) |
| [OSS-CRS](https://github.com/ossf/oss-crs) | Apache-2.0 | Reference for the remediation loop's patch-validation pipeline |
| [MITRE ATT&CK](https://attack.mitre.org/) | ATT&CK Terms of Use | Technique taxonomy used throughout `docs/compliance/` |
| [Sigma](https://github.com/SigmaHQ/sigma) | DRL 1.1 | Detection rule format emitted by the detection-engineering module |

**Anthropocene intentionally does not vendor, fork, or redistribute
ARTEX, CAIRN, HexStrike, or CyberStrikeAI.** Several of these projects
have unclear provenance, were withdrawn by their original authors
after documented abuse, or ship without any authorization checks.
Any future adapter for a framework in this category requires a
signed-off [adapter proposal](.github/ISSUE_TEMPLATE/adapter_proposal.yml),
maintainer review under `GOVERNANCE.md`, and — at minimum — running
the tool in a network-isolated sandbox with no persistent credentials.
See `docs/architecture/02-adapter-layer.md`.

Because Anthropocene is AGPL-3.0, any adapter that statically links or
directly incorporates GPL/AGPL-incompatible code must instead shell
out to that tool as a separate process or container, not import it
as a library.
