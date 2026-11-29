# SmartFlow · Windows Install Script
# Links skills/agents/rules/hooks to ~/.claude and checks prerequisites.
#
# Usage:
#   .\install.ps1                 # Standard mode (default): skills + agents + rules + hooks
#   .\install.ps1 -Minimal        # Minimal mode: skills + agents + rules only (no hooks)
#   .\install.ps1 -Full           # Full mode: Standard + rules/common + ECC injection + workflows + schemas + contexts
#   .\install.ps1 -Smart          # Smart mode: Full + decision engine + ALL language agents/skills (no filtering)
#   .\install.ps1 -Minimal -Replace  # Replace can be combined with any mode
#
# Modes:
#   -Minimal  : smart-flow core orchestrator + required skills/agents/rules. No hooks.
#   -Standard : Minimal + runtime hooks. Real-time coding guardrails (block-no-verify / config-protection / quality-gate).
#   -Full     : Standard + ECC rules (common + language rules) + workflows + schemas + contexts. Maximum protection.
#   -Smart    : Full + decision engine (phase-agent-matrix.json + requirement-classifier) + ALL language agents/skills.
#               SmartFlow dual-mode enabled (base mode = fixed 9-phase pipeline, smart mode = adaptive pipeline).
#
# Smart mode toggle: set WORKFLOW_SMART_MODE=on|off in repo root .env after install.
# ECC enhancement toggle: set WORKFLOW_ECC_ENHANCEMENTS=on|off in repo root .env after install.
# Runtime toggles (set in .env): WORKFLOW_ORCH_REVIEW=on|off, WORKFLOW_AUTO_CONTEXT=on|off, WORKFLOW_AUTO_DETECT_STACK=on|off
# Hook activation: merge the hooks block from hooks/hooks.json into Claude Code's settings.json hooks block.
#   Replace <workflow-root> with actual path, or set WORKFLOW_ROOT env var pointing to this repo.
#
# Idempotent: safe to run repeatedly.

param(
    [switch]$Minimal,
    [switch]$Full,
    [switch]$Smart,
    [switch]$Replace
)

$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$HomeClaude = Join-Path $HOME ".claude"
$BackupRoot = Join-Path $HomeClaude "smartflow-backups"

# Mode priority: Smart > Full > Minimal > Standard
$Mode = if ($Smart) { "Smart" } elseif ($Full) { "Full" } elseif ($Minimal) { "Minimal" } else { "Standard" }

function New-LinkOrCopy {
    param([string]$Target, [string]$Link, [switch]$Replace)
    if (Test-Path $Link) {
        $item = Get-Item $Link -Force
        if ($item.LinkType -eq "SymbolicLink" -and $item.Target -eq $Target) {
            Write-Host "  already linked: $Link (skip)" -ForegroundColor DarkGray
            return
        }
        if (-not $Replace) {
            if (-not $item.LinkType) {
                Write-Host "  exists (copy): $Link (skip)" -ForegroundColor DarkGray
            } else {
                Write-Host "  exists (other link): $Link (skip)" -ForegroundColor DarkGray
            }
            return
        }
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $bak = Join-Path $BackupRoot "$(Split-Path -Leaf $Link).$stamp"
        New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null
        Write-Host "  backup -> $bak" -ForegroundColor Yellow
        Move-Item -Path $Link -Destination $bak -Force
        if (Test-Path $Link) {
            Remove-Item -Path $Link -Recurse -Force
        }
    }
    try {
        New-Item -ItemType SymbolicLink -Path $Link -Target $Target -ErrorAction Stop | Out-Null
        Write-Host "  linked: $Link" -ForegroundColor Green
    } catch {
        Write-Host "  symlink failed (needs Developer Mode / Admin), fallback to copy: $Link" -ForegroundColor Yellow
        Copy-Item -Path $Target -Destination $Link -Recurse -Force
    }
}

Write-Host "== SmartFlow Install ==" -ForegroundColor Cyan
Write-Host "Repo: $Repo"
Write-Host "Target: $HomeClaude"
Write-Host "Mode: $Mode"
if ($Replace) { Write-Host "Replace: -Replace (take over existing items, backup to $BackupRoot)" -ForegroundColor Yellow }
else { Write-Host "Safe: fill gaps only, existing items untouched" -ForegroundColor DarkGray }
Write-Host ""

# ============================
# 1) skills
# ============================
Write-Host "[1] skills" -ForegroundColor Cyan
New-Item -ItemType Directory -Path (Join-Path $HomeClaude "skills") -Force | Out-Null

