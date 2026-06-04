---
description: "Use this instruction when proposing, reviewing, or executing Git branching workflows for this repository."
applyTo: "**/*.md"
---

# Branching Strategy Rule

Mandatory branch roles:

- `main`: production-ready history only.
- `staging`: QA/UAT validation before production.
- `development`: integration branch for active development.

Mandatory promotion order:

1. `development` -> `staging`
2. `staging` -> `main`

Mandatory hotfix rule:

1. Start hotfix from `main`.
2. Merge hotfix to `main`.
3. Back-merge the same change to `staging` and `development`.

Copilot must not suggest flows that bypass `staging` for standard releases.

For step-by-step release execution guidance, use the skill at:

- `.github/skills/branching-release-workflow/SKILL.md`
