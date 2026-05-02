# Phase 7: Hardening, Backtest e Entrega Final - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Realizar o hardening completo do EA: implementar tratamento de erros de execução (broker), sistema de persistência e recuperação de estado (crash recovery), localização total da interface para Português, e validação rigorosa em múltiplos pares (EURUSD, GBPUSD, XAUUSD) com 6 a 12 meses de histórico. O foco é estabilidade, segurança e polimento final da v1.0, sem adição de novos conceitos analíticos.

</domain>

<decisions>
## Implementation Decisions

### Resiliência na Execução (Tratamento de Erros)
- **D-01 (Margem Insuficiente):** Se a ordem falhar por falta de margem, o EA tentará recalcular o lote uma única vez respeitando o lote mínimo. Se falhar novamente, o setup é bloqueado, um alerta é exibido no painel e o erro é registrado no log.
- **D-02 (Erros Críticos):** Para erros como `Invalid Stops`, `Invalid Volume`, `Requote`, `Off Quotes` ou mercado fechado, o EA cancelará a execução do setup atual, registrará o motivo e exibirá um alerta visual discreto no dashboard. Sem loops de repetição.

### Persistência e Recuperação (Crash Recovery)
- **D-03 (Estado a Persistir):** O EA deve salvar em variáveis globais (GlobalVariables) ou arquivo local: ticket da posição, direção, entrada, SL/TP, estado da FSM, POI ativo e validade do setup.
- **D-04 (Recuperação ao Iniciar):** 
    - Se houver posição aberta: retomar apenas a lógica de gestão (SL/TP/Parcial).
    - Se houver setup pendente: revalidar condições analíticas antes de qualquer execução. Setup expirado ou inválido será descartado.

### UX e Polimento (v1.0 Localizada)
- **D-05 (Localização):** Padronizar descrições de inputs e labels do painel para Português. Nomes de variáveis internas permanecem em Inglês. Logs podem ser bilíngues para facilitar depuração.
- **D-06 (Modo Performance):** Implementar input `ModoPerformanceBacktest`. Quando ativo, o EA desabilita desenhos complexos, remove objetos desnecessários e limita o logging ao essencial para acelerar backtests e otimizações.

### Protocolo de Validação
- **D-07 (Pares e Tempo):** Validação obrigatória em EURUSD, GBPUSD e XAUUSD. Mínimo de 6 meses de histórico (ideal 12 meses).
- **D-08 (Checklist v1.0):** Garantir que todos os 56 requisitos sejam validados no Strategy Tester, incluindo filtros de sessão, spread e notícias, além da recuperação de estado.

### the agent's Discretion
- Escolha entre `GlobalVariableSet` ou escrita em arquivo `.bin` para persistência (recomenda-se GlobalVariables para rapidez ou arquivo para maior complexidade).
- Design exato das mensagens de erro no dashboard (discreto).
- Estrutura exata do Checklist de Entrega final no `walkthrough.md`.

</decisions>

<specifics>
## Specific Ideas

- "O objetivo é entregar uma v1.0 estável, testável e segura."
- "Nada de adicionar conceito novo de ICT/SMC nesta fase."
- "Modo Performance deve ser o 'turbo' para otimização de parâmetros."

</specifics>

<canonical_refs>
## Canonical References

### Requisitos e Roadmap
- `.planning/ROADMAP.md` — Fase 7: Hardening e Backtest.
- `.planning/REQUIREMENTS.md` — Lista completa de 56 requisitos v1.
- `.planning/PROJECT.md` — Core Value e restrições da v1.0.

### Código e APIs
- `MQL5/Experts/SmartMoney_EA.mq5` — Ponto de entrada do EA.
- `MQL5/Include/SmartMoney/Trade/TradeHandler.mqh` — Local sugerido para D-01/D-02.
- `MQL5/Include/SmartMoney/Core/Persistence.mqh` — [NEW] Local para lógica de D-03/D-04.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `CVisualManager`: Será modificado para suportar o `ModoPerformanceBacktest`.
- `CSignalOrchestrator`: Deve ser estendido para suportar salvamento/carregamento de estado.
- `CUIHandler`: Atualizar para exibir alertas de erro de execução.

### Integration Points
- `OnInit()`: Onde a recuperação de estado (`D-04`) deve ocorrer.
- `OnTick()`: Onde o monitoramento de erros de execução será integrado.
- `OnDeinit()`: Ponto ideal para salvar o estado atual de setups pendentes.

</code_context>

<deferred>
## Deferred Ideas

- Novas estratégias ICT (Breaker Blocks v2, Silver Bullet, etc.) — Reservado para v2.0.
- Dashboards externos (Web/HTML).
- Integração avançada com Telegram.

</deferred>

---

*Phase: 07-hardening-backtest-e-entrega-final*
*Context gathered: 2026-05-02*
