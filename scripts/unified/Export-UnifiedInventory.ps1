param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path,
    [string]$OutDir = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $RepoRoot "docs\unified\generated"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

function Get-RelativePath {
    param([string]$Path)
    $full = (Resolve-Path -LiteralPath $Path).Path
    return $full.Substring($RepoRoot.Length).TrimStart("\", "/")
}

function Write-CsvStable {
    param(
        [object[]]$Rows,
        [string]$Path
    )

    if ($Rows.Count -eq 0) {
        "" | Set-Content -LiteralPath $Path -Encoding UTF8
        return
    }

    $Rows | Sort-Object * | Export-Csv -LiteralPath $Path -NoTypeInformation -Encoding UTF8
}

function Get-GitSha {
    param([string]$Path)
    if (!(Test-Path -LiteralPath $Path)) {
        return "missing"
    }
    return (git -C $Path rev-parse HEAD).Trim()
}

$sources = @(
    [PSCustomObject]@{ Id = "hac2-baseline"; Path = "external\hac2-baseline"; Sha = Get-GitSha (Join-Path $RepoRoot "external\hac2-baseline") },
    [PSCustomObject]@{ Id = "chimera"; Path = "external\chimera"; Sha = Get-GitSha (Join-Path $RepoRoot "external\chimera") },
    [PSCustomObject]@{ Id = "opensauce"; Path = "external\opensauce"; Sha = Get-GitSha (Join-Path $RepoRoot "external\opensauce") }
)
Write-CsvStable $sources (Join-Path $OutDir "source-pins.csv")

$hacCommandFile = Join-Path $RepoRoot "src\hac\ConsoleCommands.cpp"
$hacCommands = @()
if (Test-Path -LiteralPath $hacCommandFile) {
    $lineNo = 0
    foreach ($line in Get-Content -LiteralPath $hacCommandFile) {
        $lineNo++
        if ($line -match 'args\[0\]\.compare\("([^"]+)"\)') {
            $hacCommands += [PSCustomObject]@{
                Project = "hac2"
                Command = $Matches[1]
                Source = "src/hac/ConsoleCommands.cpp"
                Line = $lineNo
            }
        }
    }
}
Write-CsvStable $hacCommands (Join-Path $OutDir "hac2-commands.csv")

$chimeraCommands = @()
$chimeraReadme = Join-Path $RepoRoot "external\chimera\README.md"
if (Test-Path -LiteralPath $chimeraReadme) {
    $lineNo = 0
    foreach ($line in Get-Content -LiteralPath $chimeraReadme) {
        $lineNo++
        if ($line -match '\*\*Usage:\*\*\s+`([^`\s]+)') {
            $chimeraCommands += [PSCustomObject]@{
                Project = "chimera"
                Command = $Matches[1]
                Source = "external/chimera/README.md"
                Line = $lineNo
            }
        }
    }
}
Write-CsvStable $chimeraCommands (Join-Path $OutDir "chimera-commands.csv")

$chimeraSignatures = @()
$chimeraSrc = Join-Path $RepoRoot "external\chimera\src\chimera"
if (Test-Path -LiteralPath $chimeraSrc) {
    foreach ($file in Get-ChildItem -LiteralPath $chimeraSrc -Recurse -File -Include *.cpp,*.hpp,*.h,*.c,*.S) {
        foreach ($match in Select-String -LiteralPath $file.FullName -Pattern 'get_signature\("([^"]+)"\)' -ErrorAction SilentlyContinue) {
            foreach ($capture in [regex]::Matches($match.Line, 'get_signature\("([^"]+)"\)')) {
                $chimeraSignatures += [PSCustomObject]@{
                    Project = "chimera"
                    Signature = $capture.Groups[1].Value
                    Source = (Get-RelativePath $match.Path).Replace("\", "/")
                    Line = $match.LineNumber
                }
            }
        }
    }
}
Write-CsvStable $chimeraSignatures (Join-Path $OutDir "chimera-signatures.csv")

$hacHooks = @()
$hacSrc = Join-Path $RepoRoot "src\hac"
if (Test-Path -LiteralPath $hacSrc) {
    $patterns = @("new CaveHook", "new PatchHook", "FindCode", "CodeFinder", "short signature")
    foreach ($file in Get-ChildItem -LiteralPath $hacSrc -Recurse -File -Include *.cpp,*.h,*.c) {
        foreach ($match in Select-String -LiteralPath $file.FullName -Pattern $patterns -SimpleMatch) {
            $hacHooks += [PSCustomObject]@{
                Project = "hac2"
                Pattern = ($patterns | Where-Object { $match.Line.Contains($_) } | Select-Object -First 1)
                Source = (Get-RelativePath $match.Path).Replace("\", "/")
                Line = $match.LineNumber
                Context = $match.Line.Trim()
            }
        }
    }
}
Write-CsvStable $hacHooks (Join-Path $OutDir "hac2-hook-candidates.csv")

$openSauceProjects = @()
$openSauceRoot = Join-Path $RepoRoot "external\opensauce"
if (Test-Path -LiteralPath $openSauceRoot) {
    $projectExtensions = @(".sln", ".vcxproj", ".def")
    foreach ($file in Get-ChildItem -LiteralPath $openSauceRoot -Recurse -File | Where-Object { $projectExtensions -contains $_.Extension }) {
        $openSauceProjects += [PSCustomObject]@{
            Project = "opensauce"
            Type = $file.Extension.TrimStart(".")
            Source = (Get-RelativePath $file.FullName).Replace("\", "/")
            Name = $file.Name
        }
    }
}
Write-CsvStable $openSauceProjects (Join-Path $OutDir "opensauce-projects.csv")

$summary = [PSCustomObject]@{
    GeneratedBy = "scripts/unified/Export-UnifiedInventory.ps1"
    Sources = $sources.Count
    Hac2Commands = $hacCommands.Count
    ChimeraCommands = $chimeraCommands.Count
    ChimeraSignatures = $chimeraSignatures.Count
    Hac2HookCandidates = $hacHooks.Count
    OpenSauceProjects = $openSauceProjects.Count
}

$summary | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath (Join-Path $OutDir "summary.json") -Encoding UTF8
$summary
