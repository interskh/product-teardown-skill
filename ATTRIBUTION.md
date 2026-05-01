# Attribution

The `product-teardown/` skill in this repository is a fork of the
`competitive-teardown` skill from
[alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills),
licensed MIT. **Full credit to Alireza Rezvani for the original work** — the
12-dimension rubric, the analysis templates, the data-collection methodology,
and the Python matrix builder are all from upstream.

This file documents what is unchanged, what is modified, and what is added,
so upstream changes can be merged later if desired.

## Upstream

- Repo: <https://github.com/alirezarezvani/claude-skills>
- Path: `product-team/competitive-teardown/`
- License: MIT (preserved in `LICENSE`)

## Verbatim from upstream (unchanged)

These files are copied verbatim from upstream and should be re-pulled when
merging upstream updates:

- `product-teardown/references/analysis-templates.md`
- `product-teardown/references/competitive-analysis-frameworks.md`
- `product-teardown/references/data-collection-guide.md`
- `product-teardown/references/scoring-rubric.md`
- `product-teardown/scripts/competitive_matrix_builder.py`

## Modified from upstream

`product-teardown/SKILL.md` — diff vs upstream:

| Change | Why |
|--------|-----|
| Frontmatter `name`: `competitive-teardown` → `product-teardown` | Broadens scope from pure competitor analysis to general product UX research. Spec requires the skill name to match the parent dir. |
| Frontmatter `description`: extended to mention homepage UI + first-party demo + third-party review video ingestion | So agents pick this skill for "study this product's UX from public sources," not only "compare us to competitor X." |
| Frontmatter `compatibility`: added | Declares optional CLI deps (`capture-website-cli`, `yt-dlp`, `ffmpeg`) and runtime requirement (vision + ideally video understanding). Per agentskills.io spec. |
| Title `# Competitive Teardown` → `# Product Teardown` + fork banner | Match new name + flag the fork to readers. |
| `When to Use`: 2 bullets added | Cover the "study a product I don't compete with" and "demo vs reality" cases. |
| `Teardown Workflow`: new step 3 "Capture visuals", remaining steps renumbered 4–7 | The visual phase is the core addition. |
| `Scoring Rubric` example row for Dimension 3 (UX): added a `Visual:` evidence sentence | Forces visual evidence to flow into the rubric. |
| `Related Skills` section: replaced cross-references to other upstream skills (which aren't in this fork) with cross-references to in-repo references files + a note pointing back to upstream for the others | Avoid broken pointers; preserve upstream attribution. |

No other prose was changed. The data-collection guide, full rubric, templates,
and Python script are reused from upstream as-is.

## New files (this fork only)

- `product-teardown/references/visual-ingestion-guide.md` — homepage screenshot
  + demo/review video capture methodology, two-path design (native runtime
  ingestion vs `yt-dlp` + `ffmpeg` fallback).
- `product-teardown/references/visual-ux-prompts.md` — three runtime-agnostic
  structured prompts (homepage, first-party demo, third-party review) with
  explicit JSON output schemas.
- `product-teardown/scripts/capture_visuals.sh` — CLI helper that wraps
  `capture-website-cli` + `yt-dlp` + `ffmpeg` into one command. No LLM calls.

## Design principle: model-agnostic

The original upstream skill was written with Claude in mind but is largely
runtime-agnostic. This fork preserves and reinforces that property: the skill
describes *what capability is needed* (vision, ideally video understanding) and
lets the host runtime use whatever model it has — Claude, Gemini, or another.

Concretely, no body text in this fork pins on a specific model name. Where a
runtime can ingest a YouTube URL natively, the prompts run as-is. Where it
cannot, `visual-ingestion-guide.md` describes a fallback pipeline that produces
transcript text and keyframe images instead. Both paths feed the same prompts.

## Re-merging upstream changes

```bash
git remote add upstream https://github.com/alirezarezvani/claude-skills.git
git fetch upstream main
# Inspect upstream changes to product-team/competitive-teardown/
git diff HEAD..upstream/main -- ':(exclude)product-teardown/references/visual-*' \
                                 ':(exclude)product-teardown/scripts/capture_visuals.sh' \
                                 ':(exclude)README.md' ':(exclude)LICENSE' ':(exclude)ATTRIBUTION.md'
# Manually port relevant changes; the verbatim-from-upstream files are the easy ones
```

If upstream renames files, restructures `references/`, or makes substantial
changes to `scoring-rubric.md` or `analysis-templates.md`, those should be
ported here.
