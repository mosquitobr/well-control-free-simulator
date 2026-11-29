<#
.SYNOPSIS
    Packages the Compose Desktop Windows app-image into a Microsoft Store-ready MSIX package.

.DESCRIPTION
    Renders packaging/msix/AppxManifest.xml.template with the official Partner Center identity,
    generates resources.pri via MakePri.exe (isolated to Assets/ so bundled JVM files are never
    misinterpreted as MRT qualifiers), and builds the .msix archive via MakeAppx.exe.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$AppImageDir,

    [Parameter(Mandatory = $true)]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [string]$OutputPath,

    [string]$PackageName = "Mosquitobr.WellControlFreeSimulator",
    [string]$Publisher = "CN=964E21A5-0565-46E7-953F-FAAAC14BE811",
    [string]$StoreDisplayName = "WellControlFreeSimulator",
    [string]$PublisherDisplayName = "Mosquitobr",
    [switch]$ValidateOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$TemplatePath = Join-Path $RepoRoot "packaging\msix\AppxManifest.xml.template"
$AssetsDir = Join-Path $RepoRoot "packaging\msix\Assets"

if (-not (Test-Path $TemplatePath)) {
    throw "Missing manifest template: $TemplatePath"
}
if (-not (Test-Path $AssetsDir)) {
    throw "Missing MSIX assets directory: $AssetsDir"
}

# Normalize version to 4-part Store format (Major.Minor.Patch.0)
$cleanVer = $Version.TrimStart('v')
$parts = $cleanVer.Split('.')
if ($parts.Count -eq 3) {
    $msixVersion = "$cleanVer.0"
} elseif ($parts.Count -eq 4) {
    $msixVersion = $cleanVer
} else {
    throw "Unsupported version format '$Version'. Expected X.Y.Z or X.Y.Z.0."
}

$template = Get-Content -Path $TemplatePath -Raw -Encoding UTF8
$manifestXml = $template `
    -replace '__PACKAGE_NAME__', $PackageName `
    -replace '__PUBLISHER_CN__', $Publisher `
    -replace '__MSIX_VERSION__', $msixVersion `
    -replace '__STORE_DISPLAY_NAME__', $StoreDisplayName `
    -replace '__PUBLISHER_DISPLAY_NAME__', $PublisherDisplayName

# Validate generated XML is well-formed
[xml]$parsed = $manifestXml
if ($parsed.Package.Identity.Version -ne $msixVersion) {
    throw "Manifest XML version validation failed."
}
Write-Host "[MSIX] Manifest validated: Name=$PackageName, Version=$msixVersion, DisplayName=$StoreDisplayName"

if ($ValidateOnly) {
    $assetCount = (Get-ChildItem -Path $AssetsDir -Filter "*.png").Count
    Write-Host "[MSIX] ValidateOnly passed ($assetCount PNG assets ready)."
    exit 0
}

if (-not (Test-Path $AppImageDir)) {
    throw "AppImageDir not found: $AppImageDir"
}
$exePath = Join-Path $AppImageDir "ControleDePoco2.exe"
if (-not (Test-Path $exePath)) {
    throw "Expected executable not found in AppImageDir: $exePath"
}

function Find-WindowsSdkTool([string]$ToolName) {
    $inPath = Get-Command $ToolName -ErrorAction SilentlyContinue
    if ($inPath) { return $inPath.Source }

    $kitsRoot = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\bin"
    if (Test-Path $kitsRoot) {
        $candidates = Get-ChildItem -Path $kitsRoot -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } |
            Sort-Object { [version]$_.Name } -Descending
        foreach ($dir in $candidates) {
            $candidate = Join-Path $dir.FullName "x64\$ToolName"
            if (Test-Path $candidate) { return $candidate }
        }
    }
    throw "Windows SDK tool '$ToolName' not found. Install Windows 10/11 SDK or run on GitHub windows-2022 runner."
}

$makePri = Find-WindowsSdkTool "makepri.exe"
$makeAppx = Find-WindowsSdkTool "makeappx.exe"
Write-Host "[MSIX] Using MakePri : $makePri"
Write-Host "[MSIX] Using MakeAppx: $makeAppx"

$workRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wcfs-msix-" + [System.Guid]::NewGuid().ToString("N"))
$layoutDir = Join-Path $workRoot "layout"
$priStageDir = Join-Path $workRoot "pri-stage"
$priConfigPath = Join-Path $workRoot "priconfig.xml"

try {
    New-Item -ItemType Directory -Force -Path $layoutDir, $priStageDir | Out-Null

    # 1. Populate layout with Compose Desktop app-image + Apache-2.0 legal notices + Assets
    Copy-Item -Path (Join-Path $AppImageDir "*") -Destination $layoutDir -Recurse -Force
    foreach ($notice in @("LICENSE", "NOTICE", "THIRD-PARTY-NOTICES.txt")) {
        $srcNotice = Join-Path $RepoRoot $notice
        if (Test-Path $srcNotice) {
            Copy-Item -Path $srcNotice -Destination $layoutDir -Force
        }
    }
    Copy-Item -Path $AssetsDir -Destination (Join-Path $layoutDir "Assets") -Recurse -Force

    # Write AppxManifest.xml (UTF-8 without BOM)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $manifestDest = Join-Path $layoutDir "AppxManifest.xml"
    [System.IO.File]::WriteAllText($manifestDest, $manifestXml, $utf8NoBom)

    # 2. Generate resources.pri from an isolated staging dir (AppxManifest.xml + Assets only)
    #    so MakePri indexes all scale/targetsize PNGs without scanning JVM runtime files.
    Copy-Item -Path $manifestDest -Destination (Join-Path $priStageDir "AppxManifest.xml") -Force
    Copy-Item -Path $AssetsDir -Destination (Join-Path $priStageDir "Assets") -Recurse -Force

    & $makePri createconfig /cf $priConfigPath /dq pt-BR /o
    if ($LASTEXITCODE -ne 0) { throw "MakePri createconfig failed with exit code $LASTEXITCODE" }

    $priOutPath = Join-Path $layoutDir "resources.pri"
    & $makePri new /pr $priStageDir /cf $priConfigPath /mn (Join-Path $priStageDir "AppxManifest.xml") /of $priOutPath /o
    if ($LASTEXITCODE -ne 0) { throw "MakePri new failed with exit code $LASTEXITCODE" }

    if (-not (Test-Path $priOutPath)) {
        throw "MakePri did not produce resources.pri"
    }

    # 3. Pack MSIX archive
    $outFull = [System.IO.Path]::GetFullPath($OutputPath)
    $outParent = Split-Path -Parent $outFull
    if (-not (Test-Path $outParent)) {
        New-Item -ItemType Directory -Force -Path $outParent | Out-Null
    }

    & $makeAppx pack /v /o /d $layoutDir /p $outFull
    if ($LASTEXITCODE -ne 0) { throw "MakeAppx pack failed with exit code $LASTEXITCODE" }

    $info = Get-Item $outFull
    Write-Host ("[MSIX] Built successfully: {0} ({1:N2} MB)" -f $info.FullName, ($info.Length / 1MB))
} finally {
    if (Test-Path $workRoot) {
        Remove-Item -Recurse -Force $workRoot -ErrorAction SilentlyContinue
    }
}
