#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="dl-docker"
CONTAINER_NAME="${USER}-${IMAGE_NAME}"
WORKDIR_HOST="${HOME}/Desktop/dl-docker-dir"
WORKDIR_CONT="/dl-docker-dir"

mkdir -p "$WORKDIR_HOST"

DOCKER_ARGS=(
  --rm
  -it
  --name "$CONTAINER_NAME"
  -v "$WORKDIR_HOST:$WORKDIR_CONT"
  -w "$WORKDIR_CONT"
  -v "$HOME:$HOME"
  -e HOME="$HOME"
)

# Linux only: keep file ownership clean
if [[ "$(uname)" == "Linux" ]]; then
  DOCKER_ARGS+=(
    --user "$(id -u):$(id -g)"
    -v /etc/passwd:/etc/passwd:ro
    -v /etc/group:/etc/group:ro
  )
fi

docker run "${DOCKER_ARGS[@]}" "$IMAGE_NAME"