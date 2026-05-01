#!/usr/bin/env bash
#
# youtube_transcript.sh — single URL → transcript text.
#
# Use this when you just need a YouTube transcript and don't need the full
# competitor capture from capture_visuals.sh. Output goes to stdout by default
# so an agent can pipe or capture it.
#
# !! DO NOT use WebFetch on YouTube URLs. WebFetch returns only the page
# !! chrome (header/footer), never transcript content. This script is the
# !! correct path.
#
# Tries `yt-dlp` first (most robust). Falls back to the
# `youtube-transcript-api` Python lib via `uvx` if yt-dlp is missing.
#
# Usage:
#   youtube_transcript.sh <url-or-video-id>
#   youtube_transcript.sh <url-or-video-id> --timestamps   # keep [MM:SS]
#   youtube_transcript.sh <url-or-video-id> --out path.txt # write to file
#   youtube_transcript.sh <url-or-video-id> --raw-vtt      # emit VTT, not text
#
# Exit codes:
#   0 — transcript printed/saved
#   1 — bad usage
#   2 — no transcript available (video has no captions, or fetch failed)
#   3 — neither yt-dlp nor uvx is available

set -euo pipefail

URL=""
WANT_TIMESTAMPS=0
OUT_PATH=""
RAW_VTT=0

usage() { sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --timestamps) WANT_TIMESTAMPS=1; shift ;;
    --out) OUT_PATH="$2"; shift 2 ;;
    --raw-vtt) RAW_VTT=1; shift ;;
    -h|--help) usage 0 ;;
    -*) echo "unknown flag: $1" >&2; usage 1 ;;
    *) URL="$1"; shift ;;
  esac
done

[[ -z "$URL" ]] && { echo "url required" >&2; usage 1; }

have() { command -v "$1" >/dev/null 2>&1; }

emit() {
  if [[ -n "$OUT_PATH" ]]; then
    cat > "$OUT_PATH"
    echo "wrote $OUT_PATH" >&2
  else
    cat
  fi
}

# ---- Path 1: yt-dlp (preferred — yt-dlp tracks YouTube changes aggressively)
if have yt-dlp; then
  TMPDIR_T="$(mktemp -d)"
  trap 'rm -rf "$TMPDIR_T"' EXIT

  if ! yt-dlp --write-auto-sub --skip-download \
              --sub-format vtt --sub-lang en \
              -o "$TMPDIR_T/v.%(ext)s" "$URL" >/dev/null 2>&1; then
    echo "yt-dlp could not fetch captions for $URL" >&2
    exit 2
  fi

  VTT="$(ls "$TMPDIR_T"/v*.en.vtt 2>/dev/null | head -1 || true)"
  [[ -z "$VTT" || ! -f "$VTT" ]] && { echo "no .vtt file produced (video may have no captions)" >&2; exit 2; }

  if [[ "$RAW_VTT" == "1" ]]; then
    cat "$VTT" | emit
    exit 0
  fi

  if [[ "$WANT_TIMESTAMPS" == "1" ]]; then
    # Keep cue start times as [MM:SS] prefixes per line, dedup by text content
    # (auto-generated VTT files have overlapping cues — same text appears in 2+ cues).
    awk '
      /^[0-9]+:[0-9]+:[0-9]+\.[0-9]+ -->/ {
        match($0, /^[0-9]+:[0-9]+:[0-9]+/);
        ts = substr($0, RSTART, RLENGTH);
        sub(/^00:/, "", ts);
        next_is_text = 1; next
      }
      /^WEBVTT|^[[:space:]]*$|^Kind:|^Language:/ { next_is_text = 0; next }
      next_is_text {
        gsub(/<[^>]*>/, "");
        if ($0 != "" && $0 != prev_text) {
          printf "[%s] %s\n", ts, $0;
          prev_text = $0;
        }
        next_is_text = 0
      }
    ' "$VTT" | emit
  else
    sed -E '/^WEBVTT|^[0-9:.]+ -->|^[[:space:]]*$|^Kind:|^Language:/d; s/<[^>]*>//g' "$VTT" \
      | awk 'NF && $0 != prev { print; prev = $0 }' \
      | emit
  fi
  exit 0
fi

# ---- Path 2: uvx + youtube-transcript-api fallback (no yt-dlp installed)
if have uvx; then
  PY_FLAG=""
  [[ "$WANT_TIMESTAMPS" == "1" ]] && PY_FLAG="--timestamps"

  uvx --quiet --from "youtube-transcript-api>=1.0.0" python - <<'PYEOF' "$URL" "$PY_FLAG" | emit
import re, sys
from youtube_transcript_api import YouTubeTranscriptApi

url = sys.argv[1]
want_ts = (len(sys.argv) > 2 and sys.argv[2] == "--timestamps")

m = re.search(r"(?:v=|youtu\.be/|embed/)([A-Za-z0-9_-]{11})", url)
vid = m.group(1) if m else (url if re.fullmatch(r"[A-Za-z0-9_-]{11}", url) else None)
if not vid:
    sys.stderr.write("could not extract video id from %r\n" % url); sys.exit(2)

try:
    fetched = YouTubeTranscriptApi().fetch(vid)
except Exception as e:
    sys.stderr.write("youtube-transcript-api failed: %s\n" % e); sys.exit(2)

for snip in fetched:
    text = snip.text.replace("\n", " ").strip()
    if not text:
        continue
    if want_ts:
        s = int(snip.start)
        h, rem = divmod(s, 3600); mi, se = divmod(rem, 60)
        ts = f"{h:02d}:{mi:02d}:{se:02d}" if h else f"{mi:02d}:{se:02d}"
        print(f"[{ts}] {text}")
    else:
        print(text)
PYEOF
  exit 0
fi

echo "neither 'yt-dlp' nor 'uvx' is installed." >&2
echo "install one:" >&2
echo "  brew install yt-dlp        # preferred" >&2
echo "  brew install uv            # fallback (uses youtube-transcript-api)" >&2
exit 3
