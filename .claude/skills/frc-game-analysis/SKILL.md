---
name: frc-game-analysis
description: >
  2026 FRC game knowledge skill for REBUILT presented by Haas. Covers field layout,
  scoring elements (FUEL), game phases (AUTO/TELEOP), hub activation shifts, tower
  climbing levels, ranking points, AprilTag positions, and programming implications
  for autonomous routines, targeting, and alliance-aware code. Use this skill whenever
  a student or mentor asks about the 2026 game — field dimensions, scoring thresholds,
  hub targets, obstacle dimensions, AprilTag IDs, autonomous strategy, or how game
  rules translate into robot programming decisions. Trigger for any prompt mentioning
  REBUILT, FRC 2026 game, hub, fuel, tower, rung, trench, outpost, depot, or any
  question about what to do during auto or teleop this season.
  IMPORTANT: Game rules change via Team Updates (TUs). Always fetch the latest manual
  or TU from firstfrc.blob.core.windows.net before citing specific rule numbers.
  Current version as of skill creation: TU15.
---

# FRC Game Analysis Skill — REBUILT (2026)

## ⚠️ Live Data Warning

Game rules are updated via **Team Updates (TUs)** published every Tuesday through
April 21, 2026. Before citing specific rule numbers or dimensions in a response,
always verify with a current fetch:

- **Game Manual (latest):** https://firstfrc.blob.core.windows.net/frc2026/Manual/2026GameManual.pdf
- **All Team Updates:** https://firstfrc.blob.core.windows.net/frc2026/Manual/TeamUpdates/REBUILT_TeamUpdate-Combined.pdf
- **Q&A System:** https://frc-qa.firstinspires.org
- **WPILib AprilTag JSON (2026):** included in WPILib 2026.2.1+ install

---

## Game Overview — REBUILT presented by Haas

Two alliances (Red & Blue, 3 robots each) compete to score **FUEL** into their
**HUB**, cross **obstacles**, and **climb the TOWER**. The alliance with the most
points wins.

**Match timing:**
- Autonomous (AUTO): 20 seconds — robots operate independently
- Teleop: 2 minutes 20 seconds total
  - Transition: 10 sec (2:20 → 2:10)
  - Shift 1: 25 sec (2:10 → 1:45)
  - Shift 2: 25 sec (1:45 → 1:20)
  - Shift 3: 25 sec (1:20 → 0:55)
  - Shift 4: 25 sec (0:55 → 0:30)
  - Final (all hubs active): last 30 seconds

---

## Field Dimensions

- **Field size:** ~317.7 in × 651.2 in (~8.07m × 16.54m)
- **Surface:** Low pile carpet (Shaw Floors, Philadelphia Commercial, Neyland II 20)
- **WPILib coordinate origin:** Blue alliance corner (always — Red alliance must mirror)
- **Field length for mirroring:** 16.54m

### Key Field Elements

| Element | Key Dimension | Notes |
|---|---|---|
| BUMP | 6.5 in tall, 73 in wide | Drive over |
| TRENCH | 40.25 in tall, 65.65 in wide | Drive under |
| TOWER | 32.25 in wide | Climbing structure |
| LOW RUNG | 27 in from carpet | TOWER Level 1 |
| MID RUNG | 45 in from carpet | TOWER Level 2 |
| HIGH RUNG | 63 in from carpet | TOWER Level 3 |
| Rungs spacing | 18 in apart | |
| DEPOT | Stores 24 FUEL | Collection zone |
| CHUTE (Outpost) | Holds ~24 FUEL | HP distribution arm |

---

## Scoring

### FUEL Scoring
- **AUTO hub score:** 1 point per FUEL
- **TELEOP hub score:** 1 point per FUEL
- FUEL can be pre-loaded, obtained from HP, collected at DEPOT, or picked up mid-field
- Robots may control any amount of FUEL at a time

### TOWER Climbing (points awarded at end of match)
| Level | Points | Notes |
|---|---|---|
| Level 1 (LOW RUNG) | 10 pts | Available in AUTO (max 2 robots) AND TELEOP |
| Level 2 (MID RUNG) | 20 pts | TELEOP only |
| Level 3 (HIGH RUNG) | 30 pts | TELEOP only |

**Important rule (TU15):** A robot may only earn TOWER points for **Level 1 during AUTO**.
A robot may only earn TOWER points for a **single level during TELEOP**.
A robot that earns TOWER points in AUTO is eligible to earn additional TOWER points in TELEOP.

### Ranking Points (RP)
| RP | Threshold | Value |
|---|---|---|
| Energized | FUEL scored ≥ 100 | 1 RP |
| Supercharged | FUEL scored ≥ 360 | 1 RP |
| Traversal | TOWER points in match ≥ 50 | 1 RP |
| Win | — | 3 RP |
| Tie | — | 1 RP |

