FROM rust:1-alpine AS build

WORKDIR /src
COPY Cargo.toml Cargo.lock build.rs ./
COPY .cargo ./.cargo
COPY src ./src
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/target \
    bin="$(awk -F'"' '/^name = "/ { print $2; exit }' Cargo.toml)" && \
    cargo build --locked --release --bin "$bin" && \
    mkdir -p /usr/local/bin && \
    cp "target/release/$bin" /usr/local/bin/app

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /usr/local/bin/app /usr/local/bin/app
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/app"]
