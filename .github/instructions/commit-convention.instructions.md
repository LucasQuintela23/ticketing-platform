---
description: "Use this instruction when generating commit messages, pull request titles, or contribution guidance for this repository."
applyTo: "**/*.md"
---

# Commit Convention Rule

This repository must follow:

- https://github.com/iuricode/padroes-de-commits

Mandatory format:

- `<type>: <short description>`
- Optional emoji format from iuricode: `:<emoji_alias>: <type>: <short description>`

Mandatory accepted types:

- `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `chore`, `ci`, `raw`, `cleanup`, `remove`

Copilot must not suggest non-semantic commit messages for this repository.

For operational guidance, edge cases, and examples, use the skill at:

- `.github/skills/commit-message-workflow/SKILL.md`
