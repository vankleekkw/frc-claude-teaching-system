---
name: frc-simulation
description: >
  FRC robot simulation skill — how to set up, run, and use WPILib desktop simulation
  with CTRE Phoenix 6 motors for your team's Java codebase. Use this skill whenever a
  student or mentor asks about running robot code without the physical robot, testing
  autonomous paths on a computer, debugging subsystems without enabling hardware,
  simulating motor behavior, visualizing robot pose, or using AdvantageScope or Glass
  with simulated data. Triggers for: "how do I simulate", "test without the robot",
  "simulate our turret", "run auto in sim", "sim GUI", "Field2d", "Mechanism2d",
  "DCMotorSim", "TalonFXSimState", or any mention of simulation or testing offline.
  This is one of the highest-value debugging tools for late-night sessions — push
  students to use sim before enabling physical hardware.
---

# FRC Robot Simulation — WPILib + CTRE Phoenix 6

## Why Simulation Matters for Your Team

Simulation lets you:
- **Test autonomous paths** without field space or a charged robot
- **Verify PID tuning** and see if mechanisms reach setpoints before enabling hardware
- **Debug logic bugs** — a bug class that's bitten real teams: alliance-color-dependent
  turret/heading direction errors (flip lambda or gyro offset not actually applied for Red) are
  easy to miss on the bench and obvious the moment you flip alliance color in sim — entirely in
  software, before it costs you a match
- **Develop code** when the robot is being assembled or repaired
- **Practice late-night debugging** safely — no risk of a runaway mechanism at 11pm

> "Sim first, hardware second" — if it works in sim, you have one less variable when
> something goes wrong on the real robot.

---

## Step 1 — Enable Desktop Simulation Support

Desktop support must be enabled in the project before simulation works.

**Option A — VS Code Command Palette:**
1. `Ctrl+Shift+P` → type `WPILib: Change Desktop Support Enabled Setting`
2. Select `Enable`

**Option B — Edit `build.gradle` manually:**
```groovy
// In build.gradle, find this line and change false → true:
includeDesktopSupport = true
```

> ⚠️ Desktop support adds native desktop libraries to the build. This is required
> for `./gradlew simulateJava` to work. It's safe to leave enabled permanently.

---

## Step 2 — Run the Simulation

**From VS Code:**
1. `Ctrl+Shift+P` → `WPILib: Simulate Robot Code`
2. A dialog appears — check **Sim GUI** (always) and optionally **Use Real DriverStation**
3. Click OK — the simulation GUI opens automatically

**From terminal:**
```bash
./gradlew simulateJava
```

**What launches:**
- **Sim GUI (Glass)** — the robot's control panel: enable/disable, set alliance, inject joystick input
- Your robot code runs on your computer exactly as it would on the roboRIO
- NetworkTables is served to `localhost` — connect Elastic or AdvantageScope to it

---

## Step 3 — The Simulation GUI (Glass)

The Sim GUI is your virtual Driver Station + hardware panel.

| Panel | What it does |
|---|---|
| **Robot State** | Click Autonomous / Teleop / Test to change mode. Click Enable/Disable. |
| **Timing** | Shows elapsed time. Can pause/step through time for debugging. |
| **Joysticks** | Map keyboard keys or a real gamepad to virtual joystick axes/buttons |
| **NetworkTables** | Browse all NT keys — see what your subsystems are publishing |
| **FMS** | Set alliance color (Red/Blue) — critical for testing alliance flip logic |

**Setting alliance color in sim (critical for any alliance-aware mechanism):**
In the Sim GUI → FMS panel → set Alliance to Red → verify turret aims correctly.
This is exactly how to catch an alliance-flip-direction bug before it ever reaches hardware.

---

## Step 4 — Connecting AdvantageScope and Elastic

Both tools connect to `localhost` when simulation is running.

**AdvantageScope:**
1. Open AdvantageScope (in WPILib 2026 Tools folder, or download from Team 6328)
2. File → Connect to Robot → enter `localhost`
3. Now you can see all logged signals, Field2d poses, and Mechanism2d widgets live

**Elastic:**
1. Open Elastic
2. Settings → change server address to `localhost`
3. All NetworkTables widgets (subsystem states, PID setpoints, sensor values) appear live

---

