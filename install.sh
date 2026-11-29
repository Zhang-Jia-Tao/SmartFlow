#!/usr/bin/env bash
# SmartFlow · macOS/Linux Install Script
# Links skills/agents/rules/hooks to ~/.claude and checks prerequisites.
#
# Usage:
#   ./install.sh                 # Standard mode (default): skills + agents + rules + hooks
#   ./install.sh --minimal       # Minimal mode: skills + agents + rules only (no hooks)
#   ./install.sh --full          # Full mode: Standard + rules/common + ECC injection + workflows + schemas + contexts
#   ./install.sh --smart         # Smart mode: Full + decision engine + ALL language agents/skills (no filtering)
#   ./install.sh --minimal --replace  # Replace can be combined with any mode
#
# Modes:
#   --minimal  : smart-flow core orchestrator + required skills/agents/rules. No hooks.
#   (default)  : Minimal + runtime hooks. Real-time coding guardrails (block-no-verify / config-protection / quality-gate).
#   --full     : Standard + ECC rules (common + language rules) + workflows + schemas + contexts. Maximum protection.
#   --smart    : Full + decision engine (phase-agent-matrix.json + requirement-classifier) + ALL language agents/skills.
#                SmartFlow dual-mode enabled (base mode = fixed 9-phase pipeline, smart mode = adaptive pipeline).
#
# Smart mode toggle: set WORKFLOW_SMART_MODE=on|off in repo root .env after install.
# ECC enhancement toggle: set WORKFLOW_ECC_ENHANCEMENTS=on|off in repo root .env after install.
# Runtime toggles (set in .env): WORKFLOW_ORCH_REVIEW=on|off, WORKFLOW_AUTO_CONTEXT=on|off, WORKFLOW_AUTO_DETECT_STACK=on|off
# Hook activation: merge the hooks block from hooks/hooks.json into Claude Code's settings.json hooks block.
#   Replace <workflow-root> with actual path, or set WORKFLOW_ROOT env var pointing to this repo.
#
# Idempotent: safe to run repeatedly.
set -euo pipefail

MODE="standard"
REPLACE=""
for arg in "$@"; do
  case "$arg" in
    --minimal) MODE="minimal" ;;
    --full)    MODE="full" ;;
    --smart)   MODE="smart" ;;
    --replace) REPLACE="--replace" ;;
    *)         echo "Unknown arg: $arg"; echo "Usage: $0 [--minimal|--full|--smart] [--replace]"; exit 1 ;;
  esac
done

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
BACKUP_DIR="$CLAUDE_DIR/smartflow-backups"

link_or_copy() {
  local target="$1" link="$2" force="${3:-}"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    echo "  already linked: $link (skip)"; return
  fi
  if [ -e "$link" ] || [ -L "$link" ]; then
    if [ "$force" != "--replace" ]; then
      echo "  exists: $link (skip, safe mode)"; return
    fi
    local name stamp bak
    name="$(basename "$link")"
    stamp="$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    bak="$BACKUP_DIR/$name.$stamp"
    echo "  backup -> $bak"
    mv "$link" "$bak"
  fi
  if ln -s "$target" "$link" 2>/dev/null; then
    echo "  linked: $link"
  else
    echo "  symlink failed, fallback to copy: $link"
    cp -r "$target" "$link"
  fi
}

echo "== SmartFlow Install =="
echo "Repo: $REPO"
echo "Target: $CLAUDE_DIR"
echo "Mode: $MODE"
if [ "$REPLACE" = "--replace" ]; then
  echo "Replace: --replace (take over existing items, backup to $BACKUP_DIR)"
else
  echo "Safe: fill gaps only, existing items untouched"
fi
echo

mkdir -p "$CLAUDE_DIR/skills" "$CLAUDE_DIR/agents" "$CLAUDE_DIR/rules"

# ============================
# 1) skills
# ============================
echo "[1] skills"

