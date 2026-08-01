# IntervalSchedulerManager (ISM) — Roadmap

> **Status (2026-08-01): planned, not built.** Repo scaffolded when the portfolio glossary changed:
> **IS** = IntervalScheduler, the user's NINA scheduler plugin (`..\IntervalScheduler\`, runs on
> BIRDWATCHER, the user's replacement for TS); **ISM** = this app, **"TSM but for IS"**. ISM absorbs
> two prior charters: the old dossier's "IS desktop app" role (plan authoring / precompute / review)
> and the deleted **LCM** (LibraryCatalogManager, removed 2026-08-01) — the authored intent store.

## Charter

| | role | analogy |
|---|---|---|
| **IS** (`..\IntervalScheduler\`) | NINA-hosted scheduler plugin: executes plans at night, owns the **live** scheduler db on BIRDWATCHER | TS |
| **ISM** (this) | day-side manager app: sync + edit + plan-author against IS's db | TSM |

**Sync model (decided 2026-08-01): TSM's proven shape.** The live db sits with the plugin on
BIRDWATCHER; ISM pulls a local working copy at open, edits are journaled, and a reviewed push sends
them back. This *reverses* the old dossier's model (desktop app owns the authoritative db, plugin
reads a deployed copy) — IS-repo docs carry `[STATUS]` notes where the dossier says otherwise.

**Editing/planning surface** (absorbed "IS desktop app" role): projects / targets / exposure plans /
templates editing, 5-minute precompute, plan review, "Replan".

## Authored intent store (absorbed from LCM, 2026-08-01)

Direction set 2026-07-08 (then assigned to LCM; now ISM's): the intent store — working name
**`Catalog.db`** — is the **permanent, user-owned home of intent** (targets, coords authored from
disk centroids at promotion, plans, `desired`, membership), from which the disposable TS db is
*projected/regenerated* while TS remains the nightly driver, and which IS later reads natively.

- **Named requirement: TS ⇄ IS migration** — lift (read-only from TS; scope = the fields the user
  actually uses) and back-projection = **bulk-regenerate a fresh `schedulerdb.sqlite`** (profile
  linkage + templates carried; never in-place surgery); invariant `lift(project(store)) == store`.
- **Shape fork (open, leaning plan-only):** a small authored **plan-db** joined against a *fresh disk
  scan* by every consumer (mirrors TSM's architecture; trivial single-writer; actuals never
  persisted/stale) vs a derived **union db** built by `CatalogBuilder`.
- **New fork (2026-08-01, opened by IS absorbing the scheduler role):** with IS owning its own schema,
  does the intent store **collapse into IS's scheduler db** (one store; projection exists only during
  the TS transition)? Resolve when IS schema work starts — see IS
  `docs/design/is-scheduler-db-schema.md`.
- **Derived → authored is the commitment:** the store becomes the one portfolio file that is NOT
  delete-and-rebuild (rule-15 exemption); while TS exists intent can be re-lifted after schema churn,
  post-IS the store is the sole holder. Backup posture decided when it's stood up.
- **Count write-back stays in TSM's world** while TS is the nightly driver (shipped in TSM 2026-07-06
  as the automatic post-load step under the sync model).

## Actuals cache / catalog build (LCM's original role — optional residue)

If the plan-only shape wins, a disk-ACTUAL catalog survives only as an **optional actuals cache**.
The entire build already exists as one AL call — no rewrite needed if it's ever wanted:

```csharp
// Astronomy.Catalog/Build/CatalogBuilder.cs — disk-ACTUAL-only Catalog.db, ZERO TS:
CatalogBuildReport report = await CatalogBuilder.BuildAsync(catalogDbPath, libraryRoot, targetSchedulerDbPath: null);
```

AL surface (all public, all present now): `CatalogBuilder.BuildAsync`; `CatalogStore.Open /
OpenReadOnly / WriteCatalog / GetTargets / GetShotTargets / GetInventoryFilters / GetExposurePlans /
GetReconciliation`; `Reconciler.MergeFamilies / Reconcile` (+ `ReconcileStatus`,
`TargetReconciliation`, `FilterReconciliation`); `ReconciliationProjection.Project`;
`ImageLibraryScanner.ScanAsync`; `ResolveOptions` (0.5° default match tolerance, only relevant if a
TS source is passed). Exact pre-removal CLI source (console renderer etc.) is in TSM's git history on
`dev` at `a9f6453~1` — `git show a9f6453~1 --stat` lists the CLI files
(`Cli/{BuildCommand,ConsoleRenderer,WriteBackCommand,CliOptions}.cs`,
`Shared/{DevDefaults,TsDatabaseResolver}.cs`, under the repo's pre-rename root directory).
Path defaults live on in TSM's `App\Shared\DevDefaults.cs`.

## Build order / cautions

1. **Nothing until IS schema work starts.** ISM's shape follows the scheduler's — don't design the
   store or the editor against a phantom consumer; wait for real IS requirements (the intent *layer's*
   needs arrived 2026-07-08 and may be designed; scoring/conditions machinery still waits for IS).
2. **Start minimal** when building begins: the sync + view layer first (TSM's M1-view precedent),
   editing second, intent-store authoring third.
3. **Write-back stays TSM-side** while TS is the nightly driver; ISM's equivalent arrives with IS.

## Repo / build notes (when created)

- Target `net10.0-windows`, x64, `ImplicitUsings`/`Nullable` on (match the AL/TSM convention).
- Cross-repo local `ProjectReference` to `..\Library\...` (local disk is source of truth — no NuGet
  hop), same as TSM.
- Pure-managed graph (AL + Astronomy.XISF), so plain `dotnet build` works (no `.vcxproj` caveat).
