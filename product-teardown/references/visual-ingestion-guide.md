# Visual Ingestion Guide

How to capture the *visible product surface* — homepage UI, first-party demo videos, third-party review videos — and feed it to whatever vision/video model your runtime provides.

Purpose: text-only signals (reviews, job posts, pricing pages) miss what UI/UX actually teaches. This guide covers the inputs, capture tooling, and folder layout. The structured prompts that consume the captured material live in `visual-ux-prompts.md`.

## ⚠️ Critical anti-pattern: WebFetch on YouTube URLs (and SPA pages)

**Do not use any tool labelled "WebFetch", "URL fetch", or generic HTTP-get for:**
1. **YouTube URLs** — the page is heavily client-rendered and protected. WebFetch returns only chrome (header, footer, nav, "Sign in" button); never transcript, never visual frames, never description text.
2. **Auth-walled or SPA-rendered apps** (`app.*.com/signup`, dashboards, app shells) — WebFetch gets only the static HTML shell, typically just the title and a `<div id="root">`. Real content lives behind JS execution.

If you find yourself reaching for WebFetch on either, **stop** — use a browser driver instead. (See path 2 below.)

### Visual content has two halves — capture both

The skill consistently underestimates this. **What was said** (audio/transcript) and **what was shown** (visual frames) are independent signals and answer different questions:

| Side | Tool | Use for |
|------|------|---------|
| Audio / what was said | `scripts/youtube_transcript.sh` (or any transcript skill) | Quotes, claims, narrative arc, pacing |
| Visual / what was shown | Browser-driver scrubbing (preferred) OR `scripts/youtube_keyframes.sh` (fallback) | UI layout, hero/empty/error states, micro-interactions, friction shown vs hidden |

For a UI/UX teardown the **visual side is usually more valuable** — the demo says "click Create" but the frame shows *where* Create lives, what state preceded it, what animation runs after.

### Resolution path (in priority order)

| # | Method | When | How |
|---|--------|------|-----|
| 1 | **Native URL ingestion** | Your runtime accepts YouTube URLs directly and reasons about video content | Pass URL with prompts from `visual-ux-prompts.md`. No download. |
| 2 | **Browser-driver scrubbing** (preferred for visual) | You have playwright / chrome-devtools / a browser-MCP available — true for most modern agents | Read transcript first to find structurally meaningful timestamps (intro, first UI shown, "wow moment", failure-or-skipped, closing CTA). Then for each: navigate to `https://youtube.com/watch?v=<id>&t=<seconds>`, run `document.querySelector('video').pause(); document.querySelector('video').currentTime = <seconds>;`, wait 500–1000ms for the frame to render, screenshot the player region. **Aim for 5–10 deliberately chosen frames, not 50 random ones.** |
| 3 | **Bundled transcript helper** | Audio side, any runtime with shell access | `bash scripts/youtube_transcript.sh "<url>" --out transcript.txt` (add `--timestamps` for `[MM:SS]` prefixes) |
| 4 | **Bundled keyframes helper** (fallback for visual) | Browser MCP unavailable, only shell access | `bash scripts/youtube_keyframes.sh "<url>" --out-dir ./frames --max-frames 12`. Programmatic — extracts scene-change frames or evenly-spaced frames. Produces `frames/manifest.json` mapping each frame to its timestamp. |
| 5 | **Bundled full-capture helper** | You're capturing homepage + multiple videos for one competitor | `bash scripts/capture_visuals.sh --competitor "<name>" --homepage <url> --first-party-demo <url> --third-party-review <url>` |
| 6 | **External YouTube skill** | A focused YouTube skill is co-installed | Invoke it (e.g. `youtube-transcript`-style skills). Same output shape. |
| 7 | **Document gap** | All of the above fail (captions disabled, video unlisted, network blocked) | Note explicitly in the Visual Capture evidence table. Do **not** substitute WebFetch. |

