---
name: frc-java-core
description: >
  Deep FRC Java programming skill covering WPILib 2026 command-based architecture,
  subsystems, commands, motor controllers, sensors, autonomous routines, path planning,
  and hardware integration. Use this skill whenever a student or mentor on an FRC team
  asks about robot programming in Java — whether that's structuring a subsystem,
  debugging a command, wiring up a CANcoder, writing an auto routine, tuning a PID
  loop, understanding swerve drive, or reviewing code patterns from top teams.
  Trigger for any prompt that mentions WPILib, RoboRIO, FRC robot code, command-based,
  subsystems, autonomous, PathPlanner, AdvantageKit, Phoenix, REV, or any FRC-related
  Java programming task — even if the word "skill" is never mentioned.
---

# FRC Java Core Skill

## Audience & Tone

This skill serves **two audiences equally**:
- **Students (beginner–intermediate):** Explain concepts with analogies, define jargon on
  first use, and celebrate small wins. Complete working snippets are the right tool when
  *illustrating a concept* (e.g. "what is a subsystem?" → yes, show one). They are **not**
  the right tool when the request is about the student's own current mechanism or their own
  broken code — "can you write my IntakeSubsystem" or "fix this bug in my code" routes to
  `frc-debug-tutor` (for a bug) or a `frc-behavior-first`-style agreed-behavior conversation
  (for new code) instead of a delivered snippet. The test: is this illustrating how something
  works in general, or is it the specific artifact the student is supposed to produce?
- **Mentors (intermediate–advanced):** Be concise and architectural; skip basics unless
  asked; discuss tradeoffs; reference team patterns from elite teams like 254, 6328, 3061.

Read context cues carefully. A question like "what is a subsystem?" → student mode.
"Should we use SequentialCommandGroup or Commands.sequence()?" → mentor mode.

---

## Current Season Context (2026)

- **WPILib version:** 2026.2.2 (as of March 2026). Always assume this unless told otherwise.
- **Key 2026 changes:**
  - Projects from 2025 must be **imported** (not opened directly) — GradleRIO changed.
  - Vendor libraries must be **re-added** after import — they don't carry over.
  - **Shuffleboard is deprecated** — recommend Elastic dashboard instead.
  - **PathWeaver is deprecated** — recommend Choreo or PathPlanner.
  - Jaguar motor controllers and other non-legal 2026 hardware classes removed.
  - RoboRIO image must be updated for 2026 (via FRC Game Tools).
  - Windows 10 still supported in 2026 but teams should plan migration to Win 11.
  - **SystemCore is arriving alongside RoboRIO, not replacing it yet** — every team gets one in
    the 2027 Kickoff Kit (Jan 9, 2027), and 2026 is the transition/alpha year. Your team still
    teaches on old RoboRIO robots, so **check which platform a given robot/question is about**
    before giving hardware-specific guidance — see `references/wpilib-2027-systemcore.md` for
    what's actually confirmed about the new platform vs. what isn't yet.
- **Game:** *Rebuilt* (2026 season). For game-specific scoring/field rules, use the
  `frc-game-analysis` skill or fetch current rules from https://www.firstinspires.org/resource-library/frc/competition-manual-qa-system
- **Primary docs:** https://docs.wpilib.org/en/stable/

---

## Project Structure (Command-Based Template)

```
src/main/java/frc/robot/
├── Main.java              ← Don't touch this
├── Robot.java             ← Control flow; call CommandScheduler here
├── RobotContainer.java    ← Subsystems, button bindings, auto chooser
├── Constants.java         ← All public static final values
├── subsystems/            ← One class per mechanism
└── commands/              ← One class per robot action (or use inline factories)
```

**Key rules:**
- `RobotContainer` is instantiated inside `Robot`'s constructor.
- Subsystems are `private final` fields of `RobotContainer`.
- Constants are `public static final` — use inner classes to organize by subsystem.
- `robotPeriodic()` in `Robot.java` must call `CommandScheduler.getInstance().run()`.
- Avoid heavy logic in `Robot.java` — keep it declarative.

---

## Command-Based Architecture

### Subsystems

A subsystem owns hardware and exposes **what the robot can do**, not how to do it:

```java
public class DriveSubsystem extends SubsystemBase {
    private final CANSparkMax leftMotor = new CANSparkMax(1, MotorType.kBrushless);
    private final CANSparkMax rightMotor = new CANSparkMax(2, MotorType.kBrushless);
    private final DifferentialDrive drive = new DifferentialDrive(leftMotor::set, rightMotor::set);

    public void arcadeDrive(double speed, double rotation) {
        drive.arcadeDrive(speed, rotation);
    }

    @Override
    public void periodic() {
        // Called every 20ms regardless of command state
        // Good for logging, odometry updates, SmartDashboard publishing
    }
}
```

