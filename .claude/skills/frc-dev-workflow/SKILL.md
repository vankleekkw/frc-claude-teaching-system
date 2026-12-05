---
name: frc-dev-workflow
description: >
  FRC development workflow skill — Git/GitHub usage, build system, vendor library
  setup, debugging tools, and Driver Station basics for your team's students. Use this
  skill when a student asks about Git commands, how to commit or push code, what to
  do when the build fails, how to add or update vendor libraries, how to read Driver
  Station logs, how to use Elastic dashboard, how to recover from a broken build,
  what to check when the robot won't enable, or how to use the @claude PR review
  workflow. Triggers for: "how do I push my code", "build failed", "vendor library
  error", "robot won't enable", "how do I add a library", "git conflict", "how do I
  use Elastic", "Driver Station error", "what does this DS error mean", or any
  workflow/tooling question that isn't about Java syntax or robot subsystem logic.
---

# FRC Development Workflow

## Git + GitHub for Student Programmers

### The Basic Daily Workflow

Every student should follow this pattern every session:

```bash
# 1. Start of session — get latest code from GitHub:
git pull origin main

# 2. Create a branch for your work (don't work directly on main):
git checkout -b your-name/what-you-are-doing
# Example: git checkout -b alex/turret-pid-tuning

# 3. Write code, then save your work:
git add .                              # stage all changed files
git commit -m "Tune turret kP to 0.8, fix overshoot"  # describe what you did

# 4. Push your branch to GitHub:
git push origin your-name/what-you-are-doing

# 5. Open a Pull Request on github.com — then type @claude in a comment
#    Claude will review your code and leave feedback on the PR
```

### Resolving a Merge Conflict

When two students edit the same file, Git can't auto-merge. Here's how to fix it:

```bash
git pull origin main  # this may report conflicts

# Git marks conflicts in the file like this:
# <<<<<<< HEAD
# double kP = 0.8;   ← your version
# =======
# double kP = 0.6;   ← what's on main
# >>>>>>> main

# Open the file in VS Code, decide which version to keep, delete the markers
# Then:
git add .
git commit -m "Resolve merge conflict in Constants.java"
git push
```

**Tip:** VS Code highlights merge conflicts in red and shows Accept Current/Incoming buttons.

### The @claude PR Review Workflow (your team's setup)

After pushing and opening a PR on GitHub:
1. In a PR comment, type `@claude` followed by your question
2. Claude will review the changed files and respond with feedback
3. This works for: "does this look right?", "is this safe to deploy?", "what did I miss?"

### Useful Git Commands

```bash
git status              # what files have I changed?
git log --oneline -10   # last 10 commits
git diff                # what exactly changed in my files?
git stash               # temporarily hide changes (useful before a git pull)
git stash pop           # bring those changes back
git checkout main       # switch back to main branch
git branch              # list all branches
```

---

## Build System — Gradle and Vendor Libraries

### When the Build Fails

Most build failures have one of three causes:

**1. Vendor library version mismatch**
```
Error: cannot find symbol: method getPosition()
```
Someone updated a vendor library on one machine but not another. Fix:
```bash
# In VS Code: Ctrl+Shift+P → "WPILib: Manage Vendor Libraries" → "Install new libraries (online)"
# Or check build.gradle for the vendordep URL and re-add it
```

**2. Java syntax error**
```
error: ';' expected
```
Look at the line number in the error. Usually a typo. Check for: missing semicolons,
mismatched braces, unclosed strings.

**3. Out-of-date Gradle cache**
```
# Run a clean build:
./gradlew clean build
# Or in VS Code: Ctrl+Shift+P → "WPILib: Build Robot Code"
```

### Adding / Updating Vendor Libraries

**Method 1 — VS Code (recommended for students):**
1. `Ctrl+Shift+P` → `WPILib: Manage Vendor Libraries`
2. Select `Install new libraries (online)`
3. Paste the vendordep URL

**Key vendordep URLs for your team:**
| Library | URL |
|---|---|
| CTRE Phoenix 6 (2026) | `https://maven.ctr-electronics.com/release/com/ctre/phoenix6/latest/Phoenix6-frc2026-latest.json` |
| REV Robotics | `https://software-metadata.revrobotics.com/REVLib-2026.json` |
| PathPlanner | `https://3015rangerrobotics.github.io/pathplannerlib/PathplannerLib.json` |
| PhotonVision | `https://maven.photonvision.org/repository/internal/org/photonvision/photonlib-json/1.0/photonlib-json-1.0.json` |

**Method 2 — Edit `vendordeps/` folder manually:**
Each `.json` file in `vendordeps/` is one library. You can delete one to remove it,
or copy in a new `.json` to add it.

### Enabling Desktop Simulation Support

Required before `simulateJava` works:
```groovy
// In build.gradle, change:
includeDesktopSupport = false
// to:
includeDesktopSupport = true
```

---

## Elastic Dashboard — Live Robot Debugging

Elastic is your team's dashboard (Shuffleboard is deprecated in 2026).

### Connecting Elastic

| Situation | Elastic server address |
|---|---|
| Real robot (connected to robot WiFi) | `10.TE.AM.2` (robot IP — template, see below) |
| Simulation running on laptop | `localhost` |
| USB tether to robot | `172.22.11.2` |

**The `10.TE.AM.2` convention:** FRC robot IPs always follow `10.TE.AM.2`, where `TE` and `AM`
are your team number split into two 2-digit groups. For example, team 1234 → `10.12.34.2`;
team 4321 → `10.43.21.2`. Substitute your own team's resolved IP here — this is a template,
not a literal address.

