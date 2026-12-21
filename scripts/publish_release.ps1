<#
.SYNOPSIS
    Publishes the AECS CLI as a self-contained single-file release.
.DESCRIPTION
    Builds a release package for the AECS pilot (v0.1.0).
    Produces a self-contained single-file executable with checksums.
.PARAMETER OutputDir
    Directory where the release artifacts are placed. Default: ./release
.PARAMETER Runtime
    Target runtime identifier. Default: win-x64
#>
param(
    [string]$OutputDir = ".\release",
    [string]$Runtime = "win-x64"
)

$ErrorActionPreference = "Stop"
if ($PSScriptRoot) {
    $ProjectRoot = Split-Path -Parent $PSScriptRoot
} else {
    $ProjectRoot = (Get-Location).Path
}

$CliProject = Join-Path $ProjectRoot "src\AECS.Cli\AECS.Cli.csproj"
$Version = "0.1.0"
$SHA = git -C $ProjectRoot rev-parse --short HEAD 2>$null
if (-not $SHA) { $SHA = "unknown" }
$FullSHA = git -C $ProjectRoot rev-parse HEAD 2>$null
if (-not $FullSHA) { $FullSHA = "unknown" }
$BuildDate = Get-Date -Format "yyyy-MM-dd"

Write-Host "=== AECS Release Build ===" -ForegroundColor Cyan
Write-Host "Version : $Version"
Write-Host "SHA     : $FullSHA"
Write-Host "Runtime : $Runtime"
Write-Host "Output  : $OutputDir"
Write-Host ""

# Clean output
if (Test-Path $OutputDir) { Remove-Item -Recurse -Force $OutputDir }
New-Item -ItemType Directory -Force $OutputDir | Out-Null

$PublishDir = Join-Path $OutputDir "aecs-$Version-$Runtime"

# Build tests first to ensure nothing is broken
Write-Host "Running unit tests..." -ForegroundColor Yellow
dotnet test (Join-Path $ProjectRoot "tests\AECS.UnitTests\AECS.UnitTests.csproj") --configuration Release --verbosity quiet
if ($LASTEXITCODE -ne 0) {
    Write-Host "ABORT: Unit tests failed. No release produced." -ForegroundColor Red
    exit 1
}
Write-Host "All tests passed." -ForegroundColor Green
Write-Host ""

# Publish self-contained single file
Write-Host "Publishing self-contained CLI..." -ForegroundColor Yellow
dotnet publish $CliProject `
    --configuration Release `
    --runtime $Runtime `
    --self-contained true `
    -p:PublishSingleFile=true `
    -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:EnableCompressionInSingleFile=true `
    --output $PublishDir

if ($LASTEXITCODE -ne 0) {
    Write-Host "ABORT: Publish failed." -ForegroundColor Red
    exit 1
}

# Copy essential files
Copy-Item (Join-Path $ProjectRoot "README.md") $PublishDir
Copy-Item (Join-Path $ProjectRoot ".env.example") $PublishDir
Copy-Item (Join-Path $ProjectRoot "docs\task-contract.md") $PublishDir

# Copy example tasks
$TasksDir = Join-Path $PublishDir "tasks"
New-Item -ItemType Directory -Force $TasksDir | Out-Null
Copy-Item (Join-Path $ProjectRoot "tasks\*.yaml") $TasksDir

# Generate checksums
Write-Host "Generating checksums..." -ForegroundColor Yellow
$ChecksumFile = Join-Path $OutputDir "CHECKSUMS-SHA256.txt"
$files = Get-ChildItem -Path $PublishDir -File -Recurse
$checksums = @()
foreach ($f in $files) {
    $hash = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash.ToLower()
    $rel = $f.FullName.Substring($PublishDir.Length + 1).Replace("\", "/")
    $checksums += "$hash  $rel"
}
$checksums | Out-File -FilePath $ChecksumFile -Encoding utf8

# Generate manifest
$ManifestFile = Join-Path $OutputDir "MANIFEST.json"
$manifest = @{
    version       = $Version
    sha           = $FullSHA
    shortSha      = $SHA
    runtime       = $Runtime
    buildDate     = $BuildDate
    dotnetSdk     = $(try { dotnet --version 2>$null } catch { "unknown" })
    targetFramework = "net8.0"
    fileCount     = $files.Count
    totalSizeBytes = ($files | Measure-Object -Property Length -Sum).Sum
} | ConvertTo-Json -Depth 3
$manifest | Out-File -FilePath $ManifestFile -Encoding utf8

Write-Host ""
Write-Host "=== Release artifacts ===" -ForegroundColor Green
Write-Host "Package  : $PublishDir"
Write-Host "Checksums: $ChecksumFile"
Write-Host "Manifest : $ManifestFile"
Write-Host ""
Write-Host "Release v$Version ($SHA) ready." -ForegroundColor Green
