FROM ubuntu:24.04

LABEL Description="Ubuntu 24.04 with yt-dlp, ffmpeg, and media tools" \
      Version="2.0" \
      Maintainer="Nicolas Meunier <nm.nicolasmeunier@gmail.com>"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TZ=Asia/Tokyo \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:${PATH}"

# Official static Deno binary (multi-arch amd64 + arm64) used natively by yt-dlp for JS challenges
COPY --from=denoland/deno:bin /deno /usr/local/bin/deno

RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        atomicparsley \
        ca-certificates \
        curl \
        ffmpeg \
        gosu \
        nano \
        python3 \
        python3-pip \
        python3-venv \
        tzdata && \
    rm -rf /var/lib/apt/lists/* && \
    userdel -r ubuntu 2>/dev/null || true

# Install latest yt-dlp (with default extras + curl-cffi) in a shared writable venv
# so non-root users can also run `ydl-update` inside a running container.
RUN python3 -m venv /opt/venv && \
    /opt/venv/bin/pip install --no-cache-dir --upgrade pip && \
    /opt/venv/bin/pip install --no-cache-dir --upgrade "yt-dlp[default,curl-cffi]" && \
    chmod -R a+rwX /opt/venv && \
    mkdir -p /dl-docker-dir /etc/dl-docker

COPY bashrc.sh /etc/dl-docker/bashrc.sh
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh && \
    echo '[ -f /etc/dl-docker/bashrc.sh ] && . /etc/dl-docker/bashrc.sh' >> /etc/bash.bashrc

WORKDIR /dl-docker-dir

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/bash"]
