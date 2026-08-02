#requires -version 5.1
# Release scaffold for IntervalSchedulerManager — the app project does not exist yet (see
# RELEASING.md). The shared portfolio pre-flight below is real; the packaging step
# deliberately aborts. When the app lands, flesh this out from TSM's scripts\release.ps1
# (dotnet publish → AL -alpha stamp gate on the publish output → vpk pack → vpk upload
# github), filling in the project path, exe name, packTitle, and repoUrl.

[CmdletBinding()]
param(
    # Skip the GitHub upload step (useful for local dry-runs of vpk pack).
    [switch] $NoUpload
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot
try {
    $tag = git describe --tags --abbrev=0 2>$null
    if (-not $tag) {
        throw "No git tag reachable from HEAD. Tag a release first (e.g. 'git tag v0.1.0')."
    }
    $version = $tag.TrimStart('v')
    Write-Host "Releasing IntervalSchedulerManager $version (tag $tag)" -ForegroundColor Cyan

    # AL coordination gate (see RELEASING.md): the installer embeds the sibling Library working
    # tree at pack time, unpinned — it must be a published (tagged, clean) AL state.
    $alDirty = git -C (Join-Path $repoRoot '..\Library') status --porcelain
    if ($alDirty) { throw "..\Library working tree is dirty - commit and release AL first (Library\RELEASING.md)." }

    throw "IntervalSchedulerManager has no app project yet (RELEASING.md). This script is a scaffold; flesh out from TSM's release.ps1 when the app lands."
}
finally {
    Pop-Location
}
