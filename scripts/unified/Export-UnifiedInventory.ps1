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

    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    if ($Rows.Count -eq 0) {
        [System.IO.File]::WriteAllText($Path, "`n", $utf8NoBom)
        return
    }

    $csv = ($Rows | Sort-Object * | ConvertTo-Csv -NoTypeInformation) -split "\r?\n" | ForEach-Object { $_ -replace '[ \t]+$', '' }
    [System.IO.File]::WriteAllText($Path, (($csv -join "`n") + "`n"), $utf8NoBom)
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
    if ($RelativePath -like "src/loader/*") { return "hac2" }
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
    @{ Kind = "CodeFinder reference"; Pattern = "CodeFinder" },
    @{ Kind = "FindCode reference"; Pattern = "FindCode" },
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

$hookOperationSummary = @()
$hookOperations | Group-Object Project, Kind | ForEach-Object {
    $parts = $_.Name -split ", "
    $hookOperationSummary += [PSCustomObject]@{
        Project = $parts[0]
        Kind = $parts[1]
        Count = $_.Count
    }
}
Write-CsvStable $hookOperationSummary (Join-Path $OutDir "hook-operation-summary.csv")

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

$commandOverlap = @()
$allCommands = @($hacCommands + $chimeraCommands)
$allCommands | Group-Object Command | Where-Object { ($_.Group.Project | Sort-Object -Unique).Count -gt 1 } | ForEach-Object {
    $commandOverlap += [PSCustomObject]@{
        Command = $_.Name
        Projects = (($_.Group.Project | Sort-Object -Unique) -join ";")
        Sources = (($_.Group.Source | Sort-Object -Unique) -join ";")
        Count = $_.Count
    }
}
Write-CsvStable $commandOverlap (Join-Path $OutDir "command-overlap.csv")

$configOverlap = @()
$configKeys | Group-Object Key | Where-Object { ($_.Group.Project | Sort-Object -Unique).Count -gt 1 } | ForEach-Object {
    $configOverlap += [PSCustomObject]@{
        Key = $_.Name
        Projects = (($_.Group.Project | Sort-Object -Unique) -join ";")
        Sources = (($_.Group.Source | Sort-Object -Unique) -join ";")
        Count = $_.Count
    }
}
Write-CsvStable $configOverlap (Join-Path $OutDir "config-overlap.csv")

