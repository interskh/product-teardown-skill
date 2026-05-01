#!/usr/bin/env bash
#
# youtube_keyframes.sh — single URL → scene-change keyframes (jpg files) +
# manifest.json mapping each frame to its timestamp in the video.
#
# Companion to youtube_transcript.sh:
#   - youtube_transcript.sh = AUDIO side (what they said)
#   - youtube_keyframes.sh  = VISUAL side (what they showed)
#
# For product UI/UX research the visual side is usually the MORE valuable
# signal — the demo says "click Create" but the frame shows WHERE Create
# lives, what state preceded it, and what the rest of the UI looks like.
#
# Use both for a complete picture. Many runtimes' vision models accept the
# frames + transcript text together with the prompts in
# references/visual-ux-prompts.md.
#
# !! DO NOT use WebFetch on YouTube URLs. WebFetch returns only page chrome.
# !! Visual frames cannot be obtained from WebFetch. This script is the path.
#
# Required: yt-dlp, ffmpeg (both via `brew install yt-dlp ffmpeg`).
#
# Usage:
#   youtube_keyframes.sh <url-or-video-id> [options]
#
# Options:
#   --out-dir DIR          where to write frames + manifest (default: ./keyframes-<vid>)
#   --threshold FLOAT      ffmpeg scene-change sensitivity, 0.1–0.6, default 0.3
#                          lower = more frames, higher = fewer frames
#                          (0.4+ for screencasts with frequent cuts; 0.2 for live talks)
#   --max-frames N         hard cap on number of frames (default 40)
#   --min-frames N         if scene-detect produces fewer than this, fall back to
#                          fixed-interval extraction (default 6)
#   --max-resolution N     yt-dlp height cap (default 720; 360 is faster)
#   --keep-video           don't delete the downloaded mp4 after extraction
#   --quality N            jpeg quality, 2-31, lower=better, default 4
#
# Exit codes:
#   0 — frames extracted
#   1 — bad usage
#   2 — yt-dlp / ffmpeg failed (no captions or video unavailable)
#   3 — yt-dlp or ffmpeg not installed

set -euo pipefail

URL=""
OUT_DIR=""
THRESHOLD="0.3"           # 0.1–0.6; lower = more frames. 0.3 works for most demos and talks.
MAX_FRAMES=40
MIN_FRAMES=6              # if scene-detect produces fewer, fall back to fixed-interval
MAX_RES=720
QUALITY=4
KEEP_VIDEO=0

usage() { sed -n '2,42p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    --threshold) THRESHOLD="$2"; shift 2 ;;
    --max-frames) MAX_FRAMES="$2"; shift 2 ;;
    --min-frames) MIN_FRAMES="$2"; shift 2 ;;
    --max-resolution) MAX_RES="$2"; shift 2 ;;
    --quality) QUALITY="$2"; shift 2 ;;
    --keep-video) KEEP_VIDEO=1; shift ;;
    -h|--help) usage 0 ;;
    -*) echo "unknown flag: $1" >&2; usage 1 ;;
    *) URL="$1"; shift ;;
  esac
done

[[ -z "$URL" ]] && { echo "url required" >&2; usage 1; }

have() { command -v "$1" >/dev/null 2>&1; }

if ! have yt-dlp || ! have ffmpeg; then
  echo "missing dep:" >&2
  have yt-dlp || echo "  yt-dlp not installed (brew install yt-dlp)" >&2
  have ffmpeg || echo "  ffmpeg not installed (brew install ffmpeg)" >&2
  exit 3
fi

# Extract video id for default OUT_DIR naming
VID="$(printf '%s' "$URL" | sed -E 's|.*[?&]v=([A-Za-z0-9_-]{11}).*|\1|; s|.*youtu\.be/([A-Za-z0-9_-]{11}).*|\1|; s|.*embed/([A-Za-z0-9_-]{11}).*|\1|')"
[[ ! "$VID" =~ ^[A-Za-z0-9_-]{11}$ ]] && VID="video"

[[ -z "$OUT_DIR" ]] && OUT_DIR="./keyframes-$VID"
mkdir -p "$OUT_DIR"
echo "==> output: $OUT_DIR" >&2

# ---- 1. download video at capped resolution
TMPDIR_K="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_K"' EXIT