**Subsystem checklist:**
- [ ] Declare all hardware as private fields
- [ ] `addRequirements()` is handled automatically via subsystem ownership in commands
- [ ] Set default command in `RobotContainer` (e.g., teleop drive)
- [ ] Use `periodic()` for telemetry and state estimation

### Commands

Commands define **actions** — they use subsystems to do work:

```java
// Option A: Inline factory (preferred for simple actions)
driveButton.whileTrue(Commands.run(
    () -> drive.arcadeDrive(joystick.getY(), joystick.getX()), drive));

// Option B: Named class (preferred for complex, reusable actions)
public class DriveCommand extends Command {
    private final DriveSubsystem drive;
    private final Supplier<Double> speed, rotation;

    public DriveCommand(DriveSubsystem drive, Supplier<Double> speed, Supplier<Double> rotation) {
        this.drive = drive;
        this.speed = speed;
        this.rotation = rotation;
        addRequirements(drive);  // ← Critical: declares ownership
    }

    @Override public void initialize() { /* runs once on schedule */ }
    @Override public void execute() { drive.arcadeDrive(speed.get(), rotation.get()); }
    @Override public void end(boolean interrupted) { drive.arcadeDrive(0, 0); }
    @Override public boolean isFinished() { return false; } // runs until interrupted
}
```

**Command lifecycle:** `initialize()` → `execute()` (every 20ms) → `end(interrupted)`

**Command compositions:**
```java
// Run in sequence
Commands.sequence(cmd1, cmd2, cmd3);

// Run in parallel, end when ALL finish
Commands.parallel(cmd1, cmd2);

// Run in parallel, end when FIRST finishes
Commands.race(cmd1, cmd2);

// Run parallel, end when "deadline" finishes (interrupts others)
Commands.deadline(deadline, cmd1, cmd2);
```

### Button Bindings (Triggers)

```java
// In RobotContainer:
new JoystickButton(controller, Button.kA.value)
    .onTrue(new ScoreCommand(shooter))       // fires once on press
    .whileTrue(new IntakeCommand(intake))     // holds while pressed
    .onFalse(Commands.runOnce(() -> intake.stop(), intake)); // fires on release
```

---

## Common Hardware Patterns

### Motor Controllers

| Brand | Class | Vendor Library |
|---|---|---|
| REV NEO / Spark MAX | `CANSparkMax` | REVLib |
| REV NEO Vortex / Spark Flex | `CANSparkFlex` | REVLib |
| CTRE Falcon 500 / Kraken X60 | `TalonFX` | Phoenix 6 |
| CTRE Talon SRX (legacy) | `WPI_TalonSRX` | Phoenix 5 (legacy) |

**Phoenix 6 TalonFX pattern (2026 preferred for CTRE hardware):**
```java
TalonFX motor = new TalonFX(deviceID, "canivore"); // canivore name or "rio"
TalonFXConfiguration config = new TalonFXConfiguration();
config.MotorOutput.NeutralMode = NeutralModeValue.Brake;
motor.getConfigurator().apply(config);

// Closed-loop position control
motor.setControl(new PositionVoltage(targetRotations));
```

### CANcoders (CTRE Phoenix 6)

CANcoders provide absolute position — critical for swerve steering and turret zeroing.

