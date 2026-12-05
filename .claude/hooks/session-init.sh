#!/usr/bin/env bash
# SessionStart hook: reminds Claude to ask who's working before answering the
# first real question. Output goes to stdout -> session context, same pattern
# as claude-dev-system's session-init, deliberately much smaller — this repo
# doesn't need handoffs, plan summaries, or feedback counts, just the one ask.
set -uo pipefail

echo "=== SESSION START ==="
echo "Before answering the first real programming question this session, ask who's"
echo "working (first name + last initial is enough — e.g. 'Alex K') so it can be"
echo "logged correctly. Don't ask again later in the same session once you have it."
echo "If this is a mentor rather than a student, that's fine too — just note"
echo "that in the log instead of a student name."
echo "Once they answer, go back and actually answer THEIR original question in that"
echo "same reply, then log it — don't let asking for a name turn into forgetting to"
echo "answer what they actually asked."
