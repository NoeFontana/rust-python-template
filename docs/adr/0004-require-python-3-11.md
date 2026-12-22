# ADR-0004: Require Python 3.11 or later

- **Status:** accepted
- **Date:** 2026-12-22
- **Deciders:** @NoeFontana
- **Consulted:** —
- **Informed:** all contributors

## Context and problem statement

The project supported Python 3.10 and built `abi3-py310` wheels. Python 3.10
reached end of life in October 2026. Fixed releases of `pillow` and `filelock`,
used by the docs and test tools, require Python 3.11, so the lockfile kept
vulnerable versions for 3.10.

## Decision drivers

- No known-vulnerable versions in the lockfile where a fix exists.
- One Python floor for the package, tooling and CI.

## Considered options

1. **Keep 3.10.** Dismiss the alerts as tooling-only.
2. **Require 3.11 for the docs and test tools only.**
3. **Require 3.11 everywhere.**

## Decision outcome

Chosen: **option 3**. Option 1 leaves the vulnerable versions installed.
Option 2 keeps two floors, and the test tools would not run on a version the
package claims to support.

## Consequences

- **Positive.** The lockfile resolves a single, fixed `pillow` and `filelock`.
- **Negative.** Python 3.10 users cannot install new releases, and projects
  made from this template start at 3.11.
- **Neutral.** Wheels become `abi3-py311`, still one per platform.

## Links and references

- ADR-0003: the documentation tools affected.
