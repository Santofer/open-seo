# SerpBear → OpenSEO — feature gap analysis (for upstream PRs)

Source: https://github.com/towfiqi/serpbear (open-source rank tracker).
Compared against OpenSEO current capabilities. Priority = agency value.

## Verdict by axis

| Axis | SerpBear | OpenSEO today | Verdict |
|---|---|---|---|
| Rank tracking | daily/weekly/monthly, desktop+mobile, country+city, tags/notes | configs, devices, location/lang, serpDepth, schedule, position matrix + trends + history, via DataForSEO | ahead (except tags/notes) |
| "Ads" (kw ideas) | Google Ads API (needs Ads account + OAuth) | DataForSEO research_keywords / get_keyword_metrics / get_domain_keyword_suggestions | ahead — not a gap |
| Google Discover | Discover + News from GSC | backend supports searchType `discover`/`googleNews` (MCP get_search_console_performance); **no UI selector** | semi-gap: UI surfacing only |
| Insights | surfaces GSC queries you rank for but don't track → "add to tracker" | GSC perf + rank tracking exist but **no bridge** | REAL GAP — highest value |
| Notifications | email/Slack/webhook on rank change | scheduled checks, **no alerting** | GAP — agency value |
| Public report | shareable read-only stats page | none | GAP — matches "public link report" goal |
| Pluggable scrapers | ScrapingRobot/Ant/SerpApi/custom + proxy (near-zero cost) | DataForSEO only | ARCH GAP — matches "Obscura scraper" idea |

## Top 3 to port (by value)

1. **GSC → rank-tracker "opportunities"** (SerpBear's *insights*): GSC queries at position ~5–20 not currently tracked → "add to tracker" suggestions. Bridges GSC data into the tracked-keyword pipeline. Highest ROI.
2. **Rank alerts** (email/webhook): top-3 / top-10 crossing, drop >5 positions. Proactive client comms.
3. **Surface Discover/News in GSC UI**: near-free — backend already supports it (searchType enum in src/server/features/gsc/searchAnalytics.ts). Just add a `searchType` toggle in the dashboard GSC view.

## Bonus (ties to open workstreams)

- **Tags/notes per keyword** → this is where a per-keyword **target URL** would live. `rankTrackingKeywords` has no tag/targetUrl field today (only id, configId, keyword, searchVolume, keywordDifficulty, cpc, metricsFetchedAt, createdAt + uniqueIndex(configId, keyword)). Add `tag` + `note`/`targetUrl`. Compare intended URL vs the URL that actually ranks.
- **Pluggable scrapers** = the "Obscura scraper" PR: alternative rank-check provider to cut DataForSEO cost.
- **Public report** = the "public client report link" goal (maintainer expressed interest).

## Not a gap (state clearly if asked)

- "Ads" keyword ideas: OpenSEO does this via DataForSEO without needing a Google Ads account/OAuth — arguably better than SerpBear's Google-Ads-only path.
