FROM rust:slim-trixie AS builder
RUN apt-get update && apt-get install -y --no-install-recommends cmake && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN cargo build --release

FROM rust:slim-trixie AS tester
RUN apt-get update && apt-get install -y --no-install-recommends cmake && rm -rf /var/lib/apt/lists/* \
    && rustup component add llvm-tools-preview \
    && cargo install cargo-llvm-cov cargo-audit --locked
WORKDIR /app
COPY . .

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /svc
COPY --from=builder /app/target/release/porkbun_ddns .
ENV RUST_LOG=info
CMD ["./porkbun_ddns"]