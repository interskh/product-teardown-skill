# Competitive Data Collection Guide

## Overview

This guide outlines systematic approaches for gathering competitive intelligence from publicly available sources. All methods described here are ethical and rely on information that competitors have made publicly accessible.

## Public Data Sources

### Review Platforms
- **G2**: Enterprise software reviews, feature comparisons, satisfaction scores
- **Capterra**: SMB-focused reviews, pricing transparency, deployment details
- **TrustRadius**: In-depth reviews with verified users, TrustMaps
- **Product Hunt**: Launch positioning, early adopter sentiment, feature highlights
- **App Store / Google Play**: Mobile app ratings, review themes, update frequency

### Company Publications
- **Pricing Pages**: Tier structure, feature gating, enterprise vs self-serve
- **Changelogs / Release Notes**: Development velocity, feature priorities, tech direction
- **Blog Posts**: Strategic messaging, thought leadership topics, market positioning
- **Case Studies**: Target customer profiles, value propositions, success metrics
- **Help Documentation**: Feature depth, API capabilities, integration ecosystem

### Talent & Organization Signals
- **Job Postings**: Technology stack, team growth areas, strategic initiatives
- **LinkedIn**: Team size, org structure, key hires, department ratios
- **Glassdoor**: Company culture, internal challenges, growth trajectory

### Financial & Legal
- **Patent Filings**: Innovation direction, defensive IP, technology differentiation
- **SEC Filings (public companies)**: Revenue, growth rate, customer count, churn
- **Crunchbase / PitchBook**: Funding rounds, investors, valuation trends

### Technical Intelligence
- **BuiltWith / Wappalyzer**: Technology stack detection
- **GitHub**: Open-source contributions, SDK quality, developer engagement
- **API Documentation**: Integration capabilities, rate limits, data models
- **Status Pages**: Uptime history, incident frequency, infrastructure maturity

## Data Points to Collect Per Competitor

### Product
- Core features and capabilities (feature-by-feature matrix)
- Unique differentiators and proprietary technology
- Platform support (web, mobile, desktop, API)
- Integration ecosystem (number and quality of integrations)
- Performance benchmarks (if available from reviews)

### Business
- Pricing tiers and per-seat/usage costs
- Target customer segments (SMB, mid-market, enterprise)
- Estimated customer count and notable logos
- Geographic focus and localization
- Go-to-market model (PLG, sales-led, hybrid)

### Team & Technology
- Estimated team size and engineering ratio
- Technology stack and infrastructure choices
- Development velocity (release frequency)
- Open-source involvement and developer relations

### Market Position
- Market share estimates
- Brand perception and NPS (from reviews)
- Analyst coverage (Gartner, Forrester positioning)
- Partnership and channel strategy

## Ethical Guidelines

1. **Use only public information** - Never access private systems, NDA-protected content, or internal documents
2. **No deception** - Do not misrepresent yourself to obtain information (e.g., fake sales inquiries)
3. **Respect terms of service** - Follow scraping policies and API usage terms
4. **Attribute sources** - Document where each data point came from for verification
5. **No employee poaching for intelligence** - Hiring decisions should be talent-driven, not intelligence-driven
6. **Legal compliance** - Ensure data collection complies with local regulations

## Source-tier classification

Reviews and third-party coverage vary in epistemic weight. Classify every external source before using it as evidence — and never average sentiment across tiers.

| Tier | What qualifies | Examples | Treat as |
|------|----------------|----------|----------|
| **Hands-on review** | Independent reviewer who actually used the product, 8+ minutes, shows real workflow with on-screen evidence of friction or delight | YouTube reviewer with no sponsorship disclosure walking through a real task; in-depth blog post with screenshots of failure paths | High signal — quote verbatim |
| **Sponsored content** | Paid placement, free product credits, "this video is sponsored by…", press tour | TechCrunch sponsored launch piece; YouTuber with disclosure; a TestingCatalog or BetaList feature where the company submitted | Press release tier — useful for *positioning the vendor chose*, not for UX truth |
| **Press-release rewrite** | Tech-blog rewriting an announcement with no hands-on evaluation | Most TechCrunch / VentureBeat / The Information short pieces on funding rounds | Press release tier |
| **Analyst opinion** | Gartner / Forrester / G2 grid / Trust Radius categorical placement | "G2 Leader for Q4 2026" badge on the homepage; magic quadrant placement | Strategic signal (category position), not UX signal |
| **Community discussion** | Reddit, HN, Discord, Slack, X/Twitter threads | r/SaaS thread, HN front-page comments, Discord channel | Honest but anecdotal — quote verbatim, don't aggregate |

