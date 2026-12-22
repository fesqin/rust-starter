FROM rust:1.100.1-alpine AS build

WORKDIR /src
COPY Cargo.toml Cargo.lock build.rs ./
COPY .cargo ./.cargo
COPY src ./src
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/target \
    cargo build --locked --release --bin rust-starter && \
    cp target/release/rust-starter /rust-starter

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /rust-starter /usr/local/bin/rust-starter
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/rust-starter"]
