<div align="center">

# Docker image for TTS WebUI ALL IN ONE

[![Docker Pulls](https://img.shields.io/docker/pulls/ashleykza/tts-webui?style=for-the-badge&logo=docker&label=Docker%20Pulls)](https://hub.docker.com/r/ashleykza/tts-webui)
[![Template Version](https://img.shields.io/github/v/tag/ashleykleynhans/tts-webui-docker?style=for-the-badge&logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4KPCEtLSBHZW5lcmF0b3I6IEFkb2JlIElsbHVzdHJhdG9yIDI2LjUuMywgU1ZHIEV4cG9ydCBQbHVnLUluIC4gU1ZHIFZlcnNpb246IDYuMDAgQnVpbGQgMCkgIC0tPgo8c3ZnIHZlcnNpb249IjEuMSIgaWQ9IkxheWVyXzEiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyIgeG1sbnM6eGxpbms9Imh0dHA6Ly93d3cudzMub3JnLzE5OTkveGxpbmsiIHg9IjBweCIgeT0iMHB4IgoJIHZpZXdCb3g9IjAgMCAyMDAwIDIwMDAiIHN0eWxlPSJlbmFibGUtYmFja2dyb3VuZDpuZXcgMCAwIDIwMDAgMjAwMDsiIHhtbDpzcGFjZT0icHJlc2VydmUiPgo8c3R5bGUgdHlwZT0idGV4dC9jc3MiPgoJLnN0MHtmaWxsOiM2NzNBQjc7fQo8L3N0eWxlPgo8Zz4KCTxnPgoJCTxwYXRoIGNsYXNzPSJzdDAiIGQ9Ik0xMDE3Ljk1LDcxMS4wNGMtNC4yMiwyLjM2LTkuMTgsMy4wMS0xMy44NiwxLjgyTDM4Ni4xNyw1NTUuM2MtNDEuNzItMTAuNzYtODYuMDItMC42My0xMTYuNiwyOS43MwoJCQlsLTEuNCwxLjM5Yy0zNS45MiwzNS42NS0yNy41NSw5NS44LDE2Ljc0LDEyMC4zbDU4NC4zMiwzMjQuMjNjMzEuMzYsMTcuNCw1MC44Miw1MC40NSw1MC44Miw4Ni4zMnY4MDYuNzYKCQkJYzAsMzUuNDktMzguNDEsNTcuNjctNjkuMTUsMzkuOTRsLTcwMy4xNS00MDUuNjRjLTIzLjYtMTMuNjEtMzguMTMtMzguNzgtMzguMTMtNjYuMDJWNjY2LjYzYzAtODcuMjQsNDYuNDUtMTY3Ljg5LDEyMS45Mi0yMTEuNjYKCQkJTDkzMy44NSw0Mi4xNWMyMy40OC0xMy44LDUxLjQ3LTE3LjcsNzcuODMtMTAuODRsNzQ1LjcxLDE5NC4xYzMxLjUzLDguMjEsMzYuOTksNTAuNjUsOC41Niw2Ni41N0wxMDE3Ljk1LDcxMS4wNHoiLz4KCQk8cGF0aCBjbGFzcz0ic3QwIiBkPSJNMTUyNy43NSw1MzYuMzhsMTI4Ljg5LTc5LjYzbDE4OS45MiwxMDkuMTdjMjcuMjQsMTUuNjYsNDMuOTcsNDQuNzMsNDMuODIsNzYuMTVsLTQsODU3LjYKCQkJYy0wLjExLDI0LjM5LTEzLjE1LDQ2Ljg5LTM0LjI1LDU5LjExbC03MDEuNzUsNDA2LjYxYy0zMi4zLDE4LjcxLTcyLjc0LTQuNTktNzIuNzQtNDEuOTJ2LTc5Ny40MwoJCQljMC0zOC45OCwyMS4wNi03NC45MSw1NS4wNy05My45Nmw1OTAuMTctMzMwLjUzYzE4LjIzLTEwLjIxLDE4LjY1LTM2LjMsMC43NS00Ny4wOUwxNTI3Ljc1LDUzNi4zOHoiLz4KCQk8cGF0aCBjbGFzcz0ic3QwIiBkPSJNMTUyNC4wMSw2NjUuOTEiLz4KCTwvZz4KPC9nPgo8L3N2Zz4K&logoColor=%23ffffff&label=Template%20Version&color=%23673ab7)](https://console.runpod.io/explore/3zyimdisfg)

</div>

Web UI for:
- Ace-Step
- Kimi Audio
- Piper TTS
- GPT-SoVITS
- CosyVoice
- XTTSv2
- DIA
- Kokoro
- OpenVoice
- ParlerTTS
- Stable Audio
- MMS
- StyleTTS2
- MAGNet
- AudioGen
- MusicGen
- Tortoise
- RVC
- Vocos
- Demucs
- SeamlessM4T
- Bark

The core v3 UI also includes Chains (node graph), the DAW, Synth, SFX pages,
sherpa-onnx engines, and audio.cpp studios.

## Installs

* Ubuntu 22.04 LTS
* CUDA 12.8
* Python 3.11.12 (system Python; engines get their own uv venvs)
* [TTS-WebUI](
  https://github.com/rsxdalv/TTS-WebUI) v3.1.0 (`core-v3.1.0`)
* Go launcher (built from source in the image)
* uv 0.13.6, and the uv platform is installed on first boot (uv, Python 3.10.11 and the tools, for the detected GPU)
* Torch 2.11.0 (base image; each engine installs the torch it needs)
* [Jupyter Lab](https://github.com/jupyterlab/jupyterlab)
* [code-server](https://github.com/coder/code-server)
* [runpodctl](https://github.com/runpod/runpodctl)
* [OhMyRunPod](https://github.com/kodxana/OhMyRunPod)
* [RunPod File Uploader](https://github.com/kodxana/RunPod-FilleUploader)
* [croc](https://github.com/schollz/croc)
* [rclone](https://rclone.org/)

## Available on Runpod

This image is designed to work on [Runpod](https://runpod.io?ref=2xxro4sy).
You can use my custom [Runpod template](https://console.runpod.io/explore/3zyimdisfg?ref=2xxro4sy)
to launch it on Runpod.

## Building the Docker image

> [!NOTE]
> You will need to edit the `docker-bake.hcl` file and update `REGISTRY_USER`,
> `RELEASE` and `TTS_WEBUI_VERSION`.  You can obviously edit the other values
> too, but these are the most important ones.

```bash
# Clone the repo
git clone https://github.com/ashleykleynhans/tts-webui-docker.git

# Log in to Docker Hub
docker login

# Build the image, tag the image, and push the image to Docker Hub
cd tts-webui-docker
docker buildx bake -f docker-bake.hcl --push
```

## Running Locally

### Install Nvidia CUDA Driver

- [Linux](https://docs.nvidia.com/cuda/cuda-installation-guide-linux/index.html)
- [Windows](https://docs.nvidia.com/cuda/cuda-installation-guide-microsoft-windows/index.html)

### Start the Docker container

```bash
docker run -d \
  --gpus all \
  -v /workspace \
  -p 3000:3000 \
  -p 7777:7777 \
  -p 8000:8000 \
  -p 8888:8888 \
  -p 2999:2999 \
  ashleykza/tts-webui:latest
```

You can obviously substitute the image name and tag with your own.

### Ports

| Connect Port | Internal Port | Description            |
|--------------|---------------|------------------------|
| 3000         | 3000          | TTS WebUI (nginx)      |
| 7777         | 7777          | Code Server            |
| 8000         | 8000          | Application Manager    |
| 8888         | 8888          | Jupyter Lab            |
| 2999         | 2999          | Runpod File Uploader   |

nginx proxies port 3000 to the Go launcher on 127.0.0.1:7770. The launcher
serves the React UI and the engine pages from that single port. nginx also
proxies the launcher API (`/api/ext`, `/api/steps`, `/api/app`, `/api/launcher`
and `/api/health`) from port 3000 to the control port (7999), which stays on
loopback inside the container, so extension installs work through the pod URL.
The install streams send a keepalive line while a step is quiet, so long installs
are not cut off by idle proxy timeouts. Slow engine calls (a first generation
that downloads its models, or one that waits on an engine start) and model
downloads send keepalives too, so the browser does not lose the response behind
the proxy.
The OpenAI-compatible API (7778, when enabled) also stays on the container.

### Engine environments

Since core v3 there is no shared Python environment. When you install an engine
from the UI, the launcher downloads a pinned uv and Python 3.10.11 and creates a
venv for that engine under `/workspace/TTS-WebUI/.venvs`, with its own torch
build for your GPU. The first install of each engine therefore takes a few
minutes and disk space; nothing is synced back into the image.

The first boot installs the shared uv platform for you. It detects the GPU
(`NVIDIA GPU` on a GPU pod, `CPU` otherwise), installs uv, Python and the tools
under `/workspace/TTS-WebUI/platforms/uv`, and points `HF_HOME` and `TORCH_HOME`
at `/workspace/TTS-WebUI/data/model-cache` so model downloads stay on the
volume. That is the one-time setup the Install button on an engine page cannot
do, so installs work from both the engine page and **Tools > Installed** without
a GPU prompt. The first boot takes a little longer while this runs, and if you
remove the platform from **Tools > Platforms** it stays removed on later boots.

Because the engine venvs live on `/workspace`, importing large packages such as
torch from a network volume can take several minutes on the first start. The
image gives a starting engine 10 minutes to listen (`TTS_ENGINE_READY_TIMEOUT`)
before the launcher marks it failed; if the engine comes up later, the page
clears the start error.

### Environment Variables

| Variable                  | Description                                                                   | Default               |
|---------------------------|-------------------------------------------------------------------------------|-----------------------|
| JUPYTER_LAB_PASSWORD      | Set a password for Jupyter lab                                                | not set - no password |
| DISABLE_AUTOLAUNCH        | Disable TTS WebUI from launching automatically                                | (not set)             |
| DISABLE_SYNC              | Disable syncing if using a RunPod network volume                              | (not set)             |
| TTS_ENGINE_READY_TIMEOUT  | How long a starting engine may take to listen (Go duration or seconds)        | 10m                   |

`TTS_GO_PROXY_LISTEN=loopback` and `TTS_GO_PRIVILEGED_REMOTE=1` are set by the
start script. The privileged routes (extension install and server settings) are
served on the public port because `config.json` sets
`proxy.block_privileged_on_main` to `false`, and nginx proxies the launcher API
to the control port with the token from `TTS_LAUNCHER_TOKEN`. That is what makes
engine installs work through the Runpod URL; there is no authentication in front
of it, so treat the pod URL as admin access.

## Logs

TTS WebUI creates a log file, and you can tail the log instead of
killing the service to view the logs.

| Application | Log file                |
|-------------|-------------------------|
| TTS WebUI   | /workspace/logs/tts.log |

For example:

```bash
tail -f /workspace/logs/tts.log
```

## Community and Contributing

Pull requests and issues on [GitHub](https://github.com/ashleykleynhans/tts-webui-docker)
are welcome. Bug fixes and new features are encouraged.

## Appreciate my work?

<a href="https://www.buymeacoffee.com/ashleyk" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" style="height: 60px !important;width: 217px !important;" ></a>
