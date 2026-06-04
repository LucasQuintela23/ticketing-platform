---
name: branching-release-workflow
description: "Use when planning or executing branch promotions, release flow, or hotfix propagation across development, staging, and main."
---

# Branching Release Workflow

## Objective

Provide a safe, repeatable branch promotion workflow for this repository.

## Branch Model

- `development`: integration branch for active work.
- `staging`: branch for QA/UAT validation.
- `main`: stable production branch.

## Standard Release Workflow

1. Integrate completed work into `development`.
2. Validate integrated changes.
3. Promote `development` into `staging`.
4. Run QA/UAT checks in `staging`.
5. Promote approved changes from `staging` into `main`.

## Hotfix Workflow

1. Create `hotfix/<name>` from `main`.
2. Implement and validate the fix.
3. Merge hotfix into `main`.
4. Back-merge the same fix into `staging`.
5. Back-merge the same fix into `development`.

## Pull Request Guidance

- Standard release PRs:
  - `development` -> `staging`
  - `staging` -> `main`
- Hotfix PRs:
  - `hotfix/*` -> `main`
  - `main` (or hotfix commit) -> `staging`
  - `main` (or hotfix commit) -> `development`

## Safety Checklist

- Ensure no direct feature branch merge into `main`.
- Ensure promotion order is preserved.
- Ensure hotfix back-merge is completed in both long-lived branches.
- Ensure PR description includes scope, risk, and rollback note.
