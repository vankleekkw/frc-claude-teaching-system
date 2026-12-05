---
name: frc-teacher-summary
description: >
  Reads data/teaching-log.md and produces a digest for the mentor — who's asking what, which
  topics recur, who hasn't engaged recently. Use when the mentor asks for a
  summary, status check, or "what has everyone been working on" over the teaching log. This
  is mentor-only — a student asking for this should get redirected to ask their mentor instead,
  not a readout of other students' logged questions.
---

# FRC Teacher Summary

## Who this is for
Mentor-only. If a student (not a mentor, and not under an active `frc-teacher-override`
session) asks to see the log or a summary of it, decline and say that's something to ask the
mentor for — don't read other students' entries out to a student.

## What to produce
Read `data/teaching-log.md` in full (it's append-only and small enough to read whole — don't
try to be clever about partial reads) and summarize:

1. **By student** — who's asked questions, roughly how many, and what topics (not every
   individual question — group by skill/topic).
2. **Recurring topics** — any topic/skill that keeps coming up across multiple students or
   multiple sessions from the same student. That's the signal worth acting on (a lesson to
   teach the whole team, not just answer one more time).
3. **Who hasn't shown up** — students who haven't logged a question in a while, if there's a
   roster to compare against (there isn't one built into this system yet — if the mentor names
   who should be engaging, compare against that; otherwise just report who HAS appeared).
4. **Teacher-override entries** — report separately, don't mix into student topic counts; they
   represent the mentor's own work, not a student's learning pattern.

Default to the whole log unless asked for a date range ("this week," "since districts," etc.) —
filter on the log's own timestamps, don't guess at a cutoff.

## What NOT to do
Don't editorialize about a student's competence from question volume or topic — a student who
asks a lot of questions is engaging, not behind. Report patterns, not judgments.
