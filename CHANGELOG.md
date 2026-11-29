# Changelog

This file records the changes to this project. Versions follow [Semantic Versioning](https://semver.org/).

## [0.8.0] - 2026-11-29

### Added
- You can choose where design docs and ADRs are kept with two lines in your CLAUDE.md, `- Design docs: <directory>` and `- ADRs: <directory>`. Without them, the skills use `docs/design/` and `docs/adr/` as before. `/sdd:init` puts both lines in a new CLAUDE.md, or proposes adding them to an existing one, and creates the directories where they point.
- The directories can be outside the repository (or ignored by git), for example `~/notes/<project>/design/`. Let Claude read them with `/add-dir` or `permissions.additionalDirectories`. `/sdd:ship` doesn't commit those files and doesn't write their paths, links, titles, or quotes in commit messages or the PR body. For an ADR directory outside the repository, it treats an ADR modified since the branch started as added by the branch (category B).

### Changed
- `/sdd:ask`, `/sdd:design`, `/sdd:adr`, `/sdd:ship`, and `sdd:verifier` use the directories named in CLAUDE.md. The CLAUDE.md template and the ADR 0001 template that `/sdd:init` writes refer to "the design doc directory" and "the ADR directory" instead of `docs/design/` and `docs/adr/`.

## [0.7.2] - 2026-11-29

### Removed
- `README.ja.md`, the Japanese translation of the README. The README is now in English only.

### Changed
- In this repository's CI, a `reviewed` date older than 60 days in a skill or agent is now a warning instead of a failure. The other budgets (the number of skills and agents, the length of `guide.md`, and missing or invalid `retire-when` and `reviewed`) still fail the check. Creating a GitHub Release stops until the warnings are fixed. The skills themselves are unchanged.

### Fixed
- In this repository, the check for invisible Unicode characters (`check-public-files.sh`) no longer passes silently when `git grep` fails, for example in a non-UTF-8 locale. It now works in any locale and fails if the check can't run.

## [0.7.1] - 2026-11-25

### Added
- After creating the PR, `/sdd:ship` tells you that you can type Claude Code's bundled `/steward` yourself (v2.1.330 or later, not in cloud sessions) to have Claude watch the PR and fix failing checks and review comments. Claude doesn't start it for you, and in auto mode it pushes those fixes without asking. The rest of `/sdd:ship` is unchanged: it still reviews before approval and asks before pushing and creating the PR.

## [0.7.0] - 2026-11-06

### Changed
- Approving a design doc or plan is now treated as your prior permission for the changes it describes and for running `/sdd:ship` up to the push and PR, even if your settings or CLAUDE.md say in general to ask before changes. A design doc made by an older version, which has no "After approval" part, follows the one in the template. After approval, Claude carries out the tasks without stopping and then runs `/sdd:ship` itself, stopping only just before pushing and creating the PR.
- The design doc template has a new "After approval" part at the end of the implementation tasks. It lists the only cases where Claude stops after approval: an ADR draft that needs approval, a conflict with an Accepted ADR, missing or contradictory requirements or work beyond the plan, test failures that need a design change, operations that are hard to undo or visible outside (production, publishing), and just before pushing and creating the PR. It is saved in every design doc, so you see it when approving and Claude can read it again after the context is summarized.
- After each task passes its checks, Claude commits locally to the working branch (creating one if you are on the default branch). It doesn't push until you approve the PR. In a directory not under git, nothing is committed.
- `/sdd:ship` asks for approval before pushing and creating the PR, and shows the commits made at task boundaries along with the rest of the changes.
- Rule 7 of "Development flow" in the CLAUDE.md template carries the same rule for plans without a design doc. If your CLAUDE.md already has rule 7 from 0.6.0, replace it with the new one.

## [0.6.0] - 2026-11-02

### Changed
- Fewer stops for approval. Once you approve a design doc or plan, Claude carries out its tasks without asking between them. It stops only when the work goes outside the plan, conflicts with an Accepted ADR, needs a check only you can do, or reaches commit and PR. `/sdd:design` carries this rule, and the CLAUDE.md template has it as rule 7 of "Development flow". If your CLAUDE.md already has that section, add rule 7 yourself so that it also applies to plans outside `/sdd:design`.
- `/sdd:adr` saves an ADR without asking when it records a task of an approved design doc or plan. Review it with the PR. An ADR on its own, a decision from outside the plan, or one that makes an existing ADR Superseded still asks for approval.
- The CLAUDE.md template has a new "Places needing care" section. `/sdd:ship` raises the category of a diff that touches the places listed there.
- `/sdd:init` also proposes "Common commands" (filled in from the repository, such as package.json scripts) and "Places needing care" when an existing CLAUDE.md lacks them.
- `/sdd:ask` shows a command only a human can start and its argument separately: type the command first, then paste the argument. Pasting the whole line doesn't start the command.
- The README explains how to use sdd in cloud sessions (claude.ai/code): add it to your claude.ai account.

## [0.5.0] - 2026-10-23

### Changed
- `/sdd:design` now leaves the questions, the plan, and its approval to Claude Code's Plan Mode. It only gives the plan the design doc form and has it saved after approval.
- The design doc template starts its implementation tasks with T0, which saves the plan as `docs/design/YYYY-MM-<slug>.md` with Status: Approved. The path is written in T0 while planning, so you can check the file name before approving, and the plan is saved even if you clear the context when approving. The plan file in `~/.claude/plans` (or in your `plansDirectory`) is kept. You don't need to set `plansDirectory`; if you do, don't point it at `docs/design/`, or draft plans pile up there.
- The retirement condition of `/sdd:design` is now: Claude Code's built-in Plan Mode can save an approved plan in the repository under a chosen file name and mark it as approved.

## [0.4.0] - 2026-10-23

### Changed
- The decision criteria now say: when in doubt about the size of a change, choose the lower category and move up when needed. While planning, a design decision moves the change up to B (`/sdd:adr`), and requirements that need sorting out move it up to A (`/sdd:design`).
- `/sdd:ship` scales its steps to the change's category and declares the category in one line before starting. A (an approved design doc) runs all steps. B (an ADR added on the branch) has `sdd:verifier` check only consistency with ADRs and runs `/simplify` only when logic is added or changed. C (neither) skips `sdd:verifier` and `/simplify` and runs `/code-review low`. C is raised to B when the diff touches runtime configuration, shared constants, public APIs, schemas, dependencies, security, or places listed in your CLAUDE.md, and B is raised to A only when the diff touches such places beyond what the added ADR covers. The category is never lowered except by your override: `/sdd:ship <A|B|C>`.
- `sdd:verifier` can check only consistency with ADRs when asked.

## [0.3.0] - 2026-10-22

### Breaking changes
- Removed the plugin's `language` setting (`userConfig.language`). The conversation now follows Claude Code's own `language` setting, and generated files (CLAUDE.md, design docs, ADRs) and the commit messages and PR bodies from `/sdd:ship` follow the documents language in your project's CLAUDE.md (or AGENTS.md), or the language of the conversation if it has none.
- If you chose `ja` in 0.2.0: set Claude Code's `language` to `japanese` (in `/config` or `"language": "japanese"` in settings.json), and write the documents language in your project's CLAUDE.md if you want the documents in Japanese. You can delete `pluginConfigs["sdd@sdd-lite"].options.language` from your user settings.

### Changed
- Removed the Japanese versions of the skills' supporting files (`*.ja.md`). The templates are in English; their headings are translated when writing in another language, while the `- Status:` lines and `- [ ]` checkboxes stay as they are. `README.ja.md` remains.
- `/sdd:init` adds a line to CLAUDE.md that sets the language of documents (design docs, ADRs), commit messages, and PRs, also when it appends to an existing CLAUDE.md.
- Claude Code v2.1.271 or later is no longer required. Tested with v2.1.306.

## [0.2.0] - 2026-10-20

### Added
- A `language` setting (`en` / `ja`, default `en`). You are asked for it when you enable the plugin, and you can change it later in `/config`. All skills and `sdd:verifier` converse and generate files in the chosen language. If you set Claude Code's own `language` setting, the conversation follows that setting instead.
- Japanese versions of the supporting files (`*.ja.md`), and `README.ja.md`.

### Changed
- The skill and agent instructions, README, CHANGELOG, guide, templates, and manifest descriptions are now written in English. The README, the guide, and the templates have Japanese translations alongside them.
- Requires Claude Code v2.1.271 or later.
- If you used 0.1.0, the output becomes English after updating. To keep using Japanese, choose `ja` in `/config`.

## [0.1.0] - 2026-10-19

### Added
- First release as the marketplace `sdd-lite` and the plugin `sdd`.
- Skills `/sdd:ask`, `/sdd:init`, `/sdd:design`, `/sdd:adr`, and `/sdd:ship`, and the subagent `sdd:verifier`.

### Changed
- Renamed the skills and agent from the version kept in each user's `~/.claude/skills/` (`ask-sdd` → `ask`, `sdd-init` → `init`, `sdd-design` → `design`, `sdd-adr` → `adr`, `sdd-ship` → `ship`, `sdd-verifier` → `verifier`). If you installed them under the old names, delete the old skills before installing again.
