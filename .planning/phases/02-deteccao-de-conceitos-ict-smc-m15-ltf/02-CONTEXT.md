# Phase 2: Detecção de Conceitos ICT/SMC (M15 + LTF) - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Esta fase é o núcleo analítico do SmartMoney_EA. Vamos implementar os detectores para todos os conceitos de Price Action institucional que definem a estratégia ICT/SMC. O foco é a análise do timeframe intermediário (M15) para confirmação de setups e do timeframe de entrada (LTF - M1/M5) para refinamento.

Ao final desta fase, o robô deve:
1. Detectar BOS e CHoCH no M15.
2. Identificar Order Blocks e FVGs (com controle de mitigação).
3. Calcular zonas de Premium/Discount e o Fibonacci OTE.
4. Identificar sweeps de liquidez no M15.
5. Filtrar operações por Kill Zones (horários específicos).

</domain>

<decisions>
## Implementation Decisions

### Detecção de Estrutura (BOS/CHoCH)
- **Timeframe**: Principalmente M15.
- **Confirmação**: Exigir fechamento de corpo de vela (`Close`) além do nível de swing para validar BOS/CHoCH, evitando sinais falsos de pavios.

### Order Blocks e FVG
- **Persistência**: Manter listas dinâmicas de POIs (Points of Interest) ativos.
- **Auto-limpeza**: Remover automaticamente POIs que foram totalmente mitigados ou invalidados para economizar memória e processamento.
- **Refinamento**: No LTF (M1/M5), buscar OBs que estejam dentro de OBs do M15 (confluência).

### Sessões (Kill Zones)
- **Referência**: Nova York (UTC-5/UTC-4). O EA deve detectar automaticamente o offset do servidor ou permitir configuração manual.

</decisions>

<canonical_refs>
## Canonical References

### Projeto
- `.planning/REQUIREMENTS.md` — Requisitos `ICT-01` a `ICT-12` e `MTF-04` a `MTF-08`.
- `.planning/ROADMAP.md` — Metas da Fase 2.

### Técnico
- `02-RESEARCH.md` — Detalhes algorítmicos para OB, FVG, BOS, OTE e Kill Zones.

</canonical_refs>

<specifics>
## Specific Ideas
- Criar classes separadas para cada conceito em `Include/SmartMoney/Concepts/` para manter o código limpo.
- Implementar um sistema de "Score" opcional para a qualidade do POI (ex: OB com FVG acoplado tem score maior).

</specifics>

<deferred>
## Deferred Ideas
- Execução real de ordens (Fase 3).
- Desenho de todos os objetos no gráfico (Fase 4 - nesta fase focamos na lógica interna).
</deferred>

---

*Phase: 02-deteccao-de-conceitos-ict-smc-m15-ltf*
*Context gathered: 2026-05-02*
