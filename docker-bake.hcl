variable "REGISTRY" {
    default = "docker.io"
}

variable "REGISTRY_USER" {
    default = "ashleykza"
}

variable "APP" {
    default = "tts-webui"
}

variable "RELEASE" {
    default = "v3.0.4"
}

variable "RELEASE_SUFFIX" {
    default = ""
}

# Upstream TTS-WebUI release tag (git tag to clone). Since core-v3.0.0 the
# release tags are prefixed with "core-" and no longer match this project's
# semver RELEASE.
variable "TTS_WEBUI_VERSION" {
    default = "core-v3.0.0"
}

variable "BASE_IMAGE_REPOSITORY" {
    default = "ashleykza/runpod-base"
}

variable "BASE_IMAGE_VERSION" {
    default = "2.4.19"
}

variable "CUDA_VERSION" {
    default = "12.8.1"
}

variable "TORCH_VERSION" {
    default = "2.11.0"
}

variable "PYTHON_VERSION" {
    default = "3.11"
}

target "default" {
    dockerfile = "Dockerfile"
    tags = ["${REGISTRY}/${REGISTRY_USER}/${APP}:${RELEASE}${RELEASE_SUFFIX}"]
    args = {
        RELEASE = "${RELEASE}"
        TTS_WEBUI_VERSION = "${TTS_WEBUI_VERSION}"
        BASE_IMAGE = "${BASE_IMAGE_REPOSITORY}:${BASE_IMAGE_VERSION}-python${PYTHON_VERSION}-cuda${CUDA_VERSION}-torch${TORCH_VERSION}"
        APP_MANAGER_VERSION = "2.0.3"
    }
}
