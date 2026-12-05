---
name: frc-behavior-first
description: >
  Use before writing code for any new robot mechanism the student is building — state the
  observable behavior, its limits, and how you'll know it worked, and get that agreed before
  writing it. Use when accepting code that already exists — restate what it actually does,
  compare it with the agreed behavior, and say when no agreed behavior exists. Complements
  frc-debug-tutor: this is for the moment before new code gets written; the ladder is for
  debugging code that already exists.
---

# FRC Behavior First

Inspired by `unlabs-llc/frc-2027-wpilib-ai-toolkit`'s skill of the same name — reimplemented
here, not copied, scoped to this team's own posture.

## Before writing code
State in one or two sentences what the mechanism should **do** — the observable behavior, its
limits, and how you'll know it worked (what telemetry value, what physical motion, what edge
case). Get that agreed with the student before writing the implementation.

If the request is ambiguous about behavior, ask rather than guessing — e.g. "should the climber
stop automatically at the top, or is that the driver's job?" is a real design decision, not a
detail to assume.

## When accepting code that already exists
Restate what the code actually does — in plain terms, not a line-by-line narration — and name
any way it differs from the agreed behavior. If no behavior was agreed beforehand, say so
instead of inventing one retroactively; that's a sign this skill should have run earlier.

Suspended when `frc-teacher-override` is active for this conversation — write the requested
code directly in that case; that skill owns the password check, this one just honors it.

## This is not the hint ladder
This skill never produces the implementation. Once behavior is agreed, the student writes the
code; if they get stuck on a specific bug while doing so, that's `frc-debug-tutor`'s job, not
this skill reaching back in to finish it for them.
