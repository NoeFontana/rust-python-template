# AGENTS.md

Machine-facing project instructions (`CLAUDE.md` imports this via `@AGENTS.md`).
Humans should read `docs/contributing.md`.

## Commands

All workflows go through `just` (`just --list` for the full list; CI mirrors
these recipes 1:1):

```bash
just bootstrap    # uv sync --all-groups, pin PYO3_PYTHON, maturin develop --profile pyext
just develop      # rebuild FFI extension (incremental pyext profile)
just check        # lint + test + docs-test (default gate)
just spell        # codespell (locked in test group)
just docs-index   # regenerate docs/reference/adr-index.md (must leave clean diff)
just docs-build   # mkdocs build --strict
just doc-rust     # rustdoc -D warnings --cfg docsrs
just msrv         # cargo build against workspace rust-version (1.85)
just audit        # cargo deny check
```

Single-test invocations:
- Rust: `cargo nextest run -p rust-python-template-core -- add_works`
- Python: `uv run pytest tests/python/test_add.py::test_add`

## Architecture

```text
crates/rust-python-template-core/  pure Rust; #![forbid(unsafe_code)]; zero Python deps
crates/rust-python-template-ffi/   PyO3 → rust_python_template._core; publish = false; conversion only
python/rust_python_template/       public Python wrapper + .pyi stubs + py.typed
tests/{rust,python}/               Rust integration tests (-core) and pytest (FFI boundary)
docs/{adr,engineering}/            unpublished ADRs and opt-in extension catalogue
tools/docs/                        generators for committed reference pages
```

## Hard constraints

- **ADRs are binding.** Before changing API, crate boundaries, build config,
  or release workflows, check `docs/adr/`. `accepted` records are final
  (never silently work around them — see `.agents/skills/adr/SKILL.md`).
- **Crate firewall:** `-core` is `#![forbid(unsafe_code)]` with zero Python
  deps; `-ffi` does data conversion only (no business logic) and any `unsafe`
  requires a `// SAFETY:` comment (`undocumented_unsafe_blocks = "deny"`).
- **Toolchain & lints:** stable Rust (`rust-toolchain.toml`), edition `2024`,
  resolver `3`, MSRV `1.85`. Workspace lints deny `unwrap_used`,
  `expect_used`, `panic`, `todo`, `unimplemented`, `dbg_macro`, and warn on
  `missing_docs` and `unreachable_pub`. Use `thiserror` in `-core` and map
  to `PyErr` in `-ffi`.
- **Python packaging:** PyO3 with `abi3-py310` (one wheel for Python
  3.10–3.14). Strict Pyright on `python/rust_python_template`; keep
  `_core.pyi` free of docstrings (`PYI021`/`PYI048`).
- **Docs (ADR-0003):** Diátaxis quadrants only (`tutorials/`, `how-to/`,
  `reference/`, `explanation/`). Two reference surfaces: rustdoc/docs.rs for
  `-core`, mkdocs for Python — never mirror one into the other. Never edit
  generated `docs/reference/adr-index.md` by hand. Every fenced `python`
  block in `docs/` runs as a test (`continuation` for tutorial state;
  `notest` only when genuinely unrunnable).
- **Out of scope:** CLI, fuzzing, benchmarks, NumPy interop, oracles, slow CI
  — see `docs/engineering/opt-in-extensions.md` (adopting one needs an ADR).

## Before finishing

Run `just check && just spell && just docs-index && just docs-build && just doc-rust && just msrv && just audit`
(after `just develop` on a clean tree) and verify `git diff --exit-code -- docs/reference/`.
Update doc comments in the same commit as any public symbol change.
