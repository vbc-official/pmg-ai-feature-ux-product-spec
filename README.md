# Specifying Probabilistic AI Features, Latency Budgets, and Fallbacks (Đặc tả sản phẩm cho tính năng AI xác suất, ngân sách độ trễ và phương án dự phòng)

> **Category / Danh mục:** Product Management & Agile | **Repository:** `vbc-official/pmg-ai-feature-ux-product-spec` | **License:** MIT

- **EN:** Authors specialized product specifications for LLM and ML-powered features, defining probabilistic quality thresholds, evaluation datasets, streaming latency budgets, cost/token ceilings, confidence UX, and deterministic fallbacks.
- **VI:** **Đặc tả sản phẩm cho tính năng AI xác suất, ngân sách độ trễ và phương án dự phòng** - Viết đặc tả sản phẩm chuyên biệt cho tính năng LLM và ML, quy định ngưỡng chất lượng xác suất, tập dữ liệu đánh giá, ngân sách độ trễ streaming, trần chi phí token, UX độ tin cậy và fallback tất định.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Specifying Probabilistic AI Features, Latency Budgets, and Fallbacks** (**Đặc tả sản phẩm cho tính năng AI xác suất, ngân sách độ trễ và phương án dự phòng**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Designing a new AI/LLM feature (copilot, RAG search, auto-classification, summarization, agentic workflow).
- Converting a promising AI prototype into a reliable, cost-bounded production product spec.
- Defining how the UI handles hallucinations, low-confidence outputs, refusals, and model timeouts.
- Setting up offline golden evaluation sets and online human-feedback loops before launch.

**Sample Prompts (EN / VI):**
- *"Use `pmg-ai-feature-ux-product-spec` to execute Specifying Probabilistic AI Features, Latency Budgets, and Fallbacks for my current project."*
- *"Áp dụng skill `pmg-ai-feature-ux-product-spec` (Đặc tả sản phẩm cho tính năng AI xác suất, ngân sách độ trễ và phương án dự phòng) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Specifying Probabilistic AI Features, Latency Budgets, and Fallbacks."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- AI features are probabilistic, not deterministic: specify acceptable precision/recall and error UX instead of assuming 100% accuracy.
- Design for perceived latency: stream tokens, show progressive intermediate steps, and enforce strict timeout budgets.
- Always pair AI automation with human-in-the-loop verification (citations, edit-before-apply, 1-click undo) for high-stakes actions.
- Build deterministic fallbacks and cost/rate-limit guardrails so model outages or prompt abuse never crash the core product.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **AI Task & User Stakes** | What the model does (generate, extract, classify, route) and the cost of an error (low UX annoyance vs. financial/legal harm). |
| **Context & Data Sources** | Inputs passed to the model (user prompt, retrieved docs/RAG, structured DB records) and privacy/PII rules. |
| **Latency, Cost & Model Constraints** | Target TTFT (Time-to-First-Token), total p95 latency budget, max cost per request/user, and approved model providers. |
| **Evaluation Baseline** | Minimum quality bar (e.g., >= 90% groundedness, < 2% hallucination rate) on a golden test set. |

**Sample JSON Payload (`input.json`):**
```json
{
  "AI Task & User Stakes": "<What the model does (generate, extract, classify>",
  "Context & Data Sources": "<Inputs passed to the model (user prompt, retriev>",
  "Latency, Cost & Model Constraints": "<Target TTFT (Time-to-First-Token), total p95 lat>",
  "Evaluation Baseline": "<Minimum quality bar (e.g., >= 90% groundedness, >"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Assess Risk Tier and Human-in-the-Loop Level
  - Classify the feature by blast radius: Assistive Draft (user reviews before saving), Semi-Autonomous (reversible with 1-click undo), or Autonomous (requires strict confidence threshold + audit log).
  - Require explicit user confirmation before any AI action that mutates external state, sends messages, or spends money.

### Step 2: Specify Quality Metrics and Golden Eval Set
  - Define 3 to 4 task-specific eval metrics: Groundedness/Citation accuracy, Format validity (JSON schema), Refusal precision, and Task success rate.
  - Require a curated Golden Dataset (50 to 200 representative + adversarial cases) that must pass CI evals before prompt/model changes ship.

### Step 3: Set Latency, Token, and Cost Budgets
  - Specify target Time-to-First-Token (e.g., <= 800ms), total completion p95 (e.g., <= 6s), and hard timeout cutoff.
  - Define per-request token limits, user rate limits, and unit-economics cost ceiling per active user/month.

### Step 4: Design Confidence UX, Grounding, and Fallbacks
  - Specify how outputs show source citations, confidence indicators, and inline edit/regenerate/thumbs-down controls.
  - Define deterministic fallback behavior on timeout, 429 rate-limit, empty retrieval, or safety refusal (e.g., fall back to keyword search or manual form).

### Step 5: Define Safety, Privacy, and Post-Launch Monitoring
  - Specify PII redaction, prompt-injection boundaries, and whether user data is excluded from model training.
  - Instrument online signals: Accept/Apply rate, Edit-distance rate, Undo rate, Thumbs-down reasons, and Token Cost per Task.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Human-Control Rule: High-stakes AI outputs (emails sent externally, billing, code/data deletion) must default to Draft/Preview mode, never silent auto-execute.
- Eval Gate Rule: No prompt, RAG chunking, or model version change ships to production without passing the Golden Eval Set regression threshold.
- Graceful Degradation Rule: If the LLM endpoint fails or exceeds timeout, the user must still be able to complete the core workflow manually.
- Cost Guardrail: `Unit Cost per Successful Task = (Input + Output Token Cost + Embedding/Retrieval Cost) / Task Completion Rate` must stay within tier margin.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Shipping a demo-driven prompt with zero offline eval set, making quality regressions invisible until users complain.
- [!] Blocking the UI with a 12-second spinner instead of streaming or progressive loading.
- [!] Letting the AI fabricate answers when RAG retrieval returns empty results instead of admitting 'No matching source found'.
- [!] Ignoring unit economics until a power user burns $50/month of inference on a $15/month plan.

### Verification Checklist
- [ ] AI Product Spec with Risk Tier, Human-in-the-Loop UX, and explicit Non-Goals.
- [ ] Latency (TTFT, p95, timeout) and Cost/Rate-Limit budget table.
- [ ] Golden Eval Set criteria (50-200 cases) and production acceptance thresholds.
- [ ] Deterministic fallback matrix covering timeout, empty retrieval, refusal, and low-confidence states.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/pmg-ai-feature-ux-product-spec.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\pmg-ai-feature-ux-product-spec` (Windows) or `~/.gemini/config/plugins/pmg-ai-feature-ux-product-spec` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/pmg-ai-feature-ux-product-spec/` into `.agents/skills/pmg-ai-feature-ux-product-spec` or `.claude/skills/pmg-ai-feature-ux-product-spec`.

### Repository Layout / Cấu trúc tệp
```text
pmg-ai-feature-ux-product-spec/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/pmg-ai-feature-ux-product-spec/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
