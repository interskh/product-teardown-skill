# Visual UX Prompts

Three pinned, runtime-agnostic prompts to extract structured product/UX intelligence from the visual material captured per `visual-ingestion-guide.md`. Pass the captured artifacts (URLs or files, depending on which ingestion Path you used) alongside the prompt body.

Outputs feed:
- The **UX Audit** template in `analysis-templates.md`
- The **visual evidence** column for dimension 3 (UX) in `scoring-rubric.md`
- The **Voice of Customer** slide in the stakeholder presentation

---

## Prompt 1 — Homepage UI/UX Teardown

**Inputs:** `homepage.png` (full-page screenshot). Optionally also `homepage-atf.png` and `homepage-mobile.png`. Optionally include the homepage URL for context.

**When to use:** captures what the vendor *thinks* matters — IA, hero strategy, social proof, CTA hierarchy, design language, copy patterns.

**Prompt body:**

```
You are analyzing the homepage of <COMPETITOR_NAME> to extract structured
UI/UX intelligence for a product teardown. Be specific and quote copy verbatim
where useful. Avoid generic adjectives ("clean", "modern") — describe concrete
choices.

Inputs:
- Full-page screenshot (attached)
- Optional: above-the-fold screenshot, mobile breakpoint screenshot
- URL: <HOMEPAGE_URL>

Produce a JSON object with these fields. Every field MUST be filled — if a
section is absent, set the field to null and add a note.

{
  "information_architecture": {
    "section_order": ["hero", "..."],         // top-to-bottom, in order shown
    "total_sections": <number>,
    "scroll_depth_estimate": "<short | medium | long>",
    "notable_omissions": ["..."]              // e.g. "no pricing on homepage"
  },
  "hero": {
    "value_prop_headline": "<verbatim>",
    "subhead": "<verbatim or null>",
    "primary_cta_label": "<verbatim>",
    "primary_cta_destination_guess": "<signup | demo | pricing | docs | other>",
    "secondary_cta_label": "<verbatim or null>",
    "hero_asset_type": "<product screenshot | product video | illustration | photograph | abstract | none>",
    "asset_shows_real_ui": <true | false>,
    "above_the_fold_friction": "<one sentence on what is or isn't immediately clear>"
  },
  "social_proof": {
    "patterns_used": ["customer logos", "testimonial quotes", "case studies",
                      "review badges", "press mentions", "user counts",
                      "ratings", "none"],
    "specific_examples": ["..."],             // e.g. "Trusted by 50,000+ teams", "G2 Leader badge"
    "credibility_signal_strength": "<weak | moderate | strong>"
  },
  "cta_hierarchy": {
    "total_distinct_ctas_above_fold": <number>,
    "total_distinct_ctas_full_page": <number>,
    "primary_cta_repeats": <number>,
    "competing_ctas_observed": ["..."]        // CTAs that compete for attention
  },
  "copy_patterns": {
    "tone": "<one or two adjectives — be specific, e.g. 'matter-of-fact and benefit-led'>",
    "feature_naming_style": "<descriptive | branded/proper-noun | mixed>",
    "jargon_level": "<low | medium | high>",
    "use_of_proof_numbers": "<none | sparing | heavy>",
    "notable_copy_patterns": ["..."]          // e.g. "every section opens with a customer quote"
  },
  "design_language": {
    "primary_color": "<hex or color name>",
    "type_pairing": "<sans + sans | sans + serif | display + body | other>",
    "density": "<airy | balanced | dense>",
    "motion_used": <true | false>,
    "asset_quality": "<bespoke | stock-feeling | mixed>"
  },
  "ux_friction_signals": [
    // observable friction the vendor created — be concrete
    "Sticky cookie banner covers the primary CTA on first scroll",
    "..."
  ],
  "ux_strength_signals": [
    "..."
  ],
  "table_stakes_present": ["..."],            // patterns expected for this category that are present
  "table_stakes_missing": ["..."],            // patterns expected for this category that are absent
  "differentiation_attempts": ["..."],        // distinctive choices that try to stand out
  "one_paragraph_summary": "<3-5 sentences capturing the homepage's narrative strategy>"
}
```

---

## Prompt 2 — First-Party Demo Video Analysis

**Inputs:** the demo video URL (Path A) OR transcript + keyframes folder (Path B).

**When to use:** captures what the vendor *shows* matters — narrative arc, "wow moment" placement, what they emphasize, what they skip.

**Prompt body:**

```
You are analyzing a vendor-published demo video for <COMPETITOR_NAME> to
extract structured intelligence on what they choose to show, in what order,
and where they place their strongest claims. Cite timestamps (mm:ss) for
every observation.

Inputs:
- Video URL: <FIRST_PARTY_DEMO_URL>
- Optional: transcript and keyframe images (if your runtime cannot ingest video URLs directly)

Produce a JSON object with these fields:

{
  "video_meta": {
    "duration_seconds": <number>,
    "narrator_style": "<voiceover | on-camera | text-only>",
    "production_quality": "<polished | mid | scrappy>",
    "ui_visible_proportion": "<<25% | ~50% | >75%>"
  },
  "opening_30_seconds": {
    "hook": "<what they lead with — verbatim if narrated>",
    "ui_shown": <true | false>,
    "value_promise_made": "<verbatim or paraphrase>"
  },
  "narrative_arc": [
    // chronological beats with timestamps
    { "ts": "00:00", "beat": "Logo + tagline" },
    { "ts": "00:15", "beat": "Problem framing — quote: '...'" },
    { "ts": "00:45", "beat": "First UI shown — Inbox view" }
  ],
  "wow_moment": {
    "ts": "<mm:ss>",
    "what_happens": "<one sentence>",
    "why_it_lands": "<the implicit user-value claim>"
  },
  "ui_patterns_demonstrated": [
    // each entry: a distinct UI/UX pattern shown
    { "ts": "01:20", "pattern": "Drag-and-drop reordering", "screen": "Project board" },
    { "ts": "02:10", "pattern": "Inline AI suggestion accepted with Tab", "screen": "Editor" }
  ],
  "what_is_emphasized": ["..."],              // claims/features given the most airtime
  "what_is_skipped_or_glossed": [
    // friction the vendor avoids showing — be specific
    "No empty state shown — workspace already populated",
    "No error or failure state shown",
    "Pricing not mentioned"
  ],
  "claims_made": [
    // verbatim if possible
    { "ts": "00:50", "claim": "'Set up in under 2 minutes'" }
  ],
  "implicit_target_user": "<role + seniority based on language and scenarios shown>",
  "demo_persuasion_strategy": "<one sentence summarizing how the demo tries to convince — e.g. 'Speed-led: the demo is paced to feel effortless'>",
  "one_paragraph_summary": "<3-5 sentences>"
}
```

