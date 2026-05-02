# Phase 1: Infraestrutura e Análise H4 (Bias) - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Esta fase inicial estabelece o alicerce técnico do SmartMoney_EA. O objetivo é criar a estrutura de arquivos modular em MQL5 que suporte a complexidade das estratégias SMC/ICT e implementar o primeiro nível de análise: o Bias do High Timeframe (H4). 

Ao final desta fase, o robô deve ser capaz de:
1. Organizar-se em módulos (Análise, Execução, Visual, etc.).
2. Identificar a estrutura de mercado no H4 (HH/HL ou LH/LL).
3. Definir o viés operacional (Bullish, Bearish ou Neutro).
4. Identificar zonas de liquidez macro (BSL/SSL).
5. Registrar suas decisões em um arquivo CSV para auditoria.

</domain>

<decisions>
## Implementation Decisions

### Arquitetura MQL5
- **Estrutura Modular**: Uso intensivo de arquivos `.mqh` dentro de `Include/SmartMoney/` para separação de responsabilidades.
- **POO (Programação Orientada a Objetos)**: Cada módulo principal (Analyzer, Logger, etc.) será uma classe para facilitar a manutenção e expansão.
- **Include Guards**: Obrigatório em todos os arquivos de cabeçalho.

### Análise de Bias
- **Timeframe HTF**: Fixo em H4 para esta versão inicial.
- **Detecção de Swings**: Algoritmo de pivot de 5 barras (2 à esquerda, 1 central, 2 à direita) para evitar repaints.
- **Lógica de Bias**: 
    - Bullish: Sequência de HH (Higher High) e HL (Higher Low).
    - Bearish: Sequência de LH (Lower High) e LL (Lower Low).
    - Neutro: Falha em renovar estrutura ou consolidação.

### Observabilidade
- **Logging**: Arquivo CSV local na pasta `MQL5/Files`. O log deve ser "append-only" e incluir o Bias atual e os níveis de liquidez detectados.

</decisions>

<canonical_refs>
## Canonical References

### Projeto
- `.planning/PROJECT.md` — Visão geral e Core Value.
- `.planning/REQUIREMENTS.md` — Requisitos v1 (MTF-01 a 03, INFRA-01 a 04).
- `.planning/ROADMAP.md` — Metas da Fase 1.

### Técnico
- `01-RESEARCH.md` — Padrões de arquitetura e algoritmos de detecção.

</canonical_refs>

<specifics>
## Specific Ideas
- Usar enums claros para os estados do Bias.
- Implementar uma função `IsNewBar()` eficiente para evitar cálculos repetitivos no mesmo candle de H4.

</specifics>

<deferred>
## Deferred Ideas
- Análise M15 e M1/M5 (Fase 2).
- Execução de ordens (Fase 3).
- Interface visual complexa (Fase 4).
</deferred>

---

*Phase: 01-infraestrutura-e-analise-h4-bias*
*Context gathered: 2026-05-02*
