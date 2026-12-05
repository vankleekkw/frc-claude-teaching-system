# Side-by-side: how much do you trust a vision pose estimate?

**Topic:** every swerve robot with AprilTag vision faces the same problem — a camera-estimated
pose is sometimes wrong (bad tag angle, motion blur, multi-tag ambiguity), so you can't just feed
every vision measurement straight into odometry. Two real, verified, architecturally different
answers, both pulled from the teams' actual current public repos (fetched and read directly, not
assumed from the discovery notes in `known-repos.md`):

## Team 6328 — continuous trust, weighted by confidence
`Mechanical-Advantage/RobotCode2025Public`, `subsystems/vision/Vision.java` (~line 220):

```java
double xyStdDev = xyStdDevCoefficient
    * Math.pow(avgDistance, 1.2)
    / Math.pow(tagPoses.size(), 2.0)
    * cameras[instanceIndex].stdDevFactor();
```

Every vision measurement gets **used**, but weighted by a standard-deviation estimate that grows
with distance to the tag and shrinks with more tags in view. That stddev is handed to WPILib's
`SwerveDrivePoseEstimator`, which is a Kalman-filter-style estimator — it blends vision and wheel
odometry proportionally to how much each one is trusted *right now*, continuously. A far-away,
single-tag read still contributes, just barely; a close multi-tag read dominates.

## Team 1678 — discrete gate, binary accept/reject
`frc1678/C2024-Public`, `subsystems/vision/VisionPoseAcceptor.java` (full file, ~50 lines):

```java
if (robotVelocity.norm() > 4.0) {
    SmartDashboard.putString("Vision validation", "Max velocity");
    return false;
}
if (isInAuto) {
    if (visionFieldToVehicle.distance(lastFieldToVehicle) > kMaxVisionCorrection) {
        return false;
    }
}
```

Every vision measurement is checked against explicit rules — out-of-field bounds, robot moving
too fast, too big a jump from the last fused pose during auto — and either **fully accepted or
fully thrown away**. No partial trust; a borderline-good reading either gets the exact same
weight as a great one, or zero weight.

## Why this is the real comparison to show a student
Neither is "more correct" — they're different engineering tradeoffs:
- **6328's approach** needs no hand-tuned thresholds (no "what counts as too fast"), but requires
  understanding and tuning a Kalman filter correctly — get the stddev formula wrong and you can
  silently over- or under-trust vision with no obvious symptom.
- **1678's approach** is easy to reason about and debug (the `SmartDashboard` string literally
  says why a frame was rejected), but every threshold (`4.0` m/s, `2.0` m) is a hand-picked number
  that needs retuning per robot/game, and a reading just inside the threshold vs. just outside
  gets wildly different treatment for almost no real difference in quality.

Worth asking a student: does your own team's vision-gating code lean more toward 6328's
continuous weighting, or 1678's discrete gate? If it's closer to a discrete gate, what's one
thing from 6328's approach that could improve it without a full rewrite?

## Adding more comparisons
This is the first entry in `references/comparisons/` — the mechanism `frc-top-teams-code` and
`frc-orchestrator` route to when a side-by-side is useful. Each new comparison file should follow
this shape: real code fetched and read (not paraphrased from `known-repos.md`'s notes), at least
two teams with a genuinely different approach to the same concrete problem, and a "why this is
the real comparison" section that states the actual tradeoff, not just "team A does X, team B
does Y." Natural next topics given what's already curated: swerve odometry correction, auto
path-following (PathPlanner vs. custom), superstructure/state-machine coordination.
