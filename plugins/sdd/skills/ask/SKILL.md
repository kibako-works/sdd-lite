---
name: ask
description: Entry point for lightweight SDD (the sdd plugin's skills, design docs, and ADRs). Call it as "/sdd:ask <what you want to do>", or with no arguments, and it tells you which sdd skill and steps to use next, based on the current state and the size of the change. Use it when asked how to proceed with lightweight SDD - where to start, what to do next, or which skill to use.
argument-hint: [what you want to do (omit to get the next step from the current state)]
disable-model-invocation: false
allowed-tools: Read(/${CLAUDE_SKILL_DIR}/*)
metadata:
  kit: sdd
  reviewed: 2026-11-06
  retire-when: Delete when a Claude Code built-in feature guides users to, or routes them among, the skills in a set, or when all other sdd skills have been removed
---
Target: $ARGUMENTS

This skill only gives guidance. It doesn't run skills or write files. Base the guidance only on the criteria in the guide. For anything not in the guide (including requests unrelated to how to proceed with lightweight SDD), say it is outside the scope of sdd and stop. Don't guess and recommend other tools or skills.

1. Read the guide at `${CLAUDE_SKILL_DIR}/guide.md`.
2. Collect the state needed for the table in section 6 of the guide. Don't read file contents; get only presence and counts, in as few calls as possible.
   - The design doc directory and the ADR directory are the paths on the "Design docs" and "ADRs" lines of the project's CLAUDE.md (already in context; read AGENTS.md only if there is no CLAUDE.md), or lines with the same role in any language; default docs/design/ and docs/adr/.
   - `ls -d CLAUDE.md <design doc directory> <ADR directory>`
   - Approved design docs: `grep -l '^- Status: Approved' <design doc directory>/*.md`. For each file found, count the unchecked tasks with `grep -cF -- '- [ ]' <file>`.
   - Under git: `git rev-parse --is-inside-work-tree`. If not, don't use the git commands below.
   - Uncommitted changes: `git status --porcelain`
   - Commits not on the default branch: find the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD` (if that fails, whichever of `main` or `master` exists), and count with `git rev-list --count <default branch>..HEAD`. If you are on the default branch, count the commits not yet pushed upstream with `git rev-list --count @{u}..HEAD`.
   - If you can't decide from these, ask instead of guessing.
3. Use section 6 of the guide (the table and "Use the request text") to decide where the user is and the next step.
4. If you asked a question, decide again from step 3 with the answer. Once decided, give guidance in this form and stop.
   - Where the user is, and why you decided so
   - The command to type next, with an example argument where it takes one (not for `/sdd:ship`, whose argument overrides the category). If only a human can start it, say so, and show the command and the argument in separate code blocks (type the command, then paste the argument)
   - What to do before it (for example, enter Plan Mode)
   - An overview of what follows
