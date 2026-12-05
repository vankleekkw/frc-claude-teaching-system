# Known Public FRC Robot Code Repositories — 2023–2025

Last verified: March 2026
Source: GitHub org pages, Chief Delphi threads, frc-software-releases

---

## Tier 1 — Consistently Public, High Quality, Java

These teams release full competition code publicly, every year. Always check here first.

---

### Team 254 — The Cheesy Poofs (San Jose, CA)
**GitHub org:** https://github.com/Team254
**Release pattern:** Post-season release (typically after worlds), MIT license
**Code language:** Java (custom framework, NOT standard command-based)

| Year | Repo | Robot Name | Notable Features |
|---|---|---|---|
| 2025 | https://github.com/Team254/FRC-2025-Public | Undertow | Modal control system, SuperstructureStateMachine, swerve, vision |
| 2024 | https://github.com/Team254/FRC-2024-Public | (Crescendo) | Custom path following, state machines |
| 2023 | https://github.com/Team254/FRC-2023-Public | (Charged Up) | Swerve, arm control, cone/cube auto |

**Architecture notes:**
- Does NOT use WPILib command-based. Uses their own `Loop` / `Action` system
- `com.team254.lib.*` = reusable library, `com.team254.frc{year}.*` = robot-specific
- Constants in `Constants.java` with `k[UpperCamelCase]` naming convention
- Very advanced — best for mentor-level study, not beginner students

**Best files to study:**
- `subsystems/Drive.java` — swerve drive implementation
- `auto/actions/` — autonomous action library
- `RobotState.java` — pose/vision fusion

---

### Team 6328 — Mechanical Advantage (Littleton, MA)
**GitHub org:** https://github.com/Mechanical-Advantage
**Release pattern:** LIVE during build season (updated daily), open source always
**Code language:** Java, command-based + AdvantageKit logging framework

| Year | Repo | Robot Name | Notable Features |
|---|---|---|---|
| 2026 | https://github.com/Mechanical-Advantage/RobotCode2026Public | (Rebuilt) | Live current season |
| 2025 | https://github.com/Mechanical-Advantage/RobotCode2025Public | Manta | AdvantageKit, swerve, vision |
| 2024 | https://github.com/Mechanical-Advantage/RobotCode2024Public | (Crescendo) | AdvantageKit v3, full telemetry |
| 2023 | https://github.com/Mechanical-Advantage/RobotCode2023Public | (Charged Up) | AdvantageKit v2 |

**Architecture notes:**
- Creators of **AdvantageKit** — their code IS the reference implementation
- IO layer abstraction: each subsystem has a `{Subsystem}IO.java` interface
  + `{Subsystem}IOReal.java` (hardware) + `{Subsystem}IOSim.java` (simulation)
- Makes code fully simulatable without hardware changes — powerful for testing
- Command-based, heavy use of suppliers and functional patterns
- See also: https://github.com/Mechanical-Advantage/AdvantageKit

**Best files to study:**
- `subsystems/drive/` — swerve with AdvantageKit logging
- `subsystems/vision/` — AprilTag pose estimation with trust factor
- Any `IO` interface pattern — reusable across your team's subsystems

---

### Team 1678 — Citrus Circuits (Davis, CA)
**GitHub org:** https://github.com/frc1678
**Release pattern:** Post-season public release, custom license (check per repo)
**Code language:** Java, command-based

| Year | Repo | Robot Name | Notable Features |
|---|---|---|---|
| 2025 | https://github.com/frc1678/C2025-Public | SubLime | Single-controller operation, LED state feedback |
| 2024 | https://github.com/frc1678/C2024-Public | Nik | Extended Kalman filter localization, pure pursuit, regression maps |
| 2023 | https://github.com/frc1678/C2023-Public | (Charged Up) | Vision + odometry fusion |

**Architecture notes:**
- Strong localization work — Kalman filter merging vision + wheel odometry
- Multi-regression maps for shooter angle/RPM based on distance
- Request queue pattern for superstructure (elevator, intake, indexer)
- 2024 code has excellent vision trust-factor implementation

**Best files to study:**
- `subsystems/Drivetrain.java` — Phoenix 6 swerve + pose estimation
- `RobotState.java` — vision-odometry fusion with Kalman filter
- Superstructure state management for multi-mechanism coordination

---

### Team 2910 — Jack in the Bot (Bothell, WA)
**GitHub org:** https://github.com/FRCTeam2910
**Release pattern:** Post-season public release
**Code language:** Java, command-based (credits 254 and 6328 for inspiration)

| Year | Repo | Robot Name | Notable Features |
|---|---|---|---|
| 2025 | https://github.com/FRCTeam2910/2025CompetitionRobot-Public | (Reefscape) | Swerve, autos |
| 2024 | https://github.com/FRCTeam2910/2024CompetitionRobot-Public | (Crescendo) | Pure PathPlanner autos |

**Architecture notes:**
- Uses 6328 license format (credits them)
- More approachable than 254 — closer to standard command-based structure
- Good intermediate-level study target for students moving beyond WPILib templates

---

## Tier 2 — Public Code, Varies by Year

---

### Team 973 — Greybots (Atwater, CA)
**GitHub org:** https://github.com/frc973
**Release pattern:** Inconsistent — sometimes public in-season, sometimes post-season
**Note:** Check `https://github.com/frc973` for most recent repo list

---

### Team 148 — Robowranglers (Greenville, TX)
**GitHub org:** https://github.com/Team148
**Release pattern:** Varies — some years public post-season
**Note:** Historically influential swerve implementations

---

## FIN District Teams

### Team 4272 — Maverick Robotics (Lafayette, IN)
**GitHub org:** https://github.com/maverick-boiler-robotics-team-4272
**Open Alliance:** Yes (2024, 2025) — Chief Delphi build threads with weekly updates
**Release pattern:** KitBot / practice code public; competition robot code may be limited
**Other resources:**
- Custom PCB designs public on GitHub (custom absolute encoders, wiring boards)
- CAD public on Onshape: check team4272.com/resources for links
- Build threads: search Chief Delphi for "4272 Maverick {year} build thread"
- **Note:** If full competition code isn't in repo, the Open Alliance build thread
  often has video, code snippets, and detailed writeups of their implementations

### Team 1323 — MadTown Robotics (Madera, CA)
**GitHub org:** https://github.com/team1323
**Release pattern:** Historically inconsistent for recent years — check org page
**Note:** 1323's library work (swerve lib) has been widely adopted; older code
  (2019-2022 era) is more publicly available than recent seasons

---

## Discovery Resources

When looking for teams not listed here:

| Resource | URL | Use For |
|---|---|---|
| FRC Software Releases list | https://github.com/flamingchickens1540/frc-software-releases | Community-maintained multi-year list |
| Open Alliance list | https://github.com/theopenalliance/theopenalliance.github.io | Teams sharing in-season builds |
| Chief Delphi code release threads | search: `site:chiefdelphi.com "code release" {year} {team}` | Find announcement threads |
| TBA team page | https://www.thebluealliance.com/team/{number} | Links sometimes include GitHub |

---

## Release Timing Patterns

| Team type | When code goes public |
|---|---|
| Open Alliance teams | During build season (weekly updates) |
| Worlds-competitive teams | Post-season, usually May-August |
| District teams | Varies — some never release |
| Teams with sponsors requiring IP protection | Sometimes never release |

> ⚠️ If a team's competition code isn't public, do not assume it's similar to
> their older public code. Game requirements change dramatically year to year.