echo "==> downloading video (max ${MAX_RES}p)" >&2
if ! yt-dlp -q --no-warnings \
            -f "bestvideo[height<=$MAX_RES]+bestaudio/best[height<=$MAX_RES]/best" \
            --merge-output-format mp4 \
            -o "$TMPDIR_K/video.%(ext)s" "$URL" 2>"$TMPDIR_K/yt-dlp.err"; then
  echo "yt-dlp failed:" >&2
  cat "$TMPDIR_K/yt-dlp.err" >&2
  exit 2
fi

VIDEO_FILE="$(ls "$TMPDIR_K"/video.* 2>/dev/null | head -1 || true)"
[[ -z "$VIDEO_FILE" || ! -f "$VIDEO_FILE" ]] && { echo "no video file produced" >&2; exit 2; }

# Probe duration
DURATION="$(ffprobe -v error -show_entries format=duration \
                    -of default=nokey=1:noprint_wrappers=1 "$VIDEO_FILE" 2>/dev/null \
                    | awk '{printf "%d\n", $1}')"
[[ -z "$DURATION" ]] && DURATION=0

echo "==> extracting scene-change frames (threshold=$THRESHOLD, max=$MAX_FRAMES)" >&2
EXTRACTION_METHOD="scene_threshold"

# ---- 2. extract scene-change frames; capture timestamps via showinfo.
# `|| true` prevents `set -e` from killing us if ffmpeg exits nonzero (which
# happens on some videos when the scene filter selects zero frames).
SHOWINFO_LOG="$TMPDIR_K/showinfo.log"
ffmpeg -hide_banner -loglevel info -i "$VIDEO_FILE" \
  -vf "select='gt(scene\\,$THRESHOLD)',showinfo" \
  -vsync vfr -q:v "$QUALITY" \
  "$OUT_DIR/frame-%03d.jpg" 2> "$SHOWINFO_LOG" >/dev/null || true

# showinfo emits lines like:
#   [Parsed_showinfo_1 @ 0x...] n:0 pts:1234 pts_time:12.345 ...
# We pull pts_time per emitted frame, in order. Use a while-read loop instead
# of `mapfile` so we work on the bash 3.2 that ships with macOS.
# `|| true` on grep so empty match doesn't kill us under pipefail.
TIMES=()
while IFS= read -r t; do TIMES+=("$t"); done < <(
  (grep -oE 'pts_time:[0-9.]+' "$SHOWINFO_LOG" || true) | sed 's/pts_time://'
)

# ---- 2b. fallback: scene detection found too few frames (continuous-shot
# video, sparse cuts, or a screencast that holds one frame for a long time).
# Re-extract at fixed intervals so we always produce something useful.
SCENE_FRAME_COUNT=$(find "$OUT_DIR" -maxdepth 1 -name 'frame-*.jpg' 2>/dev/null | wc -l | tr -d ' ')
if [[ "$SCENE_FRAME_COUNT" -lt "$MIN_FRAMES" ]]; then
  echo "==> scene-detect produced only $SCENE_FRAME_COUNT frames (< MIN_FRAMES=$MIN_FRAMES); falling back to fixed-interval (~$MAX_FRAMES frames)" >&2
  EXTRACTION_METHOD="fixed_interval"
  rm -f "$OUT_DIR"/frame-*.jpg
  # Rate that produces ~MAX_FRAMES frames over the video duration.
  if [[ "$DURATION" -gt 0 ]]; then
    INTERVAL=$(awk -v d="$DURATION" -v n="$MAX_FRAMES" 'BEGIN { printf "%.3f", d/n }')
    [[ "$(awk -v i="$INTERVAL" 'BEGIN{print(i<1)}')" == "1" ]] && INTERVAL="1.0"
  else
    INTERVAL="2.0"
  fi
  ffmpeg -hide_banner -loglevel info -i "$VIDEO_FILE" \
    -vf "fps=1/$INTERVAL,showinfo" \
    -q:v "$QUALITY" \
    "$OUT_DIR/frame-%03d.jpg" 2> "$SHOWINFO_LOG" >/dev/null || true

  TIMES=()
  while IFS= read -r t; do TIMES+=("$t"); done < <(
    (grep -oE 'pts_time:[0-9.]+' "$SHOWINFO_LOG" || true) | sed 's/pts_time://'
  )
