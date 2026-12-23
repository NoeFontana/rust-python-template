# AGENTS.md

Instructions for coding agents (`CLAUDE.md` is a symlink to this file).
Humans should read `docs/contributing.md`.

## Commands

Use `just` for everything; CI runs the same checks. Set `BUILD_PROFILE=agent` in your
environment (Claude Code gets it from `.claude/settings.json`).

```bash
just bootstrap    # first-time setup: venv, pinned interpreter, FFI extension
just develop      # rebuild the FFI extension after a Rust change
just check        # lint + test + docs-test (default gate)
just fmt          # format and auto-fix
cargo nextest run --cargo-profile agent add_works    # one Rust test; no Python needed
uv run pytest tests/python/test_add.py::test_add     # one Python test
```

**Before finishing**, run `just check spell docs-index docs-build doc-rust msrv audit`
and confirm `git diff --exit-code -- docs/reference/` is clean.

## Rules

- **ADRs are binding.** Check `docs/adr/` before changing API, crate boundaries, build
  config or releases; such changes need a record (`.agents/skills/adr/SKILL.md`).
- **Crate firewall.** Logic goes in `crates/*-core` (no Python, no `unsafe`). `crates/*-ffi`
  only converts data and maps `thiserror` errors to `PyErr`; `unsafe` there needs
  `#[expect(unsafe_code, reason = "...")]` and a `// SAFETY:` comment.
- **No panics in library code.** `unwrap`, `expect`, `panic!` and float `==` are denied;
  tests may unwrap. Fix the cause of a lint, do not silence it.
- **Never loosen a numerical tolerance to make a test pass.** Find the source of the error.
- **Python.** Strict basedpyright. Keep `_core.pyi` in step with `-ffi`, without docstrings.
- **Docs (ADR-0003).** Diátaxis quadrants only. Every fenced `python` block in `docs/` runs
  as a test. Never hand-edit `docs/reference/adr-index.md`, and never mirror rustdoc into
  the docs site. Update doc comments in the same commit as the public symbol.
- **Out of scope** without an ADR: everything in `docs/engineering/opt-in-extensions.md`.

## Coordinate and math conventions

<!-- Fill in per project, one line each: units, scalar type, frame handedness, transform
     naming and direction, quaternion order, array layout at the FFI boundary. -->

None defined yet. Ask before assuming one.
