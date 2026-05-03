# Phase 10: Correcao e Hardening Total do Robo - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Corrigir os problemas criticos identificados no EA para tornar a operacao consistente em conta real, com foco em: isolamento multi-simbolo de ponta a ponta, execucao semi-auto funcional, persistencia/recovery por simbolo e eliminacao de inconsistencias de estado entre analise, filtros, execucao e logging.

</domain>

<decisions>
## Implementation Decisions

### Escopo e prioridade da fase
- **D-01:** A Fase 10 sera repactuada para hardening/correcoes criticas do robo (meta "100% operacional"), substituindo temporariamente o escopo de ML previsto no roadmap atual.
- **D-02:** O gate de conclusao exige compilacao sem erros + validacao comportamental com backtest estendido multi-ativo (nao apenas "compila").

### Multi-simbolo 100% correto
- **D-03:** Regra obrigatoria: zero uso de `_Symbol` em logica de analise/POI/risco/execucao quando houver simbolo de trabalho explicito.
- **D-04:** `_Symbol` fica restrito a elementos de grafico/UI e compatibilidade de contexto do chart principal.
- **D-05:** Deteccao e atualizacao de OB/FVG/mitigacao devem operar por simbolo, sem contaminacao cruzada entre ativos.

### Execucao e modo semi-auto
- **D-06:** `MODE_SEMI_AUTO` deve executar ordem real no clique BUY/SELL, usando contexto pendente salvo no momento do sinal pronto.
- **D-07:** Clique `CANCEL` limpa contexto pendente e retorna FSM para estado coerente sem side effects.
- **D-08:** `ExecutionEngine` deve validar filling mode por simbolo da ordem e manter fallback/retry com retcodes auditaveis.

### Persistencia e recovery por simbolo
- **D-09:** Persistencia passa a ser por simbolo (estado FSM + metadados de setup), com restore e revalidacao na inicializacao.
- **D-10:** Chave de limite "1 execucao por simbolo/janela Silver Bullet/dia" deve ser persistida para sobreviver a restart do terminal/EA.
- **D-11:** Controle de "new bar" deve considerar chave `symbol+timeframe` para evitar gatilhos incorretos em scanner multi-ativo.

### Consistencia de filtros e observabilidade
- **D-12:** Consultas de status para dashboard nao podem alterar estado interno operacional (sem side effects em chamadas de UI).
- **D-13:** Logs/eventos por simbolo devem refletir o ativo real processado, incluindo transicoes de FSM e tentativas de execucao.

### the agent's Discretion
- Estrutura de dados interna para estado por simbolo (array indexado, helper map-like, ou composicao de structs), desde que mantenha legibilidade e baixa latencia no `OnTick`.
- Formato exato das mensagens de log/alerta, preservando rastreabilidade por simbolo e por evento.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Planejamento e direcao de produto
- `.planning/ROADMAP.md` — origem da fase 10 e necessidade de repactuacao de escopo (ML adiado).
- `.planning/PROJECT.md` — prioridade de estabilidade operacional, cadeia MTF e objetivo de conta real.
- `.planning/STATE.md` — estado operacional atual antes da fase de correcoes.

### Contexto consolidado de fases anteriores
- `.planning/phases/09-ict-advanced-sessions-silver-bullet/09-CONTEXT.md` — regra de janela Silver Bullet e limite por simbolo/janela.
- `.planning/phases/08-multi-simbolo-e-observabilidade-remota/08-CONTEXT.md` — decisao de isolamento por simbolo e throttle de varredura.
- `.planning/phases/07-hardening-backtest-e-entrega-final/07-CONTEXT.md` — requisitos de resiliencia, persistencia e validacao rigorosa.

### Mapeamento tecnico do codebase
- `.planning/codebase/STACK.md` — stack MQL5 e modulos base reutilizaveis.
- `.planning/codebase/ARCHITECTURE.md` — funil analitico + FSM como backbone da correcoes.
- `.planning/codebase/INTEGRATIONS.md` — contratos com MT5/broker e pontos de integracao internos.
- `.planning/codebase/CONCERNS.md` — riscos conhecidos (filling mode, sincronizacao, multi-simbolo) a enderecar nesta fase.

### Codigo fonte critico
- `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5` — loop principal, varredura multi-simbolo, disparo de execucao e eventos de UI.
- `MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh` — FSM por simbolo, validade/expiracao/invalidacao de setup.
- `MQL5/Include/SmartMoney/Core/MultiSymbolContext.mqh` — throttle e ciclo de simbolos monitorados.
- `MQL5/Include/SmartMoney/Core/Persistence.mqh` — persistencia atual a ser evoluida para granularidade por simbolo.
- `MQL5/Include/SmartMoney/Core/Utils.mqh` — utilitarios de sincronizacao (incluindo new bar).
- `MQL5/Include/SmartMoney/Analysis/MTFAnalyzer.mqh` — deteccao de setup e POI em M15.
- `MQL5/Include/SmartMoney/Analysis/LTFAnalyzer.mqh` — confirmacao MSS no LTF por simbolo.
- `MQL5/Include/SmartMoney/Concepts/OrderBlock.mqh` — armazenamento/mitigacao de OB (hoje acoplado a `_Symbol`).
- `MQL5/Include/SmartMoney/Concepts/FVGDetector.mqh` — varredura/mitigacao de FVG (hoje acoplado a `_Symbol`).
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh` — gates operacionais e estado de janela SB.
- `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh` — envio de ordens, filling mode e tratamento de retcodes.
- `MQL5/Include/SmartMoney/Trade/RiskManager.mqh` — calculo de lote que precisa respeitar simbolo alvo.
- `MQL5/Include/SmartMoney/Logging/CSVLogger.mqh` — trilha de auditoria por evento/simbolo.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `CSignalOrchestrator`: ja possui base de estado por simbolo e transicoes explicitas, bom ponto para consolidar recovery coerente.
- `CMultiSymbolContext`: ja controla habilitacao, throttle e marca de scan por simbolo.
- `CExecutionEngine`: ja possui `OrderCheck`, fallback de filling e retcodes, faltando reforco por simbolo.
- `CRemoteNotifier` e `CCSVLogger`: estrutura pronta para observabilidade por evento.

### Established Patterns
- Fluxo state-driven (FSM) com gates de filtro e invalidador de setup deve ser preservado.
- Arquitetura modular `Core/Analysis/Filters/Trade/Visual` ja define pontos claros para correcao sem reescrever o EA.
- Regras de Silver Bullet e limite por janela/simbolo ja existem; o gap principal e persistencia entre sessoes.

### Integration Points
- `OnInit`: bootstrap de contexto multi-simbolo, restore de estado e validacao de dados.
- `OnTick`: orquestracao por simbolo, atualizacao analitica e chamada de execucao.
- `OnChartEvent`: fechamento do ciclo semi-auto (confirmacao -> execucao real).
- Camadas `Concepts` + `Analysis`: remover acoplamentos residuais a `_Symbol` em estruturas compartilhadas.

</code_context>

<specifics>
## Specific Ideas

- Meta declarada pelo usuario: "corrigir todos esses problemas para deixar o robo 100%".
- Prioridade pratica: confiabilidade operacional primeiro; expansoes de capacidade ficam para fases seguintes.

</specifics>

<deferred>
## Deferred Ideas

- Escopo original de ML da Fase 10 (coleta de dados de treinamento e scoring de setup) foi adiado para fase futura dedicada apos hardening.

</deferred>

---

*Phase: 10-correcao-hardening-total-do-robo*
*Context gathered: 2026-05-02*