---

## Hub Activation (Shift System)

Hub activation is the defining strategic mechanic of REBUILT:

1. AUTO result determines initial hub states for Teleop
2. During Teleop, hubs **alternate between active and inactive** on a shift schedule
3. **HUB indicators:**
   - 100% brightness = HUB ACTIVE (score now)
   - Color pulsing = HUB deactivating in 3 seconds (finish up!)
   - Off = HUB INACTIVE
4. Last ~30 seconds: **all hubs become active** simultaneously

**Programming implication:** Autonomous routine should be designed to maximize FUEL
scored in the first 20 seconds regardless of hub state — initial hub activity in
auto may be driven by pre-match configuration. Verify current Q&A for definitive rules.

---

## AprilTag Reference (2026 REBUILT)

**⚠️ TU15 correction:** AprilTag ID 9 coordinate was corrected in Field Dimension
Drawings. Ensure your WPILib install is **2026.2.1 or later** which includes the
corrected AprilTag map. Always load tag poses from the WPILib JSON rather than
hardcoding coordinates.

### Tag Loading in Code
```java
// WPILib automatically loads the correct 2026 AprilTag layout
AprilTagFieldLayout layout = AprilTagFieldLayout.loadField(AprilTagFields.k2026Rebulit);
Optional<Pose3d> tagPose = layout.getTagPose(tagId);
```

### Red Alliance HUB Tags (facing field center / scoring side)
Tags 2, 3, 4, 5, 8, 9, 10, 11 are associated with the Red Alliance HUB.
Tags 3 and 4 face the Red Alliance driver station wall (~90% confidence — verify via
WPILib JSON or official CAD).

### Other Field Elements
- Red Alliance Tower Wall: Tags 15, 16
- Red Alliance Outpost: Tags 13, 14
- Red Alliance Trench: Tags 1, 6, 7, 12

**Always verify tag-to-element mapping from the official WPILib JSON or Onshape CAD.**
Do not hardcode tag-to-structure assumptions — these have been corrected mid-season.

---

## Human Player (HP) / Outpost

- OUTPOST is the HP area
- HP can send FUEL through the **bottom OUTPOST opening** into the field
- HP rotates **CHUTE arm** to open and close fuel distribution
- FUEL exits the HUB into the NEUTRAL ZONE via one of four exits after scoring

---

## Key Programming Implications

### Auto Strategy Priorities (ranked)
1. **Score FUEL in hub** — 1 pt each, contributes to Energized/Supercharged RP
2. **Level 1 climb** — 10 pts + contributes to Traversal RP (max 2 robots in auto)
3. **Cross obstacles** — field positioning for teleop

### Alliance-Aware Code (critical — see frc-java-core for implementation)
- WPILib origin is always Blue corner → Red alliance must mirror X coordinates
- Field length: 16.54m (use this for all X-axis mirroring)
- Always use `DriverStation.getAlliance()` with `Optional` handling
- PathPlanner: alliance flip lambda **must** return `true` for Red alliance

### Targeting the Hub
- Hub is the primary scoring target — vision targeting should lock onto hub AprilTags
- Use WPILib `AprilTagFieldLayout` to get 3D hub pose for field-relative targeting
- Do NOT hardcode hub coordinates — load from WPILib JSON so TU corrections apply

### Obstacle Traversal
- BUMP (6.5 in tall): most drivetrains cross without issue; test with your ground clearance
- TRENCH (40.25 in tall): robot must fit under — check your robot's max height in travel config

---

## Team Update Tracker (as of TU15)

Key changes that affect programming:

| TU | Change | Impact |
|---|---|---|
| TU15 | AprilTag ID 9 coordinate corrected | Update WPILib to 2026.2.1+ |
| TU15 | TOWER points rules clarified (single level per phase) | Auto/teleop climb logic |
| TU15 | Hub deflectors removed | Vision targeting unobstructed |
| TU15 | Driver Station "ERROR -44021 Radio Version" is cosmetic bug | Ignore — doesn't affect connectivity |
| TU15 | Field Manual updated to V4 | |
| WPILib 2026.2.1 | Game field images + AprilTag map added | Required for AdvantageScope field viz |

---

## Quick Reference Links

- Game page: https://www.firstinspires.org/programs/frc/game-and-season
- Official manual: https://firstfrc.blob.core.windows.net/frc2026/Manual/2026GameManual.pdf
- Team Updates: https://firstfrc.blob.core.windows.net/frc2026/Manual/TeamUpdates/REBUILT_TeamUpdate-Combined.pdf
- Field CAD/drawings: https://www.firstinspires.org/programs/frc/game-and-season (Playing Field section)
- Q&A: https://frc-qa.firstinspires.org
- KitBot Java guide: https://firstfrc.blob.core.windows.net/frc2026/KitBot/2026-kitbot-java-guide.pdf
