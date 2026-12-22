# AGENTS Contract

Doc-ID: AGENTS-RUST-STARTER
Version: 1.0.1
Updated-UTC: 2026-12-22T11:00:15Z

Mandatory rules for human and agent contributors.

## Implementation

1. Follow the Rust API Guidelines and every idiom in https://rust-unofficial.github.io/patterns/idioms/: borrowed arguments (`&str`, `&[T]`, `&T` over `&String`, `&Vec<T>`, `&Box<T>`), `format!` for string building, `new`/`Default` constructors, `Drop` for finalisation, `mem::take`/`replace`, `Option` iteration, closure variable rebinding, `#[non_exhaustive]`/private fields, returning consumed arguments on error, easy doc initialization, temporary mutability, on-stack dynamic dispatch, and collections as smart pointers.
2. `src/main.rs` is wiring only; reusable logic lives in `src/lib.rs` and its modules (`src/greet.rs`). Use `pub(crate)` for internal items.
3. No speculative code: no unrequested features, placeholder traits, kitchen-sink options, or logging/metrics/tracing abstraction layers.
4. Every change passes `make pre-commit` (format, Clippy, `cargo test`, coverage floor, `dockerlint`) before merge.

## Tests

1. Write the failing test first, observe it fail for the intended reason, then implement until it passes; never retrofit tests onto implementation-first code.
2. A test that cannot fail for its claimed reason MUST NOT be committed.
3. Integration tests live under `tests/` and exercise the public API unless the behavior is genuinely private.
4. Every public item has a test covering its contract and boundary inputs (empty, zero, maximum).
5. Tests are deterministic and independent: no shared mutable state, execution-order, wall-clock, or network dependence.
6. `make coverage-check` enforces the coverage floor; coverage is a floor, not evidence of TDD. Commit tests with the code they cover.

## Architecture (C4)

1. Model architecture as Mermaid C4 source in `docs/architecture/`: `context.md` (L1), `container.md` (L2), `component.md` (L3); `context.md` is the format example.
2. Scale the level to the reach: L1 for a new actor, boundary, or third-party dependency; L2 for a new binary, module boundary, or datastore; L3 for a new module's internals.
3. A diagram contradicting the code is a defect equal to a failing test; update it in the same change.
4. No rendered images; use stable IDs matching real identifiers and no decorative styling or colors.

## Toolchain and versions

