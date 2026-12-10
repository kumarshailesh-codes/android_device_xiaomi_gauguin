#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# All-in-one dependency setup helper for Xiaomi Mi 10i / Mi 10T Lite (gauguin) on AxionOS.
# Run from ROM root OR directly from device/xiaomi/gauguin:
#   bash device/xiaomi/gauguin/builder.sh [--shallow] [--fresh] [--dry-run]
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "${PWD}/build/envsetup.sh" ]]; then
    TOP="${PWD}"
elif [[ -f "${SCRIPT_DIR}/../../../build/envsetup.sh" ]]; then
    TOP="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
else
    echo "ERROR: Could not locate ROM root (build/envsetup.sh). Run from ROM source root." >&2
    exit 1
fi

SHALLOW=0
FRESH=0
DRY_RUN=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --shallow)
            SHALLOW=1
            shift
            ;;
        --fresh)
            FRESH=1
            shift
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        -h|--help)
            sed -n '5,9p' "${BASH_SOURCE[0]}"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

log() {
    printf '\n==> %s\n' "$*"
}

sync_repo() {
    local rel_path="$1"
    local repo_url="$2"
    local branch="$3"
    local use_lfs="${4:-0}"
    local replace_existing="${5:-0}"
    local dest="${TOP}/${rel_path}"

    log "Syncing ${rel_path} (${branch}) <- ${repo_url}"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [dry-run] dest=${dest} branch=${branch} lfs=${use_lfs} replace=${replace_existing} shallow=${SHALLOW} fresh=${FRESH}"
        return 0
    fi

    if [[ ("$FRESH" -eq 1 || "$replace_existing" -eq 1) && -e "$dest" ]]; then
        echo "Removing existing ${rel_path}..."
        rm -rf "$dest"
    fi

    if [[ -d "${dest}/.git" || -f "${dest}/.git" ]]; then
        if [[ -n "$(git -C "$dest" status --porcelain)" ]]; then
            echo "  Skipping pull in ${rel_path}: working tree has local changes."
        else
            git -C "$dest" fetch "$repo_url" "$branch"
            git -C "$dest" checkout -B "$branch" FETCH_HEAD
        fi
    else
        mkdir -p "$(dirname "$dest")"
        local clone_args=(-b "$branch")
        if [[ "$SHALLOW" -eq 1 ]]; then
            clone_args+=(--depth=1)
        fi
        git clone "${clone_args[@]}" "$repo_url" "$dest"
    fi

    if [[ "$use_lfs" -eq 1 ]]; then
        if command -v git-lfs >/dev/null 2>&1 || git lfs version >/dev/null 2>&1; then
            git -C "$dest" lfs install --local
            git -C "$dest" lfs pull
        else
            echo "ERROR: git-lfs is required for ${rel_path}!" >&2
            exit 1
        fi
    fi
}

log "ROM Root: ${TOP}"

# Device / Vendor / Kernel / Camera / Hardware / Audio / BCR dependencies (AxionOS)
sync_repo "kernel/xiaomi/gauguin" \
    "https://github.com/kumarshailesh-codes/android_kernel_xiaomi_gauguin.git" \
    "17" 0

sync_repo "vendor/xiaomi/gauguin" \
    "https://github.com/kumarshailesh-codes/proprietary_vendor_xiaomi_gauguin_17.git" \
    "staging/lineage-24.0-miuicamera" 0

sync_repo "device/xiaomi/miuicamera-gauguin" \
    "https://github.com/kumarshailesh-codes/android_device_xiaomi_miuicamera-gauguin.git" \
    "miuicamera-fixes" 0

sync_repo "vendor/xiaomi/miuicamera-gauguin" \
    "https://github.com/kumarshailesh-codes/android_vendor_xiaomi_miuicamera-gauguin.git" \
    "main" 1

sync_repo "hardware/xiaomi" \
    "https://github.com/xiaomi-sm7225-devs/android_hardware_xiaomi.git" \
    "lineage-24.0" 0

sync_repo "hardware/lineage/interfaces" \
    "https://github.com/xiaomi-sm7225-devs/android_hardware_lineage_interfaces.git" \
    "lineage-24.0" 0 1

sync_repo "hardware/qcom-caf/sm8250/audio" \
    "https://github.com/xiaomi-sm7225-devs/android_hardware_qcom_audio.git" \
    "lineage-24.0-caf-sm8250" 0 1

sync_repo "vendor/bcr" \
    "https://github.com/Chaitanyakm/vendor_bcr.git" \
    "main" 0

log "All AxionOS gauguin dependencies are ready."

if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would run: . build/envsetup.sh"
    exit 0
fi

cd "$TOP"
set +u
# shellcheck disable=SC1091
. build/envsetup.sh
set -u
