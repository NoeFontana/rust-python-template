# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Documentation site: Diátaxis information architecture built with Zensical,
  with a generated Python API reference and decision-record index (ADR-0003,
  ADR-0006).
- Code-example gate: every fenced `python` block in `docs/` and every wrapper
  docstring example runs in CI.

### Changed

- Require Python 3.11 or later; wheels are built as `abi3-py311` (ADR-0004).
- Require Rust 1.100 or later to build from source (ADR-0007).
- The `dev` profile has full debuginfo again; a new `agent` profile, selected with
  `BUILD_PROFILE=agent`, keeps the faster settings (ADR-0005).
- Bare `cargo test` covers only the `-core` crate.
- Passing tests print nothing in nextest and little in pytest.
- Type checking uses basedpyright in strict mode for the package, tests and tools.
- Decision records moved from `docs/decisions/` to `docs/adr/` and adopted the
  MADR format, matching the sibling `python-template` (ADR-0002).
- Agent guidance moved from `CLAUDE.md` to `AGENTS.md`; `CLAUDE.md` now defers
  to it.
- `CLAUDE.md` is a symlink to `AGENTS.md`.

## [0.1.0]

### Added

- Initial release of the Rust-core + PyO3 + Python-wrapper template
- Two-crate workspace: pure-Rust `-core` and PyO3 `-ffi`
- `maturin` + `uv` build with abi3 wheels covering Python 3.10–3.14
- `just` task surface mirrored by CI
- `cargo-deny` supply-chain auditing
- Architectural decision records
