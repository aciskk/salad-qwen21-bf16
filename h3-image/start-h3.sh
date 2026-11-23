#!/usr/bin/env bash
set -Eeuo pipefail

MODEL_ROOT="${MODEL_DIR:-/opt/ComfyUI/models}"
REVISION="89c635085f539d03ad35485ed542c5a286e3c6d6"
REPO_BASE="https://huggingface.co/Comfy-Org/MiniMax-H3-Image/resolve/${REVISION}"

log() {
  printf '[h3-start] %s\n' "$*"
}

download_verified() {
  local relative_path="$1"
  local expected_size="$2"
  local expected_sha256="$3"
  local destination="${MODEL_ROOT}/${relative_path}"
  local partial="${destination}.part"
  local marker="${destination}.sha256-ok"
  local url="${REPO_BASE}/${relative_path}?download=true"
  local reserve_bytes=5000000000
  local partial_size=0
  local remaining_bytes=0
  local available_bytes=0

  mkdir -p "$(dirname "${destination}")"

  if [[ -f "${destination}" && -f "${marker}" ]] \
      && [[ "$(stat -c '%s' "${destination}")" == "${expected_size}" ]] \
      && [[ "$(<"${marker}")" == "${expected_sha256}" ]]; then
    log "Using verified cached model: ${relative_path}"
    return
  fi

  if [[ -f "${destination}" ]]; then
    log "Existing unverified model will be replaced: ${relative_path}"
    rm -f "${destination}" "${marker}"
  fi

  if [[ -f "${partial}" ]]; then
    partial_size="$(stat -c '%s' "${partial}")"
    if (( partial_size > expected_size )); then
      log "Oversized partial file will be discarded: ${relative_path}"
      rm -f "${partial}"
      partial_size=0
    fi
  fi

  remaining_bytes=$((expected_size - partial_size))
  available_bytes="$(df -PB1 "${MODEL_ROOT}" | awk 'NR==2 {print $4}')"
  if (( available_bytes < remaining_bytes + reserve_bytes )); then
    log "Not enough free disk for ${relative_path}: ${available_bytes} bytes available, $((remaining_bytes + reserve_bytes)) required including reserve"
    return 1
  fi

  if (( partial_size < expected_size )); then
    log "Downloading ${relative_path} (${partial_size}/${expected_size} bytes already present)"
    curl --location --fail --show-error --silent \
      --retry 8 --retry-delay 5 --retry-all-errors \
      --continue-at - --output "${partial}" "${url}"
  else
    log "A complete partial file is present; verifying ${relative_path}"
  fi

  if [[ "$(stat -c '%s' "${partial}")" != "${expected_size}" ]]; then
    log "Size mismatch for ${relative_path}; removing partial file"
    rm -f "${partial}"
    return 1
  fi

  if ! printf '%s  %s\n' "${expected_sha256}" "${partial}" | sha256sum --check --status; then
    log "SHA256 mismatch for ${relative_path}; removing corrupt partial file"
    rm -f "${partial}" "${marker}"
    return 1
  fi
  mv -f "${partial}" "${destination}"
  printf '%s' "${expected_sha256}" > "${marker}"
  log "Verified ${relative_path}"
}


mkdir -p "${MODEL_ROOT}"

# MiniMax-H3-Image（Comfy-Org 官方 ComfyUI 打包，原版權重量化，不是社區改版）
# 32GB 顯存＋38GB 記憶體：預設 w4a8 圖像模型＋nvfp4 文字編碼器（合計約 29GB）
download_verified \
  "diffusion_models/minimax_h3_image_pruned_w4a8.safetensors" \
  "12549794530" \
  "517cc19b85348386f4df7c806dce80d839d0899e7cdaa3e1dbb09de964381dbb"

download_verified \
  "text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors" \
  "15687142551" \
  "35a88d51044231fe332301d7a62aa81e3f2cba62febeb446e2c1e3e0ef76f2c6"

download_verified \
  "vae/minimax_h3_image_vae_fp16.safetensors" \
  "1168505312" \
  "d80e9c2e5cfc9844869961ff5a58c9a9e52182df6bfb30b26018dd7f348721af"

# 選用：H3_INT8=1 另下 int8 圖像模型（約 21GB，畫質較好，但 38GB 記憶體可能不夠）
if [[ "${H3_INT8:-0}" == "1" ]]; then
  download_verified \
    "diffusion_models/minimax_h3_image_pruned_int8_convrot.safetensors" \
    "20979314802" \
    "83eb140f1ff95c068f8a6886e6d3f3d0d4ab2e07bb2fe6d2ef992a51146ee622"
fi

log "All MiniMax-H3-Image model files are ready; starting ComfyUI API"
exec /opt/comfyui-api
