use std::process::Command;

use rust_starter::greet::greet;

#[test]
fn greets_named_input() {
    assert_eq!(greet("dummy"), "Hello, dummy!");
}

#[test]
fn greets_empty_input_as_world() {
    assert_eq!(greet(""), "Hello, world!");
}

#[test]
fn binary_prints_greeting() {
    let output = Command::new(env!(concat!("CARGO_BIN_EXE_", env!("CARGO_PKG_NAME"))))
        .output()
        .expect("binary should run");

    assert!(output.status.success());
    assert_eq!(String::from_utf8(output.stdout).unwrap(), "Hello, dummy!\n");
    assert!(output.stderr.is_empty());
}
