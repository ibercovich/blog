#!/bin/bash
set -euo pipefail

export JEKYLL_ENV=production
bundle exec jekyll build

# Build the same four-mission campaign as the standalone site, outside Jekyll's source tree.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone --quiet --depth 1 --single-branch --branch field-notes-voice-trailer \
  https://github.com/ibercovich/pdoom-tactics-game.git "$work/game"
echo "Packaging p(doom) Tactics at $(git -C "$work/game" rev-parse --short HEAD)"

# Clean Pages runners may lack the encoder used to make the trailer fit the per-file limit.
if ! command -v ffmpeg >/dev/null || ! command -v ffprobe >/dev/null; then
  python3 -m pip install --disable-pip-version-check --only-binary=:all: --no-deps \
    --target "$work/media" ffmpeg-binaries==1.1.0
  export PATH="$work/media/ffmpeg/binaries:$PATH"
  chmod +x "$work/media/ffmpeg/binaries/"{ffmpeg,ffprobe}
fi

npm --prefix "$work/game" run site
# The game's top-level _headers applies to its standalone host. Pages serves our movie directly.
rm "$work/game/dist/_headers"
mkdir -p _site/pdoom-tactics
cp -R "$work/game/dist/." _site/pdoom-tactics/