# ECC-origin skills installed only in Full or Smart mode
$eccSkills = @(
    "security-gate", "security-review", "gateguard",
    "springboot-patterns", "springboot-security", "springboot-tdd", "springboot-verification",
    "jpa-patterns", "java-coding-standards",
    "vue-patterns", "vite-patterns",
    "tdd-workflow", "verification-loop", "coding-standards", "e2e-testing",
    "ai-regression-testing",
    "architecture-decision-records", "api-design", "contract-first",
    "context-budget", "strategic-compact",
    "deployment-patterns", "database-migrations", "git-workflow",
    "python-patterns", "python-testing", "golang-patterns", "golang-testing",
    "rust-patterns", "rust-testing", "kotlin-patterns", "kotlin-testing", "kotlin-coroutines-flows",
    "cpp-coding-standards", "cpp-testing", "dotnet-patterns", "csharp-testing",
    "django-patterns", "django-tdd", "django-security", "django-verification",
    "fastapi-patterns", "react-testing", "react-performance",
    "error-handling", "santa-method", "docker-patterns", "kubernetes-patterns",
    "blueprint", "product-lens", "hexagonal-architecture",
    "production-audit", "canary-watch",
    "frontend-patterns", "frontend-a11y", "design-system",
    "postgres-patterns", "mysql-patterns", "prisma-patterns",
    "security-scan",
    "swiftui-patterns", "swift-concurrency-6-2", "dart-flutter-patterns",
    "laravel-patterns", "laravel-tdd"
)

# Smart mode: ALL additional language/framework skills
$smartOnlySkills = @(
    "python-patterns", "python-testing", "golang-patterns", "golang-testing",
    "rust-patterns", "rust-testing", "kotlin-patterns", "kotlin-testing", "kotlin-coroutines-flows",
    "cpp-coding-standards", "cpp-testing", "dotnet-patterns", "csharp-testing",
    "django-patterns", "django-tdd", "django-security", "django-verification",
    "fastapi-patterns", "react-testing", "react-performance",
    "error-handling", "santa-method", "docker-patterns", "kubernetes-patterns",
    "blueprint", "product-lens", "hexagonal-architecture",
    "production-audit", "canary-watch",
    "frontend-patterns", "frontend-a11y", "design-system",
    "postgres-patterns", "mysql-patterns", "prisma-patterns",
    "security-scan",
    "swiftui-patterns", "swift-concurrency-6-2", "dart-flutter-patterns",
    "laravel-patterns", "laravel-tdd"
)

Get-ChildItem -Path (Join-Path $Repo "skills") -Directory | ForEach-Object {
    # In Smart mode: install everything (no filtering)
    if ($Smart) {
        New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "skills\$($_.Name)") -Replace:$Replace
        return
    }
    # In Full mode: install eccSkills
    if ($Full) {
        New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "skills\$($_.Name)") -Replace:$Replace
        return
    }
    # In Standard/Minimal mode: skip ECC skills
    if ($eccSkills -contains $_.Name) { return }
    # Skip smart-only skills in non-Smart modes
    if ($smartOnlySkills -contains $_.Name) { return }
    New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "skills\$($_.Name)") -Replace:$Replace
}

# ============================
# 2) agents
# ============================
Write-Host "[2] agents" -ForegroundColor Cyan
New-Item -ItemType Directory -Path (Join-Path $HomeClaude "agents") -Force | Out-Null

# Language-specific reviewer agents (only in Smart mode)
$smartOnlyAgents = @(
    "cpp-reviewer.md", "csharp-reviewer.md", "django-reviewer.md", "fastapi-reviewer.md",
    "flutter-reviewer.md", "fsharp-reviewer.md", "go-reviewer.md", "java-reviewer.md",
    "kotlin-reviewer.md", "php-reviewer.md", "python-reviewer.md", "react-reviewer.md",
    "rust-reviewer.md", "swift-reviewer.md", "typescript-reviewer.md", "vue-reviewer.md",
    "dart-build-resolver.md", "cpp-build-resolver.md", "django-build-resolver.md",
    "go-build-resolver.md", "java-build-resolver.md", "kotlin-build-resolver.md",
    "pytorch-build-resolver.md", "react-build-resolver.md", "rust-build-resolver.md",
    "swift-build-resolver.md"
)

Get-ChildItem -Path (Join-Path $Repo "agents") -Filter "*.md" -File | ForEach-Object {
    # In Smart mode: install everything
    if ($Smart) {
        New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "agents\$($_.Name)") -Replace:$Replace
        return
    }
    # In Full mode: install everything
    if ($Full) {
        New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "agents\$($_.Name)") -Replace:$Replace
        return
    }
    # In Standard/Minimal mode: skip smart-only agents
    if ($smartOnlyAgents -contains $_.Name) { return }
    New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "agents\$($_.Name)") -Replace:$Replace
}