$surfaceRisk = @(
    [PSCustomObject]@{ Surface = "loader"; Hac2 = "controls/loader.dll + hac.dll"; Chimera = "strings.dll"; OpenSauce = "dinput8"; Risk = "high"; InitialOwner = "HAC2"; Decision = "keep"; NextAction = "Keep HAC2 loader until a new suite loader is explicitly designed." },
    [PSCustomObject]@{ Surface = "console-input"; Hac2 = "active command hook"; Chimera = "console command/signature hooks"; OpenSauce = "unknown CE hook references"; Risk = "high"; InitialOwner = "HAC2"; Decision = "keep"; NextAction = "Keep HAC2 console owner; port command ideas as adapters only." },
    [PSCustomObject]@{ Surface = "d3d-render"; Hac2 = "Optic/bookmark overlay"; Chimera = "D3D/reset/end-scene/render fixes"; OpenSauce = "post-processing/render stack"; Risk = "high"; InitialOwner = "HAC2 initially"; Decision = "compose candidate"; NextAction = "Design one render service before enabling external render fixes." },
    [PSCustomObject]@{ Surface = "map-download"; Hac2 = "active downloader/reconnect"; Chimera = "downloader/templates/compressed maps"; OpenSauce = "map server/tooling"; Risk = "medium"; InitialOwner = "HAC2"; Decision = "merge candidate"; NextAction = "Compare Chimera downloader flow against HAC2 reconnect behavior." },
    [PSCustomObject]@{ Surface = "server-browser"; Hac2 = "server/query sanitizing and join helpers"; Chimera = "fast server listing"; OpenSauce = "network/tooling code"; Risk = "medium"; InitialOwner = "Chimera candidate"; Decision = "merge candidate"; NextAction = "Prototype offline parser/sort improvements before touching live hooks." },
    [PSCustomObject]@{ Surface = "chat"; Hac2 = "custom chat"; Chimera = "custom chat"; OpenSauce = "interface/tag systems"; Risk = "high"; InitialOwner = "undecided"; Decision = "merge candidate"; NextAction = "Choose one renderer owner after source review and visual test criteria." },
    [PSCustomObject]@{ Surface = "fov-hud"; Hac2 = "FOV/HUD scaling"; Chimera = "FOV/widescreen/safe zones"; OpenSauce = "HUD/tag extensions"; Risk = "high"; InitialOwner = "undecided"; Decision = "merge candidate"; NextAction = "Inventory exact FOV/HUD writes before any runtime activation." },
    [PSCustomObject]@{ Surface = "high-fps-interpolation"; Hac2 = "limited fixes"; Chimera = "interpolation/timing/fade fixes"; OpenSauce = "possible render/tag side effects"; Risk = "high"; InitialOwner = "Chimera candidate"; Decision = "replace/merge candidate"; NextAction = "Select the smallest Chimera high-FPS fix and gate it behind a feature flag." },
    [PSCustomObject]@{ Surface = "optic-medals-audio"; Hac2 = "Optic medals/audio"; Chimera = "none"; OpenSauce = "none"; Risk = "low"; InitialOwner = "HAC2"; Decision = "keep"; NextAction = "Keep HAC2 Optic; consider event adapters only." },
    [PSCustomObject]@{ Surface = "lua-scripting"; Hac2 = "Optic Lua"; Chimera = "Chimera Lua scripting"; OpenSauce = "tooling/script references"; Risk = "medium"; InitialOwner = "HAC2 initially"; Decision = "compose candidate"; NextAction = "Keep Lua APIs separate until a shared event bridge is designed." },
    [PSCustomObject]@{ Surface = "yelo-modding"; Hac2 = "none"; Chimera = "none"; OpenSauce = ".yelo/tag extensions"; Risk = "high"; InitialOwner = "OpenSauce candidate"; Decision = "defer"; NextAction = "Audit OpenSauce dependencies and install/runtime layout first." },
    [PSCustomObject]@{ Surface = "bookmarks-queue"; Hac2 = "bookmarks, queue, Alt+number join"; Chimera = "bookmarks/history/spam-to-join"; OpenSauce = "none"; Risk = "medium"; InitialOwner = "HAC2 initially"; Decision = "merge candidate"; NextAction = "Compare data models and timing behavior before replacing UI." },
    [PSCustomObject]@{ Surface = "sightjacker-timers"; Hac2 = "sightjacker and timers"; Chimera = "spectate/player commands"; OpenSauce = "none"; Risk = "low"; InitialOwner = "HAC2"; Decision = "keep"; NextAction = "Keep HAC2 owner; adapter only if Chimera command UX is useful." }
)
Write-CsvStable $surfaceRisk (Join-Path $OutDir "surface-risk-summary.csv")

$runtimeSurfacePatterns = @(
    [PSCustomObject]@{ Surface = "loader"; Terms = @("loader", "loadlibrary", "dllmain", "strings.dll", "dinput8") },
    [PSCustomObject]@{ Surface = "console-input"; Terms = @("console", "command", "input", "keyboard", "key_press") },
    [PSCustomObject]@{ Surface = "d3d-render"; Terms = @("d3d", "direct3d", "render", "shader", "rasterizer", "endscene", "reset") },
    [PSCustomObject]@{ Surface = "map-download"; Terms = @("mapdownload", "map download", "download", "compressed map", "maps") },
    [PSCustomObject]@{ Surface = "server-browser"; Terms = @("server browser", "server list", "master server", "gamespy", "serverquery", "query") },
    [PSCustomObject]@{ Surface = "chat"; Terms = @("chat", "message", "say") },
    [PSCustomObject]@{ Surface = "fov-hud"; Terms = @("fov", "field_of_view", "widescreen", "hud", "safe zone") },
    [PSCustomObject]@{ Surface = "high-fps-interpolation"; Terms = @("fps", "interpolation", "tick", "frame rate", "vsync") },
    [PSCustomObject]@{ Surface = "optic-medals-audio"; Terms = @("optic", "medal", "miniaudio", "sound", "audio") },
    [PSCustomObject]@{ Surface = "lua-scripting"; Terms = @("lua", "script") },
    [PSCustomObject]@{ Surface = "yelo-modding"; Terms = @("yelo", "cheape", "tag_groups", "tag_files", "open_sauce") },
    [PSCustomObject]@{ Surface = "bookmarks-queue"; Terms = @("bookmark", "queue", "history", "favorite") },
    [PSCustomObject]@{ Surface = "sightjacker-timers"; Terms = @("sightjacker", "timer", "powerup", "scoreboard") }
)

