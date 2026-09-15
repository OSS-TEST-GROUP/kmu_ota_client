#!/usr/bin/env bash
set -euo pipefail

project_root="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
install_dir="${INSTALL_PREFIX:-${project_root}/install}"

export PARA_ROOT="${PARA_ROOT:-${install_dir}}"
export PARA_CORE="${PARA_CORE:-${PARA_ROOT}}"
export PARA_CONF="${PARA_CONF:-${PARA_CORE}/etc}"
export PARA_DATA="${PARA_DATA:-${PARA_CORE}/var}"
export PARA_APPL="${PARA_APPL:-${PARA_CORE}/opt}"
export OTA_CLIENT_CONFIG="${OTA_CLIENT_CONFIG:-${install_dir}/opt/OTAClient/etc/ota_client_config.json}"
export MMF_DDS_DOMAIN_ID="${MMF_DDS_DOMAIN_ID:-${DDS_DOMAIN_ID:-42}}"

exec "${install_dir}/opt/OTAClient/bin/OTAClient"
