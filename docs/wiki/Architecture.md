# Architecture

The [architecture overview](https://github.com/JoeyHammoth/Anthropocene/blob/main/docs/architecture/00-overview.md)
and its layer documents are canonical. The design is organized around:

1. Authorization and scoped tokens.
2. Isolated, budgeted adapters.
3. A shared asset and exploration graph.
4. Human-reviewed remediation.
5. Detection engineering and audit evidence.

Adapters are expected to default to reporting-only behavior and to
refuse missing or out-of-scope authorization. See the
[adapter contract](https://github.com/JoeyHammoth/Anthropocene/blob/main/docs/architecture/02-adapter-layer.md)
and [finding schema](https://github.com/JoeyHammoth/Anthropocene/blob/main/docs/architecture/schemas/finding.schema.json).
