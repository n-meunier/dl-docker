#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="dl-docker"
WORKDIR_HOST="${DL_DIR:-${HOME}/Desktop/dl-docker-dir}"
WORKDIR_CONT="/dl-docker-dir"

FORCE_UPDATE=0
BUILD_ONLY=0
CMD_ARGS=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [-- COMMAND...]

Start the ${IMAGE_NAME} container on Ubuntu or macOS.
Automatically builds the Docker image on first run.

Options:
  -u, --update, --rebuild   Rebuild the image (--pull --no-cache) to get the
                            latest yt-dlp, ffmpeg, deno, and OS packages
  -b, --build-only          Build/update the image and exit without starting
  -d, --dir <path>          Host download directory (default: ~/Desktop/dl-docker-dir
                            or \$DL_DIR)
  -h, --help                Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -u|--update|--rebuild)
            FORCE_UPDATE=1
            shift
            ;;
        -b|--build-only)
            BUILD_ONLY=1
            shift
            ;;
        -d|--dir)
            if [[ $# -lt 2 ]]; then
                echo "Error: $1 requires a directory path." >&2
                exit 1
            fi
            WORKDIR_HOST="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            CMD_ARGS=("$@")
            break
            ;;
        *)
            echo "Error: Unknown option '$1'" >&2
            usage >&2
            exit 1
            ;;
    esac
done

# Expand leading ~/ if provided manually, then resolve to an absolute path
case "$WORKDIR_HOST" in
    "~/"*) WORKDIR_HOST="${HOME}/${WORKDIR_HOST#\~/}" ;;
    "~")   WORKDIR_HOST="${HOME}" ;;
esac

if ! command -v docker >/dev/null 2>&1; then
    echo "Error: 'docker' is not installed or not in PATH." >&2
    exit 1
fi

if ! docker info >/dev/null 2>&1; then
    echo "Error: Docker daemon is not running or not accessible." >&2
    exit 1
fi

# Build image if missing, or rebuild with latest packages when --update is passed
if [[ "$FORCE_UPDATE" -eq 1 ]]; then
    echo "Rebuilding ${IMAGE_NAME} with the latest packages..."
    docker build --pull --no-cache -t "$IMAGE_NAME" "${SCRIPT_DIR}/docker"
elif ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
    echo "Docker image '${IMAGE_NAME}' not found. Building it now..."
    docker build -t "$IMAGE_NAME" "${SCRIPT_DIR}/docker"
fi

if [[ "$BUILD_ONLY" -eq 1 ]]; then
    exit 0
fi

mkdir -p "$WORKDIR_HOST"
WORKDIR_HOST="$(cd "$WORKDIR_HOST" && pwd)"

HOST_USER="${USER:-$(id -un)}"
HOST_UID="$(id -u)"
HOST_GID="$(id -g)"

SAFE_USER="$(printf '%s' "$HOST_USER" | tr -c 'a-zA-Z0-9_.-' '-')"
SAFE_USER="${SAFE_USER%-}"
CONTAINER_NAME="${SAFE_USER:-user}-${IMAGE_NAME}"

# Allow opening multiple concurrent container terminals without name collision
if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    CONTAINER_NAME="${CONTAINER_NAME}-$$"
fi

# Detect rootless Docker on Linux (where container uid 0 already maps to host user)
DOCKER_ROOTLESS=0
if [[ "$(docker info -f '{{println .SecurityOptions}}' 2>/dev/null || true)" == *rootless* ]]; then
    DOCKER_ROOTLESS=1
fi

# Detect host timezone portably across Ubuntu and macOS (fallback: Asia/Tokyo)
HOST_TZ="${TZ:-}"
if [[ -z "$HOST_TZ" && -L /etc/localtime ]]; then
    LINK_TARGET="$(readlink /etc/localtime || true)"
    case "$LINK_TARGET" in
        *zoneinfo/*) HOST_TZ="${LINK_TARGET##*zoneinfo/}" ;;
    esac
fi
HOST_TZ="${HOST_TZ:-Asia/Tokyo}"

DOCKER_ARGS=(
    --rm
    --name "$CONTAINER_NAME"
    --hostname "$IMAGE_NAME"
    -v "${WORKDIR_HOST}:${WORKDIR_CONT}"
    -w "$WORKDIR_CONT"
    -e "HOST_USER=${HOST_USER}"
    -e "HOST_UID=${HOST_UID}"
    -e "HOST_GID=${HOST_GID}"
    -e "DOCKER_ROOTLESS=${DOCKER_ROOTLESS}"
    -e "TZ=${HOST_TZ}"
)

if [[ -t 0 && -t 1 ]]; then
    DOCKER_ARGS+=(-it)
else
    DOCKER_ARGS+=(-i)
fi

if [[ ${#CMD_ARGS[@]} -gt 0 ]]; then
    exec docker run "${DOCKER_ARGS[@]}" "$IMAGE_NAME" "${CMD_ARGS[@]}"
else
    exec docker run "${DOCKER_ARGS[@]}" "$IMAGE_NAME"
fi
