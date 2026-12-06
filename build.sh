#!/bin/bash
set -euo pipefail

export JEKYLL_ENV=production
bundle exec jekyll build

# Build the same four-mission campaign as the standalone site, outside Jekyll's source tree.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone --quiet --depth 1 --filter=blob:none --sparse --single-branch --branch field-notes-voice-trailer \
  https://github.com/ibercovich/pdoom-tactics-game.git "$work/game"
# The high-quality editing master is the only trailer file the site never needs.
git -C "$work/game" sparse-checkout set --no-cone '/*' '!/trailer/master.mp4'
echo "Packaging p(doom) Tactics at $(git -C "$work/game" rev-parse --short HEAD)"

npm --prefix "$work/game" run site
# The game's top-level _headers applies to its standalone host. Pages serves our movie directly.
rm "$work/game/dist/_headers"
mkdir -p _site/pdoom-tactics
cp -R "$work/game/dist/." _site/pdoom-tactics/

# Alan's Heart keeps its build guide as one finished page in the repository. Fetch that page and
# the screenshot the Projects page shows, and leave the repository's 100 MB of 3D files behind.
git clone --quiet --depth 1 --single-branch --branch main --filter=blob:none --no-checkout \
  https://github.com/ibercovich/alans-heart.git "$work/heart"
echo "Packaging Alan's Heart at $(git -C "$work/heart" rev-parse --short HEAD)"
git -C "$work/heart" checkout --quiet HEAD -- alans-heart.html docs/screenshot.png
mkdir -p _site/alans-heart
cp "$work/heart/alans-heart.html" _site/alans-heart/index.html
cp "$work/heart/docs/screenshot.png" _site/alans-heart/screenshot.png
