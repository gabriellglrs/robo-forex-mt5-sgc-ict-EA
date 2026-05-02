# Discussion Log: Phase 07 — Hardening, Backtest e Entrega Final

**Date:** 2026-05-02
**Phase:** 07

## Discussion Areas

### 1. Resiliência na Execução
- **Options Presented:** 
    - A) Retry multiple times.
    - B) Recalculate once for margin, then block. (Selected)
- **User Selection:** B — Recalcular uma única vez para margem, bloquear para outros erros (Invalid Stops, etc.).
- **Notes:** Foco em não entrar em loop e manter o log limpo.

### 2. Persistência e Recuperação
- **Options Presented:** 
    - A) Minimal (only trades).
    - B) Full state (trade + setup context). (Selected)
- **User Selection:** B — Salvar estado do setup, POI, validade e tickets. Retomar gestão ou revalidar setup ao reiniciar.

### 3. Polimento e UX
- **User Instructions:** 
    - Padronizar tudo para Português (Inputs e Painel).
    - Criar `ModoPerformanceBacktest` para acelerar testes desativando visuais.

### 4. Protocolo de Backtest
- **Target Assets:** EURUSD, GBPUSD, XAUUSD.
- **Period:** 6-12 meses.
- **Goal:** Estabilidade total.

## Deferred Ideas
- Nenhum conceito novo de ICT/SMC para a v1.0.

## the agent's Discretion Items
- Implementação técnica da persistência (GlobalVars vs Files).
- Estilo visual dos alertas de erro no dashboard.
