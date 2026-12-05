# MiniMax-H3 video (first/last frame to video with audio, official Comfy-Org template
# video_minimax_h3_i2v: fl2va pruned int8 + qwen3vl 32b nvfp4 + video VAE int8 + audio VAE).
# Half-baked (2026-12-05): all four files together are about 40 GB, over Salad's 35 GB
# compressed image limit. The diffusion model, both VAEs and the optional turbo 8-step LoRA
# are baked in; the 15.7 GB text encoder is downloaded and verified at container start.
# Based on the H3 image r1 image (ComfyUI 0.46.2 already has the MiniMaxH3 video nodes,
# comfyui-api 1.19.2). A separate start script; the image models are not downloaded.
FROM ghcr.io/aciskk/salad-h3-image:comfy0.46.2-h3image-w4a8-r1

ARG REVISION=4b53a35191437de05370da548e59aeabe2a5a09a
ARG REPO_BASE=https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/${REVISION}
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# No warmup prompt: a video warmup would take minutes of GPU time on every start.
ENV WARMUP_PROMPT_FILE=""

COPY start-h3video.sh /opt/h3/start-h3video.sh
RUN chmod 0755 /opt/h3/start-h3video.sh && mkdir -p /opt/ComfyUI/models/loras

RUN set -eux; f=vae/minimax_h3_audio_vae_fp32.safetensors; \
    sha=8e505d95dd1561d47abd43d4238fd40d9bb1ae9e147ed0a4cba778d76ae4db48; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 605254808; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=vae/minimax_h3_video_vae_int8_convrot.safetensors; \
    sha=52a2c8c73583c86e4f41cdcce3a6ad0ea562987bc0bf3d60a0cef5f5c8e60c0e; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 2811065184; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=loras/minimax_h3_fl2v_turbo_8step_v1.0_comfyui_bf16.safetensors; \
    sha=2339acdf19bfe123f46b971ea35d367a84adb85de43627e1eceafa5a5b2b111e; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 1956193000; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

RUN set -eux; f=diffusion_models/minimax_h3_fl2va_pruned_int8_convrot.safetensors; \
    sha=e889202c41dafb67b10d67b97f0d8541508036a6090af23425a5c2615d03c47a; \
    mkdir -p "/opt/ComfyUI/models/$(dirname "$f")"; \
    curl --location --fail --show-error --silent --retry 8 --retry-delay 5 --retry-all-errors -o "/opt/ComfyUI/models/$f" "${REPO_BASE}/$f?download=true"; \
    test "$(stat -c %s "/opt/ComfyUI/models/$f")" = 20970379616; \
    echo "$sha  /opt/ComfyUI/models/$f" | sha256sum --check --status; \
    printf '%s' "$sha" > "/opt/ComfyUI/models/$f.sha256-ok"

CMD ["/opt/h3/start-h3video.sh"]
