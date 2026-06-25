$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
$BuildingDir = Join-Path $Root 'Assets\art\final\buildings'
$IconDir = Join-Path $Root 'Assets\icons'
$UiDir = Join-Path $Root 'Assets\ui'

New-Item -ItemType Directory -Force -Path $BuildingDir, $IconDir, $UiDir | Out-Null

function Write-Utf8NoBom {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][string]$Content
    )
    $Utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
}

function New-BuildingSvg {
    param(
        [string]$Name,
        [string]$Accent,
        [string]$Symbol,
        [string]$Extra = ''
    )
@"
<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
  <defs>
    <linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#4f6670"/>
      <stop offset="1" stop-color="#22343c"/>
    </linearGradient>
    <linearGradient id="roof" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#d9e6ec"/>
      <stop offset="1" stop-color="#7892a0"/>
    </linearGradient>
    <filter id="shadow" x="-20%" y="-20%" width="140%" height="140%">
      <feDropShadow dx="0" dy="8" stdDeviation="5" flood-color="#071116" flood-opacity="0.45"/>
    </filter>
  </defs>
  <rect width="256" height="256" fill="none"/>
  <g filter="url(#shadow)">
    <polygon points="54,92 128,52 202,92 128,132" fill="url(#roof)" stroke="#e8f4f7" stroke-width="4"/>
    <polygon points="54,92 128,132 128,204 54,162" fill="#2f4953" stroke="#b7ced7" stroke-width="4"/>
    <polygon points="202,92 128,132 128,204 202,162" fill="url(#body)" stroke="#b7ced7" stroke-width="4"/>
    <polygon points="74,110 128,140 128,184 74,154" fill="#1c2a30" opacity="0.55"/>
    <polygon points="182,110 128,140 128,184 182,154" fill="#5b747e" opacity="0.35"/>
    <rect x="111" y="126" width="34" height="50" rx="6" fill="$Accent" stroke="#ffe6bd" stroke-width="3"/>
    <circle cx="128" cy="151" r="16" fill="#111a1f" opacity="0.35"/>
    <text x="128" y="158" text-anchor="middle" font-family="Arial, sans-serif" font-size="24" font-weight="700" fill="#fff4da">$Symbol</text>
    $Extra
  </g>
</svg>
"@
}

function New-IconSvg {
    param(
        [string]$Accent,
        [string]$Symbol,
        [string]$Shape = 'circle'
    )
    $ShapeSvg = if ($Shape -eq 'diamond') {
        '<polygon points="128,28 228,128 128,228 28,128" fill="#243942" stroke="#c5d8df" stroke-width="8"/>'
    } elseif ($Shape -eq 'hex') {
        '<polygon points="76,34 180,34 232,128 180,222 76,222 24,128" fill="#243942" stroke="#c5d8df" stroke-width="8"/>'
    } else {
        '<circle cx="128" cy="128" r="96" fill="#243942" stroke="#c5d8df" stroke-width="8"/>'
    }
@"
<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
  <rect width="256" height="256" fill="none"/>
  $ShapeSvg
  <circle cx="128" cy="128" r="64" fill="$Accent" opacity="0.92"/>
  <circle cx="128" cy="128" r="44" fill="#101a1f" opacity="0.32"/>
  <text x="128" y="145" text-anchor="middle" font-family="Arial, sans-serif" font-size="46" font-weight="700" fill="#fff4da">$Symbol</text>
</svg>
"@
}

function New-UiSvg {
    param(
        [string]$Kind,
        [string]$Accent
    )
    if ($Kind -eq 'warning') {
@"
<svg xmlns="http://www.w3.org/2000/svg" width="512" height="96" viewBox="0 0 512 96">
  <rect x="6" y="10" width="500" height="76" rx="8" fill="#33191a" stroke="$Accent" stroke-width="4"/>
  <path d="M28 48 L58 22 L88 48 L58 74 Z" fill="$Accent"/>
  <rect x="112" y="34" width="360" height="8" fill="#f6c7a4" opacity="0.5"/>
  <rect x="112" y="54" width="280" height="8" fill="#f6c7a4" opacity="0.3"/>
</svg>
"@
    } elseif ($Kind -eq 'route') {
@"
<svg xmlns="http://www.w3.org/2000/svg" width="512" height="180" viewBox="0 0 512 180">
  <rect x="8" y="8" width="496" height="164" rx="10" fill="#1d2b32" stroke="#8fb0bd" stroke-width="4"/>
  <circle cx="70" cy="90" r="26" fill="$Accent"/>
  <circle cx="442" cy="90" r="26" fill="#5e7985"/>
  <path d="M104 90 C180 36 304 144 408 90" fill="none" stroke="#c9dce3" stroke-width="8" stroke-dasharray="18 12"/>
  <rect x="132" y="30" width="250" height="14" fill="#8fb0bd" opacity="0.45"/>
  <rect x="132" y="136" width="180" height="14" fill="#8fb0bd" opacity="0.25"/>
</svg>
"@
    } elseif ($Kind -eq 'badge') {
@"
<svg xmlns="http://www.w3.org/2000/svg" width="256" height="128" viewBox="0 0 256 128">
  <path d="M24 64 L64 18 H192 L232 64 L192 110 H64 Z" fill="#1d2b32" stroke="#c9dce3" stroke-width="5"/>
  <path d="M72 64 L96 38 H160 L184 64 L160 90 H96 Z" fill="$Accent"/>
  <circle cx="128" cy="64" r="18" fill="#fff4da" opacity="0.55"/>
</svg>
"@
    } else {
@"
<svg xmlns="http://www.w3.org/2000/svg" width="512" height="320" viewBox="0 0 512 320">
  <rect x="8" y="8" width="496" height="304" rx="12" fill="#18252b" stroke="#8fb0bd" stroke-width="4"/>
  <rect x="24" y="24" width="464" height="48" fill="#263a43"/>
  <rect x="28" y="88" width="456" height="2" fill="$Accent" opacity="0.9"/>
  <rect x="32" y="110" width="180" height="16" fill="#8fb0bd" opacity="0.35"/>
  <rect x="32" y="140" width="320" height="16" fill="#8fb0bd" opacity="0.22"/>
  <rect x="32" y="170" width="260" height="16" fill="#8fb0bd" opacity="0.22"/>
</svg>
"@
    }
}

