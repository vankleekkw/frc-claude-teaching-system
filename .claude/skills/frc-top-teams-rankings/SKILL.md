---
name: frc-top-teams-rankings
description: >
  FRC elite team research skill for identifying championship-caliber teams using
  the three most recently COMPLETED FRC seasons. Use this skill whenever a student
  or mentor asks about top FRC teams to learn from, which teams have the best autonomous
  routines, who were alliance captains or first picks at district championships or worlds,
  EPA rankings, Statbotics data, or scouting targets for code study. Triggers for
  questions like "who has the best auto", "which teams should we study", "who were the
  top teams at FIN champs", "show me elite teams from the last few years", or any request
  to identify high-performing teams by statistics. Primary filter: Alliance picks 1-3
  (captain or first pick) at district championships and world championship events,
  ranked by auto EPA. Focus is on completed seasons — the current in-progress season's
  code is rarely public until after Worlds.
---

# FRC Top Teams — Elite Rankings & Auto Performance Research

## Core Philosophy

The goal of this skill is to identify **teams worth learning from** — specifically
those who have demonstrated championship-level autonomous performance over the
**three most recently completed FRC seasons**. Students use this to find teams whose
code is worth studying.

**Primary filter criteria (always apply in this order):**
1. **Event scope:** District Championships and World Championship ONLY
2. **Alliance position:** Captains and First Picks only (Picks 0 and 1)
   Second picks are sometimes defensive robots — less useful for auto study
3. **Time window:** ALL THREE of the most recently completed seasons must be evaluated
   (see "Determining the window" below)
4. **Sort key:** **Auto EPA** — teams with highest autonomous point contribution
5. **Consistency bonus:** Teams appearing in top alliance positions across 2+ seasons
   are higher priority than single-year performers

> ⚠️ **MANDATORY:** Every ranking response MUST cover all three of the most recently
> completed seasons. Returning only one year of data is incorrect execution of this skill.

---

## Determining the window (self-advancing — do this first)

An FRC season **completes at the World Championship in late April**. So:

- Let **Y = the most recently completed season**. If today's date is **May or later**,
  Y is the current calendar year; if **January–April**, the current year's season is
  still in progress, so Y is last year.
- The window is **Y, Y-1, Y-2** (three seasons).
- The **current in-progress season** (the one not yet finished) is almost never
  useful here — its robot code is rarely public until after Worlds. Target completed
  seasons only.

**Worked example (as of mid-2026):** the 2026 season finished at Worlds in April 2026,
so Y = 2026 and the window is **2026, 2025, 2024**. Throughout this skill, wherever
you see `{Y}`, `{Y-1}`, `{Y-2}`, substitute the resolved years for the current date.
Always resolve the window live rather than trusting any year hardcoded in an example
or reference table below.

---

## Primary Data Sources

### 1. Statbotics REST API — EPA Data (lead source, use this first)

**IMPORTANT: The Statbotics website (statbotics.io) is JavaScript-rendered and
web_fetch will return an empty page shell with no data. Always use the REST API
or individual team search snippets instead.**

**REST API base:** `https://api.statbotics.io`

**Key REST API endpoints:**
| Need | Endpoint |
|---|---|
| Top teams by year (sorted by EPA) | `GET https://api.statbotics.io/v3/team_years?year={year}&metric=epa&limit=20` |
| Single team in a year | `GET https://api.statbotics.io/v3/team_years/{team}/{year}` |
| Team all-time summary | `GET https://api.statbotics.io/v3/teams/{team}` |
| Event team stats | `GET https://api.statbotics.io/v3/team_events?event={event_key}&metric=epa` |

**Key JSON fields returned:**
- `epa.breakdown.auto_points` — autonomous contribution → **primary sort field**
- `epa.breakdown.teleop_points` — teleop contribution
- `epa.breakdown.endgame_points` — endgame contribution
- `epa.total_points` — total EPA
- `epa.unitless` — normalized cross-season value (use for multi-year comparison)
- `record.wins`, `record.losses` — season record

