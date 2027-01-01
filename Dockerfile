ARG BASE_IMAGE

# Clone the TTS WebUI sources at the pinned release tag. The tag is a build
# argument so the image version (RELEASE) and the upstream version can move
# independently.
FROM alpine:3.21 AS source
ARG TTS_WEBUI_VERSION
# launcher-token.patch lets the Docker image pin the launcher API token so nginx
# can proxy the launcher API (/api/ext, /api/steps, ...) from the public port.
# stream-keepalive.patch keeps install streams alive through proxies when a step
# prints nothing for minutes.
# engine-ready-timeout.patch makes the engine ready timeout configurable with
# TTS_ENGINE_READY_TIMEOUT and clears the start error if a slow engine comes up.
# long-request-keepalive.patch keeps slow engine calls and model downloads alive
# through proxies, and makes the page recognise late errors.
COPY build/patches/ /tmp/patches/
RUN apk add --no-cache git ca-certificates \
    && git clone --depth 1 --branch "${TTS_WEBUI_VERSION}" \
        https://github.com/rsxdalv/TTS-WebUI.git /src \
    && git -C /src apply /tmp/patches/launcher-token.patch /tmp/patches/stream-keepalive.patch /tmp/patches/engine-ready-timeout.patch /tmp/patches/long-request-keepalive.patch \
    && rm -rf /src/.git

# Build the Go launcher. Since core-v3.0.0 the app is a Go binary (router, React
# UI, extension manager) instead of server.py and Gradio. The bootstrap command
# installs the uv platform on first boot with the same installer code.
FROM golang:1.27 AS launcher
WORKDIR /src/core
COPY --from=source /src/core /src/core
COPY build/bootstrap_uv_platform.go /src/core/cmd/bootstrap-uv-platform/main.go
RUN CGO_ENABLED=0 go build -trimpath -o /out/tts-webui ./cmd/tts-webui \
    && CGO_ENABLED=0 go build -trimpath -o /out/bootstrap-uv-platform ./cmd/bootstrap-uv-platform

# Build the React UI static export. Node here is a build dependency only; the
# TTS UI is served from frontend/out by the Go launcher. The runtime image gets
# Node 22 for the Application Manager.
FROM node:22 AS frontend
WORKDIR /src/frontend
COPY --from=source /src/frontend /src/frontend
RUN npm install && npm run build:static

FROM ${BASE_IMAGE}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
# Engine venvs live on the network volume; importing torch can take minutes, so
# wait longer than the launcher's 120s default before marking a start failed.
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=on \
    SHELL=/bin/bash \
    HF_HOME=/workspace \
    TORCH_HOME=/workspace \
    TTS_ENGINE_READY_TIMEOUT=10m

RUN apt-get update && apt-get install -y \
    libavformat-dev \
    libavcodec-dev \
    libavdevice-dev \
    libavutil-dev \
    libavfilter-dev \
    libswscale-dev \
    libswresample-dev \
    ffmpeg \
    pkg-config \
    git \
    build-essential \
    python3-dev \
    python3-venv \
    python-is-python3 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Node 22 runs the Application Manager. The base image ships Node 12, which the
# current app-manager no longer supports, so copy Node from the build stage.
COPY --from=frontend /usr/local/bin/node /usr/local/bin/node
COPY --from=frontend /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && node --version

# uv at the version the launcher's uv platform pins
# (core/internal/platform/uv/pin.go). Engines get their own Python 3.10.11 venv
# from uv on first install; the system Python runs no app code.
RUN python3 -m pip install --no-cache-dir uv==0.13.6

# Install TTS WebUI core v3.1.0
COPY --from=source /src /TTS-WebUI
COPY --from=frontend /src/frontend/out /TTS-WebUI/frontend/out
COPY --from=launcher /out/tts-webui /usr/local/bin/tts-webui
COPY --from=launcher /out/bootstrap-uv-platform /usr/local/bin/bootstrap-uv-platform

# Copy configuration files
COPY config.json /TTS-WebUI/config.json
COPY .env /TTS-WebUI/.env

# Install Application Manager
ARG APP_MANAGER_VERSION
COPY --chmod=755 build/install_app_manager.sh /install_app_manager.sh
RUN /install_app_manager.sh
COPY app-manager/config.json /app-manager/public/config.json
COPY --chmod=755 app-manager/*.sh /app-manager/scripts/

# Remove existing SSH host keys
RUN rm -f /etc/ssh/ssh_host_*

# NGINX Proxy
COPY nginx/nginx.conf /etc/nginx/nginx.conf

# Set template version
ARG RELEASE
ENV TEMPLATE_VERSION=${RELEASE}

# Copy the scripts
WORKDIR /
COPY --chmod=755 scripts/* ./

# Start the container
SHELL ["/bin/bash", "--login", "-c"]
CMD [ "/start.sh" ]
