$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$required = @(
  'Assets',
  'Assets\Scripts\SimulationCore\SimulationController.cs',
  'Assets\Scripts\BaseRegions\RegionSimulation.cs',
  'Assets\Scripts\ResourceFlow\ResourceStockpile.cs',
  'Assets\Scripts\HeatCore\HeatCoreController.cs',
  'Assets\Scripts\ExternalMap\ExternalMapSimulation.cs',
  'Assets\Scripts\CrisisClock\CrisisClockController.cs',
  'Packages\manifest.json',
  'ProjectSettings\ProjectVersion.txt',
  'docs\GDD-lite.md',
  'docs\TECH_DESIGN.md',
  'docs\ART_BIBLE.md',
  'docs\EVIDENCE_LEDGER.md',
  'README.md'
)
$missing = @()
foreach ($item in $required) {
  $path = Join-Path $root $item
  if (-not (Test-Path -LiteralPath $path)) { $missing += $item }
}
if ($missing.Count -gt 0) {
  Write-Error "Missing required scaffold items: $($missing -join ', ')"
}
Write-Host "Scaffold validation passed for $root"
