# ADR-0007: Require the latest stable Rust

- **Status:** accepted
- **Date:** 2026-12-22
- **Deciders:** @NoeFontana
- **Consulted:** —
- **Informed:** all contributors

## Context and problem statement

The workspace declared Rust 1.85 as its minimum version, while development and CI
use the latest stable release. The minimum was about two years old, so new code
could not use anything stabilized since then, and Cargo chose dependency versions
that still support it.

## Decision drivers

- One Rust version for development and for the declared minimum.
- Python users install wheels and are not affected.

## Considered options

1. **Keep 1.85.**
2. **Require the latest stable release, currently 1.100.**

## Decision outcome

Chosen: **option 2**. No user of this template needs an older compiler, so option 1
limits the code without helping anyone.

The minimum does not follow new releases automatically. Raise `rust-version` in
`Cargo.toml` when a newer feature or dependency needs it; that does not need a new
record. A project whose Rust crate has outside users should choose its own minimum.

## Consequences

- **Positive.** Code can use current language and library features.
- **Negative.** Building from source, or using the `-core` crate, needs Rust 1.100.

## Links and references

- ADR-0004: the same decision for Python.