**Workflow when using the API** (resolve `{Y}`, `{Y-1}`, `{Y-2}` for today — see
"Determining the window"):
```
web_fetch: https://api.statbotics.io/v3/team_years?year={Y}&metric=epa&limit=20
web_fetch: https://api.statbotics.io/v3/team_years?year={Y-1}&metric=epa&limit=20
web_fetch: https://api.statbotics.io/v3/team_years?year={Y-2}&metric=epa&limit=20
```
Then cross-reference each year's top teams against TBA alliance picks.

**Fallback if REST API returns errors:**
```
Step 1: web_search "statbotics team {number} {year} EPA auto breakdown"
        → Individual team pages sometimes appear in search snippets WITH EPA values
Step 2: web_fetch https://www.statbotics.io/team/{number}/{year}
        → May work for individual teams even when leaderboard doesn't
Step 3: If all Statbotics access fails, use TBA alliance positions as a
        performance proxy — but EXPLICITLY STATE in the output:
        "Auto EPA unavailable — ranking based on alliance position only"
```

**Website URLs (for reference links only — do not web_fetch for data):**
| Need | URL |
|---|---|
| Team profile | `https://www.statbotics.io/team/{number}` |
| Team in year | `https://www.statbotics.io/team/{number}/{year}` |
| Event breakdown | `https://www.statbotics.io/event/{event_key}` |

---

### 2. FIRST Event System — Alliance Selection Ground Truth (primary for picks)

**Base URL:** `https://frc-events.firstinspires.org`

This is the most reliable source for alliance selection results. TBA often returns
403 errors, but the FIRST event system is consistently fetchable.

**Key URL patterns:**
| Need | URL |
|---|---|
| World Championship playoffs | `https://frc-events.firstinspires.org/{year}/CMPTX/playoffs` |
| FIN State Championship playoffs | `https://frc-events.firstinspires.org/{year}/INCMP/playoffs` |
| FIN State Championship awards | `https://frc-events.firstinspires.org/{year}/INCMP/awards` |
| Team season results | `https://frc-events.firstinspires.org/{year}/team/{number}` |

**Always fetch all three years in the window** (`{Y}`, `{Y-1}`, `{Y-2}`):
```
web_fetch: https://frc-events.firstinspires.org/{Y}/CMPTX/playoffs
web_fetch: https://frc-events.firstinspires.org/{Y-1}/CMPTX/playoffs
web_fetch: https://frc-events.firstinspires.org/{Y-2}/CMPTX/playoffs
web_fetch: https://frc-events.firstinspires.org/{Y}/INCMP/playoffs
web_fetch: https://frc-events.firstinspires.org/{Y-1}/INCMP/playoffs
web_fetch: https://frc-events.firstinspires.org/{Y-2}/INCMP/awards  ← awards page has winner data
```

---

### 3. The Blue Alliance — Secondary Validation

**Website:** https://www.thebluealliance.com
**Note:** TBA event pages often return 403. Use FIRST event system above as primary.
TBA team pages (`/team/{number}/{year}`) are more reliable than event pages.

**Key URL patterns:**
| Need | URL |
|---|---|
| Team year summary | `https://www.thebluealliance.com/team/{number}/{year}` |
| Event page (may 403) | `https://www.thebluealliance.com/event/{event_key}` |
| FIN State Championship | `https://www.thebluealliance.com/event/{year}incmp` |

---

## Stats Glossary (student-friendly)

### EPA — Expected Points Added (Statbotics)
A team's estimated average point contribution per match, derived from match results
using a model similar to Elo but scaled to actual point values. More predictive than
OPR because it accounts for prior performance and updates continuously.

- **Auto EPA** is the key metric here — it tells you how many points a team
  reliably contributes *before* the driver touches the controller. High auto EPA
  = well-programmed, consistent autonomous routine.
