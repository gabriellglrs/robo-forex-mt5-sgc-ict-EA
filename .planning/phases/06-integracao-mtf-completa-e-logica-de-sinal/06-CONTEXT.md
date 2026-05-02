# Phase 6: Integração MTF Completa e Lógica de Sinal - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Integrar todos os módulos (H4, M15, LTF, Filtros, Visual e Execução) em um fluxo orquestrado por uma máquina de estados robusta. Implementar a lógica de sinal completa da cadeia MTF e garantir que o robô tome decisões de entrada e gestão de forma autônoma e resiliente.

</domain>

<decisions>
## Implementation Decisions

### Máquina de Estados e Ciclo de Vida do Setup
- **D-01:** Implementar estados explícitos: `WAITING_HTF_BIAS`, `WAITING_M15_SWEEP`, `WAITING_M15_BOS_CHOCH`, `WAITING_LTF_MSS`, `WAITING_POI_RETEST`, `READY_TO_EXECUTE`, `IN_TRADE`, `EXPIRED`, `INVALIDATED`.
- **D-02:** Expiração padrão de 5 candles do M15 após detecção do setup M15 (configurável via `M15SetupExpirationCandles`).
- **D-03:** Invalidação automática se o preço romper o extremo do sweep (`InvalidateIfBreaksSweepExtreme = true`).
- **D-04:** Invalidação por distância excessiva do POI (`MaxDistanceFromPOIPoints`).

### Estratégia de Execução (Entrada)
- **D-05:** Implementar modo `EntryExecutionMode = HYBRID` como padrão (tenta Limit no OB/FVG; se o preço não voltar mas confirmar continuação no LTF, permite Market se dentro da distância máxima e RR mínimo).
- **D-06:** Modos alternativos suportados: `LIMIT_ON_POI` (estrito) e `MARKET_AFTER_CONFIRMATION`.
- **D-07:** RR mínimo obrigatório de 2.0 para qualquer execução.

### Orquestração de Filtros e Bloqueios
- **D-08:** Bloqueios temporários (spread, notícia, sessão) colocam o setup em estado `BLOCKED_WAITING_FILTER`.
- **D-09:** Reavaliação automática após o desbloqueio do filtro (`ReevaluateAfterFilterUnlock = true`).
- **D-10:** Para notícias: não entrar se faltar menos de X minutos. Após a janela, requer nova confirmação LTF se o preço ainda estiver na zona.

### Direção e Conflitos
- **D-11:** Operar estritamente a favor do Bias H4 (`AllowCounterTrendSignals = false`).
- **D-12:** Exibir alertas visuais para setups de contratendência sem executá-los.
- **D-13:** Limite de uma posição ativa por símbolo. Em Netting, sinais contrários apenas geram alertas e não fecham a posição atual automaticamente (deixa a gestão de SL/TP atuar).

### the agent's Discretion
- Detalhes da implementação da máquina de estados (Switch vs Classes de Estado).
- Algoritmo exato de cálculo de distância do POI para entradas a mercado no modo Hybrid.
- Formatação exata dos logs de transição de estado.

</decisions>

<specifics>
## Specific Ideas

- "O painel deve mostrar o raciocínio do robô em tempo real" — feedback visual é crítico para confiança.
- Exemplos de mensagens de estado: `Sweep detectado - aguardando BOS/CHoCH`, `Setup bloqueado por notícia`, `Setup invalidado: rompeu extremo do sweep`.
- O robô deve ser "paciente": se o preço não retornar ao POI dentro da validade, descarta sem hesitar.

</specifics>

<canonical_refs>
## Canonical References

### Requisitos e Roadmap
- `.planning/ROADMAP.md` — Definição da Fase 6 e critérios de sucesso.
- `.planning/REQUIREMENTS.md` — Seções MTF, EXEC e FILT para validação final.
- `.planning/PROJECT.md` — Core Value: cadeia H4 -> M15 -> M1/M5.

### Infraestrutura Existente
- `MQL5/Include/SmartMoney/Core/Defines.mqh` — Definições de enums e estruturas.
- `MQL5/Include/SmartMoney/Analysis/HTFAnalyzer.mqh` — Motor de Bias H4.
- `MQL5/Include/SmartMoney/Analysis/MTFAnalyzer.mqh` — Detector de estrutura M15.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `CHTFAnalyzer`, `CMTFAnalyzer`, `CLTFAnalyzer`: Já implementam a detecção bruta dos conceitos.
- `CFilterManager`: Já centraliza a lógica de bloqueio por spread, notícia e horário.
- `CVisualManager` & `CUIHandler`: Devem ser estendidos para mostrar os novos estados da máquina.

### Established Patterns
- Uso de `IsNewBar()` para reduzir overhead de processamento estrutural.
- Singleton-like access para classes globais no `SmartMoney_EA.mq5`.

### Integration Points
- `OnTick()`: Onde a máquina de estados será processada a cada variação de preço.
- `OnTimer()`: Ideal para verificações de expiração de tempo (timeout).
- `OnChartEvent()`: Gate final para confirmação no modo Semi-Automático.

</code_context>

<deferred>
## Deferred Ideas

- Fechamento automático por sinal contrário (Reversão) — Avaliar para V2.
- Modo multi-par simultâneo — Backlog 999.1.
- Otimização por Machine Learning do sinal — Backlog 999.6.

</deferred>

---

*Phase: 06-integracao-mtf-completa-e-logica-de-sinal*
*Context gathered: 2026-05-02*
