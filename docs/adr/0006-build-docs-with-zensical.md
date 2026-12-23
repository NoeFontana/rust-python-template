# ADR-0006: Build the documentation with Zensical

- **Status:** accepted
- **Date:** 2026-12-22
- **Deciders:** @NoeFontana
- **Consulted:** —
- **Informed:** all contributors

## Context and problem statement

ADR-0003 chose mkdocs-material (Axis B, option 1). Its authors now develop
Zensical, a separate site generator that reads the same Markdown and supports the
plugins this site uses. The mkdocs-material build itself prints a warning against
moving to MkDocs 2.0, so staying means staying on MkDocs 1.x.

This record supersedes only the toolchain choice in ADR-0003. The page structure,
tested examples, generated reference, versioning policy and Rust API location stay.

## Decision drivers

- The docs toolchain is actively developed.
- Published URLs, the version selector and the CI checks keep working.
- Fewer packages to audit.

## Considered options

1. **Stay on mkdocs-material.**
2. **Use Zensical and keep `mkdocs.yml`.**
3. **Use Zensical with `zensical.toml`.**

## Decision outcome

Chosen: **option 3**. Option 1 keeps the project on MkDocs 1.x. Option 2 works,
but keeps a config file for a tool the project no longer runs. Zensical parses both
files to equivalent settings here, except for the theme, icons and HTML minifying.

- **Versioning.** Zensical has no native versioning yet, so the site uses its fork
  of `mike`, pinned to a tag in `[tool.uv.sources]`.
- **Navigation check.** MkDocs reported pages missing from `nav`; Zensical does not.
  `tools/docs/check_nav.py` replaces that check in `just docs-build`.
- **Removed plugins.** `macros` and `redirects` were installed but not used.

## Consequences

- **Positive.** `uv lock` resolves 49 packages instead of 80.
- **Positive.** A link to a missing heading fails the build.
- **Negative.** Zensical is at 0.1 and may change its configuration.
- **Negative.** The `mike` fork is installed from GitHub, not PyPI, and must be
  replaced when Zensical adds versioning.
- **Neutral.** `mkdocs` is still installed, as a dependency of mkdocstrings. The
  site is not built with it.
- **Neutral.** The site uses Zensical's modern theme, so it looks different.

## Links and references

- ADR-0003: documentation framework; its toolchain choice is superseded here.
- [Migrate from MkDocs](https://zensical.org/docs/compatibility/mkdocs/migration/)