# ECC-origin skills installed only in Full or Smart mode
ECC_SKILLS="security-gate security-review gateguard springboot-patterns springboot-security springboot-tdd springboot-verification jpa-patterns java-coding-standards vue-patterns vite-patterns tdd-workflow verification-loop coding-standards e2e-testing ai-regression-testing architecture-decision-records api-design contract-first context-budget strategic-compact deployment-patterns database-migrations git-workflow python-patterns python-testing golang-patterns golang-testing rust-patterns rust-testing kotlin-patterns kotlin-testing kotlin-coroutines-flows cpp-coding-standards cpp-testing dotnet-patterns csharp-testing django-patterns django-tdd django-security django-verification fastapi-patterns react-testing react-performance error-handling santa-method docker-patterns kubernetes-patterns blueprint product-lens hexagonal-architecture production-audit canary-watch frontend-patterns frontend-a11y design-system postgres-patterns mysql-patterns prisma-patterns security-scan swiftui-patterns swift-concurrency-6-2 dart-flutter-patterns laravel-patterns laravel-tdd"

# Smart-only skills (language/framework/advanced — only in Smart mode, not in Full)
SMART_ONLY_SKILLS="python-patterns python-testing golang-patterns golang-testing rust-patterns rust-testing kotlin-patterns kotlin-testing kotlin-coroutines-flows cpp-coding-standards cpp-testing dotnet-patterns csharp-testing django-patterns django-tdd django-security django-verification fastapi-patterns react-testing react-performance error-handling santa-method docker-patterns kubernetes-patterns blueprint product-lens hexagonal-architecture production-audit canary-watch frontend-patterns frontend-a11y design-system postgres-patterns mysql-patterns prisma-patterns security-scan swiftui-patterns swift-concurrency-6-2 dart-flutter-patterns laravel-patterns laravel-tdd"

is_ecc_skill() {
  for ecc in $ECC_SKILLS; do
    [ "$1" = "$ecc" ] && return 0
  done
  return 1
}

is_smart_only_skill() {
  for s in $SMART_ONLY_SKILLS; do
    [ "$1" = "$s" ] && return 0
  done
  return 1
}

for d in "$REPO"/skills/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"

  # Smart mode: install everything
  if [ "$MODE" = "smart" ]; then
    link_or_copy "$d" "$CLAUDE_DIR/skills/$name" "$REPLACE"
    continue
  fi

  # Full mode: install everything
  if [ "$MODE" = "full" ]; then
    link_or_copy "$d" "$CLAUDE_DIR/skills/$name" "$REPLACE"
    continue
  fi

  # Standard/Minimal: skip ECC skills and smart-only skills
  if is_ecc_skill "$name" || is_smart_only_skill "$name"; then
    continue
  fi
  link_or_copy "$d" "$CLAUDE_DIR/skills/$name" "$REPLACE"
done

# ============================
# 2) agents
# ============================
echo "[2] agents"

# Language-specific reviewer agents (only in Smart mode)
SMART_ONLY_AGENTS="cpp-reviewer.md csharp-reviewer.md django-reviewer.md fastapi-reviewer.md flutter-reviewer.md fsharp-reviewer.md go-reviewer.md java-reviewer.md kotlin-reviewer.md php-reviewer.md python-reviewer.md react-reviewer.md rust-reviewer.md swift-reviewer.md typescript-reviewer.md vue-reviewer.md dart-build-resolver.md cpp-build-resolver.md django-build-resolver.md go-build-resolver.md java-build-resolver.md kotlin-build-resolver.md pytorch-build-resolver.md react-build-resolver.md rust-build-resolver.md swift-build-resolver.md"

