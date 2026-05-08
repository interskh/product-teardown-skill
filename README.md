# product-teardown-skill

A runtime-agnostic [Agent Skill](https://agentskills.io/specification) for
producing structured product teardowns — competitive intelligence, market
analysis, and UI/UX research — from a competitor's homepage and demo/review
videos.

> **This is a fork.** The teardown methodology, 12-dimension scoring rubric,
> analysis templates, and Python matrix builder come from
> [alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills)
> (`product-team/competitive-teardown`, MIT). This fork adds a Visual Capture
> phase (homepage UI + first-party demo + third-party review video ingestion),
> broadens the scope from pure competitor analysis to general product UX
> research, and refactors guidance to be runtime-agnostic.
>
> Full credit and the diff vs. upstream are in [ATTRIBUTION.md](./ATTRIBUTION.md).

## What you get

For each product analyzed:

- **Feature comparison matrix** — scored 1–5 across core capabilities
- **12-dimension scorecard** — Features, Pricing, UX, Performance, Docs, Support, Integrations, Security, Scalability, Brand, Community, Innovation
- **SWOT** with each bullet anchored to a data signal
- **Positioning map** (2x2)
- **UX audit** backed by *visual evidence* — homepage screenshots + demo/review video analysis (this fork's addition)
- **Pricing analysis**
- **Action items** (quick wins / medium-term / strategic)
- **7-slide stakeholder presentation**

## Why the fork

Text-only teardowns (reviews, job posts, pricing pages) miss what UI/UX
actually teaches. The fork adds three structured prompts that extract:

- **Homepage**: information architecture, hero strategy, CTA hierarchy, social proof, design language, copy patterns
- **First-party demo video**: narrative arc, "wow moment" placement, what they emphasize vs skip, claims made
- **Third-party review video**: verbatim friction quotes, surprises, contradictions to vendor claims, real workflow

The single most valuable signal across the three is the *contradiction* between
what the vendor demos and what the reviewer experiences. That's where
competitive opportunities usually live.

## Layout

```
product-teardown-skill/
├── README.md
├── LICENSE              # MIT, preserves upstream copyright
├── ATTRIBUTION.md       # full diff vs upstream
└── product-teardown/    # the skill (folder name == skill name in frontmatter)
    ├── SKILL.md
    ├── references/
    │   ├── analysis-templates.md              [verbatim from upstream]
    │   ├── competitive-analysis-frameworks.md [verbatim from upstream]
    │   ├── data-collection-guide.md           [verbatim from upstream]
    │   ├── scoring-rubric.md                  [verbatim from upstream]
    │   ├── visual-ingestion-guide.md          [new in this fork]
    │   └── visual-ux-prompts.md               [new in this fork]
    └── scripts/
        ├── competitive_matrix_builder.py       [verbatim from upstream]
        └── capture_visuals.sh                  [new in this fork]
```

## Install

This is a portable Agent Skill — it works in any runtime that follows the
[agentskills.io spec](https://agentskills.io/specification): Claude Code,
Codex CLI, Cursor, Gemini CLI, and others.

### Claude Code

Symlink (or copy) the skill folder into your skills directory:

```bash
git clone https://github.com/interskh/product-teardown-skill.git ~/Projects/product-teardown-skill
ln -s ~/Projects/product-teardown-skill/product-teardown ~/.claude/skills/product-teardown
```

The skill activates when you say things like "tear down product X", "analyze
this competitor", or "research <product> from their homepage and demo video".

### Other runtimes

Point your runtime at the `product-teardown/` folder, or copy it to wherever
your runtime looks for `SKILL.md`-formatted skills. Nothing in the skill body
pins on a specific model.

### Optional CLI dependencies for visual capture

Required only if you want the helper script (`capture_visuals.sh`) to download
videos and produce keyframes. Native runtime ingestion of URLs/screenshots
needs none of these.

```bash
brew install yt-dlp ffmpeg
# capture-website-cli is fetched on demand via npx, or:
npm install -g capture-website-cli
```

## Validation

```bash
# Optional: validate against the spec
npx --yes @agentskills/skills-ref validate ./product-teardown
```

## Usage at a glance

The skill drives this workflow:

1. **Define** competitors (2–4) and pick a primary focus
2. **Collect data** — pricing, reviews, jobs, SEO, social (`references/data-collection-guide.md`)
3. **Capture visuals** — homepage + first-party demo + third-party review (`references/visual-ingestion-guide.md`, `scripts/capture_visuals.sh`)
4. **Score** using the 12-dimension rubric (`references/scoring-rubric.md`)
5. **Generate outputs** — feature matrix, SWOT, positioning, UX audit, pricing (`references/analysis-templates.md`)
6. **Build action plan** — quick wins / medium-term / strategic
7. **Package** — 7-slide stakeholder presentation

Step 3 is this fork's addition. The rest is upstream's.

## License

MIT. See [LICENSE](./LICENSE) for the full text. Original work (c) 2025 Alireza
Rezvani; modifications (c) 2026 Kyle Sun.