---

## Prompt 3 — Third-Party Review Video Analysis

**Inputs:** the review video URL (Path A) OR transcript + keyframes (Path B).

**When to use:** captures what real users *feel* — friction, surprises, contradictions to the demo, where the product disappoints.

**Prompt body:**

```
You are analyzing an independent third-party review of <COMPETITOR_NAME> to
extract structured intelligence on real user friction, surprises, and
contradictions to the vendor's own demo. Cite timestamps (mm:ss) for every
observation. Quote the reviewer verbatim wherever possible — verbatim quotes
are the most valuable part of this analysis.

Inputs:
- Video URL: <THIRD_PARTY_REVIEW_URL>
- Optional: transcript and keyframe images
- Optional: the output JSON of Prompt 2 (first-party demo analysis) — use this to surface contradictions

Produce a JSON object with these fields:

{
  "video_meta": {
    "duration_seconds": <number>,
    "reviewer_credibility": "<expert / power-user / newcomer / sponsored — and why you think so>",
    "stance": "<positive | mixed | negative>",
    "is_sponsored": <true | false | unclear>
  },
  "verbatim_friction_quotes": [
    // the most valuable extractions — keep these exactly verbatim
    { "ts": "04:12", "quote": "'I have no idea where the create button is'" },
    { "ts": "07:30", "quote": "'wait, why did it just do that?'" }
  ],
  "verbatim_praise_quotes": [
    { "ts": "02:00", "quote": "'this is the first time autocomplete actually felt useful'" }
  ],
  "moments_of_confusion": [
    // observable on-screen confusion — pauses, backtracks, dead-ends
    { "ts": "04:12", "what": "Scrolled the sidebar 3 times looking for the Create action" }
  ],
  "moments_of_delight": [
    { "ts": "02:00", "what": "Audible 'oh nice' when the AI suggestion appeared" }
  ],
  "surprises": [
    // things the reviewer didn't expect — positive or negative
    { "ts": "08:45", "what": "Mobile app missing a feature that was central to the desktop demo" }
  ],
  "contradictions_to_vendor_claims": [
    // pairs of (vendor demo claim) vs (reviewer reality) — populated only if Prompt 2 output was provided
    {
      "vendor_claim": "'Set up in under 2 minutes' (00:50)",
      "reviewer_reality": "Took 6 minutes including SSO setup (review 02:00–08:00)"
    }
  ],
  "praise_vendor_did_not_emphasize": [
    // strengths the reviewer noticed that the demo skipped over
    "Reviewer praises the keyboard shortcuts at 12:30; the demo never used a keyboard shortcut"
  ],
  "core_workflow_steps_observed": [
    // the actual sequence the reviewer used to accomplish the primary task
    { "ts": "01:30", "step": "Open Create modal" },
    { "ts": "02:00", "step": "Choose template" }
  ],
  "stated_recommendation": "<verbatim closing recommendation if any>",
  "would_pay_signal": "<positive | mixed | negative | not stated>",
  "one_paragraph_summary": "<3-5 sentences focused on what this product is actually like to use>"
}
```

---

## Combining the three outputs

After running all three prompts, you have three JSON objects per competitor:
`homepage.json`, `first_party_demo.json`, `third_party_review.json`.

Use them to populate:

1. **UX Audit** (`analysis-templates.md`) — onboarding, navigation, mobile, friction sections all draw from the third-party review's `core_workflow_steps_observed` and `verbatim_friction_quotes`.
2. **Dimension 3 (UX) evidence** in the rubric — combine `ux_friction_signals` from homepage, `what_is_skipped_or_glossed` from demo, and `verbatim_friction_quotes` from review. The richest evidence comes from *contradictions* between demo and review.
3. **Voice of Customer slide** — directly use `verbatim_friction_quotes` and `verbatim_praise_quotes`.

The single most valuable signal across all three is `contradictions_to_vendor_claims`. That's where the vendor's narrative breaks against real-world use, and that's where your competitive opportunities usually live.

## Notes on running the prompts

- These prompts assume the runtime has **vision** (for screenshots) and ideally **video understanding** (for direct YouTube URL ingestion). If only one is available, use Path B from `visual-ingestion-guide.md` for the missing modality.
- The JSON schemas above are *contracts*. If your runtime returns prose instead, re-prompt with: "Return strictly JSON matching the schema above. No prose."
- Long videos (15+ min) may need to be **chunked** — split into 5-minute windows and run Prompt 2 or 3 per chunk, then merge results manually. Most demo videos are <5 min and don't need this.
- Keep **temperature low** (0.2 or runtime equivalent) — these are extraction tasks, not creative ones.