for a in "$REPO"/agents/*.md; do
  [ -f "$a" ] || continue
  name="$(basename "$a")"

  # Smart mode: install everything
  if [ "$MODE" = "smart" ]; then
    link_or_copy "$a" "$CLAUDE_DIR/agents/$name" "$REPLACE"
    continue
  fi

  # Full mode: install everything
  if [ "$MODE" = "full" ]; then
    link_or_copy "$a" "$CLAUDE_DIR/agents/$name" "$REPLACE"
    continue
  fi

  # Standard/Minimal: skip smart-only agents
  skip=0
  for sa in $SMART_ONLY_AGENTS; do
    [ "$name" = "$sa" ] && skip=1 && break
  done
  [ "$skip" = "1" ] && continue
  link_or_copy "$a" "$CLAUDE_DIR/agents/$name" "$REPLACE"
done

# ============================
# 3) rules
# ============================
echo "[3] rules"
for f in "$REPO"/rules/*.md; do
  [ -f "$f" ] || continue
  link_or_copy "$f" "$CLAUDE_DIR/rules/$(basename "$f")" "$REPLACE"
done

# Full / Smart mode: also install rules/common/ and language/framework rules
if [ "$MODE" = "full" ] || [ "$MODE" = "smart" ]; then
  echo "[3a] rules/common + language/framework rules ($MODE mode)"
  for sub in common vue java typescript web react python cpp csharp dart golang kotlin php rust swift angular arkts fsharp nuxt perl react-native ruby; do
    src_sub="$REPO/rules/$sub"
    [ -d "$src_sub" ] || continue
    dest_sub="$CLAUDE_DIR/rules/$sub"
    mkdir -p "$dest_sub"
    for f in "$src_sub"/*.md; do
      [ -f "$f" ] || continue
      link_or_copy "$f" "$dest_sub/$(basename "$f")" "$REPLACE"
    done
    echo "  rules/$sub linked"
  done
fi

# ============================
# 4) hooks -- Standard / Full / Smart mode
# ============================
if [ "$MODE" != "minimal" ]; then
  echo "[4] hooks ($MODE mode)"

  HOOKS_DIR="$CLAUDE_DIR/hooks"
  mkdir -p "$HOOKS_DIR"

  # Copy hook metadata files
  for f in "$REPO"/hooks/*.json "$REPO"/hooks/*.md; do
    [ -f "$f" ] || continue
    dest="$HOOKS_DIR/$(basename "$f")"
    if [ ! -e "$dest" ] || [ "$REPLACE" = "--replace" ]; then
      cp "$f" "$dest"
      echo "  copied: $dest"
    else
      echo "  exists: $dest (skip)"
    fi
  done

  # Copy memory-persistence subdirectory
  if [ -d "$REPO/hooks/memory-persistence" ]; then
    mem_dest="$HOOKS_DIR/memory-persistence"
    if [ ! -e "$mem_dest" ] || [ "$REPLACE" = "--replace" ]; then
      cp -r "$REPO/hooks/memory-persistence" "$mem_dest"
      echo "  copied: $mem_dest"
    else
      echo "  exists: $mem_dest (skip)"
    fi
  fi

  # Write .env from template
  if [ -f "$REPO/config/env.template" ] && [ ! -f "$REPO/.env" ]; then
    cp "$REPO/config/env.template" "$REPO/.env"
    echo "  .env created from template: $REPO/.env (edit as needed)"
  fi

  echo
  echo "  i Hook activation steps:"
  echo "    1. Merge hooks block from hooks/hooks.json into Claude Code settings.json"
  echo "    2. Replace all <workflow-root> in hooks.json with: $REPO"
  echo "    3. Or set env var: WORKFLOW_ROOT=$REPO then start Claude Code"
  echo "    4. See docs/HOOKS-INTEGRATION.md for details"
fi

# ============================
# 5) config -- all modes
# ============================
echo "[5] config"
if [ -f "$REPO/config/settings.template.json" ]; then
  echo "  reference template: $REPO/config/settings.template.json (merge hooks block into your settings.json)"
fi

# Smart mode: copy decision engine configs to ~/.claude/smartflow/
if [ "$MODE" = "smart" ]; then
  echo "[5a] decision engine configs (Smart mode)"
  SMARTFLOW_CONFIG_DIR="$CLAUDE_DIR/smartflow"
  mkdir -p "$SMARTFLOW_CONFIG_DIR"

  for cfg in phase-agent-matrix.json project-stack-mappings.json; do
    src="$REPO/config/$cfg"
    if [ -f "$src" ]; then
      dest="$SMARTFLOW_CONFIG_DIR/$cfg"
      cp "$src" "$dest"
      echo "  copied: $dest"
    fi
  done
  echo "  i Decision engine configs ready. Smart mode enabled by default."
fi

# ============================
# 6) workflows -- Full / Smart mode
# ============================
if [ "$MODE" = "full" ] || [ "$MODE" = "smart" ]; then
  echo "[6] workflows ($MODE mode)"
  WF_DIR="$CLAUDE_DIR/workflows"
  mkdir -p "$WF_DIR"
  for f in "$REPO"/workflows/*; do
    [ -f "$f" ] || continue
    dest="$WF_DIR/$(basename "$f")"
    if [ ! -e "$dest" ] || [ "$REPLACE" = "--replace" ]; then
      cp "$f" "$dest"
      echo "  copied: $dest"
    else
      echo "  exists: $dest (skip)"
    fi
  done
  echo "  i orch-review workflow ready. Toggle with WORKFLOW_ORCH_REVIEW=on|off"
fi

# ============================
# 7) schemas -- Full / Smart mode
# ============================
if [ "$MODE" = "full" ] || [ "$MODE" = "smart" ]; then
  echo "[7] schemas ($MODE mode)"
  SCHEMA_DIR="$CLAUDE_DIR/schemas"
  mkdir -p "$SCHEMA_DIR"
  for f in "$REPO"/schemas/*.json; do
    [ -f "$f" ] || continue
    dest="$SCHEMA_DIR/$(basename "$f")"
    if [ ! -e "$dest" ] || [ "$REPLACE" = "--replace" ]; then
      cp "$f" "$dest"
      echo "  copied: $dest"
    else
      echo "  exists: $dest (skip)"
    fi
  done
fi

# ============================
# 8) contexts -- Full / Smart mode
# ============================
if [ "$MODE" = "full" ] || [ "$MODE" = "smart" ]; then
  echo "[8] contexts ($MODE mode)"
  CTX_DIR="$CLAUDE_DIR/contexts"
  mkdir -p "$CTX_DIR"
  for f in "$REPO"/contexts/*.md; do
    [ -f "$f" ] || continue
    dest="$CTX_DIR/$(basename "$f")"
    if [ ! -e "$dest" ] || [ "$REPLACE" = "--replace" ]; then
      cp "$f" "$dest"
      echo "  copied: $dest"
    else
      echo "  exists: $dest (skip)"
    fi
  done
  echo "  i Behavioral context profiles (research/dev/review) installed. Toggle with WORKFLOW_AUTO_CONTEXT=on|off"
fi

# ============================
# Dependency check
# ============================
echo
echo "== Dependency Check =="
check_cmd() { command -v "$1" >/dev/null 2>&1; }

all_ok=true
for c in codegraph node npm git; do
  if check_cmd "$c"; then
    echo "  OK $c"
  else
    echo "  !! $c not found"
    all_ok=false
  fi
done

if check_cmd openspec || check_cmd opsx; then
  echo "  OK openspec"
else
  echo "  !! openspec not found (npm i -g @fission-ai/openspec@latest)"
  all_ok=false
fi

if [ -d "$CLAUDE_DIR/plugins/marketplaces/understand-anything" ]; then
  echo "  OK UA (understand-anything) plugin installed"
else
  echo "  -- UA plugin not detected (install from Claude Code plugin marketplace)"
fi

echo
if $all_ok; then
  echo "All dependencies satisfied. Install complete ($MODE mode)."
  if [ "$MODE" = "smart" ]; then
    echo "SmartFlow dual-mode ready! Trigger with 'smart flow' or describe a feature request."
    echo "  Base mode = fixed 9-phase pipeline"
    echo "  Smart mode = decision-engine-driven adaptive pipeline with language-aware agent selection"
  else
    echo "Quick start: type a feature request or '/smart-flow' in Claude Code to trigger the full pipeline."
  fi
  echo "  Tip: re-run with --smart for the full adaptive pipeline with all language agents/skills"
else
  echo "Some dependencies missing. Install them and re-run this script."
fi