---
name: frc-java-basics
description: >
  Java fundamentals for FRC students — explains core Java concepts in the context of
  robot programming. Use this skill when a student is confused about Java syntax or
  concepts, asks why code works a certain way, doesn't understand an error message,
  is new to programming, or needs a concept explained before they can implement a
  feature. Triggers for: "what does this mean", "I don't understand this error",
  "what is a class", "what is extends", "what is a lambda", "what does this syntax do",
  "how do I read a stack trace", "what is an interface", "why does this not compile",
  or any request that reveals a foundational Java knowledge gap. Always explain concepts
  in robot-relevant terms — use subsystems, motors, and sensors as examples, not
  abstract textbook examples.
---

# Java Fundamentals for FRC Students

## Philosophy

Every concept here is explained using robot code as the example.
Abstract textbook examples are confusing — "a Car class with a drive() method"
means nothing to a student debugging a turret. We use motors, subsystems, and
commands because that's the world these students actually work in.

---

## 1. Classes and Objects

A **class** is a blueprint. An **object** is a thing built from that blueprint.

```java
// TalonFX is a class (blueprint for a motor controller)
// m_turretMotor is an object (one actual motor controller)
TalonFX m_turretMotor = new TalonFX(5);  // CAN ID 5
TalonFX m_driveMotorFL = new TalonFX(1); // different object, same blueprint
```

Your subsystem files ARE classes. `TurretSubsystem.java` defines the turret class.
When the robot starts, WPILib creates one object from that class.

```java
// In RobotContainer.java:
public class RobotContainer {
    // Creating objects from class blueprints:
    private final TurretSubsystem m_turret = new TurretSubsystem();
    private final DriveSubsystem m_drive = new DriveSubsystem();
}
```

---

## 2. `extends` — Inheritance

`extends` means "my class is a specialized version of that class."

```java
public class TurretSubsystem extends SubsystemBase {
    // TurretSubsystem IS a SubsystemBase, plus turret-specific stuff
}
```

`SubsystemBase` (from WPILib) already knows how to register with the command scheduler,
run `periodic()`, and handle disable. By extending it, your turret gets all of that
for free — you just add the turret-specific parts.

**Why this matters:** You never call `TurretSubsystem.periodic()` yourself — 
WPILib calls it because `SubsystemBase` knows how to schedule it.

---

## 3. `@Override` — Replacing a Parent Method

When you write `periodic()` in your subsystem, you're replacing the empty version
that `SubsystemBase` provides. `@Override` tells Java (and you) that this is intentional.

```java
@Override
public void periodic() {
    // This runs every 20ms — WPILib calls it automatically
    SmartDashboard.putNumber("Turret Degrees", getTurretDegrees());
}
```

If you forget `@Override` and misspell the method name (like `Periodic()` with a capital P),
Java won't error — it'll just create a new method that nobody calls. `@Override` catches that.

---

## 4. Interfaces — A Contract, Not a Blueprint

An **interface** defines *what* a class must do, but not *how*.
WPILib uses interfaces extensively.

```java
// Sendable is a WPILib interface — any class implementing it
// promises to have a initSendable() method:
public class TurretSubsystem extends SubsystemBase implements Sendable {
    @Override
    public void initSendable(SendableBuilder builder) {
        builder.addDoubleProperty("Degrees", this::getTurretDegrees, null);
    }
}
```

**Common FRC interfaces you'll see:**
- `Sendable` — can be sent to dashboard
- `Command` — has `initialize()`, `execute()`, `isFinished()`, `end()`
- `Supplier<T>` — a thing that provides a value (used heavily in triggers)

---

## 5. Lambdas and Suppliers — The Key to WPILib Triggers

This is the #1 confusing Java concept for FRC students. Lambdas are small,
throwaway functions written inline.

```java
// Old way (anonymous class — verbose):
new Trigger(new BooleanSupplier() {
    @Override
    public boolean getAsBoolean() {
        return m_turret.isAtTarget();
    }
});

// Lambda way (same thing, much shorter):
new Trigger(() -> m_turret.isAtTarget());

// Even shorter using method reference:
new Trigger(m_turret::isAtTarget);
```

**Reading a lambda:** `() -> something` means "a function that takes no arguments
and returns `something`."

**Common WPILib lambda patterns:**
```java
// Joystick trigger — run command when button pressed:
m_controller.a().onTrue(new TurretAimCommand(m_turret));

// Supplier for drive — passes joystick value lazily:
new DefaultDriveCommand(m_drive,
    () -> -m_controller.getLeftY(),   // forward/back
    () -> -m_controller.getLeftX()    // strafe
);

// Trigger from sensor:
new Trigger(() -> m_turret.getTurretDegrees() > 85.0)
    .onTrue(new InstantCommand(() -> System.out.println("Near limit!")));
```

**Why `() ->`?** The scheduler needs to check the condition every loop cycle.
If you passed the value directly (`m_turret.isAtTarget()`) it would only check once
at startup. The lambda lets the scheduler call it whenever it wants.

---

## 6. `this` — The Current Object

`this` means "me — the current instance of this class."

```java
public class TurretSubsystem extends SubsystemBase {
    public TurretSubsystem() {
        // Register this subsystem with the scheduler:
        // "this" = the TurretSubsystem object being created
        setDefaultCommand(new TurretIdleCommand(this));
    }
}
```

