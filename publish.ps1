# Publish exercise files to main WITHOUT solutions.
# Strips the "# === WORK BEGIN/END ===" and "# === TESTS BEGIN/END ==="
# regions (markers kept), verifies the stripped file runs in WSL, pushes.
# Usage:  .\publish.ps1 exercises/l2_types.bend [-Message "..."]
param(
  [Parameter(Mandatory, Position=0, ValueFromRemainingArguments)][string[]]$Files,
  [string]$Message = "exercise updates (solutions stripped)"
)
$ErrorActionPreference = "Stop"
$repo = $PSScriptRoot
$wt   = Join-Path $env:TEMP "bend-publish-wt"

git -C $repo fetch origin main

if (Test-Path $wt) { git -C $repo worktree remove $wt --force 2>$null; Remove-Item -Recurse -Force $wt -ErrorAction SilentlyContinue }
git -C $repo worktree add --detach $wt origin/main

foreach ($rel in $Files) {
  $relWin = $rel -replace '/', '\'
  $src = Join-Path $repo    $relWin
  $dst = Join-Path $wt      $relWin
  if (-not (Test-Path $src)) { throw "missing $src" }
  if (-not (Test-Path (Split-Path $dst))) { New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null }

  # strip WORK and TESTS regions
  $keep = @(); $skip = $false
  foreach ($line in [IO.File]::ReadAllLines($src)) {
    $trim = $line.Trim()
    if ($trim -eq '# === WORK BEGIN ===' -or $trim -eq '# === TESTS BEGIN ===') { $skip = $true; $keep += $line; continue }
    if ($trim -eq '# === WORK END ==='   -or $trim -eq '# === TESTS END ===')   { $skip = $false; $keep += $line; continue }
    if (-not $skip) { $keep += $line }
  }
  [IO.File]::WriteAllText($dst, ($keep -join "`n") + "`n")

  # gate: the stripped lesson must run green via bend in WSL
  $drv  = $dst.Substring(0, 1).ToLower()
  $path = "/mnt/$drv" + ($dst.Substring(2) -replace '\\', '/')
  Write-Host "verifying $rel ..."
  $cmd = "~/.bend/bin/bend '" + $path + "'"
  wsl -e bash -lc $cmd
  if ($LASTEXITCODE -ne 0) { throw "stripped $rel does not run - refusing to push" }
}

git -C $wt add -- @Files
git -C $wt commit -m $Message
git -C $wt push origin HEAD:main
git -C $repo worktree remove $wt --force
Write-Host "published to main: $($Files -join ', ')"