Settings (gear icon bottom-left) → Server → enter address → Connect.

### Setting Up Useful Widgets

For each subsystem, publish key values in `periodic()` and add them to Elastic:

```java
// In TurretSubsystem.periodic():
SmartDashboard.putNumber("Turret/Position Rotations", m_motor.getPosition().getValue());
SmartDashboard.putNumber("Turret/Degrees", getTurretDegrees());
SmartDashboard.putBoolean("Turret/At Target", isAtTarget());
SmartDashboard.putNumber("Turret/Motor Voltage", m_motor.getMotorVoltage().getValue());
```

In Elastic, drag these onto your layout from the NetworkTables sidebar.

**Recommended Elastic layout for debugging:**
- Field2d widget (shows robot position on field)
- Number bars for motor positions and voltages
- Booleans for subsystem states (at target, limit hit, etc.)
- Auto chooser SendableChooser widget

### Live PID Tuning Without Redeploying

Put PID gains on SmartDashboard and read them back in periodic — change gains
without reflashing:

```java
// In subsystem constructor — set initial values:
SmartDashboard.putNumber("Turret/kP", 0.5);

// In periodic() — read and apply continuously:
double kP = SmartDashboard.getNumber("Turret/kP", 0.5);
// Apply to motor config if changed... (or use LoggableTunableNumber pattern)
```

---

## Driver Station — Robot Enable and Match Basics

### Why Won't the Robot Enable?

Work through this checklist in order:

| Check | What to look for |
|---|---|
| DS shows "No Robot Communication" | Robot isn't connected — check WiFi or USB tether |
| DS shows "No Code" | Code not deployed yet — deploy with `Ctrl+Shift+P → Deploy Robot Code` |
| DS shows "Robot Code Crashed" | Exception in your code — open DS log to see error |
| Enable button grayed out | Estop may be active — press F1 to clear Estop |
| Robot enables but doesn't move | Check joystick mapping in DS, check command bindings in RobotContainer |

### Reading Driver Station Logs

When the robot crashes or behaves unexpectedly:
1. Open **FRC Driver Station** → click the gear icon → **View Log File Folder**
2. Open the most recent `.dslog` file in the **Log Viewer** (in WPILib Tools folder)
3. Look for: red marks (code crash), yellow marks (brownout/power issue), comms drops

**In the DS itself**, the message window (bottom) shows real-time errors:
- `ERROR: Unhandled exception` → code crashed, check your periodic methods
- `WARNING: Joystick X not found` → controller not connected or wrong port
- `CANivore not found` → CAN bus issue

### Auto/Teleop Timing

| Phase | Duration | What runs |
|---|---|---|
| Autonomous | 15 seconds | `autonomousInit()` + `autonomousPeriodic()`, PathPlanner auto command |
| Teleop | 2:15 (135 sec) | `teleopInit()` + `teleopPeriodic()`, driver commands |
| Endgame | Last 30 sec of teleop | No automatic change — use a timer trigger for climb alerts |

**Transition behavior:** When auto ends and teleop starts, the command scheduler continues
running. Commands that were running in auto may still be active unless you cancel them in
`teleopInit()`. Add this if needed:

```java
@Override
public void teleopInit() {
    // Cancel any leftover auto commands:
    if (m_autonomousCommand != null) {
        m_autonomousCommand.cancel();
    }
}
```

### Match Mode in Simulation

In the Sim GUI, you control match mode manually:
- Click **Autonomous** + **Enable** to test auto
- Click **Disable** → **Teleoperated** + **Enable** to test teleop
- Set **FMS** → Alliance to Red/Blue to test alliance-specific behavior

---

## Claude Code — AI-Assisted Development

Your team can set up Claude Code on both a shared team laptop and a mentor's machine.

### Using @claude in Pull Requests

After pushing a branch and opening a PR on GitHub:
1. In a PR comment, type `@claude` + your question
2. Claude reviews the code diff and responds with feedback
3. Useful phrases: `@claude does this look correct?`, `@claude is there a safety issue?`,
   `@claude what am I missing?`

### Using Claude Code in the Terminal

```bash
# Start a Claude Code session in your project folder:
claude

# Common prompts that work well for FRC:
# "Review my TurretSubsystem.java for potential bugs"
# "Why isn't my simulationPeriodic getting called?"
# "Help me implement software limits for my elevator"
```

Claude Code reads your actual files — you don't need to paste code manually.

---

## Quick Reference Card

```
DAILY WORKFLOW:
  git pull origin main             → get latest
  git checkout -b name/feature     → new branch
  git add . && git commit -m "..." → save work
  git push origin name/feature     → share it
  Open PR → comment @claude       → get review

BUILD ERRORS:
  ./gradlew clean build            → fresh build
  Check vendordeps/ folder         → library issues
  Look at line number in error     → syntax issue

ROBOT WON'T ENABLE:
  DS → "No Code" → deploy first
  DS → "No Comm" → check WiFi/USB
  DS → Crashed → check log viewer

SIMULATION:
  build.gradle: includeDesktopSupport = true
  Ctrl+Shift+P → Simulate Robot Code
  Connect Elastic to localhost
```

---

## Related Skills
- `frc-simulation` — running robot code without hardware
- `frc-java-basics` — Java concepts and reading errors
- `frc-java-core` — WPILib APIs and robot programming patterns
- your own team-context skill (created from the template) — your team's specific setup and hardware
