# Phase 9: ICT Advanced Sessions (Silver Bullet) - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Implementar o setup Silver Bullet com janelas de tempo especificas (AM/PM/London) e regras de entrada aplicaveis apenas dentro dessas janelas de 60 minutos, preservando a cadeia SMC/ICT existente e sem introduzir novas estrategias fora do escopo de sessao.

</domain>

<decisions>
## Implementation Decisions

### Definicao das Janelas Silver Bullet
- **D-01:** Expor tres janelas configuraveis por input (`SB_London`, `SB_AM`, `SB_PM`) no horario do servidor MT5, com validacao de formato e intervalo de 60 minutos.
- **D-02:** Tratar janela inativa como `disabled` por input (inicio/fim vazios), permitindo ligar/desligar cada bloco sem recompilar.

### Regra de Elegibilidade por Janela
- **D-03:** O setup so pode progredir para confirmacao/execucao quando o timestamp atual estiver dentro de uma janela Silver Bullet ativa.
- **D-04:** Fora da janela, o setup permanece bloqueado por sessao (`BLOCKED_WAITING_FILTER`) e nao dispara entrada.

### Convivencia com Filtros Existentes
- **D-05:** Os filtros existentes (spread/noticias/sessao global) continuam obrigatorios; Silver Bullet funciona como gate adicional, nao substituto.
- **D-06:** Quando um bloqueio secundario expirar ainda dentro da janela, reavaliar automaticamente o setup antes da expiracao da janela.

### Politica de Entrada na Janela de 60 Minutos
- **D-07:** Permitir no maximo 1 execucao por simbolo por janela Silver Bullet para evitar overtrading.
- **D-08:** Se a janela fechar antes da confirmacao LTF final, invalidar o setup da janela atual e aguardar nova janela.

### the agent's Discretion
- Estrutura interna para representar janelas (struct fixa, array indexado ou helper utilitario), mantendo legibilidade e baixo custo em `OnTick`.
- Formato final de labels/logs de janela no dashboard (nomes curtos, horario e status), sem alterar semantica operacional.

</decisions>

<canonical_refs>
## Canonical References

### Requisitos e roadmap
- `.planning/ROADMAP.md` — Fase 9, planos 9.1 e 9.2 (escopo funcional da fase).
- `.planning/PROJECT.md` — objetivo ADV-06 e restricoes de produto (EA autonomo no MT5).
- `.planning/STATE.md` — estado atual e transicao para discuss-phase da Fase 9.

### Contexto previo de decisoes
- `.planning/phases/08-multi-simbolo-e-observabilidade-remota/08-CONTEXT.md` — padrao de isolamento por simbolo e throttle operacional.
- `.planning/phases/07-hardening-backtest-e-entrega-final/07-CONTEXT.md` — prioridade de resiliencia e bloqueios sem loops agressivos.
- `.planning/phases/06-integracao-mtf-completa-e-logica-de-sinal/06-CONTEXT.md` — FSM e gates de confirmacao/invalidacao na cadeia MTF.

### Arquitetura e modulos relevantes
- `.planning/codebase/STACK.md` — stack MQL5 e padrao modular reutilizavel.
- `.planning/codebase/ARCHITECTURE.md` — funil analitico + FSM que recebera o gate de janela.
- `.planning/codebase/INTEGRATIONS.md` — pontos de comunicacao entre Orchestrator, filtros e execucao.

### Codigo-base
- `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5` — ciclo principal (`OnInit`/`OnTick`) e ponto de orquestracao.
- `MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh` — FSM e gate de prontidao para execucao.
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh` — agregacao de bloqueios e reavaliacao de filtros.
- `MQL5/Include/SmartMoney/Filters/SessionFilter.mqh` — base para filtro de horario/sessao.
- `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh` — garantia de limite de execucao por janela no ponto de envio.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `SignalOrchestrator`: ja centraliza estados e pode receber gate de janela sem fragmentar regras.
- `SessionFilter`/`FilterManager`: caminho natural para inserir validacao Silver Bullet e bloqueio temporal.
- `ExecutionEngine`: ponto final para reforcar limite de 1 entrada por simbolo por janela.

### Established Patterns
- FSM com estados de espera/bloqueio/invalidacao ja esta estabelecida e deve ser mantida.
- Reavaliacao apos desbloqueio de filtro ja foi adotada em fases anteriores e deve ser reaproveitada.

### Integration Points
- `OnInit`: parse e validacao dos inputs de janela (horario servidor).
- `OnTick`: avaliacao de janela ativa + gate de progressao do setup.
- Camada de filtros: consolidar status da janela junto a spread/noticias/sessao.

</code_context>

<specifics>
## Specific Ideas

- Priorizar comportamento deterministico por horario de servidor para evitar ambiguidade de timezone na primeira implementacao.
- Evitar qualquer ampliacao de escopo (ex.: novos modelos de setup); foco estrito em gate temporal Silver Bullet.

</specifics>

<deferred>
## Deferred Ideas

- Ajuste automatico por DST/fuso da bolsa via tabela externa.
- Multipla entrada na mesma janela com fracionamento de risco.
- Estatisticas de desempenho por janela Silver Bullet no dashboard.

</deferred>

---

*Phase: 09-ict-advanced-sessions-silver-bullet*
*Context gathered: 2026-05-02*
