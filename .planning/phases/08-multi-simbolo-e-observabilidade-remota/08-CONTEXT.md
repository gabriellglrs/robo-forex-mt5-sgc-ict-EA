# Phase 8: Multi-Simbolo e Observabilidade Remota - Context

**Gathered:** 2026-05-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Permitir que uma unica instancia do EA monitore varios simbolos em paralelo e envie alertas remotos (Telegram e push MT5) quando um setup atingir estado confirmado. Esta fase adiciona observabilidade e alcance operacional sem alterar a logica central de leitura SMC/ICT ja validada no milestone anterior.

</domain>

<decisions>
## Implementation Decisions

### Escopo Multi-Simbolo
- **D-01:** Implementar lista configuravel de simbolos via input (`SymbolsList`) com separador por virgula e validacao de disponibilidade no terminal.
- **D-02:** Executar ciclo por simbolo em janela de tick do grafico principal, com throttle por timestamp para evitar reprocessamento excessivo.

### Estado e Isolamento por Simbolo
- **D-03:** Manter estado analitico e FSM por simbolo (estrutura indexada por `symbol`) para evitar contaminacao entre sinais.
- **D-04:** Permitir no maximo 1 setup ativo por simbolo e controle global de concorrencia por input (`MaxConcurrentSymbols`).

### Alertas Telegram
- **D-05:** Enviar alerta somente quando setup atingir confirmacao executavel (equivalente ao ponto de prontidao de execucao), evitando spam em estados intermediarios.
- **D-06:** Implementar retry curto com backoff para falha de envio e fallback para log local quando API estiver indisponivel.

### Alertas Push MT5
- **D-07:** Push nativo replica os mesmos gatilhos do Telegram com payload resumido (simbolo, direcao, timeframe, preco de referencia, timestamp).
- **D-08:** Introduzir cooldown por simbolo e por tipo de evento para deduplicar alertas consecutivos.

### the agent's Discretion
- Formato final da mensagem (ordem de campos e emoji/labels) desde que mantenha leitura rapida.
- Estrategia interna de estrutura de dados (array de structs vs map utilitario) preservando isolamento por simbolo.

</decisions>

<canonical_refs>
## Canonical References

### Requisitos e roadmap
- `.planning/ROADMAP.md` — Fase 8, 8.1, 8.2 e 8.3 (escopo funcional desta fase).
- `.planning/PROJECT.md` — metas de expansao (ADV-01 e ADV-02) e restricoes do produto.
- `.planning/STATE.md` — status atual do projeto e ponto de partida operacional.

### Arquitetura e stack
- `.planning/codebase/STACK.md` — stack MQL5 e componentes base reutilizaveis.
- `.planning/codebase/ARCHITECTURE.md` — funil analitico e FSM para manter compatibilidade da logica.
- `.planning/codebase/INTEGRATIONS.md` — pontos de integracao MT5/broker e comunicacao interna dos modulos.
- `.planning/codebase/STRUCTURE.md` — localizacao dos modulos para extensao multi-simbolo e notificacoes.

### Codigo-base
- `MQL5/Experts/SmartMoney_EA.mq5` — loop principal (`OnInit`/`OnTick`) e ponto de orquestracao.
- `MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh` — FSM e coordenacao do fluxo de sinal.
- `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh` — referencia de eventos de prontidao/execucao.
- `MQL5/Include/SmartMoney/Logging/CSVLogger.mqh` — fallback de auditoria para falhas de notificador.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `SignalOrchestrator`: base para derivar estado por simbolo sem mudar semantica da FSM.
- `ExecutionEngine`: ponto natural para acoplamento de gatilho de alerta em estado pronto/execucao.
- `CSVLogger`: trilha de auditoria para sucesso/falha de notificacoes.

### Established Patterns
- Arquitetura em modulos `Core/Analysis/Trade/Visual` deve ser preservada para manter manutencao previsivel.
- Fluxo orientado a estado evita disparo prematuro de acao; alertas devem seguir o mesmo gate.

### Integration Points
- `OnInit`: parsing/validacao de simbolos e bootstrap de estruturas por simbolo.
- `OnTick`: scheduler de scans por simbolo + avaliacao de gatilho de alerta.
- Camada de integracao (novo modulo de notifier) para Telegram e push sem misturar com analise.

</code_context>

<specifics>
## Specific Ideas

- Alertar apenas quando houver setup realmente acionavel, nao em cada mudanca de estado.
- Manter padrao visual/logico da v1.0 e evoluir para observabilidade remota sem quebrar comportamento atual.

</specifics>

<deferred>
## Deferred Ideas

- Roteamento inteligente de simbolos por volatilidade/sessao (otimizacao futura).
- Dashboard web externo para notificacoes e historico.
- Triagem de sinais por score de ML (previsto para Fase 10).

</deferred>

---

*Phase: 08-multi-simbolo-e-observabilidade-remota*
*Context gathered: 2026-05-02*
