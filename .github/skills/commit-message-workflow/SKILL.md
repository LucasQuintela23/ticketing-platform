---
name: commit-message-workflow
description: "Use when generating commit messages, validating commit format, or helping contributors apply the iuricode commit standard."
---

# Commit Message Workflow

## Objective

Generate and validate commit messages using the project standard:

- https://github.com/iuricode/padroes-de-commits

## Mandatory Format

- `<type>: <short description>`
- Optional emoji format: `:<emoji_alias>: <type>: <short description>`

## Allowed Types

- `feat`
- `fix`
- `docs`
- `style`
- `refactor`
- `perf`
- `test`
- `build`
- `chore`
- `ci`
- `raw`
- `cleanup`
- `remove`

## Recommended Generation Steps

1. Identify the primary intention of the change.
2. Select one semantic type.
3. Write a short, objective description.
4. Optionally prepend the matching emoji alias.
5. Return one main suggestion and one fallback suggestion.

## Examples

- `feat: add ticket filtering by status`
- `fix: prevent duplicate ticket creation`
- `docs: update branching policy documentation`
- `:sparkles: feat: add ticket filtering by status`
- `:bug: fix: prevent duplicate ticket creation`

## Validation Rules

- Reject messages without an allowed type.
- Reject vague descriptions like "update stuff".
- Prefer one intention per commit message.
- If intent is ambiguous, ask for clarification before suggesting a final message.
