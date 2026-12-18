#!/usr/bin/env python3
"""Python runner and input validator for pmg-ai-feature-ux-product-spec."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "275",
  "slug": "pmg-ai-feature-ux-product-spec",
  "title": "Specifying Probabilistic AI Features, Latency Budgets, and Fallbacks",
  "description": "Authors specialized product specifications for LLM and ML-powered features, defining probabilistic quality thresholds, evaluation datasets, streaming latency budgets, cost/token ceilings, confidence UX, and deterministic fallbacks.",
  "category": "Product Management & Agile",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "AI Task & User Stakes",
      "detail": "What the model does (generate, extract, classify, route) and the cost of an error (low UX annoyance vs. financial/legal harm)."
    },
    {
      "field": "Context & Data Sources",
      "detail": "Inputs passed to the model (user prompt, retrieved docs/RAG, structured DB records) and privacy/PII rules."
    },
    {
      "field": "Latency, Cost & Model Constraints",
      "detail": "Target TTFT (Time-to-First-Token), total p95 latency budget, max cost per request/user, and approved model providers."
    },
    {
      "field": "Evaluation Baseline",
      "detail": "Minimum quality bar (e.g., >= 90% groundedness, < 2% hallucination rate) on a golden test set."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Assess Risk Tier and Human-in-the-Loop Level",
      "actions": [
        "Classify the feature by blast radius: Assistive Draft (user reviews before saving), Semi-Autonomous (reversible with 1-click undo), or Autonomous (requires strict confidence threshold + audit log).",
        "Require explicit user confirmation before any AI action that mutates external state, sends messages, or spends money."
      ]
    },
    {
      "stepTitle": "Specify Quality Metrics and Golden Eval Set",
      "actions": [
        "Define 3 to 4 task-specific eval metrics: Groundedness/Citation accuracy, Format validity (JSON schema), Refusal precision, and Task success rate.",
        "Require a curated Golden Dataset (50 to 200 representative + adversarial cases) that must pass CI evals before prompt/model changes ship."
      ]
    },
    {
      "stepTitle": "Set Latency, Token, and Cost Budgets",
      "actions": [
        "Specify target Time-to-First-Token (e.g., <= 800ms), total completion p95 (e.g., <= 6s), and hard timeout cutoff.",
        "Define per-request token limits, user rate limits, and unit-economics cost ceiling per active user/month."
      ]
    },
    {
      "stepTitle": "Design Confidence UX, Grounding, and Fallbacks",
      "actions": [
        "Specify how outputs show source citations, confidence indicators, and inline edit/regenerate/thumbs-down controls.",
        "Define deterministic fallback behavior on timeout, 429 rate-limit, empty retrieval, or safety refusal (e.g., fall back to keyword search or manual form)."
      ]
    },
    {
      "stepTitle": "Define Safety, Privacy, and Post-Launch Monitoring",
      "actions": [
        "Specify PII redaction, prompt-injection boundaries, and whether user data is excluded from model training.",
        "Instrument online signals: Accept/Apply rate, Edit-distance rate, Undo rate, Thumbs-down reasons, and Token Cost per Task."
      ]
    }
  ],
  "rules": [
    "Human-Control Rule: High-stakes AI outputs (emails sent externally, billing, code/data deletion) must default to Draft/Preview mode, never silent auto-execute.",
    "Eval Gate Rule: No prompt, RAG chunking, or model version change ships to production without passing the Golden Eval Set regression threshold.",
    "Graceful Degradation Rule: If the LLM endpoint fails or exceeds timeout, the user must still be able to complete the core workflow manually.",
    "Cost Guardrail: `Unit Cost per Successful Task = (Input + Output Token Cost + Embedding/Retrieval Cost) / Task Completion Rate` must stay within tier margin."
  ],
  "pitfalls": [
    "Shipping a demo-driven prompt with zero offline eval set, making quality regressions invisible until users complain.",
    "Blocking the UI with a 12-second spinner instead of streaming or progressive loading.",
    "Letting the AI fabricate answers when RAG retrieval returns empty results instead of admitting 'No matching source found'.",
    "Ignoring unit economics until a power user burns $50/month of inference on a $15/month plan."
  ],
  "checklist": [
    "AI Product Spec with Risk Tier, Human-in-the-Loop UX, and explicit Non-Goals.",
    "Latency (TTFT, p95, timeout) and Cost/Rate-Limit budget table.",
    "Golden Eval Set criteria (50-200 cases) and production acceptance thresholds.",
    "Deterministic fallback matrix covering timeout, empty retrieval, refusal, and low-confidence states."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
