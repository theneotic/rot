<#
.SYNOPSIS
    Installs the Rot compiler (rotc.exe and rotc_self.exe) on Windows.
.DESCRIPTION
    Downloads the latest release binaries from GitHub Releases into
    $env:LOCALAPPDATA\rot\bin, adds that directory to the User PATH
    if not already present, and verifies the installation.
#>

$ErrorActionPreference = 'Stop'

# Ensure TLS 1.2+ for GitHub release downloads on Windows PowerShell 5.1
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.ServicePointManager]::SecurityProtocol

$installDir = Join-Path $env:LOCALAPPDATA 'rot\bin'
$baseUrl    = 'https://github.com/theneotic/rot/releases/latest/download'
$binaries   = @('rotc.exe', 'rotc_self.exe')

Write-Host ''
Write-Host '  ROT // Windows Installer' -ForegroundColor Cyan
Write-Host "  Target directory: $installDir" -ForegroundColor DarkGray
Write-Host ''

if (-not (Test-Path -LiteralPath $installDir)) {
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}

foreach ($bin in $binaries) {
    $uri = "$baseUrl/$bin"
    $dest = Join-Path $installDir $bin
    Write-Host "  Downloading $bin..." -ForegroundColor Gray
    Invoke-WebRequest -Uri $uri -OutFile $dest -UseBasicParsing
}

# Add $installDir to the persistent User PATH without duplicates
$normalizedTarget = $installDir.TrimEnd('\').ToLowerInvariant()
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$existingEntries = @()
if (-not [string]::IsNullOrWhiteSpace($userPath)) {
    $existingEntries = $userPath -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
}

$alreadyInUserPath = $false
foreach ($entry in $existingEntries) {
    if ($entry.Trim().TrimEnd('\').ToLowerInvariant() -eq $normalizedTarget) {
        $alreadyInUserPath = $true
        break
    }
}

if (-not $alreadyInUserPath) {
    $newUserPath = ($existingEntries + $installDir) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newUserPath, 'User')
    Write-Host "  Added $installDir to User PATH." -ForegroundColor Green
} else {
    Write-Host "  $installDir is already in User PATH." -ForegroundColor DarkGray
}

# Ensure current PowerShell session can invoke rotc immediately
$sessionEntries = @()
if (-not [string]::IsNullOrWhiteSpace($env:Path)) {
    $sessionEntries = $env:Path -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
}
$alreadyInSession = $false
foreach ($entry in $sessionEntries) {
    if ($entry.Trim().TrimEnd('\').ToLowerInvariant() -eq $normalizedTarget) {
        $alreadyInSession = $true
        break
    }
}
if (-not $alreadyInSession) {
    $env:Path = "$installDir;$env:Path"
}

Write-Host ''
Write-Host '  Verifying installation...' -ForegroundColor Gray
$versionOutput = & "$installDir\rotc.exe" --version
Write-Host "  $versionOutput" -ForegroundColor Green
Write-Host ''
Write-Host '  Getting Started:' -ForegroundColor Cyan
Write-Host '    rotc --help' -ForegroundColor White
Write-Host '    rotc build hello.rot --native --run' -ForegroundColor White
Write-Host '    rotc build hello.rot --web --html --run' -ForegroundColor White
Write-Host '    Playground: https://theneotic.github.io/rot-web/' -ForegroundColor DarkGray
Write-Host ''
