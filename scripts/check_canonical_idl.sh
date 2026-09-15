#!/usr/bin/env bash
set -euo pipefail

project_root="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
return_value_idl="${project_root}/Machine_OTAClient/idl/common/ReturnValue.idl"
client_service_idl="${project_root}/Machine_OTAClient/idl/ota_mgr/OtamClientServiceMsg.idl"

# SHA-256 values from oss_multisw_framework v0.2.0 (d2863b6).
expected_return_value="c3e6767a543dbf3805f80a1d04a15e9928f3a6899563461407cbd6617c5d33b5"
expected_client_service="609cc50fcf0aac56ce18a92325c8f95029e9a9bb8c17151808f9a967781c3432"

verify_checksum() {
    local file="$1"
    local expected="$2"
    local actual
    actual="$(sha256sum "${file}" | awk '{print $1}')"
    if [[ "${actual}" != "${expected}" ]]; then
        echo "MMF v0.2.0 IDL checksum mismatch: ${file}" >&2
        echo "expected=${expected}" >&2
        echo "actual=${actual}" >&2
        exit 1
    fi
}

verify_checksum "${return_value_idl}" "${expected_return_value}"
verify_checksum "${client_service_idl}" "${expected_client_service}"

if [[ -n "${MMF_ROOT:-}" ]]; then
    mmf_return_value="${MMF_ROOT}/idl/dds/common/ReturnValue.idl"
    mmf_client_service="${MMF_ROOT}/idl/dds/ota_mgr/OtamClientServiceMsg.idl"
    if [[ ! -f "${mmf_return_value}" || ! -f "${mmf_client_service}" ]]; then
        echo "MMF_ROOT does not contain the expected OTA IDL files: ${MMF_ROOT}" >&2
        exit 2
    fi
    cmp "${mmf_return_value}" "${return_value_idl}"
    cmp "${mmf_client_service}" "${client_service_idl}"
    echo "Client IDL matches MMF_ROOT byte-for-byte."
else
    echo "Client IDL matches the pinned MMF v0.2.0 checksums."
fi
