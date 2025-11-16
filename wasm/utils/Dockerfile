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

FROM bindgen-base AS wasm-bundler

WORKDIR /workspace

COPY --from=wasm-build /workspace/target/wasm32-unknown-unknown/release/cayley.wasm .

RUN wasm-bindgen cayley.wasm \
    --out-dir dist/wasm_bundler \
    --target bundler

RUN tar cvf wasm_bundler.tar dist/wasm_bundler

# ---

FROM bindgen-base AS nodejs-bundler

WORKDIR /workspace

COPY --from=wasm-build /workspace/target/wasm32-unknown-unknown/release/cayley.wasm .

RUN wasm-bindgen cayley.wasm \
    --out-dir dist/wasm_nodejs \
    --target nodejs

RUN tar cvf wasm_nodejs.tar dist/wasm_nodejs

# ---

FROM docker.io/library/rust:1.70.0-slim-bookworm AS result

WORKDIR /workspace

COPY --from=wasm-bundler /workspace/wasm_bundler.tar .
COPY --from=nodejs-bundler /workspace/wasm_nodejs.tar .
