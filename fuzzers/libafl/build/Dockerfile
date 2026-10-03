# syntax=docker/dockerfile:1.7
FROM parent_image

ENV DEBIAN_FRONTEND=noninteractive
# The benchmark image's /usr replaces the builder's, so the Rust toolchain lives in /opt/rust.
ENV RUSTUP_HOME=/opt/rust/rustup
ENV CARGO_HOME=/opt/rust/cargo
ENV PATH=/opt/rust/cargo/bin:$PATH

WORKDIR /work

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        curl \
        git \
        python3-dev \
        python3-pip && \
    rm -rf /var/lib/apt/lists/*

RUN curl -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --profile minimal --default-toolchain 1.97.0

# One crate builds the fuzzers of this directory and of its child fuzzers.
COPY fuzzer /libafl
# The Nautilus fuzzer embeds the Python 3.12 of Ubuntu 24.04, which its runner installs.
RUN cd /libafl && PYO3_PYTHON=python3.12 cargo build --release --locked
