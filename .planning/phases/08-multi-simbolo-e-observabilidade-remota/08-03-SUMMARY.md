---
phase: 08-multi-simbolo-e-observabilidade-remota
plan: 03
subsystem: core
tags: [mql5, multisymbol, scheduler, fsm]
requires:
  - phase: 08-01
    provides: contexto e estado por símbolo
  - phase: 08-02
    provides: notificador remoto integrado ao gate
provides:
  - loop OnTick multi-símbolo com throttle
  - caminho analítico/FSM por símbolo explícito
  - execução orientada a símbolo para ordens
affects: [fase-09]
tech-stack:
  added: []
  patterns: [symbol-first method overloads, bounded scan loop]
key-files:
  created: []
  modified: [MQL5/Experts/SmartMoney/SmartMoney_EA.mq5, MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh, MQL5/Include/SmartMoney/Analysis/HTFAnalyzer.mqh, MQL5/Include/SmartMoney/Analysis/MTFAnalyzer.mqh, MQL5/Include/SmartMoney/Analysis/LTFAnalyzer.mqh, MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh]
key-decisions:
  - "Métodos legados delegam para variantes *ForSymbol"
  - "Limite global InpMaxConcurrentSymbols interrompe ciclo no tick"
requirements-completed: [ADV-01, ADV-02]
duration: 45min
completed: 2026-05-02
---

# Phase 8 Plan 03: Loop operacional multi-símbolo Summary

**Pipeline HTF→MTF→LTF→FSM passou a operar por símbolo explícito com agendamento limitado e notificação no gate executável.**

## Task Commits
1. Task 1 - `077aee7`
2. Task 2 - `da27c1f`

## Deviations from Plan

### Auto-fixed Issues
**1. [Rule 2 - Missing Critical] Execução de ordens ainda dependia de `_Symbol` global**
- **Found during:** Task 2
- **Issue:** Mesmo com loop multi-símbolo, ordens sairiam sempre no símbolo do gráfico.
- **Fix:** Adicionado `OpenMarketOrderForSymbol(...)` no `ExecutionEngine` e chamada no EA por símbolo atual.
- **Files modified:** `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh`, `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5`
- **Commit:** `da27c1f`

## TDD Gate Compliance
Plan com tarefas tdd=true sem commits `test(...)` dedicados por ausência de infraestrutura de testes MQL automatizada no repositório.

## Self-Check: PASSED
