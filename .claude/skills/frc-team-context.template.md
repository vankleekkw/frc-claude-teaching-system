<!-- TEMPLATE — every adopting team must customize this file.

This is the one skill in the system that is NOT generic by design: every other skill in this
repo routes to "your own team-context skill" for anything hardware/instance-specific, and this
is the shape that skill should take. Copy this file to
`.claude/skills/frc-team-context/SKILL.md` (drop the `.template` suffix, give it its own
directory) in YOUR repo, then replace every `<fill in>`-style placeholder below with your own
team's real values. Until you do, every other skill in this suite will have nowhere to point
for your actual hardware, GitHub org, and constraints — treat filling this in as step one of
adopting this system, not an optional nice-to-have. -->

---
name: frc-team-context
description: >
  <Your team name/number> context skill — provides grounding in your team's specific hardware,
  codebase, constraints, history, and goals so that every response is tailored to what your
  team actually has, not generic FRC advice. Use this skill whenever a student or mentor asks
  for help with your team's robot code, debugging a specific subsystem, adapting elite team
  patterns to your team's hardware, or any question that references "our robot", "our code",
  "our turret", "our swerve", or your team by name/number. This skill must be loaded BEFORE
  giving any hardware-specific advice. Always fetch the live repo to check current code state
  before advising — do not assume the code matches this reference file exactly.
---

# <Your Team Name/Number> — Robot Context Reference

## Team Identity

| Field | Value |
|---|---|
| Team number | `<fill in>` |
| Nickname | `<fill in>` |
| School / organization | `<fill in>` |
| District (or "regional-only") | `<fill in>` |
| Mentor(s) (primary contact) | `<fill in — first name + last initial, not a full name, if this file might ever be shared>` |
| Student programmers | `<fill in — how many, what experience level>` |
| Budget | `<fill in — any constraint worth knowing, e.g. "limited, prefer software fixes">` |
| GitHub org | `<fill in>` |
| Current season repo | `<fill in>` |
| Prior season repo(s) | `<fill in, if useful for comparison>` |

---

## Always Fetch Live Code First

Before giving any specific code advice, fetch the current state of the repo:

```
web_fetch: https://raw.githubusercontent.com/<your-org>/<your-repo>/main/README.md
web_fetch: https://raw.githubusercontent.com/<your-org>/<your-repo>/main/src/main/java/frc/robot/RobotContainer.java
```

The hardware reference below should be kept verified — but code evolves during build season.
Never assume a file exists or a class is structured a specific way without checking.

---

## Hardware Reference

Fill in your own mechanisms below. The shape that's worked well: one subsection per mechanism
that's a frequent debugging target (drivetrain, any turret/arm/elevator, vision), each with its
real gear ratios, sensor placement, control strategy, software limits, and known bug history.

### Drivetrain
- **Type:** `<fill in — swerve, tank, etc.>`
- **Motor controllers:** `<fill in>`
- **Autonomous:** `<fill in — PathPlanner, Choreo, custom>`
- **Alliance flip handling:** `<fill in — where this logic lives and what "correct" looks like>`

### `<Mechanism name>` (repeat this subsection per mechanism worth tracking)
- **Gear train:** `<fill in — stages, tooth counts, total ratio>`
- **Sensors:** `<fill in — encoder/CANcoder placement, what each reads>`
- **Control strategy:** `<fill in — e.g. absolute sensor for zero-seed only, relative for runtime>`
- **Software limits:** `<fill in>`
- **Known bug history:** `<fill in — real past issues and their fixes, so a future debugging
  session doesn't start from zero. This is exactly the kind of detail that's useful in YOUR
  private instance of this file and should never go in a public/shared copy.>`

### Vision / Sensors
- `<fill in — camera(s), AprilTag pipeline, any current field-layout caveats>`

### Robot Platform Registry
Which robot runs which controller (RoboRIO vs. newer platforms), so `frc-java-core` can default
to the right platform instead of asking every time:

| Robot | Controller | Notes |
|---|---|---|
| `<fill in>` | `<fill in>` | `<fill in>` |

### Development Environment
- **Language / WPILib version:** `<fill in>`
- **Architecture:** `<fill in — command-based, custom framework, etc.>`
- **Vendor libraries:** `<fill in>`
- **Telemetry:** `<fill in — Elastic, AdvantageKit, etc.>`
- **Dev setup:** `<fill in — e.g. "shared team laptop + a mentor's machine"; avoid putting real
  usernames or personal machine details in any copy of this file you might ever share>`

---

## Codebase Conventions

- `<fill in — project structure, naming conventions, where constants live>`

---

## Team Constraints — Always Factor These In

1. `<fill in — e.g. number of student programmers and what that means for code complexity>`
2. `<fill in — budget constraints>`
3. `<fill in — shared-laptop / multi-committer considerations>`
4. `<fill in — mid-season vs. off-season appetite for refactors, and who authorizes big changes>`
5. `<fill in — skill level mix among students>`

---

## Active Issues Log (update as resolved)

| Issue | Status | Notes |
|---|---|---|
| `<fill in>` | `<Open / Guidance provided / Resolved>` | `<fill in>` |

---

## Workflow: Helping a Student Debug Your Team's Code

```
STEP 1 — Fetch the current file they're working on

STEP 2 — Cross-reference with the hardware reference above

STEP 3 — Diagnose
  Look for the usual suspects for your hardware: incorrect gear ratios, wrong encoder
  conversions, missing alliance flip, incorrect absolute-sensor usage, software limits not
  set, command conflicts.

STEP 4 — Hand off to frc-debug-tutor
  Do NOT provide corrected code. Load frc-debug-tutor and work the 4-level ladder
  (L1 vague nudge → L2 specific line → L3 bug class → L4 the student articulates the fix).
  Diagnosis from STEP 3 informs which region/line/class to point at — it doesn't skip the ladder.
  Flag upfront if the fix will require a hardware test (e.g., re-zeroing a sensor) — that's
  logistics, not the fix, so it's fine to mention before the student has found anything.

STEP 5 — Suggest a test procedure
  How should the student verify the fix on the robot?
  What values should they see in telemetry if it's working correctly?
```

---

## Workflow: Adapting Elite Team Code to Your Team

When a student wants to use a pattern from an elite team studied via `frc-top-teams-code`:

```
STEP 1 — Load frc-top-teams-code skill to get the source pattern

STEP 2 — Load this skill for your own hardware grounding

STEP 3 — Identify mismatches:
  - Motor controller differences
  - Framework differences (their custom system vs. your command-based structure, etc.)
  - Sensor differences (different encoder types, mounting positions)
  - Complexity level appropriate for your number of student programmers?

STEP 4 — Guide the student's adaptation, don't write it for them
  Before any code: state the behavior the adapted version must produce (frc-behavior-first) —
  agree what it should do given YOUR hardware, not the elite team's.
  Walk the mismatches from STEP 3 one at a time and ask the student how each one changes the
  elite team's approach. Point at the relevant API/Constants.java pattern to look at, don't
  write the adapted class yourself.
  Once the student has a draft, review it against the agreed behavior from above — restate what
  it actually does and name any gap, the same way frc-behavior-first handles accepting code.
```

---

## Related Skills
- `frc-java-core` — WPILib patterns, CTRE/REV/etc. reference for adaptation
- `frc-top-teams-code` — find and read elite team code to adapt
- `frc-game-analysis` — current-season game rules for game-specific logic
- `frc-top-teams-rankings` — identify which teams to learn from
