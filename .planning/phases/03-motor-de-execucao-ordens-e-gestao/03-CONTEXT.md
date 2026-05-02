# Phase 3: Motor de Execução (Ordens e Gestão) - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Esta fase foca exclusivamente na infraestrutura de negociação e gestão de ordens do SmartMoney_EA. O objetivo é transformar sinais teóricos em ordens reais no MetaTrader 5, garantindo precisão no cálculo de risco e robustez na gestão de posições (parciais, Break Even e Trailing Stop).

</domain>

<decisions>
## Implementation Decisions

### Cálculo de Risco e Lote
- O risco deve ser calculado dinamicamente com base no capital da conta (Balanço ou Equity, configurável, padrão Balanço).
- A distância entre o preço de entrada e o SL (Stop Loss) define o lote final, respeitando os limites do símbolo (min/max/step).
- Se o lote calculado for menor que o `SYMBOL_VOLUME_MIN`, a operação não deve ser aberta.

### Mecanismo de Entrada
- Suporte a ordens **Limit** (preferencial para POIs como OB/FVG) e ordens a **Mercado** (para confirmações imediatas como MSS).
- Toda ordem deve obrigatoriamente ter Magic Number único e comentário descritivo do setup.

### Gestão de Posição (Protocolo Operacional)
- **TP Parcial**: Fechamento automático de 50% do volume ao atingir 1:1 de Risk-Reward (RR).
- **Break Even**: Mover o SL para o preço de entrada (ou entrada + 1-2 pontos de offset) imediatamente após a execução da parcial.
- **Trailing Stop**: Ativar somente após o BE, seguindo o preço a uma distância configurável (Trailing Distance) e com um passo mínimo (Trailing Step).

### Compatibilidade de Conta
- O sistema deve detectar automaticamente se a conta é **Hedge** ou **Netting**.
- Em contas Netting, a gestão deve ser baseada no volume total da posição. Em Hedge, deve ser baseada nos tickets individuais das ordens.

### the agent's Discretion
- Escolha da biblioteca: Usar a classe `CTrade` da biblioteca padrão do MQL5 para operações.
- Offset de BE: O agente deve decidir se aplica um pequeno "buffer" para cobrir custos operacionais ao mover para o BE.
- Logging de Execução: Registrar cada evento de negociação (abertura, modificação, fechamento parcial) no arquivo de log CSV.

</decisions>

<canonical_refs>
## Canonical References

### Project Docs
- `PROJECT.md` — Visão geral e requisitos de execução (EXEC-01 a EXEC-09)
- `ROADMAP.md` — Definição da Fase 3

### Technical Specs
- MQL5 `CTrade` documentation (Standard Library)

</canonical_refs>

<specifics>
## Specific Ideas
- Usar `SymbolInfoDouble(Symbol(), SYMBOL_TRADE_TICK_VALUE)` para precisão no cálculo monetário do risco em ativos como Ouro (XAUUSD) e Índices (US30, NAS100).

</specifics>

<deferred>
## Deferred Ideas
- Multi-par: A gestão nesta fase é focada no par atual. A expansão para multi-par será na v2.
- Notificações: Telegram/Push serão implementados na Fase 5/6.

</deferred>

---

*Phase: 03-motor-de-execucao-ordens-e-gestao*
*Context gathered: 2026-05-02*