# ============================
# 3) rules
# ============================
Write-Host "[3] rules" -ForegroundColor Cyan
New-Item -ItemType Directory -Path (Join-Path $HomeClaude "rules") -Force | Out-Null
Get-ChildItem -Path (Join-Path $Repo "rules") -File | ForEach-Object {
    New-LinkOrCopy -Target $_.FullName -Link (Join-Path $HomeClaude "rules\$($_.Name)") -Replace:$Replace
}

# Full / Smart mode: also install rules/common/ and language/framework rules
if ($Full -or $Smart) {
    Write-Host "[3a] rules/common + language/framework rules ($Mode mode)" -ForegroundColor Cyan
    $ruleSubdirs = @("common", "vue", "java", "typescript", "web", "react", "python", "cpp", "csharp", "dart", "golang", "kotlin", "php", "rust", "swift", "angular", "arkts", "fsharp", "nuxt", "perl", "react-native", "ruby")
    foreach ($sub in $ruleSubdirs) {
        $srcSub = Join-Path $Repo "rules\$sub"
        if (-not (Test-Path $srcSub)) { continue }
        $destSub = Join-Path $HomeClaude "rules\$sub"
        New-Item -ItemType Directory -Path $destSub -Force | Out-Null
        Get-ChildItem -Path $srcSub -File | ForEach-Object {
            New-LinkOrCopy -Target $_.FullName -Link (Join-Path $destSub $_.Name) -Replace:$Replace
        }
        Write-Host "  rules/$sub linked" -ForegroundColor Green
    }
}

