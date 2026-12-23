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
    mkdir -p /out && \
    cp "target/release/$bin" "/out/$bin" && \
    ln -s "$bin" /out/start

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/ /usr/local/bin/
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/start"]
