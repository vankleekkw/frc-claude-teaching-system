---
name: frc-robot-health
description: >
  Reads your team's actual robot code (read-only, via connection.md) and produces a
  plain-language status summary, a plain-language changelog entry, and a structural
  configuration-conflict check — written only into this repo's data/robot-health/, never
  back into the robot repo itself. Use when a mentor asks "what's the robot's state,"
  "what changed," or "check for config conflicts." This is generic analysis logic — the only
  team-specific thing is which repo it points at (connection.md).
---

# FRC Robot Health

## The one rule
**Read-only, always.** Clone to a temp directory (`mktemp -d`), read from it, discard it when
done. Never commit anything back to the robot repo, never open a PR, never touch its CI. All
output goes into `data/robot-health/` in *this* repo, which is gitignored — it never reaches a
public mirror of this teaching system either.

## Setup
1. Read `connection.md` for the repo URL, project root, and constants file path.
2. `git clone --depth 1 <repo-url> "$(mktemp -d)"` — shallow is enough, this only needs current
   state plus recent history for the changelog, not full history.
3. Do all three jobs below against that clone, then `rm -rf` it.

## Job 1 — plain-language status
Read the subsystem list (the project's own `CLAUDE.md` if it has one, plus the actual
`subsystems/` directory) and summarize in 3-6 sentences what the robot currently does — no Java
terms a non-coding mentor/parent wouldn't know. Write to `data/robot-health/status.md`,
overwriting the previous run (this is current state, not history — same convention as a handoff
doc).

## Job 2 — plain-language changelog entry
Read the last 10-15 commits (`git log --oneline -15`). Translate the technical messages into one
or two plain-language sentences about what changed for the robot's behavior — not a line-by-line
translation of each commit, a synthesis. Real example of what NOT to leave as-is: a commit
message like "seperate launch curves of hubs and pass" means nothing to a non-coder; the
plain-language version is something like "the shooter now aims differently depending on whether
it's scoring in the hub or passing to a teammate." **Append** one dated entry to
`data/robot-health/changelog.md` (this one IS history — don't overwrite previous entries).

## Job 3 — configuration-conflict check (honestly scoped)
This catches **mechanical, structural** issues — not every possible bug, and not tuning quality.
Say plainly in the output which of these three it actually checked, don't imply broader coverage:

1. **Duplicate CAN IDs/ports.** Extract every constant matching a CAN-ID-like pattern (names
   containing `CanID`, `CANID`, or similar; integer values) from the constants file(s) in
   `connection.md`. Group by value. Any value used by more than one differently-named constant is
   a real wiring conflict — report it plainly (which two constants, what value).
2. **Unresolved TODO/FIXME markers in constants.** Any `// TODO` or `// FIXME` comment attached to
   a constant declaration (not general code TODOs elsewhere — just the ones on configuration
   values, which are the ones a conflict can hide behind). Report file, line, and the constant
   name.
3. **Duplicate default-command assignments.** WPILib only allows one default command per
   subsystem — a second `setDefaultCommand(...)` call for the same subsystem anywhere in the
   codebase is a real, mechanically detectable conflict (the second one silently wins or errors,
   depending on WPILib version). Grep for `setDefaultCommand` calls and report any subsystem that
   appears more than once.

**What this does NOT check, say so explicitly in the output:** PID/tuning value quality,
command-scheduling conflicts beyond default-command duplication, anything requiring semantic
understanding of what a value *should* be. Those need a human (mentor or experienced student)
reading the code, not a pattern match.

Write results to `data/robot-health/conflict-report.md`, overwriting the previous run.

## Verification note for whoever builds/changes this skill
**Standing principle, not a one-time check:** if your own team's actual `Constants.java` already
has a known, unresolved/unconfirmed config value — a `// TODO: confirm CAN ID` on a constant, two
differently-named constants that turn out to share the same CAN ID, whatever the real example
happens to be in your codebase right now — that's your standing smoke test for this skill. After
any change to Jobs 1-3 above, re-run the skill against your own repo and confirm it still flags
that real, known case. If it doesn't, the check is broken, not just imprecise — fix it before
trusting any other output from this skill. Don't invent a synthetic test case for this; use
whatever genuinely unresolved config issue your own team's code currently has, since that's the
thing this skill exists to catch.