# ============================
# 4) hooks -- Standard / Full / Smart mode
# ============================
if ($Mode -ne "Minimal") {
    Write-Host "[4] hooks ($Mode mode)" -ForegroundColor Cyan

    $hooksDir = Join-Path $HomeClaude "hooks"
    New-Item -ItemType Directory -Path $hooksDir -Force | Out-Null

    # Copy hook metadata files
    Get-ChildItem -Path (Join-Path $Repo "hooks") -File | ForEach-Object {
        $dest = Join-Path $hooksDir $_.Name
        if (-not (Test-Path $dest) -or $Replace) {
            Copy-Item -Path $_.FullName -Destination $dest -Force
            Write-Host "  copied: $dest" -ForegroundColor Green
        } else {
            Write-Host "  exists: $dest (skip)" -ForegroundColor DarkGray
        }
    }

    # Copy memory-persistence subdirectory
    $memSrc = Join-Path $Repo "hooks\memory-persistence"
    $memDest = Join-Path $hooksDir "memory-persistence"
    if (Test-Path $memSrc) {
        if (-not (Test-Path $memDest) -or $Replace) {
            Copy-Item -Path $memSrc -Destination $memDest -Recurse -Force
            Write-Host "  copied: $memDest" -ForegroundColor Green
        } else {
            Write-Host "  exists: $memDest (skip)" -ForegroundColor DarkGray
        }
    }

    # Write .env from template
    $envTemplate = Join-Path $Repo "config\env.template"
    $envDest = Join-Path $Repo ".env"
    if ((Test-Path $envTemplate) -and (-not (Test-Path $envDest))) {
        Copy-Item -Path $envTemplate -Destination $envDest
        Write-Host "  .env created from template: $envDest (edit as needed)" -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "  i Hook activation steps:" -ForegroundColor Yellow
    Write-Host "    1. Merge hooks block from hooks/hooks.json into Claude Code settings.json"
    Write-Host "    2. Replace all <workflow-root> in hooks.json with: $Repo"
    Write-Host "    3. Or set env var: WORKFLOW_ROOT=$Repo then start Claude Code"
    Write-Host "    4. See docs/HOOKS-INTEGRATION.md for details" -ForegroundColor DarkGray
}

# ============================
# 5) config -- all modes
# ============================
Write-Host "[5] config" -ForegroundColor Cyan
$settingsTemplate = Join-Path $Repo "config\settings.template.json"
if (Test-Path $settingsTemplate) {
    Write-Host "  reference template: $settingsTemplate (merge hooks block into your settings.json)" -ForegroundColor DarkGray
}

# Smart mode: copy decision engine configs to ~/.claude/smartflow/
if ($Smart) {
    Write-Host "[5a] decision engine configs (Smart mode)" -ForegroundColor Cyan
    $smartflowConfigDir = Join-Path $HomeClaude "smartflow"
    New-Item -ItemType Directory -Path $smartflowConfigDir -Force | Out-Null

    $decisionConfigs = @("phase-agent-matrix.json", "project-stack-mappings.json")
    foreach ($cfg in $decisionConfigs) {
        $src = Join-Path $Repo "config\$cfg"
        if (Test-Path $src) {
            $dest = Join-Path $smartflowConfigDir $cfg
            Copy-Item -Path $src -Destination $dest -Force
            Write-Host "  copied: $dest" -ForegroundColor Green
        }
    }
    Write-Host "  i Decision engine configs ready. Smart mode enabled by default." -ForegroundColor Yellow
}

# ============================
# 6) workflows -- Full / Smart mode
# ============================
if ($Full -or $Smart) {
    Write-Host "[6] workflows ($Mode mode)" -ForegroundColor Cyan
    $wfDir = Join-Path $HomeClaude "workflows"
    New-Item -ItemType Directory -Path $wfDir -Force | Out-Null
    Get-ChildItem -Path (Join-Path $Repo "workflows") -File | ForEach-Object {
        $dest = Join-Path $wfDir $_.Name
        if (-not (Test-Path $dest) -or $Replace) {
            Copy-Item -Path $_.FullName -Destination $dest -Force
            Write-Host "  copied: $dest" -ForegroundColor Green
        } else {
            Write-Host "  exists: $dest (skip)" -ForegroundColor DarkGray
        }
    }
    Write-Host "  i orch-review workflow ready. Toggle with WORKFLOW_ORCH_REVIEW=on|off" -ForegroundColor Yellow
}

# ============================
# 7) schemas -- Full / Smart mode
# ============================
if ($Full -or $Smart) {
    Write-Host "[7] schemas ($Mode mode)" -ForegroundColor Cyan
    $schemaDir = Join-Path $HomeClaude "schemas"
    New-Item -ItemType Directory -Path $schemaDir -Force | Out-Null
    Get-ChildItem -Path (Join-Path $Repo "schemas") -File | ForEach-Object {
        $dest = Join-Path $schemaDir $_.Name
        if (-not (Test-Path $dest) -or $Replace) {
            Copy-Item -Path $_.FullName -Destination $dest -Force
            Write-Host "  copied: $dest" -ForegroundColor Green
        } else {
            Write-Host "  exists: $dest (skip)" -ForegroundColor DarkGray
        }
    }
}

# ============================
# 8) contexts -- Full / Smart mode
# ============================
if ($Full -or $Smart) {
    Write-Host "[8] contexts ($Mode mode)" -ForegroundColor Cyan
    $ctxDir = Join-Path $HomeClaude "contexts"
    New-Item -ItemType Directory -Path $ctxDir -Force | Out-Null
    Get-ChildItem -Path (Join-Path $Repo "contexts") -File | ForEach-Object {
        $dest = Join-Path $ctxDir $_.Name
        if (-not (Test-Path $dest) -or $Replace) {
            Copy-Item -Path $_.FullName -Destination $dest -Force
            Write-Host "  copied: $dest" -ForegroundColor Green
        } else {
            Write-Host "  exists: $dest (skip)" -ForegroundColor DarkGray
        }
    }
    Write-Host "  i Behavioral context profiles (research/dev/review) installed. Toggle with WORKFLOW_AUTO_CONTEXT=on|off" -ForegroundColor Yellow
}

# ============================
# Dependency check
# ============================
Write-Host ""
Write-Host "== Dependency Check ==" -ForegroundColor Cyan
function Test-Cmd { param([string]$Cmd) (Get-Command $Cmd -ErrorAction SilentlyContinue) -ne $null }

$checks = @(
    @{Name="codegraph";  Found=(Test-Cmd codegraph);  Must=$true;  Note="needed for codegraph init"},
    @{Name="node      "; Found=(Test-Cmd node);       Must=$true;  Note="hook script runtime"},
    @{Name="npm       "; Found=(Test-Cmd npm);        Must=$true;  Note="package manager"},
    @{Name="openspec  "; Found=(Test-Cmd openspec) -or (Test-Cmd opsx); Must=$true; Note="needed for /opsx:new /opsx:continue"},
    @{Name="git       "; Found=(Test-Cmd git);        Must=$true;  Note="version control"}
)
$allOk = $true
foreach ($c in $checks) {
    if ($c.Found) {
        Write-Host "  OK $($c.Name)" -ForegroundColor Green
    } else {
        Write-Host "  !! $($c.Name) not found -- $($c.Note)" -ForegroundColor Red
        if ($c.Must) { $allOk = $false }
    }
}

$uaCheck = Test-Path (Join-Path $HomeClaude "plugins/marketplaces/understand-anything")
if ($uaCheck) { Write-Host "  OK UA (understand-anything) plugin installed" -ForegroundColor Green }
else { Write-Host "  -- UA plugin not detected (install from Claude Code plugin marketplace)" -ForegroundColor Yellow }

# ---- SmartFlow G1-G7 gate self-check: verify-run.js must exist and be runnable ----
Write-Host ""
Write-Host "== SmartFlow Gate Self-Check (G1-G7) ==" -ForegroundColor Cyan
$gateScriptSource    = Join-Path $Repo    "skills/smart-flow/scripts/verify-run.js"
$gateScriptInstalled = Join-Path $HomeClaude "skills/smart-flow/scripts/verify-run.js"
$gateStateSchema     = Join-Path $HomeClaude "skills/smart-flow/schemas/run-state.schema.json"
$gateOk = $true
foreach ($p in @($gateScriptSource, $gateScriptInstalled, $gateStateSchema)) {
    if (Test-Path $p) { Write-Host "  OK $p" -ForegroundColor Green }
    else { Write-Host "  !! missing: $p" -ForegroundColor Red; $gateOk = $false }
}
if (-not (Test-Cmd node)) {
    Write-Host "  -- node not found; skip executable check (verify-run.js needs node)" -ForegroundColor Yellow
} elseif ($gateOk) {
    & node --check $gateScriptInstalled 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Host "  OK node --check verify-run.js" -ForegroundColor Green }
    else { Write-Host "  !! verify-run.js syntax check failed (node --check)" -ForegroundColor Red; $gateOk = $false }

    $probe = Join-Path ([System.IO.Path]::GetTempPath()) ("smartflow-gate-probe-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $probe -Force | Out-Null
    try {
        & node $gateScriptInstalled $probe --init *> $null
        if (Test-Path (Join-Path $probe ".smartflow/run-state.json")) {
            Write-Host "  OK verify-run.js --init executed (scaffold created)" -ForegroundColor Green
        } else {
            Write-Host "  !! verify-run.js --init created no run-state.json" -ForegroundColor Red; $gateOk = $false
        }
    } finally {
        Remove-Item -Recurse -Force $probe -ErrorAction SilentlyContinue
    }
    # decision-engine matrix must be v3+ so the runtime decision engine can read G1-G7
    $deployedMatrix = Join-Path $HomeClaude "smartflow/phase-agent-matrix.json"
    if (Test-Path $deployedMatrix) {
        $matrixCheck = & node -e "try{const o=JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'));console.log(o.qualityGates?('OK v'+o.version):('STALE v'+o.version))}catch(e){console.log('BROKEN')}" $deployedMatrix 2>$null
        if ("$matrixCheck".StartsWith("OK")) { Write-Host "  OK decision-engine matrix $matrixCheck (G1-G7 gates present)" -ForegroundColor Green }
        else { Write-Host "  !! decision-engine matrix $matrixCheck -- re-run install with -Smart to deploy G1-G7 gates" -ForegroundColor Yellow; $gateOk = $false }
    } else {
        Write-Host "  -- decision-engine matrix not deployed yet (run install with -Smart)" -ForegroundColor Yellow
    }
}
if (-not $gateOk) {
    Write-Host "  Gate self-check FAILED -- G1-G7 evidence gates cannot be verified; re-install with -Full or -Smart." -ForegroundColor Red
    $allOk = $false
} else {
    Write-Host "  Gate self-check passed: finish every run with verify-run.js ." -ForegroundColor DarkGray
}

Write-Host ""
if ($allOk) {
    Write-Host "All dependencies satisfied. Install complete ($Mode mode)." -ForegroundColor Cyan
    if ($Smart) {
        Write-Host "SmartFlow dual-mode ready! Trigger with 'smart flow' or describe a feature request." -ForegroundColor Green
        Write-Host "  Base mode = fixed 9-phase pipeline" -ForegroundColor DarkGray
        Write-Host "  Smart mode = decision-engine-driven adaptive pipeline with language-aware agent selection" -ForegroundColor DarkGray
    } else {
        Write-Host "Quick start: type a feature request or '/smart-flow' in Claude Code to trigger the full pipeline." -ForegroundColor Green
    }
    Write-Host "  Tip: re-run with -Smart for the full adaptive pipeline with all language agents/skills" -ForegroundColor DarkGray
} else {
    Write-Host "Some dependencies missing. Install them and re-run this script." -ForegroundColor Yellow
}