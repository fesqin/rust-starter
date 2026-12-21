FROM rust:1.100-alpine AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src ./src
ARG VERSION=dev
RUN cargo build --locked --release

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /src/target/release/rust-starter /usr/local/bin/rust-starter
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/rust-starter"]
