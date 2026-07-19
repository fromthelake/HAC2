param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path,
    [switch]$SkipBuild,
    [switch]$SkipPackage,
    [switch]$SkipInstallerDryRun
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $failures.Add($Message) | Out-Null
    Write-Host "FAIL: $Message" -ForegroundColor Red
}

function Assert-Path {
    param([string]$Path, [string]$Description)
    if (!(Test-Path -LiteralPath $Path)) {
        Add-Failure "$Description missing: $Path"
    }
}

Push-Location $RepoRoot
try {
    $requiredFiles = @(
        "LICENSE",
        "LICENSE-GPLv3.txt",
        "LICENSES\HAC2-MIT.txt",
        "UNIFIED_CLIENT_PLAN.md",
        "UNIFIED_SOURCES.yml",
        "docs\unified\project-index.md",
        "docs\unified\feature-matrix.md",
        "docs\unified\conflict-and-merge-matrix.md",
        "docs\unified\decision-log.md",
        "docs\unified\hook-owner-manifest.yml",
        "docs\unified\hook-inventory.md",
        "docs\unified\test-plan.md"
    )

    foreach ($file in $requiredFiles) {
        Assert-Path (Join-Path $RepoRoot $file) $file
    }

    $licenseText = Get-Content -LiteralPath (Join-Path $RepoRoot "LICENSE") -Raw
    if ($licenseText -notmatch "GNU GENERAL PUBLIC LICENSE") {
        Add-Failure "Root LICENSE is not GPL text."
    }

    $submoduleStatus = git submodule status
    foreach ($line in $submoduleStatus) {
        if ($line.StartsWith("-") -or $line.StartsWith("+") -or $line.StartsWith("U")) {
            Add-Failure "Submodule is not cleanly pinned: $line"
        }
    }

    $unifiedSources = Get-Content -LiteralPath (Join-Path $RepoRoot "UNIFIED_SOURCES.yml") -Raw
    foreach ($submodule in @("external\hac2-baseline", "external\chimera", "external\opensauce")) {
        Assert-Path (Join-Path $RepoRoot $submodule) $submodule
        if (Test-Path -LiteralPath (Join-Path $RepoRoot $submodule)) {
            $sha = (git -C (Join-Path $RepoRoot $submodule) rev-parse HEAD).Trim()
            if ($unifiedSources -notmatch [regex]::Escape($sha)) {
                Add-Failure "UNIFIED_SOURCES.yml does not contain $submodule SHA $sha"
            }
        }
    }

    Assert-Path (Join-Path $RepoRoot "external\chimera\LICENSE") "Chimera GPL license"
    Assert-Path (Join-Path $RepoRoot "external\opensauce\license\License.txt") "OpenSauce GPL license"
    Assert-Path (Join-Path $RepoRoot "external\opensauce\license\Notices.txt") "OpenSauce notices"

    & (Join-Path $RepoRoot "scripts\unified\Export-UnifiedInventory.ps1") -RepoRoot $RepoRoot | Out-Host

    $generated = Join-Path $RepoRoot "docs\unified\generated"
    foreach ($file in @("source-pins.csv", "source-tree.csv", "hac2-commands.csv", "chimera-commands.csv", "config-keys.csv", "chimera-signatures.csv", "hook-operations.csv", "hook-operation-summary.csv", "hac2-hook-candidates.csv", "module-outputs.csv", "command-overlap.csv", "config-overlap.csv", "surface-risk-summary.csv", "runtime-surface-files.csv", "runtime-surface-summary.csv", "merge-readiness.csv", "opensauce-projects.csv", "opensauce-ce-surfaces.csv", "third-party-notices.csv", "summary.json")) {
        Assert-Path (Join-Path $generated $file) "Generated inventory $file"
    }

    $manifestPath = Join-Path $RepoRoot "docs\unified\hook-owner-manifest.yml"
    if (Test-Path -LiteralPath $manifestPath) {
        $owners = New-Object System.Collections.Generic.List[object]
        $current = $null

        foreach ($line in Get-Content -LiteralPath $manifestPath) {
            if ($line -match '^\s*-\s+surface:\s*(.+?)\s*$') {
                if ($null -ne $current) {
                    $owners.Add([PSCustomObject]$current) | Out-Null
                }
                $current = @{
                    Surface = $Matches[1].Trim('"')
                    Owner = ""
                    Status = ""
                    RuntimeSurface = ""
                }
                continue
            }

            if ($null -eq $current) {
                continue
            }

            if ($line -match '^\s+owner:\s*(.+?)\s*$') {
                $current.Owner = $Matches[1].Trim('"')
            } elseif ($line -match '^\s+status:\s*(.+?)\s*$') {
                $current.Status = $Matches[1].Trim('"')
            } elseif ($line -match '^\s+runtime_surface:\s*(.+?)\s*$') {
                $current.RuntimeSurface = $Matches[1].Trim('"')
            }
        }

        if ($null -ne $current) {
            $owners.Add([PSCustomObject]$current) | Out-Null
        }

        foreach ($owner in $owners | Where-Object { $_.Status -eq "active" }) {
            if ([string]::IsNullOrWhiteSpace($owner.RuntimeSurface)) {
                Add-Failure "Active owner $($owner.Surface) has no runtime_surface."
            }
            if ($owner.Owner -eq "undecided") {
                Add-Failure "Active owner $($owner.Surface) is undecided."
            }
        }

        $activeGroups = $owners |
            Where-Object { $_.Status -eq "active" } |
            Group-Object RuntimeSurface

        foreach ($group in $activeGroups) {
            $distinctOwners = @($group.Group.Owner | Sort-Object -Unique)
            if ($group.Count -gt 1 -or $distinctOwners.Count -gt 1) {
                Add-Failure "Multiple active owners for runtime surface '$($group.Name)': $($group.Group.Surface -join ', ')"
            }
        }
    }

    git diff --check
    if ($LASTEXITCODE -ne 0) {
        Add-Failure "git diff --check failed."
    }

    if (!$SkipBuild) {
        cmake --preset vs2022-win32
        if ($LASTEXITCODE -ne 0) { Add-Failure "CMake configure failed." }

        foreach ($preset in @("debug", "release", "relwithdebinfo")) {
            cmake --build --preset $preset -- /m
            if ($LASTEXITCODE -ne 0) { Add-Failure "CMake build failed: $preset" }
        }
    }

    if (!$SkipPackage) {
        cmake --build --preset stage-release -- /m
        if ($LASTEXITCODE -ne 0) { Add-Failure "stage-release failed." }

        $packageDir = Join-Path $RepoRoot "out\build\vs2022-win32\package\HAC2-2.0.0-Release"
        foreach ($file in @("hac.dll", "controls\loader.dll", "LICENSE", "LICENSE-GPLv3.txt", "LICENSES\HAC2-MIT.txt", "UNIFIED_CLIENT_PLAN.md", "UNIFIED_SOURCES.yml", "docs\unified\hook-inventory.md", "docs\unified\generated\summary.json", "checksums.txt", "release-manifest.json")) {
            Assert-Path (Join-Path $packageDir $file) "Package file $file"
        }

        foreach ($file in @("HAC2-2.0.0-Release.zip", "HAC2-2.0.0-Release.zip.sha256", "HAC2-2.0.0-Release.zip.release.md")) {
            Assert-Path (Join-Path (Split-Path -Parent $packageDir) $file) "Package sidecar $file"
        }

        if (!$SkipInstallerDryRun) {
            $tempGame = Join-Path $env:TEMP ("hac2-suite-dryrun-" + [guid]::NewGuid().ToString("N"))
            try {
                New-Item -ItemType Directory -Force -Path (Join-Path $tempGame "controls") | Out-Null
                powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $RepoRoot "scripts\Install-HAC2.ps1") -PackageDir $packageDir -GameDir $tempGame -NoBackup -NoSelfElevate | Out-Host
                foreach ($file in @("hac.dll", "controls\loader.dll")) {
                    Assert-Path (Join-Path $tempGame $file) "Installer dry-run output $file"
                }
            }
            finally {
                if (Test-Path -LiteralPath $tempGame) {
                    Remove-Item -LiteralPath $tempGame -Recurse -Force
                }
            }
        }
    }
}
finally {
    Pop-Location
}

if ($failures.Count -gt 0) {
    throw "Unified gates failed with $($failures.Count) failure(s)."
}

Write-Host "Unified gates passed." -ForegroundColor Green