- Example: "Team 254's auto EPA of 22.4 means they contributed ~22 points per
  match just in autonomous — the world championship average might be 8-10."
- **norm_epa / unitless EPA** — normalized across seasons, useful for comparing
  a team's dominance relative to the field across different game years.

### Alliance Position Meaning
- **Alliance Captain (Pick 0):** Ranked #1 in quals at this event. Chose their partners.
- **First Pick (Pick 1):** Highest-EPA available team chosen by the captain.
  Almost always an elite scorer — prime code study target.
- **Second Pick (Pick 2):** Third team on the alliance. Sometimes defensive.
  Less reliable for autonomous code study.

**For code study purposes: focus on Captains and First Picks only.**

---

## Standard Research Workflows

### MANDATORY: Multi-Year Consistent Performance Analysis

**This is the primary workflow. ALWAYS execute all steps across all 3 seasons in the
window** (`{Y}`, `{Y-1}`, `{Y-2}` — resolve them first).

```
STEP 1 — Fetch alliance picks for ALL THREE seasons at target event type:
  web_fetch: https://frc-events.firstinspires.org/{Y}/CMPTX/playoffs   (or INCMP)
  web_fetch: https://frc-events.firstinspires.org/{Y-1}/CMPTX/playoffs
  web_fetch: https://frc-events.firstinspires.org/{Y-2}/CMPTX/playoffs

STEP 2 — Extract captain + first pick for each alliance across all seasons
  Build a raw list of team numbers that appeared as captain or pick 1

STEP 3 — Get EPA data for each team in each year they appeared:
  web_fetch: https://api.statbotics.io/v3/team_years/{team}/{year}
  Extract: epa.breakdown.auto_points, epa.total_points, epa.unitless

STEP 4 — Score for consistency:
  3 pts = captain/pick1 at worlds/champs
  2 pts = captain/pick1 at district champs
  +1 bonus = appeared in top position in 2+ years
  Sort by: auto EPA (primary), consistency score (secondary)

STEP 5 — Present ranked output using the mandatory format below
```

### "Who were the top teams at [event] in [year]?"
Even for a single-year question, always note the team's multi-year track record.
1. Fetch that year's event playoffs from FIRST event system
2. Get EPA from Statbotics API for each alliance captain and first pick
3. Present with auto EPA, total EPA, AND note their consistency across the 3-season window

### "Which teams should your team study for autonomous code?"
1. Run the full Multi-Year Consistent Performance Analysis above
2. Filter further: does the team have a public GitHub repo? (hand to frc-top-teams-code)
3. Prioritize teams with 2+ years of top-alliance presence AND public code

---

## Known Elite Teams — historical snapshot (2023–2025)

**This table is a 2023–2025 snapshot — a starting search target only.** The live window
(see "Determining the window") now extends through the latest completed season; always
verify with live Statbotics/FIRST data and add any newer-season results yourself.
Multi-year Einstein/division-winning alliance positions confirmed from official results.

| Team | Name | 2023 Worlds | 2024 Worlds | 2025 Worlds | Consistency |
|---|---|---|---|---|---|
| 1323 | MadTown Robotics | 🏆 Hopper Captain | Finalist 2nd Pick | 🏆 Newton Captain | 3/3 Einstein, 2× Champion |
| 1690 | Orbit (Israel) | — | 🏆 Daly Captain | Finalist Captain | 2× Finals |
| 254 | The Cheesy Poofs | — | Finalist Captain | Einstein participant | Perennial top EPA |
| 1678 | Citrus Circuits | Galileo Captain | Archimedes 2nd Pick | Did not reach Einstein | 10-yr Einstein streak ended |
| 6328 | Mechanical Advantage | Archimedes 1st Pick | Hopper Captain | — | 2× Einstein captain/pick |
| 2056 | OP Robotics | — | Galileo Captain | — | Elite auto every year |
| 2910 | Jack in the Bot | — | — | 🏆 Newton 1st Pick | 2025 World Champion |
| 4272 | Maverick Robotics | — | — | 🏆 Newton 2nd Pick | 2025 World Champ + FIN Finalist |
| 973 | Greybots | Johnson 2nd Pick | — | — | Strong auto, code often public |
| 148 | Robowranglers | Curie 1st Pick | — | — | 2023 Einstein; historically elite |

