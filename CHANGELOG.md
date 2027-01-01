# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v3.1.4] - 2027-01-01

### Fixed
- Slow engine calls and model downloads no longer end with a network error. The bundled engine pages keep a slow `/api/gradio/*` call alive with whitespace heartbeats while the engine starts, loads its models or generates, and report a late error instead of dropping the connection. Model downloads send NDJSON keepalive lines during quiet Hub lookups and disk writes. Both are added by `build/patches/long-request-keepalive.patch`.
- `RELEASE` bumped to `v3.1.4`

## [v3.1.3] - 2027-01-01

### Fixed
- Slow engine starts are no longer marked failed after 2 minutes. Engine venvs live on `/workspace`, and importing torch from a network volume can take minutes. The image now sets `TTS_ENGINE_READY_TIMEOUT=10m`, read by the launcher through `build/patches/engine-ready-timeout.patch`; the engine page also clears the start error if the engine becomes ready later.
- `RELEASE` bumped to `v3.1.3`

## [v3.1.2] - 2027-01-01

### Fixed
- Extension installs no longer end with `Error: network error` after a few minutes. The launcher's NDJSON install stream could stay silent while uv resolved requirements or downloaded models, and proxies closed the idle connection. `build/patches/stream-keepalive.patch` adds a JSON keepalive line every 10 seconds (and `X-Accel-Buffering: no`) to the extcatalog stream, and flushes the response headers immediately.
- `RELEASE` bumped to `v3.1.2`

## [v3.1.1] - 2027-01-01

### Fixed
- Extension installs work again from the public port. TTS-WebUI core v3.1.0 moved the Extensions page and engine page installs to the launcher's `/api/ext/*` API, which listens on the loopback control port (7999) only, so the normal port returned `HTTP 404` and Tools > Installed was read-only. nginx now proxies `/api/ext/`, `/api/steps/`, `/api/app/`, `/api/launcher/` and `/api/health` to port 7999 with the launcher token. The token is pinned with `TTS_LAUNCHER_TOKEN` via `build/patches/launcher-token.patch`, which is applied to the upstream source at build time.
- `RELEASE` bumped to `v3.1.1`

## [v3.1.0] - 2026-12-31

### Added
- Support for TTS-WebUI core v3.1.0 (`core-v3.1.0`), including zero-gradio runtime and page parity, the unified Extensions catalog, audio.cpp v0.9.9, and the new engines and extensions from the upstream release (Kitten-ASR, Magenta RealTime 3, Kyutai TTS, YuE2, ACE Music v1 Flash, SoulX-Singer, Basic Pitch, SRT Tools, VibeVoice Realtime, UltraSinger, Orpheus TTS 3B, RVC Training)

### Changed
- `TTS_WEBUI_VERSION` in `docker-bake.hcl` bumped from `core-v3.0.0` to `core-v3.1.0`
- Base image `ashleykza/runpod-base` bumped from `2.4.19` to `2.7.2`
- README updated for TTS-WebUI v3.1.0 (`core-v3.1.0`)
- `RELEASE` bumped to `v3.1.0`

## [v3.0.4] - 2026-12-10

### Fixed
- Gradio's prediction results now have their file URLs rewritten too. Generated audio comes back in the `/gradio_api/queue/data` SSE stream as `http://localhost:7770/.../gradio_api/file=...`, and that stream is `text/event-stream`, which the previous filter did not cover. `sub_filter_types` now includes `text/event-stream` and `text/plain`.
- `RELEASE` bumped to `v3.0.4`

## [v3.0.3] - 2026-12-10

### Fixed
- Gradio engine pages no longer call `http://localhost:7770` from the browser. nginx presents the Go front as loopback for its Host guard, which made Gradio build its API and websocket URLs from that host. The proxy now rewrites the origin out of HTML and JSON responses so they stay relative to the pod URL the page was loaded from.
- `RELEASE` bumped to `v3.0.3`

