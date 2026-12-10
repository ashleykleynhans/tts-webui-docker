#!/usr/bin/env bash

export PYTHONUNBUFFERED=1
export APP="TTS-WebUI"

TEMPLATE_NAME="${APP}"
TEMPLATE_VERSION_FILE="/workspace/${APP}/template.json"

echo "TEMPLATE NAME: ${TEMPLATE_NAME}"
echo "TEMPLATE VERSION: ${TEMPLATE_VERSION}"

if [[ -e ${TEMPLATE_VERSION_FILE} ]]; then
    EXISTING_TEMPLATE_NAME=$(jq -r '.template_name // empty' "$TEMPLATE_VERSION_FILE")

    if [[ -n "${EXISTING_TEMPLATE_NAME}" ]]; then
        if [[ "${EXISTING_TEMPLATE_NAME}" != "${TEMPLATE_NAME}" ]]; then
            EXISTING_VERSION="0.0.0"
        else
            EXISTING_VERSION=$(jq -r '.template_version // empty' "$TEMPLATE_VERSION_FILE")
        fi
    else
        EXISTING_VERSION="0.0.0"
    fi
else
    EXISTING_VERSION="0.0.0"
fi

save_template_json() {
    cat << EOF > ${TEMPLATE_VERSION_FILE}
{
    "template_name": "${TEMPLATE_NAME}",
    "template_version": "${TEMPLATE_VERSION}"
}
EOF
}

sync_directory() {
    local src_dir="$1"
    local dst_dir="$2"
    local use_compression=${3:-false}

    echo "SYNC: Syncing from ${src_dir} to ${dst_dir}, please wait (this can take a few minutes)..."

    # Ensure destination directory exists
    mkdir -p "${dst_dir}"

    # Check whether /workspace is fuse, overlay, or xfs
    local workspace_fs=$(df -T /workspace | awk 'NR==2 {print $2}')
    echo "SYNC: File system type: ${workspace_fs}"

    if [ "${workspace_fs}" = "fuse" ]; then
        if [ "$use_compression" = true ]; then
            echo "SYNC: Using tar with zstd compression for sync"
        else
            echo "SYNC: Using tar without compression for sync"
        fi

        # Get total size of source directory
        local total_size=$(du -sb "${src_dir}" | cut -f1)

        # Base tar command with optimizations
        local tar_cmd="tar --create \
            --file=- \
            --directory="${src_dir}" \
            --exclude='*.pyc' \
            --exclude='__pycache__' \
            --exclude='*.log' \
            --blocking-factor=64 \
            --record-size=64K \
            --sparse \
            ."

        # Base tar extract command
        local tar_extract_cmd="tar --extract \
            --file=- \
            --directory="${dst_dir}" \
            --blocking-factor=64 \
            --record-size=64K \
            --sparse"

        if [ "$use_compression" = true ]; then
            $tar_cmd | zstd -T0 -1 | pv -s ${total_size} | zstd -d -T0 | $tar_extract_cmd
        else
            $tar_cmd | pv -s ${total_size} | $tar_extract_cmd
        fi

    elif [ "${workspace_fs}" = "overlay" ] || [ "${workspace_fs}" = "xfs" ]; then
        echo "SYNC: Using rsync for sync"
        rsync -rlptDu "${src_dir}/" "${dst_dir}/"
    else
        echo "SYNC: Unknown filesystem type (${workspace_fs}) for /workspace, defaulting to rsync"
        rsync -rlptDu "${src_dir}/" "${dst_dir}/"
    fi
}

sync_apps() {
    # Only sync if the DISABLE_SYNC environment variable is not set
    if [ -z "${DISABLE_SYNC}" ]; then
        echo "SYNC: Syncing to persistent storage started"

        # Start the timer
        start_time=$(date +%s)

        echo "SYNC: Sync 1 of 1"
        sync_directory "/${APP}" "/workspace/${APP}"
        save_template_json

        # End the timer and calculate the duration
        end_time=$(date +%s)
        duration=$((end_time - start_time))

        # Convert duration to minutes and seconds
        minutes=$((duration / 60))
        seconds=$((duration % 60))

        echo "SYNC: Syncing COMPLETE!"
        printf "SYNC: Time taken: %d minutes, %d seconds\n" ${minutes} ${seconds}
    fi
}

if [ "$(printf '%s\n' "$EXISTING_VERSION" "$TEMPLATE_VERSION" | sort -V | head -n 1)" = "$EXISTING_VERSION" ]; then
    if [ "$EXISTING_VERSION" != "$TEMPLATE_VERSION" ]; then
        sync_apps

        # Create directories
        mkdir -p /workspace/logs /workspace/tmp
    else
        echo "SYNC: Existing version is the same as the template version, no syncing required."
    fi
else
    echo "SYNC: Existing version is newer than the template version, not syncing!"
fi

# Install the uv platform before the app starts. Engine installs run on it, and
# the engine page cannot ask which GPU it is for, so a volume without it answers
# the first install with "choose the GPU for the uv platform" and installs
# nothing. The bootstrap detects the GPU and records the model cache under the
# install, which is on /workspace. It does nothing once platform.json exists.
bootstrap_uv_platform() {
    local root="/workspace/${APP}"
    local state="${root}/platforms/uv/platform.json"
    local marker="${root}/.uv-bootstrapped"
    local log="/workspace/logs/uv-platform.log"

    if [[ ! -d "${root}" ]]; then
        echo "UV: ${root} does not exist, skipping the uv platform install"
        return
    fi

    if [[ -f "${state}" ]]; then
        echo "UV: the uv platform is already installed"
        touch "${marker}"
        return
    fi

    # The platform was installed by an earlier boot and removed on purpose, so
    # leave it removed instead of adding it back on every start.
    if [[ -f "${marker}" ]]; then
        echo "UV: the uv platform was removed after a previous boot, not installing it again"
        return
    fi

    mkdir -p /workspace/logs
    echo "UV: Installing the uv platform (uv, Python, git and ffmpeg), this runs once per volume..."

    bootstrap-uv-platform --root "${root}" 2>&1 | tee -a "${log}"
    status=${PIPESTATUS[0]}

    if [[ "${status}" -eq 0 ]]; then
        touch "${marker}"
        echo "UV: The uv platform is installed, engine installs no longer need a GPU choice"
    else
        echo "UV: The uv platform install failed; see ${log}"
        echo "UV: You can retry from Tools > Installed, which asks for the GPU"
    fi
}

bootstrap_uv_platform

# Start application manager
cd /app-manager
npm start > /workspace/logs/app-manager.log 2>&1 &

if [[ ${DISABLE_AUTOLAUNCH} ]]
then
    echo "Auto launching is disabled so the application will not be started automatically"
    echo "You can launch it manually:"
    echo ""
    echo "   /start_tts_webui.sh"
else
    /start_tts_webui.sh
fi
