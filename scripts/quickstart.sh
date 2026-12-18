#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="275"
SKILL_SLUG="pmg-ai-feature-ux-product-spec"
REPO_URL="https://github.com/vbc-official/pmg-ai-feature-ux-product-spec.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "AI Task & User Stakes" "What the model does (generate, extract, classify, route) and the cost of an error (low UX annoyance vs. financial/legal harm)."
  printf '  - %s: %s\n' "Context & Data Sources" "Inputs passed to the model (user prompt, retrieved docs/RAG, structured DB records) and privacy/PII rules."
  printf '  - %s: %s\n' "Latency, Cost & Model Constraints" "Target TTFT (Time-to-First-Token), total p95 latency budget, max cost per request/user, and approved model providers."
  printf '  - %s: %s\n' "Evaluation Baseline" "Minimum quality bar (e.g., >= 90% groundedness, < 2% hallucination rate) on a golden test set."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] AI Product Spec with Risk Tier, Human-in-the-Loop UX, and explicit Non-Goals."
  printf '%s\n' "2. [ ] Latency (TTFT, p95, timeout) and Cost/Rate-Limit budget table."
  printf '%s\n' "3. [ ] Golden Eval Set criteria (50-200 cases) and production acceptance thresholds."
  printf '%s\n' "4. [ ] Deterministic fallback matrix covering timeout, empty retrieval, refusal, and low-confidence states."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