$runtimeSurfaceFiles = @()
$runtimeScanRoots = @(
    "src\hac",
    "src\loader",
    "external\chimera\src",
    "external\opensauce\OpenSauce\Halo1"
)
$runtimeExtensions = @(".cpp", ".hpp", ".h", ".c", ".S", ".inl", ".cmake", ".vcxproj", ".def", ".rc", ".lua", ".ini", ".md")
foreach ($scanRoot in $runtimeScanRoots) {
    $rootPath = Join-Path $RepoRoot $scanRoot
    if (!(Test-Path -LiteralPath $rootPath)) { continue }

    foreach ($file in Get-ChildItem -LiteralPath $rootPath -Recurse -File | Where-Object { $runtimeExtensions -contains $_.Extension }) {
        $relative = (Get-RelativePath $file.FullName).Replace("\", "/")
        $content = ((Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue) + "`n" + $relative).ToLowerInvariant()

        foreach ($surfacePattern in $runtimeSurfacePatterns) {
            $matchedTerms = @()
            $matchCount = 0
            foreach ($term in $surfacePattern.Terms) {
                $termLower = $term.ToLowerInvariant()
                $count = [regex]::Matches($content, [regex]::Escape($termLower)).Count
                if ($count -gt 0) {
                    $matchedTerms += $term
                    $matchCount += $count
                }
            }

            if ($matchCount -gt 0) {
                $runtimeSurfaceFiles += [PSCustomObject]@{
                    Project = Get-ProjectFromPath $relative
                    Surface = $surfacePattern.Surface
                    Source = $relative
                    MatchedTerms = ($matchedTerms -join ";")
                    MatchCount = $matchCount
                }
            }
        }
    }
}
Write-CsvStable $runtimeSurfaceFiles (Join-Path $OutDir "runtime-surface-files.csv")

$runtimeSurfaceSummary = @()
$runtimeSurfaceFiles | Group-Object Project, Surface | ForEach-Object {
    $parts = $_.Name -split ", "
    $runtimeSurfaceSummary += [PSCustomObject]@{
        Project = $parts[0]
        Surface = $parts[1]
        FileCount = $_.Count
        MatchCount = ($_.Group | Measure-Object MatchCount -Sum).Sum
    }
}
Write-CsvStable $runtimeSurfaceSummary (Join-Path $OutDir "runtime-surface-summary.csv")

$mergeReadiness = @()
foreach ($risk in $surfaceRisk) {
    $hac2Summary = $runtimeSurfaceSummary | Where-Object { $_.Project -eq "hac2" -and $_.Surface -eq $risk.Surface } | Select-Object -First 1
    $chimeraSummary = $runtimeSurfaceSummary | Where-Object { $_.Project -eq "chimera" -and $_.Surface -eq $risk.Surface } | Select-Object -First 1
    $openSauceSummary = $runtimeSurfaceSummary | Where-Object { $_.Project -eq "opensauce" -and $_.Surface -eq $risk.Surface } | Select-Object -First 1

    $mergeReadiness += [PSCustomObject]@{
        Surface = $risk.Surface
        Risk = $risk.Risk
        Decision = $risk.Decision
        InitialOwner = $risk.InitialOwner
        Hac2Files = if ($hac2Summary) { $hac2Summary.FileCount } else { 0 }
        ChimeraFiles = if ($chimeraSummary) { $chimeraSummary.FileCount } else { 0 }
        OpenSauceFiles = if ($openSauceSummary) { $openSauceSummary.FileCount } else { 0 }
        NextAction = $risk.NextAction
    }
}
Write-CsvStable $mergeReadiness (Join-Path $OutDir "merge-readiness.csv")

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
    CommandOverlaps = $commandOverlap.Count
    ConfigOverlaps = $configOverlap.Count
    ChimeraSignatures = $chimeraSignatures.Count
    HookOperations = $hookOperations.Count
    HookOperationSummaryRows = $hookOperationSummary.Count
    Hac2HookCandidates = $hacHooks.Count
    ModuleOutputs = $moduleOutputs.Count
    OpenSauceProjects = $openSauceProjects.Count
    OpenSauceCeSurfaces = $openSauceCeSurfaces.Count
    SurfaceRiskRows = $surfaceRisk.Count
    RuntimeSurfaceFiles = $runtimeSurfaceFiles.Count
    RuntimeSurfaceSummaryRows = $runtimeSurfaceSummary.Count
    MergeReadinessRows = $mergeReadiness.Count
    ThirdPartyNoticeTerms = $thirdPartyNotices.Count
}

$summaryJson = ($summary | ConvertTo-Json -Depth 3) -split "\r?\n" | ForEach-Object { $_ -replace '[ \t]+$', '' }
$summaryPath = Join-Path $OutDir "summary.json"
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($summaryPath, (($summaryJson -join "`n") + "`n"), $utf8NoBom)
$summary