fi

# ---- 3. enforce max-frames cap by deleting later frames
TOTAL_EMITTED="$(find "$OUT_DIR" -maxdepth 1 -name 'frame-*.jpg' 2>/dev/null | wc -l | tr -d ' ')"
if (( TOTAL_EMITTED > MAX_FRAMES )); then
  echo "==> trimming from $TOTAL_EMITTED to $MAX_FRAMES frames" >&2
  # keep evenly-spaced frames so we don't bias toward the start
  find "$OUT_DIR" -maxdepth 1 -name 'frame-*.jpg' | sort | awk -v keep="$MAX_FRAMES" -v total="$TOTAL_EMITTED" '
    { lines[NR] = $0 }
    END {
      step = total / keep
      for (i = 1; i <= keep; i++) {
        idx = int((i - 0.5) * step) + 1
        if (idx > total) idx = total
        keep_set[idx] = 1
      }
      for (i = 1; i <= total; i++) if (!(i in keep_set)) print lines[i]
    }
  ' | xargs rm --

  # rename remaining to be contiguous
  i=1
  for f in "$OUT_DIR"/frame-*.jpg; do
    [[ -f "$f" ]] || continue
    new="$OUT_DIR/frame-$(printf '%03d' "$i").jpg"
    [[ "$f" != "$new" ]] && mv "$f" "$new"
    i=$((i + 1))
  done
fi

FINAL_COUNT="$(find "$OUT_DIR" -maxdepth 1 -name 'frame-*.jpg' 2>/dev/null | wc -l | tr -d ' ')"

# ---- 4. write manifest mapping each remaining frame to its timestamp
fmt_ts() {
  local s="$1"; s="${s%.*}"
  if (( s >= 3600 )); then
    printf '%02d:%02d:%02d' $((s/3600)) $(((s%3600)/60)) $((s%60))
  else
    printf '%02d:%02d' $((s/60)) $((s%60))
  fi
}

{
  printf '{\n'
  printf '  "video_url": %s,\n' "$(printf '%s' "$URL" | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))')"
  printf '  "video_id": "%s",\n' "$VID"
  printf '  "duration_seconds": %s,\n' "$DURATION"
  printf '  "extraction_method": "%s",\n' "$EXTRACTION_METHOD"
  printf '  "scene_threshold": %s,\n' "$THRESHOLD"
  printf '  "max_resolution": %s,\n' "$MAX_RES"
  printf '  "frame_count": %s,\n' "$FINAL_COUNT"
  printf '  "frames": [\n'
  i=0
  for f in "$OUT_DIR"/frame-*.jpg; do
    [[ -f "$f" ]] || continue
    bn="$(basename "$f")"
    # If we trimmed, the index in $bn doesn't match the original showinfo index
    # — pick the timestamp at proportional position in the original TIMES list.
    if (( ${#TIMES[@]} > 0 )); then
      orig_idx=$(awk -v i="$((i+1))" -v final="$FINAL_COUNT" -v total="${#TIMES[@]}" \
                  'BEGIN { printf "%d", (i / final) * total - 1; }')
      (( orig_idx < 0 )) && orig_idx=0
      (( orig_idx >= ${#TIMES[@]} )) && orig_idx=$((${#TIMES[@]} - 1))
      ts="${TIMES[$orig_idx]}"
    else
      ts="0.0"
    fi
    [[ $i -gt 0 ]] && printf ',\n'
    printf '    { "file": "%s", "timestamp_seconds": %s, "timestamp_label": "%s" }' \
      "$bn" "$ts" "$(fmt_ts "$ts")"
    i=$((i + 1))
  done
  printf '\n  ]\n'
  printf '}\n'
} > "$OUT_DIR/manifest.json"

# ---- 5. cleanup
if [[ "$KEEP_VIDEO" == "1" ]]; then
  cp "$VIDEO_FILE" "$OUT_DIR/$(basename "$VIDEO_FILE")"
fi

echo "==> done. $FINAL_COUNT frame(s) in $OUT_DIR/" >&2
echo "==> manifest: $OUT_DIR/manifest.json" >&2
echo "==> next: feed frames + manifest (and optionally a transcript) to the prompts in references/visual-ux-prompts.md" >&2
