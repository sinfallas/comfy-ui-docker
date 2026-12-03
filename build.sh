#!/usr/bin/env bash
# Made by Sinfallas <sinfallas@yahoo.com>
# Licence: GPL-2
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
	echo -e "\e[00;31mERROR: NO debe ser root.\e[00m" >&2
	exit 1
fi

CURRENT_DATE="$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
VERSION="${VERSION:-0.46.0}"
COMFYUI_REF="${COMFYUI_REF:-}"
BUILD_DATE="${BUILD_DATE:-${CURRENT_DATE}}"
REPO="${REPO:-sinfallas/comfyui}"
export VERSION COMFYUI_REF BUILD_DATE REPO

bake_args=(--file docker-bake.hcl)
if [[ "${PUSH:-true}" == "true" ]]; then
	bake_args+=(--push)
fi

docker buildx bake "${bake_args[@]}" "$@"

echo "finalizado..."
