#!/usr/bin/env bash
set -euo pipefail

# If running as root in standard Docker (Ubuntu Engine / macOS Docker Desktop / OrbStack / Colima)
# and HOST_UID is set (non-zero, non-rootless), create/match the host user so:
#   1. Prompt and `whoami` show the real host username on both Ubuntu and macOS
#   2. Downloaded files on bind mounts have clean host user ownership
if [[ "$(id -u)" -eq 0 && "${DOCKER_ROOTLESS:-0}" != "1" && -n "${HOST_UID:-}" && "${HOST_UID}" != "0" ]]; then
    HOST_USER="${HOST_USER:-dluser}"
    HOST_GID="${HOST_GID:-$HOST_UID}"

    # Ensure target GID exists (reuses existing group if GID is already taken, e.g. GID 20 on macOS)
    if ! getent group "$HOST_GID" >/dev/null 2>&1; then
        groupadd -g "$HOST_GID" "$HOST_USER" 2>/dev/null || groupadd -g "$HOST_GID" "dlgroup"
    fi

    # Ensure target UID exists with the requested username
    if getent passwd "$HOST_UID" >/dev/null 2>&1; then
        EXISTING_USER="$(getent passwd "$HOST_UID" | cut -d: -f1)"
        if [[ "$EXISTING_USER" != "$HOST_USER" ]]; then
            usermod -l "$HOST_USER" -d "/home/$HOST_USER" -m "$EXISTING_USER" 2>/dev/null || true
        fi
        usermod -g "$HOST_GID" -s /bin/bash "$HOST_USER" 2>/dev/null || true
    else
        # If another account happens to have the same name with a different UID, remove it first
        if id "$HOST_USER" >/dev/null 2>&1; then
            userdel -r "$HOST_USER" 2>/dev/null || true
        fi
        useradd --badname -K UID_MIN=100 -m -u "$HOST_UID" -g "$HOST_GID" -s /bin/bash "$HOST_USER"
    fi

    export HOME="/home/$HOST_USER"
    export USER="$HOST_USER"
    export LOGNAME="$HOST_USER"

    mkdir -p "$HOME"
    chown "$HOST_UID:$HOST_GID" "$HOME"

    if [[ -d /dl-docker-dir ]] && ! gosu "$HOST_UID:$HOST_GID" test -w /dl-docker-dir; then
        chown "$HOST_UID:$HOST_GID" /dl-docker-dir 2>/dev/null || true
    fi

    exec gosu "$HOST_UID:$HOST_GID" "$@"
fi

exec "$@"
