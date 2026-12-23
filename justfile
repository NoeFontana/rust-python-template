# The single task surface for rust-python-template. CI mirrors these recipes 1:1.

set shell := ["bash", "-cu"]
set dotenv-load

# Cargo profile for lint and test recipes. Agents set BUILD_PROFILE=agent.
profile := env("BUILD_PROFILE", "dev")

default:
    @just --list

# Sync the Python venv, pin PYO3_PYTHON, and build the editable FFI extension.
bootstrap:
    uv sync --all-groups
    ./tools/dev/pin-python.sh
    uv run maturin develop --profile pyext

# Rebuild the FFI extension using the fast incremental pyext profile.
develop:
    uv run maturin develop --profile pyext

# Build a release wheel into target/wheels/.
build:
    uv run maturin build --release

# Run the full Rust + Python test suite.
test: test-rust test-py

test-rust:
    #!/usr/bin/env bash
    set -euo pipefail
    scope=(--workspace --exclude rust-python-template-ffi)
    nextest_args=()
    if [[ "${CI:-}" == "true" ]]; then
        nextest_args=(--profile ci)
    fi
    if [[ "${CI:-}" == "true" ]] || command -v cargo-nextest >/dev/null; then
        cargo nextest run "${nextest_args[@]}" --cargo-profile {{ profile }} "${scope[@]}"
    else
        echo "note: cargo-nextest not found; falling back to cargo test" >&2
        cargo test --quiet --profile {{ profile }} --all-targets "${scope[@]}"
    fi
    cargo test --quiet --doc --profile {{ profile }} "${scope[@]}"

test-py:
    uv run pytest -m "not slow"
    uv run basedpyright --verifytypes rust_python_template --ignoreexternal

# Run the full Python suite including slow-marked tests.
test-py-all:
    uv run pytest

# Lint everything (Rust + Python). Pure checks; does not mutate files.
lint: lint-rust lint-py

lint-rust:
    cargo fmt --all -- --check
    cargo clippy --profile {{ profile }} --workspace --all-targets -- -D warnings

lint-py:
    uv run ruff check .
    uv run ruff format --check .
    uv run basedpyright

# Check spelling. Configured by [tool.codespell] in pyproject.toml.
spell:
    uv run --group test codespell

# Format everything (Rust + Python) and auto-fix safe lint issues.
fmt:
    cargo fmt --all
    uv run ruff format .
    uv run ruff check --fix .

# Needs a built extension module: run `just develop` first on a clean tree.
# Unlike the sibling python-template these omit `--no-cov`, because this
# project has no coverage plugin and therefore no threshold to suppress.
# Run every fenced Python block in docs/ and every wrapper docstring example.
docs-test:
    uv run pytest --markdown-docs docs/
    uv run pytest --doctest-modules python/

# The default gate: lint, tests, and documentation examples.
check: lint test docs-test

# Build Rust API documentation with warnings denied.
doc-rust:
    RUSTDOCFLAGS="-D warnings --cfg docsrs" cargo doc --workspace --exclude rust-python-template-ffi --no-deps --all-features

# Check compilation against the workspace MSRV declared in Cargo.toml.
msrv:
    #!/usr/bin/env bash
    set -euo pipefail
    want=$(sed -n 's/^rust-version = "\([^"]*\)"/\1/p' Cargo.toml | head -n1)
    if [[ -z "$want" ]]; then
        echo "error: rust-version not found in Cargo.toml" >&2
        exit 1
    fi
    if ! rustup toolchain list | grep -qE "^${want}(-| )"; then
        echo "error: Rust $want toolchain is not installed (rustup toolchain install $want)" >&2
        exit 1
    fi
    cargo +"$want" build --workspace --lib --bins --locked

# Serve the documentation locally with auto-reload.
docs:
    uv run zensical serve

# Build the documentation site into site/.
docs-build:
    uv run python tools/docs/check_nav.py
    uv run zensical build --strict --clean

# Regenerate the generated documentation pages.
docs-index:
    uv run python tools/docs/gen_adr_index.py

# Scaffold a new ADR from the template (usage: just adr use-pyo3).
adr TITLE:
    @cp docs/adr/template.md docs/adr/NNNN-{{ TITLE }}.md
    @echo "Created docs/adr/NNNN-{{ TITLE }}.md — number assigned on merge"

# Install the pre-commit hooks.
pre-commit:
    uv run pre-commit install

# Run the pre-commit hooks against every file.
pre-commit-run:
    uv run pre-commit run --all-files

# Run cargo-deny (advisories, licenses, bans, sources).
audit:
    cargo deny check

# Remove build artifacts and the venv.
clean:
    cargo clean
    rm -rf .venv target/wheels site
    find python -name "_core*.so" -delete -o -name "_core*.pyd" -delete

# Print versions of all required toolchains.
versions:
    @echo "rustc:  $(rustc --version)"
    @echo "cargo:  $(cargo --version)"
    @echo "uv:     $(uv --version)"
    @echo "just:   $(just --version)"
    @echo "python: $(uv run python --version)"