## [v3.0.2] - 2026-12-10

### Fixed
- The first-boot uv platform install no longer races the Python download against the ffmpeg `.tar.xz` unpack. The bootstrap installs the Python in a first pass, then the tools in a second, so ffmpeg has the platform Python it needs (`unpacking a .tar.xz needs the platform's Python`).
- `RELEASE` bumped to `v3.0.2`

## [v3.0.1] - 2026-12-10

### Added
- `build/bootstrap_uv_platform.go`, built as `bootstrap-uv-platform` and run by `scripts/pre_start.sh` on the first boot: it installs the uv platform with the detected GPU (`NVIDIA GPU` on a GPU pod) and a self-contained model cache under `/workspace/TTS-WebUI/data/model-cache`

### Changed
- Engine installs no longer stop with "choose the GPU for the uv platform before it is installed"; the platform is ready before the launcher starts, so the engine page and **Tools > Installed** both install without a GPU prompt
- `RELEASE` bumped to `v3.0.1`

## [v3.0.0] - 2026-12-10

### Added
- Support for TTS-WebUI core v3.0.0 (`core-v3.0.0`), the Go launcher rewrite (router, React UI, extension manager)
- `TTS_WEBUI_VERSION` in `docker-bake.hcl` to pin the upstream git tag independently from the image `RELEASE`
- Multi-stage `Dockerfile`: an `alpine` clone stage, a `golang:1.27` stage that builds `core/cmd/tts-webui`, and a `node:22` stage that builds the React static export
- uv 0.13.6 in the image; engines create their own Python 3.10.11 venvs under `/workspace/TTS-WebUI/.venvs`
- `proxy` and `extension_openai_tts_api` sections in `config.json`

### Changed
- `scripts/start_tts_webui.sh` and `app-manager/start_tts.sh` now run `tts-webui launch --root /workspace/TTS-WebUI --docker --start --system-python --no-browser`
- `nginx/nginx.conf` proxies port 3000 to the launcher on `127.0.0.1:7770` only, with buffering off for SSE and `Host`/`Origin` rewritten for the Go guards
- `scripts/pre_start.sh` no longer syncs or fixes an image venv; only the app tree is synced to `/workspace`
- `app-manager/stop_tts.sh` now stops ports 7770, 7778 and 7999
- `RELEASE` bumped to `v3.0.0` to track the upstream major version
- README documents the one-port layout, engine venvs and the privileged-route setting

### Removed
- `build/install.sh`; the pip venv, `requirements.txt`, extension pip installs and `react-ui` npm build are replaced by the multi-stage build and the launcher
- The React beta listener on port 3005 and the `VENV_PATH` environment variable from the docs

## [v1.5.2] - 2026-09-04

### Added
- Automated Docker image build workflow (`.github/workflows/build-docker-image.yml`) copied from `facefusion-docker` to build and push to `ghcr.io` on pushes to `main` that modify `docker-bake.hcl` and on manual dispatch (`workflow_dispatch`) at `.github/workflows/build-docker-image.yml:1`
- `RELEASE_SUFFIX` variable in `docker-bake.hcl:17` for optional tag suffixes (e.g. `-cuda128`) and updated default tag to `${RELEASE}${RELEASE_SUFFIX}` at `docker-bake.hcl:43`
- SBOM generation, provenance attestations, image verification, and job summary steps in the build workflow

### Changed
- Bumped `RELEASE` to `v1.5.2` in `docker-bake.hcl:14`
- Bumped GitHub Actions to latest major versions in `build-docker-image.yml`: `actions/checkout@v4` -> `@v7` (v7.0.1, 2026-07-20), `docker/setup-buildx-action@v3` -> `@v4` (v4.3.0, 2026-08-19), `docker/login-action@v3` -> `@v4` (v4.6.0, 2026-07-29), `actions/upload-artifact@v4` -> `@v7` (v7.0.1, 2026-04-10), retained `anchore/sbom-action@v0` (v0.24.2, 2026-08-28) on latest `v0` track
- `docker-bake.hcl` now supports `RELEASE_SUFFIX` handling consistent with `facefusion-docker`'s bake file for GHCR tagging via `docker-bake.override.hcl`