## Step 5 — Field2d: Visualize Robot Pose

Add a `Field2d` to your drive subsystem to see the robot's position on the field during sim.

```java
// In your DriveSubsystem:
private final Field2d m_field = new Field2d();

public DriveSubsystem() {
    // ...existing init code...
    SmartDashboard.putData("Field", m_field);
}

@Override
public void periodic() {
    // Update pose from odometry every loop:
    m_field.setRobotPose(getPose());
    
    // Optional: show the current PathPlanner path being followed:
    // m_field.getObject("path").setPoses(currentTrajectoryPoses);
}
```

**In AdvantageScope:** Open the 2D Field tab → select `SmartDashboard/Field` as the source.
**In Glass:** NetworkTables → SmartDashboard → Field → click "Field" button.

You'll see your robot move on a field image as auto paths execute. This is how you
catch path mirroring bugs, starting position errors, and waypoint issues without
ever touching the robot.

---

## Step 6 — Mechanism2d: Visualize Subsystem State

For mechanisms like the turret, `Mechanism2d` shows a stick-figure drawing of
your mechanism's current angle/position in real time.

```java
// In TurretSubsystem (example for a turret mechanism — substitute your own):
private final Mechanism2d m_mech = new Mechanism2d(3, 3); // 3x3 canvas
private final MechanismRoot2d m_root = m_mech.getRoot("Turret", 1.5, 1.5);
private final MechanismLigament2d m_turretArm = m_root.append(
    new MechanismLigament2d("arm", 1, 0, 6, new Color8Bit(Color.kYellow))
);

public TurretSubsystem() {
    SmartDashboard.putData("Turret Mechanism", m_mech);
}

@Override
public void periodic() {
    // Update arm angle from current motor position:
    // 10.0 is an illustrative placeholder ratio — substitute your own mechanism's actual gear ratio
    double turretDegrees = motorEncoder.getPosition().getValue() * (360.0 / 10.0);
    m_turretArm.setAngle(turretDegrees);
}
```

In AdvantageScope or Glass, open the Mechanism2d widget to see the turret arm rotate
as the motor runs. Immediately obvious if the direction or range is wrong.

---

## Step 7 — Physics Simulation for CTRE TalonFX Motors

By default, simulated TalonFX motors have no physics — they just output whatever
voltage you command with no inertia or limits. Adding `DCMotorSim` gives realistic
motor behavior: it responds to voltage, has rotational inertia, and respects limits.

**The CTRE Phoenix 6 simulation pattern (example motors — substitute your own):**

```java
import com.ctre.phoenix6.hardware.TalonFX;
import com.ctre.phoenix6.sim.TalonFXSimState;
import edu.wpi.first.math.system.plant.DCMotor;
import edu.wpi.first.math.system.plant.LinearSystemId;
import edu.wpi.first.wpilibj.simulation.DCMotorSim;
import edu.wpi.first.wpilibj.RobotController;

public class TurretSubsystem extends SubsystemBase {
    private final TalonFX m_motor = new TalonFX(/* CAN ID */);
    
    // Turret gear ratio: 10:1 total — this is an illustrative example ratio, not a specific
    // team's real value. Substitute your own mechanism's actual total gear ratio here.
    private static final double kGearRatio = 10.0;
    // Moment of inertia (kg·m²) — estimate, tune if sim feels wrong
    private static final double kMOI = 0.001;

    // Physics model — simulates how a Kraken X60 drives the turret
    private final DCMotorSim m_motorSim = new DCMotorSim(
        LinearSystemId.createDCMotorSystem(
            DCMotor.getKrakenX60Foc(1),  // or getFalcon500(1) if using Falcon
            kMOI,
            kGearRatio
        ),
        DCMotor.getKrakenX60Foc(1)
    );

    @Override
    public void simulationPeriodic() {
        // Get the sim state object for our motor
        TalonFXSimState simState = m_motor.getSimState();
        
        // Step 1: Feed battery voltage to the sim
        simState.setSupplyVoltage(RobotController.getBatteryVoltage());
        
        // Step 2: Get the voltage the motor controller is commanding
        double motorVoltage = simState.getMotorVoltage();
        
        // Step 3: Update the physics model
        m_motorSim.setInputVoltage(motorVoltage);
        m_motorSim.update(0.020); // 20ms loop time
        
        // Step 4: Feed the physics result back to the TalonFX sim
        // NOTE: DCMotorSim returns mechanism position (after gear ratio)
        // TalonFX expects rotor position (before gear ratio)
        simState.setRawRotorPosition(
            m_motorSim.getAngularPositionRotations() * kGearRatio
        );
        simState.setRotorVelocity(
            m_motorSim.getAngularVelocityRPM() / 60.0 * kGearRatio
        );
    }
}
```

