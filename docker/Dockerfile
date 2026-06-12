FROM ubuntu:24.04

LABEL Description="Ubuntu 24.04 with yt-dlp packages" Version="1.0" Maintainer="Nicolas Meunier <nm.nicolasmeunier@gmail.com>"
SHELL ["/bin/bash", "-c"]

ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV TZ=Asia/Tokyo

RUN apt-get update && \
    apt-get install -y \
        python3 \
        python3-pip \
        curl \
        ffmpeg \
        nano \
        nodejs && \
    apt-get clean

RUN python3 -m pip install --break-system-packages --no-cache-dir "yt-dlp[default]"

RUN echo 'alias ydl="yt-dlp -i"' >> ~/.bashrc && \
    echo 'alias ydlm="yt-dlp -i -x --audio-format mp3 --embed-thumbnail --embed-metadata "' >> ~/.bashrc && \
    echo 'alias ydlv="yt-dlp -i -f mp4 "' >> ~/.bashrc

CMD ["/bin/bash"]