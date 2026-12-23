# ADR-0005: Separate agent and human build profiles

- **Status:** accepted
- **Date:** 2026-12-22
- **Deciders:** @NoeFontana
- **Consulted:** —
- **Informed:** all contributors

## Context and problem statement

The `dev` profile kept only line tables to make builds faster. That suits coding
agents, which read backtraces, but a person who opens lldb or gdb cannot inspect
local variables. Agents also pay for every line of output, and passing tests
printed one line each.

Rust code was linted more strictly than Python code: tests and tools were not
type-checked in strict mode, and warnings raised during tests were ignored.

## Decision drivers

- Debugging works by default for people.
- People and agents run the same commands.
- A rule enforced in one language has a counterpart in the other where one exists.
- The `--verifytypes` check on the public Python API stays.

## Considered options

Axis A, build profile:

1. **Keep one reduced `dev` profile.**
2. **Restore `dev` and add an `agent` profile.**

Axis B, Python type checker:

1. **pyright**
2. **basedpyright**
3. **ty**

## Decision outcome

Chosen: **A2 + B2**.

### A2: a separate `agent` profile

`dev` returns to full debuginfo. `agent` inherits from it with `opt-level = 1`,
line tables only and no incremental compilation. The justfile reads
`BUILD_PROFILE` (default `dev`), so the recipes are the same for everyone. A1
was rejected because it breaks debugging for people to save agents time.

`default-members` is the `-core` crate, so bare `cargo test` does not build pyo3.

### B2: basedpyright

It keeps pyright's strict mode and `--verifytypes`, and its PyPI package installs
Node.js as a locked dependency instead of downloading it on first run. B3 was
rejected because no equivalent of `--verifytypes` was found in ty.

### Lints

- Rust: `float_cmp` is denied, and `unsafe_code` and `todo` warn. `just lint`
  turns warnings into errors. `clippy.toml` lets tests unwrap, expect and panic.
- Python: strict type checking covers the package, tests and tools. Ruff rejects
  `print`, debugger calls and blanket ignores. Pytest turns warnings into errors.

## What this ADR explicitly does *not* decide

- The `pyext` and `release` profiles, which are unchanged.
- Coordinate and math conventions, which each derived project defines.

## Consequences

- **Positive.** Debuggers show local variables, and test output is short.
- **Positive.** Agents and rust-analyzer use different target directories, so they
  do not wait for each other's build lock.
- **Negative.** A second target directory costs disk space and one more cold build.
- **Negative.** `dev` builds write more debuginfo.
- **Negative.** A deprecation warning from a dependency can now fail the tests.

## Links and references

- ADR-0003: the documentation tests also run under the stricter pytest settings.