$Buildings = @(
    @{File='building_heat_core.svg'; Accent='#ff9b42'; Symbol='H'},
    @{File='building_shelter.svg'; Accent='#7fb6c7'; Symbol='S'},
    @{File='building_workshop.svg'; Accent='#c9a15a'; Symbol='W'},
    @{File='building_depot.svg'; Accent='#8fb0bd'; Symbol='D'},
    @{File='building_oxygen_unit.svg'; Accent='#73d4d1'; Symbol='O'},
    @{File='building_generator.svg'; Accent='#ffd166'; Symbol='G'},
    @{File='building_greenhouse.svg'; Accent='#7ac77e'; Symbol='F'},
    @{File='building_transport_depot.svg'; Accent='#a6b4ff'; Symbol='T'},
    @{File='building_heater_relay.svg'; Accent='#ffb05f'; Symbol='R'},
    @{File='building_maintenance.svg'; Accent='#d0d7dc'; Symbol='M'}
)

foreach ($Asset in $Buildings) {
    Write-Utf8NoBom -Path (Join-Path $BuildingDir $Asset.File) -Content (New-BuildingSvg -Name $Asset.File -Accent $Asset.Accent -Symbol $Asset.Symbol)
}

$Icons = @(
    @{File='icon_fuel.svg'; Accent='#ff9b42'; Symbol='F'; Shape='hex'},
    @{File='icon_food.svg'; Accent='#7ac77e'; Symbol='+'; Shape='circle'},
    @{File='icon_oxygen.svg'; Accent='#73d4d1'; Symbol='O'; Shape='circle'},
    @{File='icon_power.svg'; Accent='#ffd166'; Symbol='P'; Shape='diamond'},
    @{File='icon_metal.svg'; Accent='#9eabb2'; Symbol='M'; Shape='hex'},
    @{File='icon_parts.svg'; Accent='#c9a15a'; Symbol='*'; Shape='hex'},
    @{File='icon_water_ice.svg'; Accent='#8fd3ff'; Symbol='I'; Shape='diamond'},
    @{File='icon_cold_danger.svg'; Accent='#5aa7ff'; Symbol='!'; Shape='diamond'},
    @{File='icon_route_danger.svg'; Accent='#f46060'; Symbol='!'; Shape='hex'},
    @{File='icon_repair.svg'; Accent='#d0d7dc'; Symbol='R'; Shape='circle'}
)

foreach ($Asset in $Icons) {
    Write-Utf8NoBom -Path (Join-Path $IconDir $Asset.File) -Content (New-IconSvg -Accent $Asset.Accent -Symbol $Asset.Symbol -Shape $Asset.Shape)
}

$UiAssets = @(
    @{File='ui_panel_frame.svg'; Kind='panel'; Accent='#ff9b42'},
    @{File='ui_warning_strip.svg'; Kind='warning'; Accent='#f46060'},
    @{File='ui_route_card.svg'; Kind='route'; Accent='#a6b4ff'},
    @{File='ui_phase_badge.svg'; Kind='badge'; Accent='#ff9b42'}
)

foreach ($Asset in $UiAssets) {
    Write-Utf8NoBom -Path (Join-Path $UiDir $Asset.File) -Content (New-UiSvg -Kind $Asset.Kind -Accent $Asset.Accent)
}

$Manifest = @"
# Asset Manifest

SVG source assets generated by ``tools/generate_vector_assets.ps1``.
Run ``tools/generate_png_assets.py`` after this script to refresh Unity runtime PNG assets.

## Buildings

$(($Buildings | ForEach-Object { $Png = [System.IO.Path]::ChangeExtension($_.File, 'png'); "- ``Assets/art/final/buildings/$($_.File)`` + ``Assets/art/final/buildings/$Png`` - first-pass source/runtime pair" }) -join "`r`n")

## Icons

$(($Icons | ForEach-Object { $Png = [System.IO.Path]::ChangeExtension($_.File, 'png'); "- ``Assets/icons/$($_.File)`` + ``Assets/icons/$Png`` - first-pass source/runtime pair" }) -join "`r`n")

## UI

$(($UiAssets | ForEach-Object { $Png = [System.IO.Path]::ChangeExtension($_.File, 'png'); "- ``Assets/ui/$($_.File)`` + ``Assets/ui/$Png`` - first-pass source/runtime pair" }) -join "`r`n")

## QA Status

- Palette: cold industrial palette with amber heat accents.
- Ownership: generated specifically for Frostline Core by Codex script.
- Reference safety: no copied names, characters, UI layouts, or proprietary symbols.
- Integration: SVG files are source assets; Unity imports PNG files generated from the same art specs.
"@

Write-Utf8NoBom -Path (Join-Path $Root 'Assets\ASSET_MANIFEST.md') -Content $Manifest

Write-Host "Generated $($Buildings.Count + $Icons.Count + $UiAssets.Count) vector assets."
