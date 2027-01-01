#!/usr/bin/env bash

mkdir -p /workspace/logs
echo "Starting TTS WebUI"
export PYTHONUNBUFFERED=1
export HF_HOME="/workspace"
export TORCH_HOME="/workspace"
# The Go router listens on 0.0.0.0:7770 because of --docker. nginx reaches it
# over loopback and sends Host: localhost:7770, so LAN mode stays off and the
# Host/Origin guards are satisfied without allowlisting the public hostname.
export TTS_GO_PROXY_LISTEN="loopback"
# A published port means the peer is never loopback. The privileged routes stay
# on the normal port (config.json proxy.block_privileged_on_main=false), and
# this lifts the peer check so extension installs work from a Runpod URL.
export TTS_GO_PRIVILEGED_REMOTE=1
# Engine venvs live on the network volume; importing torch can take minutes, so
# wait longer than the launcher's 120s default before marking a start failed.
export TTS_ENGINE_READY_TIMEOUT="${TTS_ENGINE_READY_TIMEOUT:-10m}"
# nginx proxies the launcher API (/api/ext, /api/steps, ...) from the public
# port to the control port and sends this token; it must match nginx.conf.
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
echo "TTS WebUI started"
echo "Log file: /workspace/logs/tts.log"