### Path 2 in detail: browser-driver video frame capture

This is the **right default** when a browser MCP is available. The agent picks the timestamps; the runtime does the work.

1. Pull the transcript via path 3 first. Skim it for structurally meaningful moments — usually 5–10 of these per demo: opening claim, first product surface shown, the "wow moment", any place the narrator skips ahead ("and now we just…"), the closing CTA. **You're building a storyboard, not catching every transition.**
2. For each chosen timestamp `T` (in seconds):
   - Navigate to `https://www.youtube.com/watch?v=<VIDEO_ID>&t=<T>` (the `&t=` will start the player at `T`).
   - Inject JS to pause + seek deterministically:
     ```js
     const v = document.querySelector('video');
     v.pause();
     v.currentTime = <T>;
     ```
   - Wait 500–1000ms for the frame to render.
   - Take a screenshot of the page (or just the player region if your screenshot API supports clipping).
   - Save as `<competitor-slug>/first-party-demo/frame-<T>s.png`.
3. Build a `manifest.json` with `{ "video_url", "frames": [{ "file", "timestamp_seconds" }] }` so prompt 2/3 in `visual-ux-prompts.md` can correlate.

This produces ~8 deliberately chosen frames vs. ~30 mechanically detected ones — and the deliberate ones make better evidence in the downstream UX audit.

### Path 4 in detail: scripted keyframes (fallback)

When no browser is available, the bundled helper does the closest equivalent programmatically:

```bash
bash scripts/youtube_keyframes.sh "<url>" \
  --out-dir ./frames \
  --max-frames 12 \
  --threshold 0.3      # 0.4+ for screencasts with frequent cuts; 0.2 for live talks
```

It downloads the video at ≤720p (default), runs `ffmpeg`'s scene-change detector, and falls back to fixed-interval extraction if the detector finds too few frames. Produces `frames/frame-NNN.jpg` plus `frames/manifest.json` with timestamps. Trade-off: less selective than browser-driver scrubbing but works in headless / CI environments.

### Capturing auth-walled / SPA-rendered pages (signup, dashboard, app shells)

Same anti-pattern applies — WebFetch on `app.example.com/signup` typically returns only the page title and an empty `<div id="root">`. Use the browser driver instead:

1. Navigate to the signup / dashboard URL.
2. Wait for `networkidle` or for a known late-loading element (`waitFor` selector).
3. Take a full-page screenshot.
4. Optionally type into form fields to reveal validation/error states — these often surface UX evidence (e.g. weak password requirements, missing fields, mis-targeted copy) that's invisible from a single snapshot.

### Subdomain inventory (capture all of them)

Most products span multiple subdomains and the *asymmetric polish* between them is itself a structural finding. Walk this checklist for every competitor:

| Subdomain pattern | What it represents |
|-------------------|---------------------|
| `<root>.com` | Marketing surface |
| `app.*` / `dashboard.*` / `console.*` | Buyer / customer side |
| `<provider-side>.*` (e.g. `expert.*`, `host.*`, `creator.*`) | Seller / supply side |
| `docs.*` | Developer/integrator surface |
| `blog.*` | Editorial / SEO surface |
| `status.*` | Operational maturity |
| `partners.*` | Channel motion |

Capture each. Asymmetric polish (e.g. buyer side polished, seller side unfinished) is a structural signal, not a cosmetic detail — usually a leading indicator of supply-side fragility.

### Known compatible external skills (alternatives to bundled helpers)

These cover paths 3 and 4 if your environment prefers them:

