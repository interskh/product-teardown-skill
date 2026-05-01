# Competitive Analysis Templates

## 1. SWOT Analysis Template

### Company/Product: [Competitor Name]
**Date:** [Analysis Date] | **Analyst:** [Name] | **Version:** [1.0]

#### Strengths (Internal Advantages)
| # | Strength | Evidence | Impact |
|---|----------|----------|--------|
| 1 | [e.g., Strong brand recognition] | [Source/data point] | High/Med/Low |
| 2 | | | |
| 3 | | | |

#### Weaknesses (Internal Limitations)
| # | Weakness | Evidence | Exploitability |
|---|----------|----------|---------------|
| 1 | [e.g., Limited API capabilities] | [Source/data point] | High/Med/Low |
| 2 | | | |
| 3 | | | |

#### Opportunities (External Favorable)
| # | Opportunity | Timeframe | Our Advantage |
|---|------------|-----------|---------------|
| 1 | [e.g., Competitor slow to adopt AI] | Short/Med/Long | [How we capitalize] |
| 2 | | | |
| 3 | | | |

#### Threats (External Unfavorable)
| # | Threat | Likelihood | Mitigation |
|---|--------|-----------|-----------|
| 1 | [e.g., Competitor acquired by larger company] | High/Med/Low | [Our response plan] |
| 2 | | | |
| 3 | | | |

---

## 2. Porter's Five Forces (Product Application)

### Market: [Your Product Category]

#### Force 1: Competitive Rivalry (Intensity: High/Med/Low)
- Number of direct competitors: ___
- Market growth rate: ___% annually
- Product differentiation level: High/Med/Low
- Switching costs for customers: High/Med/Low
- Exit barriers: High/Med/Low
- **Assessment:** [Summary of competitive rivalry intensity]

#### Force 2: Threat of New Entrants (Intensity: High/Med/Low)
- Capital requirements: High/Med/Low
- Technology barriers: High/Med/Low
- Network effects strength: Strong/Moderate/Weak
- Regulatory barriers: High/Med/Low
- Brand loyalty in market: Strong/Moderate/Weak
- **Assessment:** [Summary of new entrant threat]

#### Force 3: Threat of Substitutes (Intensity: High/Med/Low)
- Alternative solutions: [List substitutes]
- Price-performance of substitutes: Better/Same/Worse
- Switching costs to substitutes: High/Med/Low
- Customer propensity to switch: High/Med/Low
- **Assessment:** [Summary of substitute threat]

#### Force 4: Bargaining Power of Buyers (Power: High/Med/Low)
- Buyer concentration: Concentrated/Fragmented
- Price sensitivity: High/Med/Low
- Information availability: Full/Partial/Limited
- Switching costs: High/Med/Low
- Volume of purchases: High/Med/Low
- **Assessment:** [Summary of buyer power]

#### Force 5: Bargaining Power of Suppliers (Power: High/Med/Low)
- Key technology dependencies: [List]
- Cloud provider lock-in: High/Med/Low
- Talent market tightness: Tight/Balanced/Loose
- Data source dependencies: Critical/Important/Optional
- **Assessment:** [Summary of supplier power]

#### Overall Industry Attractiveness: [Score 1-10]

---

## 3. Competitive Positioning Map

### Axis Definitions
- **X-Axis:** [e.g., Ease of Use] (Low to High)
- **Y-Axis:** [e.g., Feature Completeness] (Low to High)

### Competitor Positions

| Competitor | X Score (1-10) | Y Score (1-10) | Quadrant |
|-----------|---------------|---------------|----------|
| Your Product | ___ | ___ | ___ |
| Competitor A | ___ | ___ | ___ |
| Competitor B | ___ | ___ | ___ |
| Competitor C | ___ | ___ | ___ |
| Competitor D | ___ | ___ | ___ |

### Quadrant Definitions
- **Top-Right (Leaders):** High on both axes - market leaders
- **Top-Left (Feature-Rich):** High features, lower ease of use - complex tools
- **Bottom-Right (Simple):** Easy to use, fewer features - niche players
- **Bottom-Left (Laggards):** Low on both axes - disruption candidates

