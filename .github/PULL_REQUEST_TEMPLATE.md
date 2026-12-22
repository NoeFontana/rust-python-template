<!-- Write for a reader who did not follow the work and must be able to judge it: about 300-500
     words outside <details>, plain words, every project term and symbol defined where it first
     appears. Describe the final state: rewrite, never append a phase. Failed attempts that matter
     to the decision go in the ADR.

     Maths: GitHub breaks backslash-semicolon, -comma, -exclamation and double backslashes inside
     dollar signs; use a ```math fence for those.

     Title: Conventional Commits, saying what changes in plain words.

     Before merging:
     - `just check`, `just spell`, `just docs-index`, `just docs-build`, `just doc-rust`,
       `just msrv` and `just audit` pass, and `git diff --exit-code -- docs/reference/` is clean.
     - A change to public API, crate boundaries, build config or the release process includes an
       ADR under docs/adr/. -->

## What

<!-- The change, with any key equations or signatures: the old one, the new one, each symbol
     defined. Then what users will notice. -->

## Why

<!-- The problem as a user meets it, then its cause. -->

## How it was tested

<!-- One sentence: what was compared with what, and on which inputs. Then the table, then what
     failed or is not covered. -->

| Question | Test | Pass condition | Result |
|---|---|---|---|

## Checks

<!-- One line: which checks ran and their outcome. Then the per-recipe results. -->

<details><summary>Check results</summary>

</details>

ADR: <!-- ADR-NNNN, or "none" -->
