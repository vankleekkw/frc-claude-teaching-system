# FRC Claude Teaching System — Project CLAUDE.md

This is a generic FRC (FIRST Robotics Competition) programming teaching system for Claude
Code — a skill suite built to help a team's robot code **teach students**, not just produce
code for them. It's adapted from a working FRC team's private instance, with every
team-identifying detail stripped out and replaced with placeholders your team fills in.

## What's actually real here

- **Teaching Posture (the core rule).** Explaining concepts, showing illustrative snippets, and
  reading/comparing reference code (top-team repos, WPILib docs) are all fine. What's not fine:
  producing the fix, the write-up, or the finished code for the *student's own current* bug or
  mechanism. See `frc-orchestrator`'s Universal Rule 0 for the precise version. This is a
  pedagogical choice this system makes — it is not something FIRST's rules require, and
  FIRST's Judge Manual permits AI-assisted code with attribution.
- **The hint ladder.** `frc-debug-tutor` guides a student through their own bug with four
  escalating levels (vague nudge → specific line → bug class → the student articulates the
  fix) — it never delivers the fix itself.
- **Behavior-first.** `frc-behavior-first` gets a mechanism's observable behavior agreed
  *before* code gets written, and restates what existing code actually does (vs. what was
  agreed) when accepting it.
- **Teacher override.** `frc-teacher-override` is a password-gated switch (see `.env.example`)
  that suspends the Teaching Posture entirely for a mentor debugging live at competition — not
  for students. Fails closed if unconfigured.
- **The teaching log.** Real programming questions get logged to `data/teaching-log.md` (who
  asked, what topic, one-line summary — never the full answer) so a mentor can see engagement
  and recurring topics across a season. `frc-teacher-summary` is the mentor-only digest of it.
- **Dual-platform support.** `frc-java-core` covers WPILib 2026 (RoboRIO, command-based,
  Phoenix 6/REV); `frc-java-core/references/wpilib-2027-systemcore.md` covers what's actually
  confirmed about the 2027 SystemCore transition vs. what's still alpha-volatile — it's
  explicit about which facts are safe to state and which need a live check.
- **Robot-health check.** `frc-robot-health` is a read-only skill that clones your actual robot
  repo to a temp dir, produces a plain-language status summary and changelog, and runs a
  structural (not semantic) config-conflict check — duplicate CAN IDs, unresolved TODOs on
  constants, duplicate default-command assignments. It never writes back to the robot repo.

## Setup — do this before using the system for real

1. **Create your team-context skill.** Copy `.claude/skills/frc-team-context.template.md`'s
   structure into `.claude/skills/frc-team-context/SKILL.md` and fill in every placeholder:
   team identity, hardware (gear ratios, sensor placement, known bug history), codebase
   conventions, constraints, and an active-issues log. Every other skill in this suite points
   to "your own team-context skill" for anything hardware/instance-specific — nothing works
   well until this one is filled in.

2. **Wire up robot-health (optional but recommended).** Copy
   `.claude/skills/frc-robot-health/connection.md.template` to
   `.claude/skills/frc-robot-health/connection.md` and fill in your actual robot repo's URL,
   project root, source root, and constants file path.

3. **Set up teacher override (optional).** Copy `.env.example` to `.env` and set your own
   `TEACHER_OVERRIDE_PASSWORD`. `.env` is gitignored — never commit it. Leave it unset if you
   don't want this feature; it fails closed, not open.

4. **Wire the SessionStart hook.** `.claude/hooks/session-init.sh` reminds Claude to ask who's
   working before answering the first real question (needed for the teaching log to attribute
   correctly). Point your own `.claude/settings.json`'s `SessionStart` hook at it — see
   `session-init.sh`'s header comment for the expected invocation shape.

5. **Route everything through the orchestrator.** `frc-orchestrator` is the entry point — it
   reads a question and loads the right skill combination. It's generic routing logic; once
   step 1 is done, it'll pull in your team-context skill automatically wherever a question
   needs your team's actual hardware.

6. **Keep your own instance private.** Once you fill in steps 1-2, `data/teaching-log.md` and
   anything `frc-robot-health` generates will contain your team's real students and real robot
   details. This repo is a generic *template* — fork or clone it into your own **private** repo
   for actual use, the same way this template itself was split out of a private instance. Don't
   push your filled-in version back to a public fork.

## What's intentionally NOT here

No real team's identity, hardware specs, GitHub org, mentor name, or history ship with this
repo. Every place another skill needs that kind of detail, it points at the team-context
skill you create in step 1 above — that's the one file every adopting team is expected to
write for themselves, not something this repo can ship generically.
