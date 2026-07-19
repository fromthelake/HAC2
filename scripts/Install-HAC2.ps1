param(
    [string]$PackageDir = "",
    [string]$GameDir = "C:\Program Files (x86)\Microsoft Games\Halo Custom Edition",
    [switch]$SkipD3DX,
    [switch]$NoBackup,
    [switch]$NoSelfElevate
)

$ErrorActionPreference = "Stop"

function Test-IsElevated {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Quote-ProcessArgument {
    param([string]$Value)
    return '"' + ($Value -replace '"', '\"') + '"'
}

function Restart-Elevated {
    $arguments = @(
        "-NoProfile",
        "-ExecutionPolicy",
        "Bypass",
        "-File",
        (Quote-ProcessArgument $PSCommandPath)
    )

    if (![string]::IsNullOrWhiteSpace($PackageDir)) {
        $arguments += @("-PackageDir", (Quote-ProcessArgument $PackageDir))
    }

    if (![string]::IsNullOrWhiteSpace($GameDir)) {
        $arguments += @("-GameDir", (Quote-ProcessArgument $GameDir))
    }

    if ($SkipD3DX) {
        $arguments += "-SkipD3DX"
    }

    if ($NoBackup) {
        $arguments += "-NoBackup"
    }

    $process = Start-Process -FilePath "powershell.exe" -ArgumentList $arguments -Verb RunAs -Wait -PassThru
    exit $process.ExitCode
}

if (!$NoSelfElevate -and !(Test-IsElevated)) {
    Write-Host "Administrator rights are required to install into Program Files. Requesting elevation..."
    Restart-Elevated
}

function Resolve-DefaultPackageDir {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $candidate = Join-Path $repoRoot "out\build\vs2022-win32\package\HAC2-2.0.0-Release"
    if (Test-Path $candidate) {
        return $candidate
    }

    throw "PackageDir was not provided and the default staged package was not found. Run: cmake --build --preset stage-release -- /m"
}

function Copy-WithHashCheck {
    param(
        [string]$Source,
        [string]$Destination
    )

    Copy-Item -LiteralPath $Source -Destination $Destination -Force

    $sourceHash = (Get-FileHash -LiteralPath $Source -Algorithm SHA256).Hash
    $destHash = (Get-FileHash -LiteralPath $Destination -Algorithm SHA256).Hash
    if ($sourceHash -ne $destHash) {
        throw "Hash mismatch after copy: $Destination"
    }

    [PSCustomObject]@{
        Destination = $Destination
        SHA256 = $destHash
    }
}

if ([string]::IsNullOrWhiteSpace($PackageDir)) {
    $PackageDir = Resolve-DefaultPackageDir
}

$PackageDir = (Resolve-Path -LiteralPath $PackageDir).Path
$GameDir = (Resolve-Path -LiteralPath $GameDir).Path
$ControlsDir = Join-Path $GameDir "controls"

$halo = Get-Process haloce -ErrorAction SilentlyContinue
if ($halo) {
    throw "haloce.exe is running. Close Halo Custom Edition before installing HAC2."
}

$required = @(
    (Join-Path $PackageDir "hac.dll"),
    (Join-Path $PackageDir "controls\loader.dll")
)

foreach ($path in $required) {
    if (!(Test-Path -LiteralPath $path)) {
        throw "Required package file missing: $path"
    }
}

if (!$NoBackup) {
    $backupRoot = Join-Path $GameDir ("hac2-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
    New-Item -ItemType Directory -Path $backupRoot | Out-Null

    foreach ($relative in @("hac.dll", "controls\loader.dll", "D3DX9_43.dll")) {
        $existing = Join-Path $GameDir $relative
        if (Test-Path -LiteralPath $existing) {
            $backupPath = Join-Path $backupRoot $relative
            New-Item -ItemType Directory -Path (Split-Path -Parent $backupPath) -Force | Out-Null
            Copy-Item -LiteralPath $existing -Destination $backupPath -Force
        }
    }
}

New-Item -ItemType Directory -Path $ControlsDir -Force | Out-Null

$installed = @()
$installed += Copy-WithHashCheck -Source (Join-Path $PackageDir "hac.dll") -Destination (Join-Path $GameDir "hac.dll")
$installed += Copy-WithHashCheck -Source (Join-Path $PackageDir "controls\loader.dll") -Destination (Join-Path $ControlsDir "loader.dll")

$d3dxSource = Join-Path $PackageDir "D3DX9_43.dll"
if (!$SkipD3DX -and (Test-Path -LiteralPath $d3dxSource)) {
    $installed += Copy-WithHashCheck -Source $d3dxSource -Destination (Join-Path $GameDir "D3DX9_43.dll")
}

$installed | Format-Table -AutoSize

if (!$NoBackup -and $backupRoot) {
    Write-Host "Backup: $backupRoot"
}