## [v1.5.1] - 2026-05-15

### Added
- Support for TTS-WebUI v1.5.1 with extended model coverage (Ace-Step, Kimi Audio, Piper TTS, GPT-SoVITS, CosyVoice, XTTSv2, DIA, Kokoro, OpenVoice, ParlerTTS, Stable Audio, MMS, StyleTTS2, MAGNet, AudioGen, MusicGen, Tortoise, RVC, Vocos, Demucs, SeamlessM4T, Bark)

### Changed
- Upgraded Torch to 2.11.0, xformers to 0.0.35, CUDA 12.8, Python 3.11.12, base image `ashleykza/runpod-base:2.4.19`
- Dropped `transformers<5.0.0` pin and removed orphan `tortoise` mkdir in `build/install.sh`

### Fixed
- `scripts/stop_tts.sh` now kills v1.5.1 ports 7767 and 7770
- `nginx/nginx.conf` forwards `X-Forwarded-Host` so Gradio builds correct file URLs
- Docs: wrap Docker Hub and Runpod badges with links and switch deploy URL to `console.runpod.io/explore`

## [v1.4.1] - 2026-04-27

### Changed
- Unified version variables and prefixed release with `v` tag (`v1.4.1`)

## [v1.1.0] - 2026-04-06

### Changed
- Upgraded TTS-WebUI to v1.1.0, PyTorch 2.11.0

### Fixed
- Pinned `transformers<5.0.0` for `tortoise-tts` compatibility

## [v0.3.0] - 2025-11-21

### Changed
- Bumped base image to 2.4.9
- Updated `tts_webui_extension.audiocraft` to 0.0.5 (fix for 0.0.4 regression)

## [2.4.8] - 2025-10-14

### Added
- Application Manager with React UI, persistent venv support, `ffmpeg` and audio libs (`libav*`, `pkg-config`) in `Dockerfile:10`
- Port fixes for app-manager and nginx

### Changed
- Base image 2.4.8

## [2.4.5] - 2025-09-29

### Added
- Content Security Policy `upgrade-insecure-requests`, persistent venv sync handling for Runpod network volumes

### Changed
- CUDA 12.8, Torch 2.7.0, xformers 0.0.30, base image 2.4.5

### Fixed
- Nginx mixed-content and config fixes, typo corrections

## [2.4.2] - 2025-05-18

### Changed
- CUDA 12.4, Python 3.11, Torch 0.0.29.post3, xformers 0.0.29.post3, Node.js 22, base image 2.4.2

## [2.2.3] - 2024-07-31

### Changed
- Base image 2.2.3, improved venv syncing, bumped TTS Generation WebUI to latest commit

## [2.2.1] - 2024-07-30

### Changed
- Torch 2.4.0, xformers 0.0.27.post2, base image 2.2.1

## [2.0.0] - 2024-07-15

### Changed
- Base image 2.0.0, latest TTS Generation WebUI commit, Stable Audio updates

## [1.7.0] - 2024-07-02

### Added
- `code-server`, keep venv on container disk instead of syncing

### Changed
- Base image 1.7.0

[v1.5.2]: https://github.com/ashleykleynhans/tts-webui-docker/compare/v1.5.1...v1.5.2
[v1.5.1]: https://github.com/ashleykleynhans/tts-webui-docker/compare/v1.4.1...v1.5.1
[v1.4.1]: https://github.com/ashleykleynhans/tts-webui-docker/compare/v1.1.0...v1.4.1
[v1.1.0]: https://github.com/ashleykleynhans/tts-webui-docker/compare/5.1.3...v1.1.0
