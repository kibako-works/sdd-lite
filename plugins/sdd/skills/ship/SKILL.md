---
name: ship
description: Verify, check ADRs, and create a PR, with steps scaled to the change's category (A / B / C)
argument-hint: [A|B|C to override the category]
disable-model-invocation: false
metadata:
  kit: sdd
  reviewed: 2026-11-25
  retire-when: Delete when a Claude Code built-in feature or bundled skill can verify, check ADRs, commit, and create a PR in one go
---
Override: $ARGUMENTS

Run steps 0 to 5 without stopping, including when you start this skill yourself after finishing a plan's tasks. Before step 6, stop only in the cases listed in the After approval part of the design doc (or in the project's CLAUDE.md for a plan without one), or when a step below says to ask.

0. Decide the category and declare it.
   - The changes to look at: find the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD` (if that fails, whichever of `main` or `master` exists). Look at the commits not on it (`<default branch>...HEAD`; if you are on the default branch, the commits not pushed upstream, `@{u}..HEAD`, or none if there is no upstream), the uncommitted changes (`git diff HEAD`), and the untracked files (`git status --porcelain`, lines starting with `??`).
   - The design doc directory and the ADR directory are the paths on the "Design docs" and "ADRs" lines of the project's CLAUDE.md (already in context; read AGENTS.md only if there is no CLAUDE.md), or lines with the same role in any language; default docs/design/ and docs/adr/. A directory is outside the repository if its absolute path is not under `git rev-parse --show-toplevel`, or if `git check-ignore -q <directory>` (one directory per call) exits 0. If a directory doesn't exist, say so instead of deciding.
   - Base category, from what was made while planning: A if a design doc in the design doc directory has `- Status: Approved` (if there are several, ask which one is the target); otherwise B if those changes add an ADR in the ADR directory (including an untracked one), or, if the ADR directory is outside the repository, if an ADR in it was modified after the base commit's time (the merge base with the default branch; on the default branch, the upstream, or HEAD if there is no upstream), found by getting the base time with `git log -1 --date=format-local:'%Y-%m-%d %H:%M:%S' --format=%cd <base>` and then running `find <ADR directory> -name '*.md' -newermt '<that time>'`; otherwise C.
   - Then read the content of those changes, ignoring whitespace (`git diff -w <range>` for each commit range above, and `git diff -w HEAD`), and read untracked files and the ADRs found outside the repository in full. Raise at most one step. If the base category is C, raise it to B if they touch configuration that changes runtime behavior, shared constants, a public API, a schema or migration, dependencies, or security (authentication, permissions, secrets, input validation), or a place listed in the "Places needing care" section of the project's CLAUDE.md (or the section with the same role). If the base category is B, raise it to A only if they touch such a place beyond what the added ADR covers. Never lower the category. Don't use the amount of change (line or file counts, `git diff --stat`) to decide.
   - In a directory not under git, there is no diff: use A if there is an Approved design doc, otherwise ask the user for the category.
   - If the Override above is A, B, or C, or the user names a category, use it instead. The user's choice takes precedence over raising and over "never lower".
   - Before the next step, state the category and the reason in one line (for example, "Category B: ADR 0012 was added; the diff doesn't touch anything that raises it."). Don't wait for approval; continue.
1. Match against requirements with the sdd:verifier subagent.
   - A: match the requirements in the design doc against the implementation and tests. If there is no design doc (raised to A), pass the Plan Mode plan file (by default in `~/.claude/plans/`, or in the `plansDirectory` setting) and the related ADRs as the requirements. Tell it the ADR directory. If you can't tell which plan file is for this change, ask the user.
   - B: ask it to check only that the changes are consistent with the Accepted ADRs, and tell it the ADR directory and which changes to read (the commands from step 0).
   - C: skip this step.
   - If you need to check the app's behavior, you can also choose the bundled /verify skill.
2. Run the tests, lint, and type checks, and fix any failures.
3. Clean up and review the diff with Claude Code's bundled skills.
   - /simplify: A always. B only if the diff adds functions, classes, or modules, or changes logic beyond a few lines (skip it for docs or configuration values only). C skip.
   - /code-review: every category. For C, run `/code-review low`; for A and B, don't pass a level.
   - If either rewrote anything, run step 2 again.
4. Check whether any decision in this change that should be an ADR is missing, and if so, record it with /sdd:adr, which shows the draft and waits for approval. If an ADR is added in category C, continue as category B and run step 1 for B.
5. If there is a design doc, update its task checkboxes and Status. For a change without one, check that related docs (README and so on) are updated.
6. In a directory not under git, stop here (no commit or PR). If you are on the default branch, create a working branch before committing. Commit the remaining changes to the working branch. If the design doc directory or the ADR directory is outside the repository, don't commit or push anything in it (even if it is in another git repository), and don't mention its files' paths, links, titles, or quotes in commit messages or the PR body. Show all the changes, including the commits made at task boundaries, and say that any check in production should be done before approving. Push and create the PR after the user approves. Follow the project's conventions (CLAUDE.md or AGENTS.md) for commit messages; if there are none, follow Conventional Commits. Write commit messages and the PR body in the language the conventions specify; if they specify none, use the language of the conversation. Use the gh CLI to create the PR, and include links to the design doc and ADRs that are in the repository in the PR body. Always get the user's approval before pushing and creating the PR. After the PR is created, tell the user in one line that, where Claude Code's bundled `/steward` is available (v2.1.330 or later, not in cloud sessions), they can type `/steward` themselves to have Claude watch the PR and fix failing checks and review comments, and that in auto mode it pushes those fixes without asking. Skip this line in a cloud session (the `CLAUDE_CODE_REMOTE` environment variable is `true`), which doesn't have `/steward`. Don't start `/ship` or `/steward` yourself.
