# RELEASING.md — publishing ISM to GitHub (staged; no mirror yet)

> **Charter:** the rules for pushes to the future public GitHub mirror. **The local repo is
> ground truth; GitHub is the public face** — a distribution channel, never the canonical
> location. Written pre-code (2026-08-02) so the mirror starts under the portfolio rules from
> day one rather than retrofitting them.

## The mirror

None yet. When created it will be `origin` = a public repo under `Apoplectic1` (name at
creation time). No other remotes.

## Branch policy (portfolio-shared)

- **`dev` = working branch.** All work lands here. **`dev` never pushes.**
- **`main` = distribution-ready ref, and every push of `main` carries a tag** — `vX.Y.Z`
  (semver, `v`-prefixed). Publish = fast-forward `main` to the chosen `dev` commit, tag it,
  push both:
  ```bash
  git checkout main && git merge --ff-only dev
  git tag vX.Y.Z
  git push origin main vX.Y.Z
  git checkout dev
  ```
- Publish at natural completion points; clean tree, green build/tests at the published commit.
  No tag → no push. **Docs-only exception:** a `main` push may omit the tag when the delta is
  documentation/images only.
- **AL coordination (pre-flight):** ISM will consume the sibling `..\Library` via
  `ProjectReference` (planned: `.Core`, `.Catalog`, `.Diagnostics` — the TSM pattern), so the
  installer embeds the Library **working tree** at pack time, unpinned. If AL is dirty or has
  moved past its last published tag, **publish AL first** (see Library `RELEASING.md`) so the
  payload's `Astronomy.*` DLLs stamp a clean `X.Y.Z` that exists on AL's public mirror.
  `scripts\release.ps1` carries this gate.

## Distribution: Velopack installers, built locally (planned — TSM model)

ISM is "TSM but for IS": when the app project exists, releases follow TSM's model exactly —
local `dotnet publish` → `vpk pack` → `vpk upload github`, MinVer tag-derived versions,
window title = app name + version, startup self-update. `scripts\release.ps1` is a deliberate
scaffold until then: real pre-flight, then abort before packaging. Flesh it out from TSM's
`scripts\release.ps1` (project path, exe name, packTitle, repoUrl) when the app lands.

## Content rules (to finalize at first publish)

- License: expected MIT © Dan Stark (portfolio convention for AL-consuming projects);
  finalize at mirror creation.
- Never in the repo, so never published: tokens/credentials. History publishes whole — no
  post-hoc scrub step.
