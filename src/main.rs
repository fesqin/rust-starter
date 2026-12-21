fn main() {
    println!("{}", rust_starter::greet("dummy"));
    println!("{}", option_env!("VERSION").unwrap_or("dev"));
}
