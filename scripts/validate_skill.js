#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
