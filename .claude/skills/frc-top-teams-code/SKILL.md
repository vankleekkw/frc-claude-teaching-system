---
name: frc-top-teams-code
description: >
  FRC elite team code study skill — finds, retrieves, and analyzes publicly available
  robot code from championship-caliber teams. Use this skill whenever a student or mentor
  asks to study, compare, or learn from how top FRC teams implemented specific features:
  autonomous routines, swerve drive, vision tracking, state machines, PID tuning, path
  following, telemetry/logging, superstructure control, or any other subsystem. Triggers
  for: "show me how team 254 does autos", "find elite team swerve code", "how do good
  teams implement vision", "compare how top teams structured their subsystems",
  "find public code for [feature]", or any request to examine or learn from specific
  teams' GitHub repositories. Always check references/known-repos.md first before
  searching — it contains verified public repo URLs for the top teams.
---

# FRC Top Teams — Code Study & Repository Analysis

## Core Philosophy

The goal is to help your team's students learn concrete programming patterns from
championship-caliber teams. Code study means: find the actual source, read it,
extract the relevant pattern, explain it in student-friendly terms, and connect
it to what your team is building.

**Key constraint:** Current-season (2026) code is almost never public during the
season. Focus all code study on 2023, 2024, and 2025 repositories.

---

## Step 1 — Always Check the Known Repos Reference First

Before searching GitHub or the web, read the verified repo list:

> 📋 **Read `references/known-repos.md`** for confirmed public URLs, release timing,
> license info, and what each team is known for. This avoids wasted searches on
> teams whose code is private.

If the target team is NOT in the reference file, proceed to Step 2 (Discovery).

---

## Step 2 — Discovery Workflow (Unknown Teams)

When a team isn't in the known-repos reference, find their code using this order:

```
1. web_fetch: https://github.com/{team-org-name}
   → Look for repositories named like "FRC-{year}-Public", "{year}CompetitionRobot",
     "Robot{year}", or "{year}-Robot"

2. web_search: "FRC team {number} {year} robot code GitHub public"
   → Finds GitHub repos + any Chief Delphi release threads

3. web_fetch: https://github.com/flamingchickens1540/frc-software-releases
   → Community-maintained list of public releases; search for team number

4. web_search: "site:chiefdelphi.com team {number} {year} code release"
   → Chief Delphi threads often link to repos or explain what IS public

5. If all fail: Report "No public code found for Team {number} in {year}"
   → Do not fabricate repo content or guess at implementations
```

**Verify before reading:** Confirm a repo is actually from the correct team
before fetching code. Forks and fan repos exist — check the org/user matches.

---

## Step 3 — Reading and Analyzing Code

Once a valid repo URL is confirmed:

```
1. Fetch the README first:
   web_fetch: https://github.com/{org}/{repo}/blob/main/README.md
   (or /master/README.md if main doesn't exist)
   → Understand architecture, package structure, and what the team highlights

2. Navigate to the relevant subsystem:
   web_fetch: https://github.com/{org}/{repo}/tree/main/src/main/java/frc/robot/subsystems
   → Lists subsystem files

3. Fetch specific files of interest:
   web_fetch: https://github.com/{org}/{repo}/blob/main/src/main/java/frc/robot/subsystems/{Subsystem}.java
   → Read the actual implementation

4. For autonomous routines:
   web_fetch: https://github.com/{org}/{repo}/tree/main/src/main/java/frc/robot/autos
   (or /autonomous, /auto, /auton depending on team convention)
```

**Raw file access (easier to read than rendered GitHub pages):**
Replace `github.com` with `raw.githubusercontent.com` and remove `/blob/`:
```
https://raw.githubusercontent.com/{org}/{repo}/main/src/main/java/frc/robot/subsystems/Drive.java
```

---

## Step 4 — Extracting and Teaching Patterns

After reading code, always present findings in this format:

