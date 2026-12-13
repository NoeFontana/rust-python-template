---
name: adr
description: >-
  Create, amend, or supersede an architecture decision record (ADR) in
  docs/adr/. Use when changing public APIs, crate boundaries, build config,
  or release processes, or when a task conflicts with an accepted ADR.
---

# Architecture Decision Records (MADR)

## When a record is required

Write an ADR for changes touching the public Rust or Python API, crate
boundaries, the build system, or the release process. Skip ADRs for bug
fixes, behavior-preserving refactors, and dependency bumps.

## Status semantics (second line of each record)

- `accepted` — binding and final. Implement as stated; do not redesign or
  re-propose rejected options without a superseding ADR. Stop and ask if an
  open question remains.
- `proposed` — under discussion; do not implement unless explicitly asked.
- `superseded by ADR-NNNN` / `deprecated` — historical; follow the
  superseding record instead.

## Creating or superseding a record

1. Scaffold from the template:
   ```bash
   just adr <short-kebab-title>
   ```
2. Use imperative mood for the title and keep `NNNN` as the placeholder until
   merge (the number is assigned on merge).
3. Ship the record in the same PR as the change it describes.
4. Never edit an `accepted` record except to update its status line to
   `superseded by ADR-NNNN` or append implementation PR links under
   *Links and references*.
5. Regenerate the public index and confirm it is current:
   ```bash
   just docs-index
   git diff --exit-code -- docs/reference/
   ```
