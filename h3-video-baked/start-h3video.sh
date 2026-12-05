#!/usr/bin/env bash
set -Eeuo pipefail

MODEL_ROOT="${MODEL_DIR:-/opt/ComfyUI/models}"
REVISION="4b53a35191437de05370da548e59aeabe2a5a09a"
REPO_BASE="https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/${REVISION}"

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

# MiniMax-H3 video（Comfy-Org 官方 I2V 範本那四個檔）。映像裡已有的會印 Using verified cached model，不重下。
download_verified \
  "text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors" \
  "15687142551" \
  "35a88d51044231fe332301d7a62aa81e3f2cba62febeb446e2c1e3e0ef76f2c6"

download_verified \
  "diffusion_models/minimax_h3_fl2va_pruned_int8_convrot.safetensors" \
  "20970379616" \
  "e889202c41dafb67b10d67b97f0d8541508036a6090af23425a5c2615d03c47a"

download_verified \
  "vae/minimax_h3_video_vae_int8_convrot.safetensors" \
  "2811065184" \
  "52a2c8c73583c86e4f41cdcce3a6ad0ea562987bc0bf3d60a0cef5f5c8e60c0e"

download_verified \
  "vae/minimax_h3_audio_vae_fp32.safetensors" \
  "605254808" \
  "8e505d95dd1561d47abd43d4238fd40d9bb1ae9e147ed0a4cba778d76ae4db48"

download_verified \
  "loras/minimax_h3_fl2v_turbo_8step_v1.0_comfyui_bf16.safetensors" \
  "1956193000" \
  "2339acdf19bfe123f46b971ea35d367a84adb85de43627e1eceafa5a5b2b111e"

log "All MiniMax-H3 video model files are ready; starting ComfyUI API"
exec /opt/comfyui-api
