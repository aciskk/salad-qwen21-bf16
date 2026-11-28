# MiniMax-H3-Image, model weights baked into the image (trial build, 2026-11-29).
# Based on the r1 image, so ComfyUI, the H3 nodes and start-h3.sh are unchanged.
# start-h3.sh skips a download when the file and its .sha256-ok marker match,
# so a node starts the API without the ~29 GB download after the container runs.
# Each weight is its own layer; layer sizes are reported by the build workflow.
FROM ghcr.io/aciskk/salad-h3-image:comfy0.46.2-h3image-w4a8-r1

ARG REVISION=89c635085f539d03ad35485ed542c5a286e3c6d6
ARG REPO_BASE=https://huggingface.co/Comfy-Org/MiniMax-H3-Image/resolve/${REVISION}
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN set -eux; f=vae/minimax_h3_image_vae_fp16.safetensors; \
    sha=d80e9c2e5cfc9844869961ff5a58c9a9e52182df6bfb30b26018dd7f348721af; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 1168505312; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=diffusion_models/minimax_h3_image_pruned_w4a8.safetensors; \
    sha=517cc19b85348386f4df7c806dce80d839d0899e7cdaa3e1dbb09de964381dbb; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 12549794530; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors; \
    sha=35a88d51044231fe332301d7a62aa81e3f2cba62febeb446e2c1e3e0ef76f2c6; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 15687142551; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"
