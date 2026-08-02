# CLAUDE.md

> **Status: pre-code stub** — no solution, no source. Scaffolded 2026-08-01 when the portfolio
> glossary changed (IS / ISM). Run `docs-architecture-setup` to bootstrap the full router +
> reference-doc convention when real code lands. Release rules are already staged
> (2026-08-02): `RELEASING.md` (portfolio branch policy, AL-coordination gate, TSM-model
> Velopack distribution planned) + a `scripts\release.ps1` scaffold.

## What this repo is (planned)

**IntervalSchedulerManager (ISM)** — the manager app for **IS** (IntervalScheduler, the user's NINA
scheduler plugin at `..\IntervalScheduler\`). **"TSM but for IS":** ISM manages IS's database the way
TSM manages TS's `schedulerdb.sqlite` — pull a local working copy from BIRDWATCHER at open, journaled
edits, reviewed push. IS executes plans at night on BIRDWATCHER; ISM is the day-side surface where
plans are authored, reviewed, and managed.

Planned scope (both roles absorbed 2026-08-01 — see [`ROADMAP.md`](ROADMAP.md) for detail):

- **Plan authoring & review** (the role older design docs called the "IS desktop app"): editing
  projects / targets / exposure plans / templates, precompute, plan review, "Replan".
- **The authored intent store**: the permanent, user-owned home of imaging intent, working name
  `Catalog.db`.

Planned dependencies: AL (`..\Library`) — `.Core`, `.Catalog`, `.Diagnostics`, consumed via local
`ProjectReference` the same way TSM does. UI stack TBD (TSM precedent: WinUI 3).

## Context worth reading before designing anything here

- Parent map `..\CLAUDE.md` (auto-loads) + portfolio status `..\ROADMAP.md`.
- IS repo (`..\IntervalScheduler\`): `SCHEDULER_DESIGN.md` (the scheduling design dossier) and
  `docs/design/is-scheduler-db-schema.md` (R1–R13 schema rules). The scheduler's shape drives ISM's.
- TSM (`..\TargetSchedulerManager\`): the working model ISM mirrors — sync architecture, journaled
  edits, push-as-replay.

## Conventions

Global-portfolio defaults apply (net10.0-windows, no back-compat shims, fail fast on contract
violations, local disk is source of truth, never push to the NINA/TS reference clones). See the
parent map and `~/.claude/CLAUDE.md`.
