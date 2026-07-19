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

function Get-ProjectFromPath {
    param([string]$RelativePath)
    if ($RelativePath -like "src/hac/*") { return "hac2" }
    if ($RelativePath -like "external/chimera/*") { return "chimera" }
    if ($RelativePath -like "external/opensauce/*") { return "opensauce" }
    return "unknown"
}

$sources = @(
    [PSCustomObject]@{ Id = "hac2-baseline"; Path = "external\hac2-baseline"; Sha = Get-GitSha (Join-Path $RepoRoot "external\hac2-baseline") },
    [PSCustomObject]@{ Id = "chimera"; Path = "external\chimera"; Sha = Get-GitSha (Join-Path $RepoRoot "external\chimera") },
    [PSCustomObject]@{ Id = "opensauce"; Path = "external\opensauce"; Sha = Get-GitSha (Join-Path $RepoRoot "external\opensauce") }
)
Write-CsvStable $sources (Join-Path $OutDir "source-pins.csv")

$sourceTree = @()
foreach ($entry in @(
    @{ Project = "hac2"; Root = "src\hac" },
    @{ Project = "chimera"; Root = "external\chimera\src\chimera" },
    @{ Project = "opensauce"; Root = "external\opensauce\OpenSauce\Halo1" }
)) {
    $rootPath = Join-Path $RepoRoot $entry.Root
    if (Test-Path -LiteralPath $rootPath) {
        foreach ($dir in Get-ChildItem -LiteralPath $rootPath -Directory) {
            $sourceTree += [PSCustomObject]@{
                Project = $entry.Project
                Path = (Get-RelativePath $dir.FullName).Replace("\", "/")
                Name = $dir.Name
            }
        }
    }
}
Write-CsvStable $sourceTree (Join-Path $OutDir "source-tree.csv")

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

$configKeys = @()
$chimeraIni = Join-Path $RepoRoot "external\chimera\chimera.ini"
if (Test-Path -LiteralPath $chimeraIni) {
    $section = ""
    $lineNo = 0
    foreach ($line in Get-Content -LiteralPath $chimeraIni) {
        $lineNo++
        if ($line -match '^\s*\[([^\]]+)\]') {
            $section = $Matches[1]
        } elseif ($line -match '^\s*([A-Za-z0-9_\-]+)\s*=') {
            $configKeys += [PSCustomObject]@{
                Project = "chimera"
                Section = $section
                Key = $Matches[1]
                Source = "external/chimera/chimera.ini"
                Line = $lineNo
            }
        }
    }
}

$hacPreferencePattern = 'Preferences::(?:add|find)(?:<[^>]+>)?\("([^"]+)"'
foreach ($file in Get-ChildItem -LiteralPath (Join-Path $RepoRoot "src\hac") -Recurse -File -Include *.cpp,*.h) {
    foreach ($match in Select-String -LiteralPath $file.FullName -Pattern $hacPreferencePattern -ErrorAction SilentlyContinue) {
        foreach ($capture in [regex]::Matches($match.Line, $hacPreferencePattern)) {
            $configKeys += [PSCustomObject]@{
                Project = "hac2"
                Section = "Preferences"
                Key = $capture.Groups[1].Value
                Source = (Get-RelativePath $match.Path).Replace("\", "/")
                Line = $match.LineNumber
            }
        }
    }
}
Write-CsvStable $configKeys (Join-Path $OutDir "config-keys.csv")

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

$hookOperations = @()
$hookPatterns = @(
    @{ Kind = "HAC2 CaveHook"; Pattern = "new CaveHook" },
    @{ Kind = "HAC2 PatchHook"; Pattern = "new PatchHook" },
    @{ Kind = "HAC2 CodeFinder"; Pattern = "CodeFinder" },
    @{ Kind = "HAC2 FindCode"; Pattern = "FindCode" },
    @{ Kind = "Chimera get_signature"; Pattern = "get_signature(" },
    @{ Kind = "Chimera write_code_s"; Pattern = "write_code_s(" },
    @{ Kind = "Chimera write_jmp_call"; Pattern = "write_jmp_call(" },
    @{ Kind = "Chimera write_function_override"; Pattern = "write_function_override(" },
    @{ Kind = "Chimera overwrite"; Pattern = "overwrite(" },
    @{ Kind = "OpenSauce memory layout"; Pattern = "_EngineLayout" },
    @{ Kind = "OpenSauce patch call"; Pattern = "Memory::Write" },
    @{ Kind = "Generic hook reference"; Pattern = "Hook" }
)

foreach ($scanRoot in @("src\hac", "external\chimera\src\chimera", "external\opensauce\OpenSauce\Halo1\Halo1_CE")) {
    $rootPath = Join-Path $RepoRoot $scanRoot
    if (!(Test-Path -LiteralPath $rootPath)) { continue }
    foreach ($file in Get-ChildItem -LiteralPath $rootPath -Recurse -File -Include *.cpp,*.hpp,*.h,*.c,*.S,*.inl) {
        foreach ($pattern in $hookPatterns) {
            foreach ($match in Select-String -LiteralPath $file.FullName -Pattern $pattern.Pattern -SimpleMatch -ErrorAction SilentlyContinue) {
                $relative = (Get-RelativePath $match.Path).Replace("\", "/")
                $hookOperations += [PSCustomObject]@{
                    Project = Get-ProjectFromPath $relative
                    Kind = $pattern.Kind
                    Source = $relative
                    Line = $match.LineNumber
                    Context = $match.Line.Trim()
                }
            }
        }
    }
}
Write-CsvStable $hookOperations (Join-Path $OutDir "hook-operations.csv")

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

$moduleOutputs = @()
foreach ($file in @(
    "src\loader\CMakeLists.txt",
    "src\hac\CMakeLists.txt",
    "external\chimera\src\monolith\monolith.cmake",
    "external\chimera\src\chimera\chimera.cmake",
    "external\opensauce\OpenSauce\Halo1\Halo1_CE\Halo1_CE.vcxproj"
)) {
    $path = Join-Path $RepoRoot $file
    if (!(Test-Path -LiteralPath $path)) { continue }
    $lineNo = 0
    foreach ($line in Get-Content -LiteralPath $path) {
        $lineNo++
        if ($line -match 'add_library\(([^\s\)]+)|OUTPUT_NAME\s+"?([^"\s\)]+)|<TargetName>([^<]+)</TargetName>|<RootNamespace>([^<]+)</RootNamespace>') {
            $value = @($Matches[1], $Matches[2], $Matches[3], $Matches[4]) | Where-Object { $_ } | Select-Object -First 1
            $moduleOutputs += [PSCustomObject]@{
                Project = Get-ProjectFromPath ($file.Replace("\", "/"))
                Source = $file.Replace("\", "/")
                Line = $lineNo
                Value = $value
                Context = $line.Trim()
            }
        }
    }
}
Write-CsvStable $moduleOutputs (Join-Path $OutDir "module-outputs.csv")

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

$openSauceCeSurfaces = @()
$openSauceCe = Join-Path $RepoRoot "external\opensauce\OpenSauce\Halo1\Halo1_CE"
if (Test-Path -LiteralPath $openSauceCe) {
    foreach ($dir in Get-ChildItem -LiteralPath $openSauceCe -Directory) {
        $fileCount = (Get-ChildItem -LiteralPath $dir.FullName -Recurse -File -Include *.cpp,*.hpp,*.h,*.inl,*.def,*.rc).Count
        $openSauceCeSurfaces += [PSCustomObject]@{
            Project = "opensauce"
            Surface = $dir.Name
            Path = (Get-RelativePath $dir.FullName).Replace("\", "/")
            FileCount = $fileCount
        }
    }
}
Write-CsvStable $openSauceCeSurfaces (Join-Path $OutDir "opensauce-ce-surfaces.csv")

$thirdPartyNotices = @()
foreach ($noticeFile in @(
    "THIRD_PARTY.yml",
    "external\opensauce\license\Notices.txt",
    "external\opensauce\license\License.txt",
    "external\chimera\LICENSE",
    "external\hac2-baseline\LICENSE"
)) {
    $path = Join-Path $RepoRoot $noticeFile
    if (!(Test-Path -LiteralPath $path)) { continue }
    $content = Get-Content -LiteralPath $path -Raw
    foreach ($term in @("GPL", "MIT", "zlib", "TinyXML", "Mongoose", "7zip", "SevenZipSharp", "GameSpy", "SGI", "xma_parse")) {
        if ($content -match [regex]::Escape($term)) {
            $thirdPartyNotices += [PSCustomObject]@{
                Source = $noticeFile.Replace("\", "/")
                Term = $term
            }
        }
    }
}
Write-CsvStable $thirdPartyNotices (Join-Path $OutDir "third-party-notices.csv")

$summary = [PSCustomObject]@{
    GeneratedBy = "scripts/unified/Export-UnifiedInventory.ps1"
    Sources = $sources.Count
    SourceTreeEntries = $sourceTree.Count
    Hac2Commands = $hacCommands.Count
    ChimeraCommands = $chimeraCommands.Count
    ConfigKeys = $configKeys.Count
    ChimeraSignatures = $chimeraSignatures.Count
    HookOperations = $hookOperations.Count
    Hac2HookCandidates = $hacHooks.Count
    ModuleOutputs = $moduleOutputs.Count
    OpenSauceProjects = $openSauceProjects.Count
    OpenSauceCeSurfaces = $openSauceCeSurfaces.Count
    ThirdPartyNoticeTerms = $thirdPartyNotices.Count
}

$summaryJson = ($summary | ConvertTo-Json -Depth 3) -split "\r?\n" | ForEach-Object { $_ -replace '[ \t]+$', '' }
$summaryPath = Join-Path $OutDir "summary.json"
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($summaryPath, (($summaryJson -join "`n") + "`n"), $utf8NoBom)
$summary