- [`intellectronica/agent-skills/youtube-transcript`](https://gist.github.com/intellectronica/6178110791dc19a05d7c0173118fd48e) — minimal skill using `youtube-transcript-api`, gist-only.
- [`zerowing113/claude-youtube-skill`](https://github.com/zerowing113/claude-youtube-skill) — compiles videos into reference articles with embedded player and clickable timestamps.
- ZeroPointRepo `youtube-skills` (via `npx skills add ZeroPointRepo/youtube-skills`) — multiple variants including full transcript fetch.

The bundled scripts are intentionally output-shape-equivalent to these so you can swap freely.

## Why three sources

| Source | What it teaches |
|--------|-----------------|
| **Homepage** | What the vendor *thinks* matters — IA, hero strategy, social proof, CTA hierarchy, design language |
| **First-party demo video** | What the vendor *shows* matters — onboarding flow, the "wow moment", what they emphasize, what they skip |
| **Third-party review video** | What real users *feel* — friction, surprises, contradictions to the demo, where the product disappoints |

You need all three to triangulate. A first-party demo without a third-party review is marketing. A third-party review without the first-party demo is decontextualized criticism.

## Inputs you need

Per competitor:

```
- name: <competitor>
  homepage_url: https://example.com
  first_party_demo_url: https://www.youtube.com/watch?v=...   # vendor-published
  third_party_review_url: https://www.youtube.com/watch?v=... # in-depth review, ideally 8+ minutes
```

If you can't find a vendor-published demo, fall back to a vendor-published *feature announcement* video. If you can't find a third-party review, search YouTube for `<product> review long`, `<product> tutorial`, `<product> pros and cons`, or `<product> alternatives` — review-comparison videos often surface deeper friction than dedicated reviews.

## Two ingestion paths

The skill is runtime-agnostic. Pick the path your runtime supports:

### Path A — Native URL/video ingestion (preferred when available)

If your runtime's model can ingest URLs or video files directly, pass them with the structured prompt from `visual-ux-prompts.md`. No download required.

Capability check: does your runtime accept (a) a URL pointing at a YouTube video and reason about its visual content, and/or (b) an image/screenshot of a webpage?

If yes for **video**: pass `first_party_demo_url` and `third_party_review_url` directly into the prompt.
If yes for **images**: capture the homepage as a PNG (see "Capture tooling" below) and pass the file.
If only for one of the two: use Path B for the other.

### Path B — Fallback pipeline (when the runtime cannot ingest natively)

If your runtime can't ingest video URLs:

1. Pull the **transcript** with `yt-dlp --write-auto-sub --skip-download --sub-format vtt --sub-lang en <url>` and convert vtt → plain text.
2. Extract **scene-change keyframes** with `ffmpeg -i input.mp4 -vf "select='gt(scene\,0.4)',showinfo" -vsync vfr keyframes/%03d.jpg`. Tune `0.4` (0.3 = more frames, 0.5 = fewer). Aim for 15–40 keyframes per 10 minutes of video.
3. Pass the transcript text + the keyframe images to the runtime alongside the structured prompt.

If your runtime can't ingest images:

- Use a single full-page screenshot annotated *as text* — describe the layout, then list copy verbatim from the page (use `curl + readability` or browser "save as text" to extract).

## Capture tooling

All tools below are CLI-first and runtime-agnostic. None require an API key.

### Homepage screenshots

```bash
# full page (preferred for IA / hero / CTA / social proof analysis)
npx capture-website-cli https://example.com \
  --full-page --type=png --output=homepage.png \
  --width=1440 --height=900

# above-the-fold only (for hero strategy analysis specifically)
npx capture-website-cli https://example.com \
  --type=png --output=homepage-atf.png \
  --width=1440 --height=900

# mobile breakpoint (often a different IA, worth capturing)
npx capture-website-cli https://example.com \
  --full-page --type=png --output=homepage-mobile.png \
  --width=390 --height=844 --user-agent="iPhone"
```

Alternatives if `capture-website-cli` is unavailable: `playwright screenshot <url> --full-page out.png`, `shot-scraper <url> -o out.png --full-page`, or any headless Chromium wrapper.

### Video transcripts (Path B only)

**Canonical path**: use the bundled helper. It handles VTT parsing, dedups the overlapping cues YouTube auto-captions produce, and falls back to `uvx + youtube-transcript-api` if `yt-dlp` is missing.

```bash
bash scripts/youtube_transcript.sh "<youtube-url>" --out transcript.txt
bash scripts/youtube_transcript.sh "<youtube-url>" --timestamps --out transcript.ts.txt
```

**Manual equivalent** (only if you can't use the helper for some reason):

```bash
yt-dlp --write-auto-sub --skip-download --sub-format vtt --sub-lang en \
  -o "%(id)s.%(ext)s" <youtube-url>

# vtt → plain text, strip timestamps and dedup overlapping cues
sed -E '/^WEBVTT|^[0-9:.]+ -->|^[[:space:]]*$|^Kind:|^Language:/d; s/<[^>]*>//g' \
  input.en.vtt | awk 'NF && $0 != prev { print; prev = $0 }' > transcript.txt
```

### Video keyframes (Path B only, when runtime needs visual frames)

```bash
yt-dlp -f "bestvideo[height<=720]+bestaudio/best[height<=720]" \
  -o "video.%(ext)s" <youtube-url>

mkdir -p keyframes
ffmpeg -i video.mp4 \
  -vf "select='gt(scene\,0.4)',showinfo" \
  -vsync vfr -q:v 4 keyframes/frame-%03d.jpg
```

The `gt(scene\,0.4)` selector picks frames where the visual content changes meaningfully (cuts, screen transitions, modal opens) — the parts of a demo video where UI patterns are most visible. Adjust threshold if you get too many or too few frames.

## Folder layout

Per competitor, dump everything into one folder so the analysis prompts have a single root:

```
visuals/
  <competitor-slug>/
    homepage.png                 # full-page
    homepage-atf.png             # above-the-fold
    homepage-mobile.png          # optional, mobile breakpoint
    first-party-demo/
      url.txt                    # the source URL (always)
      transcript.txt             # if Path B
      keyframes/                 # if Path B and visual frames needed
        frame-001.jpg
        ...
    third-party-review/
      url.txt
      transcript.txt
      keyframes/
        ...
    manifest.json                # see below
```

`manifest.json`:

```json
{
  "competitor": "Acme Corp",
  "captured_at": "2026-04-30T10:00:00Z",
  "homepage_url": "https://acme.example",
  "first_party_demo_url": "https://www.youtube.com/watch?v=...",
  "third_party_review_url": "https://www.youtube.com/watch?v=...",
  "ingestion_path": "A"
}
```

`ingestion_path` is `A` (native URL ingestion) or `B` (fallback pipeline). Future re-runs can short-circuit if URLs match.

## Stability tips

- **Pin viewport** to `1440x900` for desktop and `390x844` for mobile so screenshots are comparable across competitors and re-captures.
- **Wait for animations to settle** before capturing — `capture-website-cli --delay=2` or Playwright's `waitForLoadState('networkidle')`.
- **Strip cookie banners** when they hide hero content. `capture-website-cli --hide-elements='[id*="cookie"], [class*="consent"]'`.
- **Capture in incognito/private** so personalization doesn't skew the homepage.
- **Date-stamp the capture** in `manifest.json` — homepages drift; you'll want to know when this snapshot was taken.

## When to skip the visual phase

Skip if all three are true:
1. The teardown is *purely pricing or contractual* (M&A diligence, vendor-comparison shortlist).
2. You already have a recent homepage screenshot and demo video transcript from a prior run.
3. The competitor has not shipped a major UI change in the last 6 months (check changelog or release notes).

Otherwise, run it. The visual evidence is the part that text-only teardowns systematically miss.

## What to do with the captured material

Pass it into the structured prompts in `visual-ux-prompts.md`. The output of those prompts is what feeds the UX Audit (in `analysis-templates.md`) and the visual-evidence column of dimension 3 in the scoring rubric.
