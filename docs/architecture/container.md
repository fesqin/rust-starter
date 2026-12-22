# C4 Level 2: Container

Doc-ID: ARCH-CONTAINER-RUST-STARTER
Version: 1.1.0
Updated-UTC: 2026-12-22T11:21:16Z

The runnable, buildable, and deployable units inside `rust-starter`. A "container" in C4 terms is anything that executes, is built, or is deployed: the binary, the library crate, the tool binaries, the CI pipelines, and the static architecture site.

```mermaid
C4Container
    title Container diagram for rust-starter

    Person(contributor, "Contributor", "Runs make targets locally")

    Container_Boundary(repo, "rust-starter") {
        Container(cmd, "src/main.rs", "Rust binary", "Entry point; wiring only, calls the library")
        Container(internal, "src/lib.rs", "Rust library", "Reusable greeting logic in src/greet.rs")
        Container(makefile, "Makefile", "Make", "Build, test, lint, coverage, and vuln entry points")
        Container(toolbin, "bin/", "Rust and static binaries", "Built binary plus pinned cargo-audit, cargo-llvm-cov, and hadolint, git-ignored")
        Container(dockerfile, "Dockerfile", "Container image", "Multi-stage build producing a distroless non-root image")
        Container(pagesviewer, "docs/architecture/index.html", "Static HTML viewer", "Renders the Mermaid C4 sources in docs/architecture with pinned Mermaid")
        Container(pagesworkflow, ".github/workflows/pages.yaml", "GitHub Actions workflow", "Builds _site and deploys it to GitHub Pages on workflow_dispatch")
    }

    System_Ext(actions, "GitHub Actions", "CI: lint, dockerlint, test, vuln, coverage, and CodeQL jobs")
    System_Ext(pages, "GitHub Pages", "Hosts the rendered architecture diagrams")

    Rel(contributor, makefile, "Runs targets")
    Rel(makefile, cmd, "Builds via make build")
    Rel(makefile, internal, "Tests via make test and make coverage-check")
    Rel(makefile, toolbin, "Installs and invokes pinned tools")
    Rel(cmd, internal, "Calls greet")
    Rel(actions, makefile, "Runs make targets on push and pull request")
    Rel(actions, pagesworkflow, "Runs on workflow_dispatch")
    Rel(pagesworkflow, pagesviewer, "Copies into _site")
    Rel(pagesworkflow, pages, "Deploys _site to")
    Rel(dockerfile, cmd, "Builds and packages the binary")
    Rel(makefile, dockerfile, "Lints via make dockerlint and builds via docker compose")
```

## Notes

- `bin/` is a container because it holds executables, but it is git-ignored and MUST NOT be committed.
- `src/lib.rs` (with `src/greet.rs`) holds reusable logic; `src/main.rs` MUST stay wiring-only.
- `.github/workflows/pages.yaml` is manual (`workflow_dispatch`) and deploys `docs/architecture` to GitHub Pages; repositories created from this template MUST enable Pages with Source set to GitHub Actions before the first run.
