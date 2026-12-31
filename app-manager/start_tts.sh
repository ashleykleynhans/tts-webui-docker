#!/usr/bin/env bash
mkdir -p /workspace/logs
export PYTHONUNBUFFERED=1
export HF_HOME="/workspace"
export TORCH_HOME="/workspace"
export TTS_GO_PROXY_LISTEN="loopback"
export TTS_GO_PRIVILEGED_REMOTE=1
# Must match the token nginx sends when it proxies the launcher API.
export TTS_LAUNCHER_TOKEN="tts-webui-docker"
export PATH="/usr/local/bin:${PATH}"
cd /workspace/TTS-WebUI
nohup tts-webui launch \
    --root /workspace/TTS-WebUI \
    --docker \
    --start \
    --system-python \
    --no-browser \
    > /workspace/logs/tts.log 2>&1 &
