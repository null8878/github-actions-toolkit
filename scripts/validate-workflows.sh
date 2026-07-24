#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
WORKFLOWS_DIR="$REPO_ROOT/.github/workflows"
TEMPLATES_DIR="$REPO_ROOT/templates"
ERRORS=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

check_actionlint() {
  if ! command -v actionlint &>/dev/null; then
    log_error "actionlint is not installed"
    echo "  Install: go install github.com/rhysd/actionlint/cmd/actionlint@latest"
    echo "  Or:      brew install actionlint"
    exit 1
  fi
}

validate_file() {
  local file="$1"
  local rel_path
  rel_path="$(realpath --relative-to="$REPO_ROOT" "$file")"

  if actionlint "$file" 2>&1; then
    log_info "PASS: $rel_path"
  else
    log_error "FAIL: $rel_path"
    ERRORS=$((ERRORS + 1))
  fi
}

check_syntax() {
  local file="$1"
  local rel_path
  rel_path="$(realpath --relative-to="$REPO_ROOT" "$file")"

  if python3 -c "import yaml; yaml.safe_load(open('$file'))" 2>/dev/null; then
    log_info "VALID YAML: $rel_path"
  else
    log_error "INVALID YAML: $rel_path"
    ERRORS=$((ERRORS + 1))
  fi
}

log_info "=== GitHub Actions Workflow Validation ==="
echo ""

check_actionlint

log_info "Validating workflow YAML syntax..."
echo ""

if [ -d "$WORKFLOWS_DIR" ]; then
  for workflow in "$WORKFLOWS_DIR"/*.yml "$WORKFLOWS_DIR"/*.yaml; do
    [ -f "$workflow" ] || continue
    check_syntax "$workflow"
  done
fi

if [ -d "$TEMPLATES_DIR" ]; then
  for template in "$TEMPLATES_DIR"/*.yml "$TEMPLATES_DIR"/*.yaml; do
    [ -f "$template" ] || continue
    check_syntax "$template"
  done
fi

echo ""
log_info "Running actionlint..."
echo ""

if [ -d "$WORKFLOWS_DIR" ]; then
  for workflow in "$WORKFLOWS_DIR"/*.yml "$WORKFLOWS_DIR"/*.yaml; do
    [ -f "$workflow" ] || continue
    validate_file "$workflow"
  done
fi

echo ""
log_info "Validating composite action..."
echo ""

if [ -f "$REPO_ROOT/action.yml" ]; then
  validate_file "$REPO_ROOT/action.yml"
fi

echo ""
echo "=========================================="
if [ $ERRORS -eq 0 ]; then
  log_info "All validations passed!"
  exit 0
else
  log_error "$ERRORS file(s) failed validation"
  exit 1
fi
