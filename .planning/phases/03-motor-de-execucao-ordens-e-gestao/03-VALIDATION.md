---
phase: 3
slug: motor-de-execucao-ordens-e-gestao
status: draft
nyquist_compliant: true
wave_0_complete: false
created: 2026-05-02
---

# Phase 3 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | MQL5 Script Testing |
| **Config file** | none |
| **Quick run command** | `metaeditor.exe /compile:MQL5\Scripts\SmartMoney\TestExecution.mq5` |
| **Full suite command** | Strategy Tester (Manual) |
| **Estimated runtime** | ~10 seconds |

---

## Sampling Rate

- **After every task commit:** Run compilation check of modified files.
- **After every plan wave:** Run `TestExecution.mq5` compilation and (if possible) execution in a demo account or Strategy Tester.
- **Before `/gsd-verify-work`:** All components must compile without errors or warnings.
- **Max feedback latency:** 15 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 3-01-01 | 01 | 1 | EXEC-01 | T-3-01 | N/A | compile | `metaeditor.exe /compile:MQL5\Include\SmartMoney\Trade\RiskManager.mqh` | ❌ W0 | ⬜ pending |
| 3-02-01 | 02 | 2 | EXEC-02 | T-3-02 | N/A | compile | `metaeditor.exe /compile:MQL5\Include\SmartMoney\Trade\ExecutionEngine.mqh` | ❌ W0 | ⬜ pending |
| 3-03-01 | 03 | 3 | EXEC-03, 04 | T-3-03 | N/A | compile | `metaeditor.exe /compile:MQL5\Include\SmartMoney\Trade\PositionManager.mqh` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `MQL5\Scripts\SmartMoney\TestExecution.mq5` — stubs for testing execution classes.
- [ ] `MQL5\Include\SmartMoney\Trade\RiskManager.mqh` — class definition.
- [ ] `MQL5\Include\SmartMoney\Trade\ExecutionEngine.mqh` — class definition.
- [ ] `MQL5\Include\SmartMoney\Trade\PositionManager.mqh` — class definition.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Abertura de ordens Limit | EXEC-02 | Requer conexão com servidor | Abrir EA no Strategy Tester, aguardar setup e verificar se ordem Limit é colocada no preço correto. |
| Fechamento Parcial (1:1) | EXEC-03 | Requer execução em tempo real | No Strategy Tester, verificar se a posição é reduzida em 50% quando o lucro atinge a distância do SL. |
| Break Even automático | EXEC-04 | Requer execução em tempo real | No Strategy Tester, verificar se o SL é movido para o preço de entrada após o TP parcial. |
| Detecção Hedge/Netting | EXEC-09 | Depende do tipo de conta logada | Testar em conta Hedge e depois em conta Netting (demo) e verificar logs. |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 15s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
