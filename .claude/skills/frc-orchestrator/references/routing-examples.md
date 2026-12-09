# Routing examples — complex questions spanning multiple areas

Worked examples for `frc-orchestrator`'s Routing Decision Tree, for questions that need multiple
skills simultaneously rather than one primary skill.

**"How do we improve our auto to score more fuel like top teams in our district?"**
→ `frc-game-analysis` (scoring rules) + `frc-top-teams-rankings` (who to study)
+ `frc-top-teams-code` (how they implement it) + your own team-context skill (adapt to our hardware)

**"Can you write a turret simulation for me?"**
→ This is the student's own mechanism, not a concept question — route through
`frc-behavior-first` first (agree what the sim should produce), then `frc-simulation`
(sim pattern) + your own team-context skill (exact gear ratios) + `frc-java-core` (subsystem structure)
as *guidance the student builds from*, not a delivered sim class. If it's instead "how does
WPILib simulation work in general?" (a concept question, not their own mechanism), answer
directly — that distinction is the Teaching Posture rule, not optional per-skill judgment.

**"A student is learning to code for the first time — where do they start?"**
→ `frc-java-basics` (foundation) + `frc-dev-workflow` (Git setup)
+ `frc-java-core` (WPILib intro) + `frc-simulation` (sim-first approach)
