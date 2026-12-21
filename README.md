# rust-starter

A Rust application template based on [go-repo](https://github.com/festum/go-repo).
The example prints a greeting and a build version (`dev` by default).

## Development

Install stable Rust with [rustup](https://rustup.rs/), including the `rustfmt`
and `clippy` components. On Linux, macOS, and Windows:

```sh
cargo run --locked
cargo fmt --all -- --check
cargo clippy --locked --all-targets -- -D warnings
cargo build --locked
cargo test --locked
```

Set the `VERSION` environment variable when building to embed a different
version. For example, on a POSIX shell: `VERSION=1.2.3 cargo build --locked`.
The container accepts the same value as a build argument:

```sh
docker build --build-arg VERSION=1.2.3 -t rust-starter:dummy .
docker run --rm rust-starter:dummy
```

Alternatively, run `docker compose up --build` for the default version.
The image uses a non-root distroless runtime.

## Automation

CI checks formatting, Clippy, build and tests on Linux, macOS and Windows. It
also lints, builds and runs the container on Linux and checks dependencies with
`cargo-audit`; the checks run on pull requests, pushes to `main`, manually and
weekly. Dependabot groups weekly Docker, GitHub Actions and Cargo updates
separately. Dependabot auto-merge requires auto-merge to be enabled and the CI
checks configured as required in the repository's branch rules.

As in the source template, pushes to `main` and manual dispatches trigger
automatic tags and GitHub releases. The bump defaults to patch; Conventional
Commits can request minor or major bumps. Releases run independently of CI,
so protect `main` with required checks.

See [AGENTS.md](AGENTS.md) for contributor guidelines.
