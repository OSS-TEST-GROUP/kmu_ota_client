#!/usr/bin/env bash
set -euo pipefail

project_root="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
source_dir="${project_root}/Machine_OTAClient"
build_dir="${BUILD_DIR:-${project_root}/build}"
install_dir="${INSTALL_PREFIX:-${project_root}/install}"

if [[ -z "${PARA_SDK:-}" ]]; then
    echo "PARA_SDK is required." >&2
    echo "Usage: PARA_SDK=/path/to/para-sdk ./scripts/build.sh" >&2
    exit 2
fi
if [[ ! -d "${PARA_SDK}" ]]; then
    echo "PARA_SDK directory does not exist: ${PARA_SDK}" >&2
    exit 2
fi

export PARA_SDK

if [[ -e "${build_dir}/CMakeCache.txt" ]]; then
    echo "Refusing a non-clean build directory: ${build_dir}" >&2
    echo "Choose a new BUILD_DIR." >&2
    exit 2
fi

"${project_root}/scripts/check_canonical_idl.sh"

cmake -S "${source_dir}" -B "${build_dir}" \
    -DPARA_SDK="${PARA_SDK}" \
    -D_idlc_executable="${project_root}/scripts/idlc-wrapper.sh" \
    -DCMAKE_INSTALL_PREFIX="${install_dir}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_TESTING=ON

cmake --build "${build_dir}" --parallel "${BUILD_JOBS:-4}"
ctest --test-dir "${build_dir}" --output-on-failure
cmake --install "${build_dir}"