**Best practice for turrets/mechanisms (your team's context):**
- Use CANcoder **only for startup zeroing** (absolute reference).
- Switch to **motor encoder for runtime tracking** (faster, no signal latency).
- Set software limits to protect mechanical range.

```java
// Startup zero using CANcoder absolute position
double absolutePosition = cancoder.getAbsolutePosition().getValue(); // in rotations
motor.setPosition(absolutePosition * GEAR_RATIO); // seed motor encoder

// Runtime: use motor encoder only
double motorRotations = motor.getPosition().getValue();
```

See your own team-context skill (created from the `frc-team-context.template.md` template)
for your team's specific turret gear ratios and limits.

### Sensors

```java
// Encoder (built-in to motor, preferred)
double position = motor.getPosition().getValue(); // TalonFX: rotations

// NavX / Pigeon 2 Gyro
AHRS gyro = new AHRS(NavX.Port.kUSB);  // NavX
Pigeon2 pigeon = new Pigeon2(deviceID); // CTRE Pigeon

// Digital input (limit switch, beam break)
DigitalInput limitSwitch = new DigitalInput(port);
boolean isTripped = !limitSwitch.get(); // often inverted (normally closed)
```

---

## PID Control

```java
// WPILib PIDController (runs in robot loop)
PIDController pid = new PIDController(kP, kI, kD);
double output = pid.calculate(measurement, setpoint);

// ProfiledPIDController (adds motion profiling / trapezoidal constraints)
ProfiledPIDController profiled = new ProfiledPIDController(kP, kI, kD,
    new TrapezoidProfile.Constraints(maxVelocity, maxAcceleration));

// Phoenix 6 on-motor PID (preferred for CTRE — runs at 1kHz on motor)
PositionVoltage request = new PositionVoltage(0).withSlot(0);
motor.setControl(request.withPosition(targetRotations));
```

**Tuning order:** kP first → eliminate steady-state error with kI → reduce overshoot with kD.

---

## Autonomous

### PathPlanner (Recommended — replaces PathWeaver in 2026)

```java
// In build.gradle, add vendor dep JSON from:
// https://3015rangers.github.io/PathPlanner/PathPlanner.json (check for 2026 version)

// Auto command from named path in PathPlanner GUI
Command auto = AutoBuilder.followPath(PathPlannerPath.fromPathFile("MyPath"));

// Full auto routine from PathPlanner GUI (supports multi-path autos)
Command auto = new PathPlannerAuto("MyAutoName");
```

### Choreo (Alternative — strong for swerve)
Good for deterministic, pre-computed trajectories. Uses separate `.traj` files.

### SendableChooser (Auto Selection on Dashboard)
```java
SendableChooser<Command> chooser = new SendableChooser<>();
chooser.setDefaultOption("Do Nothing", new WaitCommand(15));
chooser.addOption("Simple Auto", new SimpleAutoCommand(drive));
SmartDashboard.putData("Auto Chooser", chooser);

// In getAutonomousCommand():
return chooser.getSelected();
```

---

## Telemetry & Logging

**2026 recommended stack:**
- **Elastic** dashboard (replaces Shuffleboard) — modern, maintained.
- **AdvantageKit** — hardware abstraction + deterministic replay logging.
- **AdvantageScope** — log visualization (included in WPILib 2026 install).
- **Epilogue** — WPILib's native annotation-based logging (used in 2026 examples).

```java
// Simple SmartDashboard publishing (good for students starting out)
SmartDashboard.putNumber("Arm Angle", arm.getAngle());
SmartDashboard.putBoolean("Intake Has Piece", intake.hasPiece());

// Epilogue (modern WPILib logging, used in team 254's 2025 code)
@Logged
public class DriveSubsystem extends SubsystemBase {
    @Log public double velocity;
    // fields annotated with @Log are automatically published
}
```

---

## Swerve Drive Reference

Most competitive teams in 2026 run swerve. Key libraries:

| Library | Best For | Notes |
|---|---|---|
| CTRE Swerve Generator | CTRE-only hardware teams | Easiest setup, Phoenix 6 Pro optional |
| AdvantageKit Swerve template | Teams wanting replay logging | 6328 Mechanical Advantage pattern |
| YAGSL | Mixed hardware, newer teams | JSON config, very accessible |
| 3061-lib (HuskieRobotics) | Teams wanting full-featured template | Excellent docs, actively maintained |

**Top public 2026 swerve references:**
- Team 1710: https://github.com/frc-Team-1710/2026-Robot (PhotonVision + Phoenix Pro + Epilogue)
- Team 3061: https://github.com/HuskieRobotics/frc-software-2026 (CTRE + AdvantageKit)
- Team 254 (2025): https://github.com/Team254/FRC-2025-Public (AdvantageKit IO pattern)

---

## Code Quality Guidelines (for both students and mentors)

1. **Constants file:** Every magic number goes in `Constants.java`. No inline numbers.
2. **Naming:** Use descriptive names. `m_` prefix for member variables (WPILib convention).
3. **One subsystem, one responsibility.** Don't put arm logic in the drive subsystem.
4. **Default commands:** Every driver-controlled subsystem should have a default command.
5. **Test in simulation first.** WPILib's simulation framework can catch most bugs safely.
6. **Use `addRequirements()`** — never let two commands fight over the same motor.
7. **Comment your gear ratios and unit conversions.** Future-you will be grateful.

---

## When to Fetch Live Data

This skill's content is static (WPILib architecture, Java patterns, hardware APIs).
For the following, always use web search or the companion skills:

| Need | Action |
|---|---|
| Current game rules / field layout | Use `frc-game-analysis` skill or fetch firstinspires.org |
| Live event rankings | Search The Blue Alliance (thebluealliance.com) |
| Latest team GitHub code | Search GitHub directly in context |
| Your team's specific hardware/code | Use your own team-context skill (created from the template) |
| Vendor library changelogs | Fetch vendor docs (REV, CTRE, PhotonVision, etc.) |

---

## Quick Reference Links

- WPILib Docs: https://docs.wpilib.org/en/stable/
- WPILib Java API: https://github.wpilib.org/allwpilib/docs/release/java/
- PathPlanner Docs: https://pathplanner.dev/home.html
- Phoenix 6 Docs: https://v6.docs.ctr-electronics.com/en/stable/
- REVLib Docs: https://docs.revrobotics.com/brushless/revlib/
- AdvantageKit: https://github.com/Mechanical-Advantage/AdvantageKit
- Chief Delphi (community forum): https://www.chiefdelphi.com
- The Blue Alliance: https://www.thebluealliance.com
- FRC GitHub releases list: https://github.com/flamingchickens1540/frc-software-releases