1. Pin Rust in `.rust-toolchain.toml` to the newest stable local toolchain; `rust-version` in `Cargo.toml` matches its major and minor version.
2. Pin GitHub Actions to released tags (`@vN`), or full `@vN.N.N` when no floating major tag exists; never branches.
3. Enforce formatting with `cargo fmt --check` and lints with Clippy via `[build] warnings = "deny"` in `.cargo/config.toml` (Clippy's recommended cache-friendly configuration) and `cargo clippy --all-targets --all-features`. Per-line suppression uses `#[expect(<lint>, reason = "...")]`.
4. Build containers with a multi-stage `Dockerfile` ending in a distroless non-root runtime, described by `compose.yaml`, and linted by `make dockerlint` using `.hadolint.yaml`. Pin every tool installed by `make tools` to an exact version in the `Makefile` (`CARGO_AUDIT_VERSION`, `CARGO_LLVM_COV_VERSION`, `HADOLINT_VERSION`); never `@latest`.
5. Dependabot updates three categories: `infra` (`docker`), `ci` (`github-actions`), `code-lib` (`cargo`). Each runs weekly on Monday with one catch-all group (`patterns: ["*"]`), `open-pull-requests-limit: 1`, `rebase-strategy: auto`, staggered one hour apart in UTC (`infra` 04:00, `ci` 05:00, `code-lib` 06:00).
6. `.github/workflows/dependabot-automerge.yaml` enables auto-merge and lets required status checks gate the merge. Derived repositories MUST set `allow_auto_merge: true` and recreate the ruleset.

## Artifacts and documents

1. Agent plans MUST NOT be committed; they live in the task state folder (`plan-v<N>.md`).
2. Agent-generated documents other than `AGENTS.md` and `README.md` live under `docs/`.
3. Executable scripts never live under `docs/`. Git hooks live in tracked `.githooks/`, are activated automatically by `build.rs` on the first Cargo build or test (and manually by `make install-pre-commit`) via `core.hooksPath`, and MUST block commits when `make pre-commit` fails; never copy hooks into `.git/hooks`.
4. Scratch artifacts never live in the repository or worktree; use `${TMPDIR:-/tmp}/<key>/` (fallback key `scratch-<YYYYMMDD>`).
5. The only in-repo paths an agent MAY create are `bin/`, `docs/` documents, and outputs of documented Makefile targets. Redirect tools that write inside the repo (for example `CARGO_TARGET_DIR`); otherwise git-ignore and delete the path in the same change.
6. Before completion, `git status --porcelain --ignored` MUST show nothing ignored beyond `bin/` and `target/`, and the scratch directory MUST be removed.

## Build artifacts and hygiene

1. `make build` copies the application binary to `bin/`; `target/` is Cargo's ignored cache. `bin/` artifacts MUST NOT be committed or pushed.
2. Execute all operations in a Git worktree based on the latest `main`; close or finish residual unmerged branches. Work is NOT complete until merged into `main`.
3. Bump `Version` and refresh `Updated-UTC` in every document header a change touches (`AGENTS.md`, `README.md`, `Makefile`, `.githooks/pre-commit`, `docs/architecture/*.md`); a document without a header MUST NOT be created. Configuration, workflow, and source files carry no header.
4. Version bumps are semantic: patch for docs/tooling, minor for added targets/rules/workflows, major for layout changes or rules invalidating contributor habits.
5. `make build` MUST succeed from a clean checkout with only the documented toolchain installed. Delete superseded files in the same change.
6. Every changed line traces to the current task; no incidental formatting, comments, or unrelated logic changes. Clean up orphaned code only when the change invalidates it; never delete pre-existing dead code.

## Authority and verification

1. Implement in-scope work, local debugging, and reasonable defaults directly; do not refactor outside the task scope.
2. Confirm with a human ONLY for: push, PR creation or merge, deleting remote work, publishing externally; creating or modifying a data model or database schema; a high-cost mutually exclusive architecture fork; writing to an external service.
3. When information is missing, the spec is contradictory, or verification is impossible, take the conservative default, stop, and report; never self-approve. Headless runs emit `BLOCKED: <reason>` plus the needed authorization.
4. Follow the `git-commit` skill for commit messages, base-branch sync, and pushing. NEVER commit or push without explicit human approval.
5. Before completion, review the diff for noise (debug prints, temporary logs, unrelated formatting, unused imports), defensive checks (empty/error/boundary handling), and spec consistency.
6. A pass claim requires a check run in this session with observed output; silence is not success (confirm by exit code, artifact, or probe). Cite `file:line` or command output for facts; mark speculation `inference:`; report unverifiable items as `UNVERIFIED: <what>` plus the blocker. Negative claims require full search coverage; memory never verifies current state.
7. Record each verification round as `- <UTC> <command> → CLEAN|ISSUES: <list>` in `STATE.md` `## Verification`. Chat replies lead with the verdict in prose and append `ISSUES: <list>` only on failure; no trailing `CLEAN`. Delivery reports use Done / Not done / Next.
8. ACI: one primary tool call per turn; locate with grep, read bounded windows (≤100 lines), bound command output at 100 lines; run the file's lint/format gate before editing and fix a failing gate first; after three turns editing the same file without passing its gate, emit `BLOCKED: aci edit-loop`.

## Shared task state

One folder per task at `${AGENT_STATE_DIR:-$HOME/.local/state/agents}/<key>/`, outside every repository; todo lists and session files are session-only.

1. Key: ticket ID, or `T-<YYYYMMDD>-<kebab-short-name>` (also the branch name).
2. Files: `STATE.md` (overwritten whole), `plan-v<N>.md` (new versions only), `log.md` (append-only `<UTC> <agent> <event>`).
3. Read `STATE.md` and reconcile with git before starting; update it and append one `log.md` line before ending each round.
4. Executors change only `## Status`, `## Verification`, `## Gates`, `## Sessions`, and `status`/`updated`/`by`; `## Scope & constraints` is human-owned. Git or the remote wins over `STATE.md`; correct it and append a `reconcile` line.
5. Closeout moves the folder to `_done/<YYYY>/<key>/`; never store tokens, passwords, or credentials.

### STATE.md template

````markdown
# <key> - <title>
key: <key> | aliases: <old IDs or none> | ticket: <URL or none>
repos: <repo>, <repo>
status: <planned|in-progress|verified|delivered|blocked|done>
updated: <UTC> | by: <agent|human>

## Scope & constraints (human only)
## Repos & worktrees
- <repo> | branch <branch> | worktree <path> | base <branch>
## Status
Done: ...
Not done: ...
Next: ...
## Verification
- <UTC> <command or check> -> CLEAN|ISSUES: ...
## Gates (pending human decisions; BLOCKED reasons)
## Sessions
- <agent>: <session id> (<cwd>) | pr: <URL>
## Plan
current: plan-v<N>.md
````
