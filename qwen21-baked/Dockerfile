# Qwen-Image 2.1 BF16, model weights baked into the image (2026-12-05).
# Based on the r5 image unchanged: same ComfyUI 0.42.1, same comfyui-api, same baked LoRAs, same workflows,
# same start-qwen21.sh. The three BF16 files are the exact model-lock.json files (same revision, size and SHA-256).
# start-qwen21.sh skips a download when the file and its .sha256-ok marker match, so a node starts the API
# without the 32.4 GB download after the container runs. Each weight is its own layer.
FROM ghcr.io/aciskk/salad-qwen21-bf16:comfy0.42.1-qwen2.1-bf16-r5

ARG REVISION=0217efd1d9c9452e84f6448903d6e21bfa171ffd
ARG REPO_BASE=https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/${REVISION}
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN set -eux; f=vae/qwen_image_2.1_vae_bf16.safetensors; \
    sha=bb21f7473051e1ac368515dd3f2e15cd44d7a11748ee8823e1ddca3e4876b7c9; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 675509688; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=diffusion_models/qwen_image_2.1_bf16.safetensors; \
    sha=89f4158d066cc33906a199fca85634f766892dd78f49b6698dabf187ac86c4bc; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 14230280616; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=text_encoders/qwen3vl_8b_bf16.safetensors; \
    sha=68bdc82bc1b66851162ae656225e7e2068166b603db19bd5d5a3b90eb12669a9; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 17534334616; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"