### Positioning Insights
- **White space opportunities:** [Areas with no competitor presence]
- **Crowded areas:** [Where competition is fiercest]
- **Our trajectory:** [Direction we're moving on the map]

---

## 4. Win/Loss Analysis Template

### Deal: [Opportunity Name]
**Date:** [Close Date] | **Result:** Won / Lost | **Competitor:** [Name]

#### Deal Context
- **Deal Size:** $___
- **Sales Cycle:** ___ days
- **Segment:** SMB / Mid-Market / Enterprise
- **Industry:** ___
- **Decision Makers:** [Roles involved]
- **Evaluation Criteria:** [What mattered most to buyer]

#### Competitive Comparison (Buyer Perspective)

| Factor | Us (Score 1-5) | Competitor (Score 1-5) | Decisive? |
|--------|---------------|----------------------|-----------|
| Product Fit | | | Yes/No |
| Pricing | | | Yes/No |
| Ease of Use | | | Yes/No |
| Support Quality | | | Yes/No |
| Integration | | | Yes/No |
| Brand/Trust | | | Yes/No |
| Implementation | | | Yes/No |

#### Win/Loss Factors
- **Primary reason for outcome:** [Single most important factor]
- **Secondary factors:** [Supporting reasons]
- **Buyer quotes:** ["Direct quotes from debrief"]

#### Action Items
| # | Action | Owner | Due Date |
|---|--------|-------|----------|
| 1 | [e.g., Improve onboarding flow] | [Name] | [Date] |
| 2 | | | |

---

## 5. Bidirectional Gap Tables (preferred over symmetric Feature Matrix)

Symmetric scorecards summarise; *directional* gap tables drive decisions. For every comparison, produce two tables — one per direction. Each row should be specific enough that it could become a roadmap ticket.

### What [Their Product] has that [Our Product] doesn't

| Capability / surface | Their version | Our gap | Strategic implication | Action option |
|----------------------|---------------|---------|------------------------|---------------|
| [e.g., AI-suggested ICP enrichment] | Inferred from demo at 02:15 — auto-fills firmographic data | Manual entry only | They reduce TTFV by ~40s on average | Build (4 wks) / Punt (focus elsewhere) / Counter (emphasise our verified-data angle) |
| | | | | |
| | | | | |

### What [Our Product] has that [Their Product] doesn't

| Capability / surface | Our version | Their gap | Why this matters | How to weaponise |
|----------------------|-------------|-----------|------------------|-------------------|
| [e.g., Per-tenant audit log] | SOC2 ready, line-by-line | No equivalent in their product | Tier-1 enterprise blocker for them | Add to comparison page; brief sales on SOC2 conversations |
| | | | | |
| | | | | |

**Why this beats a symmetric matrix**: a symmetric "Feature X: Us 4, Them 3" doesn't tell you what to *do*. The directional version tells you what to build, what to ignore, and what to weaponise — every row is actionable.

The 12-dimension scorecard in `scoring-rubric.md` is still useful, but as a *summary* artifact (one slide, executive-level). The bidirectional gap tables should be the primary comparison artifact and the place roadmap conversations start.

---

## 6. Watchlist Append-Log Template

Use this template when running the skill in **Mode 2 — watchlist** (see SKILL.md). Mode 2 is the right default for any target you'll re-research more than once: the structure absorbs new findings cheaply rather than producing a one-shot doc that rots within weeks.

```markdown
# [Competitor] Teardown — Watchlist

**Status:** ACTIVE | **Re-checked:** YYYY-MM-DD | **Owner:** [Name]
**Mode:** 2 (watchlist) | **First captured:** YYYY-MM-DD

<!-- New findings go below, newest at top, dated. Don't rewrite §1–§7. -->

## §0 Latest delta (newest at top)

### YYYY-MM-DD — [one-line headline]
- **Observed:** [URL or screenshot ref] — [exact change]
- **Drift from prior:** [stat as of new date; was prior on prior date]
- **Implication:** [what this changes for our roadmap, sales, or positioning]

### YYYY-MM-DD — [previous headline]
- ...

---

## §1 Snapshot (don't rewrite — append to §0 instead)
[Original captured state, frozen at first-capture date]

## §2 Pricing
[...]

## §3 Public interface / API surface
[...]

## §4 UX audit — including "What's NOT shown"
[...]

## §5 Verbatim founder positioning
[...]

## §6 Bidirectional gaps
[...]

## §7 Things to watch (open questions)
[...]
```

### Conventions

- **Append-only history**: every re-check writes a dated entry to `§0 Latest delta`. Sections §1–§7 are *frozen* — they capture what was true at first capture. Drift is recorded in §0, not by overwriting §1–§7.
- **Claim-drift format**: every stat that changes should appear in §0 as `<new value> as of <new date>; was <prior value> on <prior date>`.
- **Marker**: the literal HTML comment `<!-- New findings go below, newest at top, dated. Don't rewrite §1–§7. -->` enforces the appendable shape — it makes the convention visible to future-you (and to any agent re-running the skill).
- **Status field**: `ACTIVE` (re-check periodically), `WATCH` (only re-check on triggering event), `ARCHIVED` (no longer relevant). Helps prioritise the watchlist queue.

### When to use Mode 2 over Mode 1

| Choose Mode 2 (watchlist) when | Choose Mode 1 (one-shot) when |
|-------------------------------|-------------------------------|
| You'll re-check this competitor in <12 months | One-time strategic review |
| The target is in active development (frequent releases) | Acquisition target, frozen | 
| You'll share this doc with sales / GTM (they need fresh stats) | Internal-only board prep |
| The category is unsettled (positioning still moving) | Mature category, slow change |

The skill defaults to Mode 1, but **Mode 2 produces dramatically more durable docs** — the canonical question to ask is *"will I look at this in 6 weeks?"* If yes, Mode 2.

---

## 7. Open Questions / Things to Watch

Every teardown should explicitly enumerate the unknowns. Hidden unknowns become surprises; named unknowns become tracked questions.

### Format

For each open question:

| # | Question | Why it matters | Answerable by | Re-check trigger |
|---|----------|----------------|----------------|-------------------|
| 1 | Will they raise a Series B? | Determines whether they go upmarket or consolidate | Crunchbase / press release | Every 8 weeks, or on news of competitor funding |
| 2 | Will they introduce per-seat pricing? | Currently usage-based; per-seat would shift TAM | Their pricing page | Visualping alert; check monthly |
| 3 | Will OpenClaw bundle a competing offering? | Would compress the entire category | OpenClaw release notes / blog | Quarterly OpenClaw release |
| 4 | What happens to expert payouts as supply scales? | Supply-side fragility risk | Reddit / Discord supply-side complaints | Monthly community sweep |
| 5 | Will the category settle on "H2A" or "A2H"? | Category vocabulary; activates Dim 13 | Analyst coverage / vendor convergence | Quarterly |

### Conventions

- **3–7 questions** per teardown. Fewer than 3 means you didn't think hard enough; more than 7 means you're listing concerns, not unknowns.
- **Each question must be answerable by a specific future signal** — a pricing-page change, a funding announcement, a press release, an analyst report. Vague questions ("will they succeed?") aren't trackable.
- **Date them and re-check in watchlist mode** — when running Mode 2, every re-check should review this list and update what's now resolved.
- **Resolved questions move to a `## Resolved` section** rather than being deleted, so the watchlist preserves the historical thinking.

This section is the bridge between a teardown (snapshot) and a watchlist (stream). It's the single most underrated section to include.

---

## 8. Battle Card Template

### Competitor: [Name]
**Last Updated:** [Date] | **Confidence:** High/Med/Low

#### Quick Facts
- **Founded:** ___
- **Funding:** $___
- **Employees:** ___
- **Customers:** ___
- **HQ:** ___

#### Elevator Pitch (Their Positioning)
> [How the competitor describes themselves in one sentence]

#### Our Positioning Against Them
> [How we differentiate - our one-liner against this competitor]

#### Where They Win
| Strength | Our Counter |
|----------|------------|
| [e.g., Lower price point] | [e.g., Emphasize TCO including implementation costs] |
| [e.g., Larger integration marketplace] | [e.g., Highlight quality over quantity, key integrations] |
| | |

#### Where We Win
| Our Strength | Evidence |
|-------------|----------|
| [e.g., Superior onboarding experience] | [Metric or customer quote] |
| [e.g., Better enterprise security] | [Certification or feature] |
| | |

#### Landmines to Set
Questions to ask prospects that expose competitor weaknesses:
1. "Have you evaluated how [specific capability] scales beyond [threshold]?"
2. "What's their approach to [area where competitor is weak]?"
3. "Can you share their uptime SLA and historical performance?"

#### Objection Handling
| Objection | Response |
|-----------|----------|
| "[Competitor] is cheaper" | [Value-based response] |
| "[Competitor] has more features" | [Quality/relevance response] |
| "We already use [Competitor]" | [Migration/coexistence story] |

#### Trap Questions They Set
Questions competitors ask about us, and how to respond:
1. **Q:** "[Our known weakness]?" **A:** [Honest, redirect response]
2. **Q:** "[Feature gap]?" **A:** [Roadmap or alternative approach]

#### Recent Intel
- [Date]: [Notable change - pricing, feature, hire, funding]
- [Date]: [Notable change]