```
## [Feature] — Team [number] ([Year])
Source: [direct GitHub link to file]
License: [MIT / BSD / check repo]

### What they do
[2-3 sentences: what problem this solves and their approach]

### Key pattern (simplified for your team's context)
[Condensed code snippet or pseudocode showing the core idea]
// [Comment explaining WHY this works]

### How this compares to your team's current approach
[Specific comparison — what your team does now vs. what could be adopted]

### Adaptation notes
- [What would need to change for your team's hardware]
- [Complexity level: Beginner / Intermediate / Advanced]
- [Est. time to implement: hours/days]
```

If multiple teams implement the same feature differently, present them side-by-side so students
can choose the approach that fits their skill level and hardware. Check
`references/comparisons/` first — if a maintained worked comparison already exists for the topic
(real code, already fetched and verified, not re-derived each time), use it instead of re-fetching
live. If the topic isn't covered yet, build the ad-hoc comparison per Step 4's format above, and
consider adding it to `references/comparisons/` following `vision-trust.md`'s shape so the next
student doesn't pay the fetch cost again.

---

## What to Look For (by Feature Category)

### Autonomous Routines
- How they structure multi-step autos (sequential, parallel, state machine)
- Path following library used (PathPlanner, Choreo, custom)
- How they handle game-piece timing and vision alignment in auto
- Event markers and triggers during path execution
- Auto chooser implementation (SendableChooser pattern)

### Swerve Drive
- Module implementation (CTRE Swerve library, REV MAXSwerve, custom)
- Odometry update loop frequency and thread safety
- Field-relative drive math and alliance color flip
- Heading correction / snap-to-angle
- Coast vs brake mode management

### Vision / Pose Estimation
- AprilTag library used (PhotonVision, Limelight, GRIP)
- How they merge vision measurements with odometry (WPILib pose estimator, Kalman filter)
- Trust factor / standard deviation tuning
- Multi-camera setups
- Target ambiguity rejection

### Superstructure / State Machines
- How they coordinate multiple subsystems (elevator + arm + intake)
- Request/goal pattern vs. command-based triggers
- Safety interlocks between mechanisms
- LED feedback for driver awareness

### Telemetry / Logging
- AdvantageKit (6328's framework) — structured logging to file
- Epilogue (WPILib built-in annotation-based logging)
- SignalLogger (CTRE)
- How they log subsystem states, setpoints, and actual values

### PID / Motion Control
- Feedforward + feedback patterns for position/velocity control
- Motion profiling (TrapezoidProfile, SlewRateLimiter)
- CTRE Motion Magic vs WPILib ProfiledPIDController
- How they tune and document gains (Constants.java patterns)

---

## GitHub URL Patterns for Java FRC Projects

Standard WPILib project structure (most teams follow this):
```
{repo}/src/main/java/frc/robot/
├── Robot.java              ← main robot class
├── RobotContainer.java     ← subsystems + command bindings
├── Constants.java          ← all tunable numbers
├── subsystems/             ← one file per mechanism
├── commands/               ← command classes
└── autos/                  ← autonomous routines
    (or autonomous/ or auto/)

{repo}/src/main/deploy/
└── pathplanner/paths/      ← PathPlanner path files (.path)
    (or choreo/)            ← Choreo trajectory files (.traj)
```

Some teams (254, 6328) use non-standard structures — their READMEs explain them.

---

## Important Caveats

- **License matters:** Always check the repo license before telling students to
  copy code. Most top teams use MIT (copy freely with attribution) or BSD.
  Some have no license stated — treat as "ask before copying."
- **Hardware differences:** Code from teams with different motor controllers,
  encoders, or drivetrains needs adaptation. Always flag hardware assumptions.
- **Version mismatches:** 2023 code uses WPILib 2023.x, 2024 uses 2024.x, 2025
  uses 2025.x. API changes between years. Flag if adapting old code to 2026.
- **Don't fabricate:** If a file can't be fetched, say so. Never invent code
  and attribute it to a real team.
- **Private repos:** Some teams keep competition code private and release it
  post-season. If a repo isn't found, it may exist but not be public yet.

---

## Related Skills
- `frc-top-teams-rankings` — identifies WHICH teams to study based on EPA + alliance data
- `frc-java-core` — WPILib patterns and your team's hardware reference for adaptation
- `frc-game-analysis` — 2026 REBUILT game context for applying learned patterns
