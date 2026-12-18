<#
.SYNOPSIS
PowerShell runner for standalone skill repository pmg-ai-feature-ux-product-spec.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/pmg-ai-feature-ux-product-spec'
)

$ErrorActionPreference = 'Stop'
$SkillId = '275'
$SkillSlug = 'pmg-ai-feature-ux-product-spec'
$RepoUrl = 'https://github.com/vbc-official/pmg-ai-feature-ux-product-spec.git'

$RequiredInputs = @(
    @{ Field = 'AI Task & User Stakes'; Detail = 'What the model does (generate, extract, classify, route) and the cost of an error (low UX annoyance vs. financial/legal harm).' },
    @{ Field = 'Context & Data Sources'; Detail = 'Inputs passed to the model (user prompt, retrieved docs/RAG, structured DB records) and privacy/PII rules.' },
    @{ Field = 'Latency, Cost & Model Constraints'; Detail = 'Target TTFT (Time-to-First-Token), total p95 latency budget, max cost per request/user, and approved model providers.' },
    @{ Field = 'Evaluation Baseline'; Detail = 'Minimum quality bar (e.g., >= 90% groundedness, < 2% hallucination rate) on a golden test set.' }
)
$Checklist = @(
    'AI Product Spec with Risk Tier, Human-in-the-Loop UX, and explicit Non-Goals.',
    'Latency (TTFT, p95, timeout) and Cost/Rate-Limit budget table.',
    'Golden Eval Set criteria (50-200 cases) and production acceptance thresholds.',
    'Deterministic fallback matrix covering timeout, empty retrieval, refusal, and low-confidence states.'
)

$WorkflowSteps = @(
    @{ Step = 'Assess Risk Tier and Human-in-the-Loop Level'; Actions = @('Classify the feature by blast radius: Assistive Draft (user reviews before saving), Semi-Autonomous (reversible with 1-click undo), or Autonomous (requires strict confidence threshold + audit log).', 'Require explicit user confirmation before any AI action that mutates external state, sends messages, or spends money.') },
    @{ Step = 'Specify Quality Metrics and Golden Eval Set'; Actions = @('Define 3 to 4 task-specific eval metrics: Groundedness/Citation accuracy, Format validity (JSON schema), Refusal precision, and Task success rate.', 'Require a curated Golden Dataset (50 to 200 representative + adversarial cases) that must pass CI evals before prompt/model changes ship.') },
    @{ Step = 'Set Latency, Token, and Cost Budgets'; Actions = @('Specify target Time-to-First-Token (e.g., <= 800ms), total completion p95 (e.g., <= 6s), and hard timeout cutoff.', 'Define per-request token limits, user rate limits, and unit-economics cost ceiling per active user/month.') },
    @{ Step = 'Design Confidence UX, Grounding, and Fallbacks'; Actions = @('Specify how outputs show source citations, confidence indicators, and inline edit/regenerate/thumbs-down controls.', 'Define deterministic fallback behavior on timeout, 429 rate-limit, empty retrieval, or safety refusal (e.g., fall back to keyword search or manual form).') },
    @{ Step = 'Define Safety, Privacy, and Post-Launch Monitoring'; Actions = @('Specify PII redaction, prompt-injection boundaries, and whether user data is excluded from model training.', 'Instrument online signals: Accept/Apply rate, Edit-distance rate, Undo rate, Thumbs-down reasons, and Token Cost per Task.') }
)
$Rules = @(
    'Human-Control Rule: High-stakes AI outputs (emails sent externally, billing, code/data deletion) must default to Draft/Preview mode, never silent auto-execute.',
    'Eval Gate Rule: No prompt, RAG chunking, or model version change ships to production without passing the Golden Eval Set regression threshold.',
    'Graceful Degradation Rule: If the LLM endpoint fails or exceeds timeout, the user must still be able to complete the core workflow manually.',
    'Cost Guardrail: `Unit Cost per Successful Task = (Input + Output Token Cost + Embedding/Retrieval Cost) / Task Completion Rate` must stay within tier margin.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Specifying Probabilistic AI Features, Latency Budgets, and Fallbacks'
            Category = 'Product Management & Agile'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