`this::getTurretDegrees` (method reference) means "call `getTurretDegrees()` on this object."

---

## 7. `final` — Things That Don't Change

`final` means the variable can only be assigned once. Use it for hardware objects
that are created once and never replaced.

```java
// Good — motor is final, created once, never reassigned:
private final TalonFX m_turretMotor = new TalonFX(5);

// Bad — motor could accidentally be reassigned later:
private TalonFX m_turretMotor = new TalonFX(5);
```

`private final` on subsystem fields is a best practice — it prevents bugs where
something accidentally overwrites your motor controller reference.

---

## 8. Reading Stack Traces

A stack trace is Java telling you exactly where code crashed and how it got there.
Read it **bottom to top** — the bottom is where your code started, the top is where it died.

```
Exception in thread "main" java.lang.NullPointerException
    at frc.robot.subsystems.TurretSubsystem.periodic(TurretSubsystem.java:47)  ← your code, line 47
    at edu.wpi.first.wpilibj2.command.CommandScheduler.run(CommandScheduler.java:237)
    at frc.robot.Robot.robotPeriodic(Robot.java:55)
```

**Reading this:**
- `NullPointerException` — you called a method on something that is `null` (not initialized)
- `TurretSubsystem.java:47` → go to line 47 of your turret file — that's where the crash is
- Lines below yours are WPILib internals — usually not your problem

**Most common FRC crashes:**
| Error | Meaning | Fix |
|---|---|---|
| `NullPointerException` | Used a variable before initializing it | Check constructor — did you forget `new`? |
| `IllegalArgumentException` | Passed an invalid value (negative PID gain, etc.) | Check what value you're passing |
| `CAN device not found` | Motor/sensor with wrong CAN ID | Check Phoenix Tuner X for actual IDs |
| `Command already scheduled` | Tried to run a command that's already running | Add `.unless()` check or cancel first |

---

## 9. `Optional` — Handling "Maybe No Value"

WPILib's alliance detection uses `Optional` — it might not know the alliance yet.

```java
// WRONG — will crash if alliance isn't known yet:
DriverStation.Alliance alliance = DriverStation.getAlliance().get();

// RIGHT — check before using:
var alliance = DriverStation.getAlliance();
if (alliance.isPresent()) {
    boolean isRed = alliance.get() == DriverStation.Alliance.Red;
    // use isRed...
}

// Lambda version (for PathPlanner flip lambda):
() -> {
    var alliance = DriverStation.getAlliance();
    return alliance.isPresent() && alliance.get() == DriverStation.Alliance.Red;
}
```

---

## 10. Common WPILib Patterns Explained

### `InstantCommand` — a one-shot command
```java
// Run one thing immediately, then done:
m_controller.b().onTrue(new InstantCommand(() -> m_turret.zeroEncoder()));
```

### `RunCommand` — runs continuously while held
```java
// Run continuously while button held:
m_controller.x().whileTrue(new RunCommand(() -> m_turret.aimAtTarget(), m_turret));
// The second argument (m_turret) declares this command "requires" the turret subsystem
```

### `SequentialCommandGroup` — one after another
```java
new SequentialCommandGroup(
    new TurretAimCommand(m_turret),     // runs first, until done
    new ShootCommand(m_shooter),         // then this
    new TurretRetractCommand(m_turret)  // then this
);
```

### `ParallelCommandGroup` — at the same time
```java
new ParallelCommandGroup(
    new DriveToPositionCommand(m_drive), // these two run
    new TurretAimCommand(m_turret)       // simultaneously
);
```

---

## 11. Generics — The `<T>` You See Everywhere

Generics let WPILib write code that works with any type.

```java
// SendableChooser<Command> means "a chooser that holds Commands"
SendableChooser<Command> m_autoChooser = new SendableChooser<>();
m_autoChooser.addOption("Score 3", new ThreePieceAuto(m_drive, m_turret));

// Supplier<Double> means "something that provides a Double"
Supplier<Double> turretAngleSupplier = () -> m_turret.getTurretDegrees();
```

You don't need to write generics yourself often — mostly you just need to read them
correctly when they appear in WPILib method signatures.

---

## 12. Debugging with Telemetry (not print statements)

`System.out.println()` is unreliable on the robot (logs get buried). Use SmartDashboard
or your subsystem's `periodic()` to publish values to the dashboard instead.

```java
@Override
public void periodic() {
    // These appear live in Elastic/AdvantageScope during sim AND on real robot:
    SmartDashboard.putNumber("Turret/Position (rot)", m_motor.getPosition().getValue());
    SmartDashboard.putNumber("Turret/Target (rot)", m_targetPosition);
    SmartDashboard.putNumber("Turret/Degrees", getTurretDegrees());
    SmartDashboard.putBoolean("Turret/AtTarget", isAtTarget());
    SmartDashboard.putString("Turret/State", m_currentState.toString());
}
```

**Rule of thumb:** If you're about to `System.out.println()` a value to debug,
put it on SmartDashboard instead — then it's visible in both sim and on the field.

---

## Related Skills
- `frc-java-core` — WPILib-specific APIs, commands, subsystems, PathPlanner
- `frc-simulation` — running code without hardware to test it
- `frc-dev-workflow` — Git, build system, debugging tools
