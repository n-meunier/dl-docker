# Interactive bash configuration for dl-docker

# Only apply in interactive shells
case $- in
    *i*) ;;
      *) return ;;
esac

# Prompt: <username>@dl-docker:<cwd>$
if [[ "${DOCKER_ROOTLESS:-0}" == "1" && -n "${HOST_USER:-}" ]]; then
    PS1="\[\033[01;32m\]${HOST_USER}@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ "
else
    PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
fi

# General convenience aliases
alias ls='ls --color=auto'
alias ll='ls -alF --color=auto'

# yt-dlp aliases
alias ydl='yt-dlp -i'
alias ydlm='yt-dlp -i -x --audio-format mp3 --audio-quality 0 --embed-thumbnail --convert-thumbnails jpg --embed-metadata'
alias ydlv='yt-dlp -i -t mp4 --embed-thumbnail --convert-thumbnails jpg --embed-metadata'
alias ydl-update='python3 -m pip install --no-cache-dir --upgrade "yt-dlp[default,curl-cffi]"'

ydl-help() {
    local ver
    ver="$(yt-dlp --version 2>/dev/null || echo 'unknown')"
    printf '\033[01;36mdl-docker\033[00m (yt-dlp %s) — output dir: \033[01;34m%s\033[00m\n' "$ver" "$(pwd)"
    printf '  \033[01;32mydlm\033[00m "<url>"                    MP3 + cover art + metadata\n'
    printf '  \033[01;32mydlm\033[00m -I 2:8 "<url>"             MP3 playlist items 2..8 (also 2: or :8)\n'
    printf '  \033[01;32mydlm\033[00m --playlist-start 2 --playlist-end 8 "<url>"\n'
    printf '  \033[01;32mydlv\033[00m "<url>"                    MP4 video + cover art + metadata (supports -I)\n'
    printf '  \033[01;32mydl\033[00m  "<url>"                    yt-dlp -i (default format)\n'
    printf '  \033[01;32mydl-update\033[00m                      Update yt-dlp inside this container\n'
    printf '  \033[01;32mydl-help\033[00m                        Show this cheat sheet\n'
}

if [[ -z "${_DL_DOCKER_WELCOME_SHOWN:-}" ]]; then
    export _DL_DOCKER_WELCOME_SHOWN=1
    ydl-help
fi