> ⚠️ Starting reference only, and it lags the live window. Always fetch live Statbotics
> API data for actual auto EPA values — and the latest completed season — before
> presenting numbers to students or mentors.

---

## District Context (adapt to your own district)

- **Your district:** `<fill in your own FRC district — e.g. FIRST Indiana Robotics (FIN),
  Peachtree, Chesapeake, etc. — or "none" if your region runs regionals instead>`
- **District/State Championship event code:** look up your district's event code on
  `frc-events.firstinspires.org` (follows a per-district pattern, e.g. `INCMP` for FIN —
  substitute your own)
- **Path to worlds:** Earn district points at your district events → District/State
  Championship → top finishers qualify for World Championship (district model) — or
  qualify directly via a regional win/points (regional model), depending on your region
- **Build your own historical snapshot table here** once you know your district: same
  shape as the "Known Elite Teams" table above (team, name, year columns, results) — this
  file ships with no district-specific data since every adopting team's district differs;
  fill it in from your own district's official results so students have a local scouting
  reference alongside the national one.

---

## Mandatory Output Format

**Every team presented MUST include these fields. Never omit auto EPA without
explicitly stating it was unavailable and why.** Rows are the three seasons in the
window — resolve `{Y}`, `{Y-1}`, `{Y-2}` to actual years for the current date.

```
Team [number] — [Name]
  Location: [City, State]
  ─────────────────────────────────────────
  {Y-2}: [Event] | Role: [Captain/1st Pick/N/A] | Auto EPA: [X.X] | Total EPA: [X.X]
  {Y-1}: [Event] | Role: [Captain/1st Pick/N/A] | Auto EPA: [X.X] | Total EPA: [X.X]
  {Y}:   [Event] | Role: [Captain/1st Pick/N/A] | Auto EPA: [X.X] | Total EPA: [X.X]
  ─────────────────────────────────────────
  Consistency Score: [X/3 seasons at captain/pick1 level]
  Auto EPA Source: [Statbotics API / Search snippet / UNAVAILABLE — alliance position proxy used]
  Code Study Priority: [HIGH / MEDIUM / LOW]
  → Hand to frc-top-teams-code skill for GitHub repo search
```

If auto EPA is unavailable from Statbotics for any year, write:
`Auto EPA: N/A (Statbotics unavailable — see fallback note)`
And add a note at the bottom of the full response explaining the data gap.

---

## Important Caveats — Always State When Relevant

- **Current in-progress season:** Its code is almost never publicly posted until after
  Worlds. Redirect to the most recently completed seasons in the window.
- **EPA reliability:** Most stable after 8+ matches. Early-season values are noisy.
- **Auto EPA ≠ auto code quality:** A high value could reflect game design (easy
  auto = inflated EPA). Cross-check with match videos when possible.
- **Second picks:** Often defensive robots. Lower auto EPA is expected — don't
  penalize or over-study second picks for autonomous strategy.
- **Statbotics website vs API:** Website pages are JavaScript-rendered and return
  no data via web_fetch. Always use `api.statbotics.io` REST endpoints for data.
- **FIRST event system vs TBA:** Prefer `frc-events.firstinspires.org` for alliance
  selection data — TBA event pages frequently return 403 errors.

---

## Related Skills
- `frc-top-teams-code` — next step: find and study GitHub repos for identified teams
- `frc-java-core` — WPILib Java programming patterns and best practices
- `frc-game-analysis` — current-season game rules and autonomous scoring context
