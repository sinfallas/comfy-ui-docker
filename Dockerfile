# syntax=docker/dockerfile:1

ARG BASE_IMAGE=sinfallas/base-python-uv:3.13
ARG VARIANT=nvidia

FROM ${BASE_IMAGE} AS base
ARG COMFYUI_REF=v0.46.0
LABEL org.opencontainers.image.authors="Jesus Palencia <sinfallas@gmail.com>"
ENV DEBIAN_FRONTEND=noninteractive \
    UV_SYSTEM_PYTHON=1
WORKDIR /app
USER root
RUN mkdir -p /var/lib/apt/lists/partial \
    && apt-get update -qq \
    && apt-get -y dist-upgrade \
    && apt-get -y install --no-install-recommends curl git \
    && apt-get clean \
    && apt-get -y autoremove \
    && rm -rf /var/lib/apt /var/lib/dpkg /var/lib/cache /var/lib/log /var/cache/* /var/log/apt/* /tmp/*
RUN git clone --branch "${COMFYUI_REF}" --depth 1 https://github.com/comfyanonymous/ComfyUI.git . \
    && chown -R 1000:1000 /app

FROM base AS torch-amd
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/rocm7.2

FROM base AS torch-amd-rdna3
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install --pre torch torchvision torchaudio --index-url https://rocm.nightlies.amd.com/v2/gfx110X-all/

FROM base AS torch-amd-rdna35
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install --pre torch torchvision torchaudio --index-url https://rocm.nightlies.amd.com/v2/gfx1151/

FROM base AS torch-amd-rdna4
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install --pre torch torchvision torchaudio --index-url https://rocm.nightlies.amd.com/v2/gfx120X-all/

FROM base AS torch-intel
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/xpu

FROM base AS torch-nvidia
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu130

FROM torch-${VARIANT} AS final
RUN --mount=type=cache,target=/root/.cache/uv \
    uv pip install -r requirements.txt \
    && uv pip install -r manager_requirements.txt
USER 1000
EXPOSE 8188
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8188/ >/dev/null || exit 1
CMD ["python", "main.py", "--listen", "0.0.0.0", "--front-end-version", "Comfy-Org/ComfyUI_frontend@latest", "--enable-manager"]
ARG BUILD_DATE=""
ARG VERSION=""
LABEL org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.version="${VERSION}"
