# DL Docker

Docker environment for downloading audio and video with [`yt-dlp`](https://github.com/yt-dlp/yt-dlp), `ffmpeg`, `atomicparsley`, and `deno` on both **Ubuntu** and **macOS** (Intel & Apple Silicon).

## Features

- **Ubuntu & macOS ready**: Automatically maps your host username, UID, and GID inside the container (`<user>@dl-docker:/dl-docker-dir$`) so downloaded files have clean host ownership without breaking `~/.bashrc`.
- **Always up to date**: Includes `yt-dlp[default,curl-cffi]`, `ffmpeg`/`ffprobe`, and `deno` (JS runtime for YouTube challenges), with one-command updates on the host or inside the container.
- **Ready-to-use bash aliases**: Preconfigured shortcuts for MP3 + cover art + metadata, MP4 video, and playlist ranges.

## Quick Start

Start the container (automatically builds the `dl-docker` image on first run):

```bash
./start_container.sh
```

Downloaded files are saved to `~/Desktop/dl-docker-dir` on your host by default.

### Host Script Options

```bash
# Rebuild image from scratch (--pull --no-cache) to update yt-dlp, ffmpeg, deno, and OS packages
./start_container.sh --update

# Build/update the image without opening a container shell
./start_container.sh --update --build-only

# Use a custom download folder (or set DL_DIR=/path/to/dir)
./start_container.sh --dir ~/Downloads

# Show CLI options
./start_container.sh --help
```

## Aliases Inside the Container

Once inside the container, a quick cheat sheet is displayed automatically (run `ydl-help` anytime to see it again):

| Alias / Command | What it runs / does |
| --- | --- |
| `ydlm "<url>"` | Download audio as **MP3** (best VBR quality) with **embedded JPEG cover art** and **metadata** |
| `ydlv "<url>"` | Download **MP4** video (H.264 + AAC) with embedded cover art and metadata |
| `ydl "<url>"` | Run `yt-dlp -i` (default format, ignoring unavailable playlist items) |
| `ydl-update` | Upgrade `yt-dlp` in-place inside the running container session |
| `ydl-help` | Print the command & playlist cheat sheet |

### Playlist Start & End Examples

All aliases are standard bash aliases, so you can pass `-I <start>:<end>` (or `--playlist-start` / `--playlist-end`) directly:

```bash
# Download playlist items 2 through 8 as MP3 with metadata & cover art
ydlm -I 2:8 "https://www.youtube.com/playlist?list=..."

# Start at item 5 through the end of the playlist
ydlm -I 5: "https://www.youtube.com/playlist?list=..."

# Download only the first 10 items
ydlm -I :10 "https://www.youtube.com/playlist?list=..."

# Long-form flags work too
ydlm --playlist-start 2 --playlist-end 8 "https://www.youtube.com/playlist?list=..."
```
