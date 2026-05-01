#!/usr/bin/env bash
#
# capture_visuals.sh — capture homepage + (optionally) demo/review videos
# for one competitor. Output goes to <out-dir>/<competitor-slug>/.
#
# Pure CLI tool. No LLM calls. Feed the output to the prompts in
# references/visual-ux-prompts.md using whatever runtime model you have.
#
# Required: bash, curl. Optional but recommended: npx (for capture-website-cli),
# yt-dlp, ffmpeg, jq.
#
# Usage:
#   capture_visuals.sh \
#     --competitor "Acme Corp" \
#     --homepage https://acme.example \
#     --first-party-demo https://www.youtube.com/watch?v=AAA \
#     --third-party-review https://www.youtube.com/watch?v=BBB \
#     [--out-dir ./visuals] \
#     [--no-video] \
#     [--keyframe-threshold 0.4]
#
# The video downloads + keyframe extraction are skipped with --no-video, which
# is the right choice if your runtime can ingest YouTube URLs natively
# (Path A in visual-ingestion-guide.md). In that case, only urls are saved.

set -euo pipefail

# ---- defaults
OUT_DIR="./visuals"
NO_VIDEO=0
KF_THRESHOLD="0.4"
COMPETITOR=""
HOMEPAGE=""
DEMO_URL=""
REVIEW_URL=""

usage() {
  sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

# ---- parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --competitor) COMPETITOR="$2"; shift 2 ;;
    --homepage) HOMEPAGE="$2"; shift 2 ;;
    --first-party-demo) DEMO_URL="$2"; shift 2 ;;
    --third-party-review) REVIEW_URL="$2"; shift 2 ;;
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    --no-video) NO_VIDEO=1; shift ;;
    --keyframe-threshold) KF_THRESHOLD="$2"; shift 2 ;;
    -h|--help) usage 0 ;;
    *) echo "unknown arg: $1" >&2; usage 1 ;;
  esac
done

[[ -z "$COMPETITOR" ]] && { echo "--competitor required" >&2; usage 1; }
[[ -z "$HOMEPAGE"  ]] && { echo "--homepage required" >&2; usage 1; }

# ---- helpers
have() { command -v "$1" >/dev/null 2>&1; }

slugify() {
  printf '%s' "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g'
}

# ---- prepare output dir
SLUG="$(slugify "$COMPETITOR")"
DEST="$OUT_DIR/$SLUG"
mkdir -p "$DEST"
echo "==> output: $DEST"

# ---- 1. homepage screenshots
shoot() {
  local url="$1" out="$2" w="$3" h="$4" fullpage="$5"
  local args=(--type=png --output="$out" --width="$w" --height="$h"
              --hide-elements='[id*="cookie"], [class*="consent"], [class*="cookie"]'
              --delay=2)
  [[ "$fullpage" == "1" ]] && args+=(--full-page)

  if have npx; then
    echo "    capture-website-cli ($w x $h, fullpage=$fullpage)"
    npx --yes capture-website-cli "$url" "${args[@]}"
  elif have shot-scraper; then
    echo "    shot-scraper ($w x $h, fullpage=$fullpage)"
    local sa=(-o "$out" --width "$w" --height "$h" --wait 2000)
    [[ "$fullpage" == "1" ]] && sa+=(--full-page)
    shot-scraper "$url" "${sa[@]}"
  else
    echo "    !! neither 'npx' nor 'shot-scraper' available — skipping screenshot" >&2
    return 0
  fi
}

echo "==> [1/3] homepage screenshots"
shoot "$HOMEPAGE" "$DEST/homepage.png"        1440 900 1
shoot "$HOMEPAGE" "$DEST/homepage-atf.png"    1440 900 0
shoot "$HOMEPAGE" "$DEST/homepage-mobile.png"  390 844 1

