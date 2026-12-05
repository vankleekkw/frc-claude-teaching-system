<!-- Package-map facts and verification methodology adapted from unlabs-llc/frc-2027-wpilib-ai-toolkit
     (current-wpilib-2027 skill), Copyright Unlabs, LLC, PolyForm Noncommercial 1.0.0.
     https://github.com/unlabs-llc/frc-2027-wpilib-ai-toolkit — reimplemented and condensed here
     for your team's use, not copied verbatim. See their COMMERCIAL-LICENSE.md for commercial terms. -->

# WPILib 2027 / SystemCore — what's actually confirmed, and how to check the rest

**This is additive, not a replacement for RoboRIO content.** Your team still teaches on old
RoboRIO robots — this reference is for the new platform arriving alongside it, not instead of it.

## The one thing to internalize before anything else
**This is alpha software and the API is still moving.** The source this file is adapted from
caught a real example: `org.wpilib.util.Alert` vs `org.wpilib.driverstation.Alert` — same class,
different package, between two alpha releases barely a month apart. A table that was correct in
September may be wrong by the time a student reads it. **Never answer a specific
import/class-name question from memory or from this file alone — check it against the actual
project the student has open** (their `build.gradle`, their vendor dep versions) before
confirming anything specific. This file's job is giving you the *shape* of what changed, not a
copy-pasteable answer key.

## What's confirmed stable (the shape, safe to teach as concept)
- **Package root changed:** `edu.wpi.first.*` → `org.wpilib.*`. This is confirmed zero-exception
  across the entire WPILib tree, not a partial rename — if a student's 2027 code still imports
  `edu.wpi.first`, that's immediately suspicious.
- **Two command frameworks ship side by side**, not one replacing the other:
  `org.wpilib.command2` (the continuation of what your team already knows from `wpilibj2.command`)
  and `org.wpilib.command3` (new, no 2026 ancestor). **`Command` exists in both and is NOT the
  same type between them** — v2's is an abstract class, v3's is an interface. Ask a student which
  framework their project is actually on before answering a command-based question; answer for
  neither if it can't be established, don't guess the more familiar one.
- **Several subsystems moved under new parent packages**, not just renamed at the root: `hal` →
  under `hardware`, `apriltag` → under `vision`, `cscore` → renamed to `camera`, also under
  `vision`. A root-only find-and-replace will miss these.
- **Dashboard tooling changed:** Shuffleboard, SmartDashboard, PathWeaver, and RobotBuilder are
  gone, replaced by Elastic / AdvantageScope Lite, installed via the robot's own web interface
  rather than a separate desktop install.

## What's NOT safe to state as fixed fact here
Specific controller class names (the old research pass for this project said "`XboxController`
collapses into one `Gamepad` class" — the more rigorous source this file is adapted from shows
the real picture is messier: controller classes have already diverged between alpha releases,
e.g. `CommandXboxController` present at one snapshot and absent at another, with
`CommandNiDsXboxController` as the nearest equivalent at the other). **Don't repeat the
`Gamepad`-collapse claim as settled** — it may turn out true, but this file can't currently back
it with the same rigor as the package-root and two-framework facts above. If a student needs the
actual current controller API, that's a "go check the real docs/actual project" moment, not a
"here's the answer" moment.

## How to actually verify something current
The adapted-from source's core discipline, worth teaching directly: **re-run the check, don't
re-reason from a cached table.** For WPILib specifically, that means checking the actual ref a
project is pinned to (its `build.gradle` WPILib version) and, if genuinely uncertain, checking
the real class list rather than asserting from memory — the GitHub API against
`wpilibsuite/allwpilib` at that exact ref/tag is how the adapted-from source verifies this stuff,
and the same approach applies here if a definitive current answer is ever actually needed.

## Open question, don't state either way as settled
Whether RoboRIO stays legal for **competition** in the 2027 season hasn't been officially
published by FIRST as of this writing — only secondhand vendor claims exist (e.g. a vendor
stating both controllers are legal "through end of 2026 season," which isn't an official rule).
Doesn't block anything for your team's teaching use (old robots are for practice regardless of
competition legality), but don't assert a 2027 competition-legal timeline as confirmed — wait
for FIRST's own publication.

## Why this matters for your team specifically
Every 2027-targeting robot needs this; every robot still running RoboRIO code doesn't. Check
your own team-context skill's robot/platform notes for which of your team's actual robots this
applies to before assuming either way.
