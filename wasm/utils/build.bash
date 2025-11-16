#!/bin/env bash

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
BUILD_DIR=${SCRIPT_DIR}/../build
PROJECT_ROOT=${SCRIPT_DIR}/../../
DOCKERFILE_PATH=${SCRIPT_DIR}/../utils/Dockerfile

mkdir -p ${BUILD_DIR}

podman build ${PROJECT_ROOT} -f ${DOCKERFILE_PATH} -t cayley-builder:latest

echo "Extracting build result..."
podman run --rm --entrypoint cat cayley-builder:latest \
    /workspace/bundle.tar >${BUILD_DIR}/bundle.tar
podman run --rm --entrypoint cat cayley-builder:latest \
    /workspace/web.tar >${BUILD_DIR}/web.tar
podman run --rm --entrypoint cat cayley-builder:latest \
    /workspace/commonjs.tar >${BUILD_DIR}/commonjs.tar

tar -xvf ${BUILD_DIR}/bundle.tar
tar -xvf ${BUILD_DIR}/web.tar
tar -xvf ${BUILD_DIR}/commonjs.tar