# ---- 2 + 3. videos (Path A: just save URLs; Path B: download + transcript + keyframes)
fetch_video_assets() {
  local url="$1" subdir="$2"
  mkdir -p "$DEST/$subdir"
  echo "$url" > "$DEST/$subdir/url.txt"

  if [[ "$NO_VIDEO" == "1" ]]; then
    echo "    --no-video: skipping download for $subdir (Path A)"
    return 0
  fi

  if ! have yt-dlp; then
    echo "    !! yt-dlp not installed — skipping video download for $subdir" >&2
    echo "    install with: brew install yt-dlp  (or pipx install yt-dlp)" >&2
    return 0
  fi

  echo "    transcript ($subdir)"
  yt-dlp --write-auto-sub --skip-download --sub-format vtt --sub-lang en \
         -o "$DEST/$subdir/video.%(ext)s" "$url" >/dev/null 2>&1 || {
    echo "    !! transcript fetch failed (no captions?)" >&2
  }

  # vtt → plain text
  for vtt in "$DEST/$subdir/"*.en.vtt; do
    [[ -e "$vtt" ]] || continue
    sed -E '/^WEBVTT|^[0-9:.]+ -->|^[[:space:]]*$/d; s/<[^>]*>//g' "$vtt" \
      > "$DEST/$subdir/transcript.txt"
    break
  done

  if ! have ffmpeg; then
    echo "    ffmpeg not installed — skipping keyframes for $subdir"
    return 0
  fi

  echo "    download video ($subdir)"
  yt-dlp -f "bestvideo[height<=720]+bestaudio/best[height<=720]" \
         -o "$DEST/$subdir/video.%(ext)s" "$url" >/dev/null 2>&1 || {
    echo "    !! video download failed" >&2
    return 0
  }

  local video_file
  video_file="$(ls "$DEST/$subdir/"video.* 2>/dev/null | grep -vE '\.(vtt|txt)$' | head -1)"
  [[ -z "$video_file" ]] && return 0

  echo "    keyframes ($subdir, threshold=$KF_THRESHOLD)"
  mkdir -p "$DEST/$subdir/keyframes"
  ffmpeg -loglevel error -i "$video_file" \
    -vf "select='gt(scene\\,$KF_THRESHOLD)',showinfo" \
    -vsync vfr -q:v 4 "$DEST/$subdir/keyframes/frame-%03d.jpg" 2>&1 | tail -5

  rm -f "$video_file"  # keep transcript + keyframes; drop the heavy mp4
}

if [[ -n "$DEMO_URL" ]]; then
  echo "==> [2/3] first-party demo: $DEMO_URL"
  fetch_video_assets "$DEMO_URL" "first-party-demo"
fi

if [[ -n "$REVIEW_URL" ]]; then
  echo "==> [3/3] third-party review: $REVIEW_URL"
  fetch_video_assets "$REVIEW_URL" "third-party-review"
fi

# ---- manifest
echo "==> writing manifest.json"
cat > "$DEST/manifest.json" <<EOF
{
  "competitor": $(printf '%s' "$COMPETITOR" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))'),
  "slug": "$SLUG",
  "captured_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "homepage_url": "$HOMEPAGE",
  "first_party_demo_url": "${DEMO_URL:-null}",
  "third_party_review_url": "${REVIEW_URL:-null}",
  "ingestion_path": "$([ "$NO_VIDEO" = "1" ] && echo "A" || echo "B")",
  "keyframe_threshold": "$KF_THRESHOLD"
}
EOF

echo
echo "==> done. captured artifacts:"
find "$DEST" -type f -not -path "*/keyframes/*" | sort
KF_COUNT=$(find "$DEST" -type f -path "*/keyframes/*" 2>/dev/null | wc -l | tr -d ' ')
[[ "$KF_COUNT" -gt 0 ]] && echo "    + $KF_COUNT keyframe(s) under */keyframes/"

echo
echo "next: feed these into the prompts in references/visual-ux-prompts.md"
