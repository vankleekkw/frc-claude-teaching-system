# frc-claude-teaching-system

A Claude Code skill suite for FRC (FIRST Robotics Competition) programming teams — built to
help a team's robot code **teach students, not just produce code for them**. Explaining
concepts, illustrative snippets, and reading/comparing other teams' code are all fine; writing
the fix or finished code for a student's *own current* bug or mechanism is not — that routes
through a hint ladder or an agreed-behavior conversation instead. This is a pedagogical choice
the system makes, not something FIRST's competition rules require.

Adapted from Team 71 Hammond Robotics' own working instance, with every team-identifying
detail replaced by a template every adopting team fills in for themselves.

## What's in here

| Skill | What it covers |
|---|---|
| `frc-orchestrator` | Entry point — routes any FRC question to the right skill combination |
| `frc-java-core` | WPILib 2026 command-based architecture, CTRE Phoenix 6, PathPlanner, plus a 2027/SystemCore reference |
| `frc-java-basics` | Java fundamentals through robot-code examples |
| `frc-dev-workflow` | Git, Gradle, vendor libraries, Elastic dashboard, Driver Station troubleshooting |
| `frc-simulation` | WPILib sim, TalonFXSimState, Field2d, offline testing before hardware |
| `frc-game-analysis` | Current-season game rules, scoring, AprilTags, auto strategy |
| `frc-top-teams-rankings` | EPA/Statbotics data and alliance-selection results to identify elite teams worth studying |
| `frc-top-teams-code` | Finding and reading elite teams' public GitHub repos, with a worked 6328-vs-1678 vision-trust comparison |
| `frc-debug-tutor` | 4-level hint ladder for debugging a student's own code — never delivers the fix |
| `frc-behavior-first` | Agree a mechanism's observable behavior before building it, or when accepting existing code |
| `frc-teacher-override` | Password-gated switch that suspends the teaching posture for mentor competition debugging |
| `frc-teacher-summary` | Mentor-only digest of the teaching log — who's asking what, recurring topics |
| `frc-robot-health` | Read-only status/changelog/config-conflict check against your actual robot repo |
| `frc-team-context.template.md` | Template for the one skill every adopting team must write for itself — your hardware, GitHub org, and constraints |

## Setup

See the **Setup** section of [`CLAUDE.md`](./CLAUDE.md) — it walks through creating your
team-context skill from the template, wiring up `frc-robot-health`'s repo connection, setting
up teacher override, and wiring the SessionStart hook. Nothing here is useful to a new team
until the team-context skill is filled in, since every other skill points to it for
hardware-specific detail.

## License

[PolyForm Noncommercial 1.0.0](./LICENSE.md). This repo adapts WPILib-2027/SystemCore mapping
content from `unlabs-llc/frc-2027-wpilib-ai-toolkit`, which is itself PolyForm Noncommercial
licensed — see [`NOTICE`](./NOTICE) for the required attribution, and that project's own
`COMMERCIAL-LICENSE.md` if you need commercial terms beyond noncommercial use.
