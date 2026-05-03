# Phase 9 Research — ICT Advanced Sessions (Silver Bullet)

**Date:** 2026-05-02  
**Scope:** Gate temporal Silver Bullet (London/AM/PM) sem alterar estratégia base SMC/ICT

## Objective

Responder: o que precisa ser verdadeiro para planejar a Fase 9 com baixo risco de regressão no pipeline atual (HTF→MTF→LTF→FSM→Execução).

## Findings

### 1) Pontos de extensão naturais no código

- `Config.mqh` já centraliza inputs de sessão e é o ponto correto para adicionar `InpSB*` (D-01, D-02).
- `SessionFilter.mqh` já implementa parsing `HH:MM` e cálculo de janela temporal; pode receber função dedicada Silver Bullet sem criar nova dependência.
- `FilterManager.mqh` já agrega filtros operacionais; Silver Bullet deve entrar como gate adicional (D-05).
- `SignalOrchestrator.mqh` já possui estado `STATE_BLOCKED_WAITING_FILTER`; este estado comporta o bloqueio por janela (D-03, D-04, D-06, D-08).
- `SmartMoney_EA.mq5` é o ponto de wiring por símbolo em `OnTick`.
- `ExecutionEngine.mqh` é o último gate técnico; adequado para reforço do limite 1 execução por símbolo/janela (D-07).

### 2) Restrições técnicas relevantes

- Loop `OnTick` precisa permanecer barato; evitar cálculos pesados por tick (CONVENTIONS: `IsNewBar`, eficiência).
- Projeto já opera com contexto por símbolo (fase 8); qualquer controle de execução por janela deve ser por símbolo, não global.
- Fluxo atual passa `blocked` como booleano para orquestrador; é possível integrar Silver Bullet sem refatoração ampla de FSM.

### 3) Riscos e mitigação

- **Risco:** janela em formato inválido causar falso bloqueio/liberação.  
  **Mitigação:** validar estritamente `HH:MM`, intervalo de 60 min e suporte a janela desativada por input vazio.
- **Risco:** regressão em filtros existentes.  
  **Mitigação:** manter ordem de avaliação e semântica atual; Silver Bullet só adiciona gate.
- **Risco:** overtrading dentro da mesma janela.  
  **Mitigação:** mapear chave `{symbol + window_id + trading_day}` e bloquear segunda execução.

## Recommended Implementation Shape

1. **Contratos de janela em Config/SessionFilter** (inputs + parsing/validação/avaliação).
2. **Gate operacional no FilterManager** (resultado unificado dos filtros + Silver Bullet).
3. **Wiring FSM/EA/Execução** (bloqueio por janela, invalidação no fechamento e limite de 1 execução por símbolo/janela).

## Non-Goals Confirmed

- Sem DST avançado por calendário externo.
- Sem múltiplas entradas por janela.
- Sem analytics comparativos por janela no dashboard.

## Validation Notes for Planning

- Como não há suíte automatizada MQL5 no repositório, verificações automatizadas do plano devem usar comandos determinísticos de lint textual (ex.: `rg`) + build local MT5 quando disponível.
- Os planos devem incluir critérios grepáveis para cada decisão D-01..D-08.
