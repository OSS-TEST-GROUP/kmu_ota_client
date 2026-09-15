#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${PARA_SDK:-}" ]]; then
    echo "PARA_SDK must point to a PARA SDK installation" >&2
    exit 2
fi

idlc_path="${PARA_SDK}/share/cyclonedds/bin/idlc"
library_path="${PARA_SDK}/share/cyclonedds/lib"

if [[ ! -f "${idlc_path}" ]]; then
    echo "Cyclone DDS idlc not found: ${idlc_path}" >&2
    exit 2
fi

# Use the SDK-bundled Cyclone DDS libraries for IDL code generation.
exec /lib64/ld-linux-x86-64.so.2 \
    --library-path "${library_path}" \
    "${idlc_path}" -t "$@"
