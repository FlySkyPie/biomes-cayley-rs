# This dockerfile used to solving dependency hell from original project,
# by using multiple stage build with different version of Cargo (Rust).
#
# The process would generate 3 types of build,
# See more detail at: https://wasm-bindgen.github.io/wasm-bindgen/reference/deployment.html

FROM docker.io/library/rust:1.70.0-slim-bookworm AS wasm-build

RUN rustup target add wasm32-unknown-unknown

WORKDIR /workspace

COPY . .

RUN cargo build --target wasm32-unknown-unknown --release \
    --manifest-path Cargo.toml \
    --package wasm 

# ---

FROM docker.io/library/rust:1.83.0-slim-bookworm as bindgen-base

RUN apt-get update -y && apt-get install -y pkg-config libssl-dev

RUN cargo install --version 0.2.83 wasm-bindgen-cli

# ---
# Build required extra loader
FROM bindgen-base AS bundler-builder

WORKDIR /workspace

COPY --from=wasm-build /workspace/target/wasm32-unknown-unknown/release/cayley.wasm .

RUN wasm-bindgen cayley.wasm \
    --out-dir dist/bundle \
    --target bundler

RUN tar cvf bundle.tar dist/bundle

# ---
# Build used by Web ESM
FROM bindgen-base AS web-builder

WORKDIR /workspace

COPY --from=wasm-build /workspace/target/wasm32-unknown-unknown/release/cayley.wasm .

RUN wasm-bindgen cayley.wasm \
    --out-dir dist/web \
    --target web

RUN tar cvf web.tar dist/web

# ---
# Build used by CommonJS
FROM bindgen-base AS nodejs-builder

WORKDIR /workspace

COPY --from=wasm-build /workspace/target/wasm32-unknown-unknown/release/cayley.wasm .

RUN wasm-bindgen cayley.wasm \
    --out-dir dist/commonjs \
    --target nodejs

RUN tar cvf commonjs.tar dist/commonjs

# ---

FROM docker.io/library/rust:1.70.0-slim-bookworm AS result

WORKDIR /workspace

COPY --from=bundler-builder /workspace/bundle.tar .
COPY --from=web-builder /workspace/web.tar .
COPY --from=nodejs-builder /workspace/commonjs.tar .
