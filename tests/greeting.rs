use std::process::Command;

use rust_starter::greet;

#[test]
fn greets_named_and_empty_inputs() {
    assert_eq!(greet("dummy"), "Hello, dummy!");
    assert_eq!(greet(""), "Hello, world!");
    assert_eq!(greet("世界"), "Hello, 世界!");
}

#[test]
fn binary_prints_greeting_and_version() {
    let output = Command::new(env!("CARGO_BIN_EXE_rust-starter"))
        .output()
        .expect("binary should run");

    assert!(output.status.success());
    let version = option_env!("VERSION").unwrap_or("dev");
    assert_eq!(
        String::from_utf8(output.stdout).unwrap(),
        format!("Hello, dummy!\n{version}\n")
    );
    assert!(output.stderr.is_empty());
}