**What this buys you:**
- PID closed-loop control actually works in sim (motor responds to error)
- Software limits trigger correctly at ±2.5 rotations (using this file's illustrative 10:1
  ratio at ±90° — substitute your own mechanism's derived limit)
- Motor reaches setpoints at realistic speed — you can tune kP/kD without hardware

**Motor type reference:**
| Motor | DCMotor factory |
|---|---|
| Kraken X60 (FOC) | `DCMotor.getKrakenX60Foc(1)` |
| Kraken X60 (non-FOC) | `DCMotor.getKrakenX60(1)` |
| Falcon 500 | `DCMotor.getFalcon500(1)` |
| NEO (REV) | `DCMotor.getNEO(1)` |

---

## Step 8 — Testing PathPlanner Autos in Sim

PathPlanner autos work in simulation with zero additional setup — the path files
load from `deploy/pathplanner/paths/` exactly as on hardware.

**Workflow:**
1. Run sim (`simulateJava`)
2. Set alliance in FMS panel (Red or Blue) — this triggers the flip lambda
3. In Sim GUI → Robot State → click **Autonomous** then **Enable**
4. Watch Field2d in AdvantageScope — robot follows the path
5. Verify: does it start in the right place? Does the Red-alliance version mirror correctly?

**Common auto sim bugs to catch:**
- Robot starts at wrong position → check `AutoBuilder.configure()` reset pose call
- Path runs in wrong direction → flip lambda not returning `true` for Red
- Robot spins in circles → heading controller PID needs tuning (kP too high)
- Path never starts → check that `NamedCommands` are registered before `buildAuto()`

---

## CANcoder Simulation (for Turret Zeroing)

If your startup zero-seed reads the CANcoder, simulate the CANcoder too:

```java
import com.ctre.phoenix6.sim.CANcoderSimState;

// In simulationPeriodic(), after updating motor sim:
CANcoderSimState cancoderSim = m_cancoder.getSimState();
// Set CANcoder to match intermediate shaft position (motor ÷ stage1 ratio):
// 40.0/10.0 below is an illustrative stage-1 tooth-count example — substitute your own
// mechanism's actual stage ratio breakdown.
double intermediateShaftRotations = m_motorSim.getAngularPositionRotations()
    * kGearRatio / (40.0 / 10.0); // divide out stage 2 only
cancoderSim.setRawPosition(intermediateShaftRotations);
```

---

## Quick Reference: Simulation Checklist

Before enabling the physical robot after a code change, run through this in sim:

- [ ] `includeDesktopSupport = true` in `build.gradle`
- [ ] `simulationPeriodic()` implemented in subsystems with TalonFX motors
- [ ] Field2d added to drive subsystem and published to SmartDashboard
- [ ] Mechanism2d added for any mechanism with a visual angle/position
- [ ] Auto tested on both Blue and Red alliance in sim
- [ ] Software limits verify correctly (turret stops at ±90°)
- [ ] Joystick mapping confirmed — can drive robot in sim teleop

---

## Reference Links
- WPILib Simulation docs: https://docs.wpilib.org/en/stable/docs/software/wpilib-tools/robot-simulation/index.html
- CTRE Phoenix 6 Simulation: https://v6.docs.ctr-electronics.com/en/latest/docs/api-reference/simulation/simulation-intro.html
- AdvantageScope: https://docs.advantagescope.org
- WPILib physics sim classes: https://docs.wpilib.org/en/stable/docs/software/wpilib-tools/robot-simulation/physics-sim.html

## Related Skills
- your own team-context skill (created from the template) — hardware specs for DCMotorSim parameters
- `frc-java-core` — WPILib subsystem and command patterns
- `frc-dev-workflow` — Git workflow, Elastic dashboard, debugging methodology
