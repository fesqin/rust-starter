# rust-starter

Doc-ID: README-RUST-STARTER
Version: 1.1.0
Updated-UTC: 2026-12-22T11:21:16Z

Rust repository template with a Makefile, linting, security scanning, and GitHub Actions CI. It mirrors the behavior of [festum/go-repo](https://github.com/festum/go-repo) in idiomatic Rust.

## Requirements

- Rust 1.100.1 or newer, pinned in `.rust-toolchain.toml`

Dev tools (`cargo-audit` v0.23.0, `cargo-llvm-cov` v0.9.4, `hadolint` v2.17.0) are installed under `bin/` on demand and all together by `make tools`. Every version is pinned in the `Makefile`. `bin/` is git-ignored, so no global install is required.

## Layout

Highlights of the tree, not an exhaustive listing; `make help` lists every target.

```
src/main.rs            entry point (wiring only)
src/lib.rs             library crate root
src/greet.rs           reusable greeting logic
tests/greet.rs         integration tests
build.rs               activates .githooks via core.hooksPath on build/test
.github/workflows/     CI, CodeQL, Pages, and Dependabot workflows
docs/architecture/     C4 diagrams as Mermaid source + static viewer (index.html)
.githooks/             git hooks, auto-activated by `build.rs` and `make install-pre-commit`
.cargo/config.toml     Clippy `build.warnings = "deny"`
Dockerfile             multi-stage build, distroless non-root runtime
compose.yaml           service definition for the image
.hadolint.yaml         hadolint severity policy
.rust-toolchain.toml   pinned Rust toolchain and components
```

## Commands

| Command | Purpose |
| --- | --- |
| `make build` | Build `bin/rust-starter` from `src/main.rs` |
| `make run` | Run the application |
| `make test` | Run unit, integration, and doc tests |
| `make coverage` | Generate a code coverage report |
| `make coverage-check` | Enforce the coverage floor (`COVERAGE_MIN`, default 80) |
| `make tools` | Install pinned `cargo-audit`, `cargo-llvm-cov`, and `hadolint` into `bin/` |
| `make lint` | `cargo fmt --check` and Clippy (warnings denied) |
| `make lint-fix` | Apply formatting and Clippy autofixes |
| `make vuln` | `cargo audit` |
| `make dockerlint` | Lint `Dockerfile` with hadolint |
| `make pre-commit` | Lint, test, coverage floor, and `dockerlint`; what the git hook runs |
| `make install-pre-commit` | Point `core.hooksPath` at `.githooks` (also done by `build.rs` on build/test) |
| `make clean` | Remove `bin/` and coverage output |
| `make help` | List every target |

`make lint` is the single gate: `cargo fmt --check` and Clippy cover formatting and lints, with warnings denied by `.cargo/config.toml`. A fresh Cargo build or test activates the pre-commit hook automatically, and the hook runs `make pre-commit`, blocking the commit if any check fails. The Makefile works with GNU Make and a POSIX shell (Git Bash or WSL on Windows); CI runs `cargo` directly on Linux, macOS, and Windows.

## CI

- `.github/workflows/ci.yaml` — on push to `main` and on pull requests: `lint` (`cargo fmt --check` and Clippy), `test` (`cargo build` and `cargo test` on Linux, macOS, and Windows, plus the coverage floor on Linux), `dockerlint` (hadolint), and `vuln` (`cargo audit`). A push to `main` that only touches docs is skipped; pull requests always run so required checks never stall. In-progress runs for the same ref are cancelled.
- `.github/workflows/codeql.yaml` — CodeQL `security-and-quality` for Rust on push to `main`, weekly, and on demand. Not run per pull request: it is the slowest job and the cheapest signal to defer.
- `.github/workflows/pages.yaml`: manual (`workflow_dispatch`); copies `docs/architecture/*.md` and the viewer into `_site`, downloads the Mermaid version pinned in the workflow `env`, verifies its pinned SHA-384 hash, and deploys to GitHub Pages. Enable Pages once with **Settings → Pages → Build and deployment → Source** set to **GitHub Actions**; the site URL is shown on the run in the `github-pages` environment. The viewer resolves all paths relative to itself, so the same workflow works for any repository created from this template under a project path or a custom domain.
- `.github/workflows/dependabot-automerge.yaml` — on Dependabot pull requests only: enables auto-merge so the pull request merges itself once the required checks pass. The ruleset on `main` requires `Lint`, `Dockerfile Lint`, the `Test` matrix checks (`Test (ubuntu-latest)`, `Test (macos-latest)`, `Test (windows-latest)`), and `Vulnerability Check`; auto-merge waits for exactly those.

Dependencies are updated by Dependabot (`.github/dependabot.yml`) in three categories, each checked once a week on Monday and capped at one open pull request: `infra` (`docker`), `ci` (`github-actions`), and `code-lib` (`cargo`). Each category groups every dependency it owns into a single pull request, so a weekly run opens at most one bump per category. Dependabot rebases those pull requests automatically when the target branch moves. The three categories are staggered one hour apart in UTC (`infra` 04:00, `ci` 05:00, `code-lib` 06:00), so their pull requests never compete for the same checks or review window.

Contributor rules are mandatory and live in [AGENTS.md](AGENTS.md); they include test-driven development and C4 architecture modeling, with the diagrams under `docs/architecture/`.
