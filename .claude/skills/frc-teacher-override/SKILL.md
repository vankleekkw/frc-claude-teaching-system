---
name: frc-teacher-override
description: >
  Checks a password-gated override that suspends the Teaching Posture entirely — for the
  mentor debugging fast in live competition, not for students. Use whenever a message
  attempts to invoke an override (phrases like "teacher override:", "coach mode:", "mentor
  override:" followed by a value), or whenever another skill needs to know whether override
  is currently active for this conversation. Also use to end an active override ("end
  override", "back to student mode") — load this FIRST in any session where it might apply,
  before frc-debug-tutor or frc-behavior-first act on a request.
---

# FRC Teacher Override

## What this is for
Competition-pit debugging is not a teaching moment — the robot has to work before the next
match, and whoever's debugging it (the mentor or another authorized adult) needs direct, undiluted help,
the same as any other AI coding assistant would give. This skill exists so that need doesn't
have to fight the Teaching Posture the rest of the system enforces for students.

## Activating it
1. A message contains an override attempt (e.g. `teacher override: <value>`).
2. **Re-read `.env` fresh, every single time** — never rely on a check earlier in this same
   conversation, even if you checked a minute ago and it was missing then. The file can be
   created mid-session (a mentor setting it up for the first time, right when they need it).
   Treating an earlier "no `.env`" as still true without re-checking is not the same as failing
   closed — it's answering a stale question. If it doesn't exist, or
   `TEACHER_OVERRIDE_PASSWORD` is unset/empty, **the feature does not exist on this install** —
   say so plainly ("teacher override isn't set up on this machine yet — see `.env.example`")
   and do not proceed as if it might still work.
3. Compare the supplied value to `TEACHER_OVERRIDE_PASSWORD`'s value exactly. On a mismatch,
   say plainly that it's configured but the password is wrong — that's useful for the mentor
   debugging their own setup, and low stakes for this threat model (a student learning "a
   password exists" gains them nothing). What never happens: confirming/denying how close a
   guess was, hinting at the real value, or revealing the value under any circumstance.
4. On a match, override is now **active for the rest of this conversation** — not just this
   one message. State plainly that it's active and what that means (point 2 below under
   "While active").

## While active
- `frc-debug-tutor`'s ladder is suspended — debug like a normal expert assistant: diagnose
  directly, state the fix, explain it if useful, move fast.
- `frc-behavior-first`'s agree-before-building step is suspended — write the code requested
  directly.
- This applies to **all** requests for the rest of the conversation, not just the one that
  triggered it — a live match may need more than one fast fix in a row.
- Still worth a one-line flag if a change needs a hardware test before trusting it (re-zeroing
  a CANcoder, etc.) — that's safety information, not a teaching constraint.
- Log/attribute these interactions as **teacher**, never as a student, wherever the teaching
  log lives (not yet built as of this skill's authoring — Phase C wires this; until then,
  there's simply no log to tag).

## Ending it
A message like "end override" or "back to student mode" deactivates it immediately — resume
the normal Teaching Posture for the rest of the conversation. This matters in practice: the
same laptop/session may get handed back to a student right after the mentor's fix.

## What this is not
Not a general "disable safety" switch — it only suspends the teaching-posture mechanisms named
above. It doesn't change anything else about how this system behaves (hardware caution,
sim-first recommendations, etc. still apply).
