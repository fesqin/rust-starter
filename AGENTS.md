# Contributor guidelines

- Keep changes focused and prefer the standard library and idiomatic Rust.
- Follow the [Rust Design Patterns idioms](https://rust-unofficial.github.io/patterns/idioms/index.html),
  including borrowing appropriately (for example `&str` rather than `&String`).
- Keep the binary entry point small and put reusable behavior in the library.
- Add deterministic tests for behavior and boundary cases with each change.
- Run `cargo fmt --all -- --check`, `cargo clippy --locked --all-targets -- -D warnings`,
  `cargo build --locked`, and `cargo test --locked` before proposing changes.
- Keep `Cargo.lock` committed for reproducible application builds. Update the
  documentation and container when their behavior or requirements change.
