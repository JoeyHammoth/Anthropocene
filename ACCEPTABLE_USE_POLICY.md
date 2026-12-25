# Acceptable Use Policy

Anthropocene exists to help defenders fight agentic attackers with the
same class of tooling attackers use — legally, safely, and against
systems they are authorized to test. This policy is a condition of
using this project, separate from (and in addition to) the AGPL-3.0
license terms, which do not themselves restrict use.

## Permitted use

You may use Anthropocene to:

- Orchestrate security testing (scanning, emulation, or agentic
  pentesting) against **systems you own**, including your own lab,
  staging, or production environments with proper change-management
  sign-off.
- Test **systems you are explicitly authorized to test**, within a
  bug bounty or vulnerability disclosure program's published scope and
  rules of engagement.
- Run Anthropocene's reporting, detection-engineering, and remediation
  features against findings from authorized testing or from your own
  security monitoring.
- Use Anthropocene for academic research, including red/blue-team
  training exercises in isolated lab environments.
- Contribute to, fork, and build commercial products on Anthropocene,
  consistent with the AGPL-3.0 license.

## Prohibited use

You may **not** use Anthropocene to:

- Scan, probe, exploit, or attack any system without the explicit,
  verifiable authorization of its owner.
- Test outside a bug bounty or disclosure program's published scope or
  rules of engagement.
- Disable, bypass, or strip out the authorization-token enforcement in
  the orchestrator or any adapter.
- Use any adapter's "live" (exploitation-enabled) mode against a target
  that has not signed a matching authorization token.
- Use Anthropocene, or any tool it orchestrates, for unauthorized data
  access, extortion, denial of service, or any other illegal or
  destructive activity.

## Enforcement

This is a community norm backed by `CODE_OF_CONDUCT.md`, not a license
restriction — the AGPL-3.0 license itself remains unrestricted per its
own terms. However:

- Maintainers will remove content (issues, PRs, discussion posts,
  example code) that documents, encourages, or requests unauthorized
  use, per `CODE_OF_CONDUCT.md`.
- Maintainers will not provide support for unauthorized-use scenarios,
  and may ban accounts from project spaces that solicit it, per
  `GOVERNANCE.md`'s security response authority.
- Hosted/managed versions of Anthropocene (if any project under this org
  offers one) will have this policy as binding Terms of Service, with
  account suspension for violations.

## Compliance is on you

You are responsible for complying with the laws of your jurisdiction
regarding computer security, data protection, and authorized access —
including the U.S. Computer Fraud and Abuse Act, the UK Computer Misuse
Act, the EU's NIS2 framework, or equivalent laws elsewhere. Anthropocene's
authorization-token system is a safeguard, not a legal substitute for
your own authorization and compliance review.

## Reporting misuse

If you believe Anthropocene is being used against a system without
authorization, report it to **abuse@anthropocene.dev** and, if the target
is identifiable and you are not the target yourself, consider notifying
the target directly and/or the relevant national CERT.