**Don't average sentiment across tiers.** A sponsored video and a hands-on review are different evidence types. Surface them separately in the output. Sponsored coverage answers "what does the vendor want said about them"; hands-on review answers "what's the product actually like to use."

## Verbatim founder positioning quotes

Capture as a separate category from marketing copy — these are stickier and more reusable. Sources:

- **YC launch posts** — pinned on top of `https://www.ycombinator.com/launches`. Often the cleanest founder framing.
- **Demo video narration** — capture verbatim with timestamp: `(speaker, "quote", source_url, "00:50")`
- **Podcast and conference interviews** — search for `<founder name> podcast` / `<founder name> talk`
- **Footer slogans** — often more honest than the headline (the headline is for SEO; the footer is what they want remembered)
- **Twitter/X bios and pinned posts** — `https://x.com/<founder_handle>` and the pinned tweet
- **Founder substack / personal blog** — when present, this is the *closest* to founder thinking

Format every captured quote as:

```
"<verbatim>" — <speaker>, <source_url>, <date> [<timestamp if video>]
```

Don't paraphrase. Don't summarise. The verbatim phrasing is the strategic data — it tells you the position the founder will defend, the vocabulary they'll insist on in press, and the framing they'll bring to investors.

## Capture every stat as a versioned tuple

Competitive intel is a stream, not a snapshot. The single most valuable structural habit when collecting data is to capture every stat with provenance and a date so re-runs can detect drift.

For every numeric or factual claim, record:

```
(value, source_url, capture_date)
```

Examples:

```
("83% resolution rate", "https://acme.example/", "2026-04-30")
("19 YouTube subscribers", "https://www.youtube.com/@AcmeCorp", "2026-04-30")
("Series A $12M", "https://www.crunchbase.com/...", "2026-04-30")
```

When re-running the teardown, diff each captured value against its prior version and surface the drift in the output as a *historical* line:

```
83% resolution rate (homepage stat as of 2026-04-30; was 87% on 2026-04-16 — declining)
```

This pattern lets stale claims age out gracefully rather than being silently overwritten. Use the watchlist output mode (see `analysis-templates.md` §6 — Watchlist Append-Log Template) when running this way.

## Update Cadence Recommendations

| Data Type | Frequency | Trigger Events |
|-----------|-----------|---------------|
| Pricing | Monthly | Competitor pricing page changes |
| Features | Bi-weekly | Changelog updates, product launches |
| Reviews | Monthly | Batch review analysis |
| Job Postings | Monthly | Hiring surge detection |
| Financials | Quarterly | Earnings reports, funding rounds |
| Tech Stack | Quarterly | Major platform changes |
| Full Teardown | Quarterly | Strategic planning cycles |

## Collection Workflow

1. **Set up monitoring** - Google Alerts, competitor RSS feeds, social listening
2. **Schedule regular sweeps** - Calendar recurring data collection tasks
3. **Centralize data** - Use a shared competitive intelligence database or spreadsheet
4. **Validate findings** - Cross-reference multiple sources for accuracy
5. **Tag and categorize** - Apply consistent taxonomy for easy retrieval
6. **Share insights** - Distribute relevant findings to product, sales, and marketing teams
7. **Archive versions** - Maintain historical snapshots for trend analysis

## Tools for Automation

- **Google Alerts**: Free monitoring for competitor mentions
- **Visualping**: Website change detection (pricing pages, feature pages)
- **Feedly**: RSS aggregation for competitor blogs and news
- **SimilarWeb**: Traffic estimates and audience overlap
- **SEMrush / Ahrefs**: SEO positioning and content strategy analysis
