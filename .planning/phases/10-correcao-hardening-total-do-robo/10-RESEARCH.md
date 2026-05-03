# Phase 10 Research - Correcao e Hardening Total do Robo

**Date:** 2026-05-02  
**Scope:** Hardening operacional para conta real com isolamento multi-simbolo, semi-auto funcional, persistencia/recovery por simbolo e observabilidade coerente.

## Objective

Responder o que precisa ser verdadeiro para executar a Fase 10 com baixo risco de regressao no pipeline HTF->MTF->LTF->FSM->Execucao, com foco em consistencia por simbolo e recuperacao entre sessoes.

## Findings

### 1) Pontos de extensao corretos no codigo

- `SmartMoney_EA.mq5` concentra `OnInit`, `OnTick` e `OnChartEvent`; e o ponto certo para garantir contexto de simbolo explicito fim-a-fim.
- `SignalOrchestrator.mqh` ja mantem FSM por simbolo; e a camada mais segura para consolidar transicoes coerentes apos restore/cancel.
- `Persistence.mqh` precisa evoluir de snapshot geral para chaves por simbolo (`symbol + state domain`) e restore deterministico.
- `Utils.mqh` ja contem logica de barra nova; deve usar chave `symbol+timeframe` para eliminar gatilho cruzado.
- `OrderBlock.mqh` e `FVGDetector.mqh` ainda possuem acoplamento residual a `_Symbol`; devem operar com simbolo parametrizado.
- `ExecutionEngine.mqh` e `RiskManager.mqh` sao os ultimos gates de ordem real; volume, filling e retcodes devem ser calculados/registrados pelo simbolo alvo.

### 2) Restricoes tecnicas relevantes

- Loop multi-ativo em `OnTick` precisa permanecer O(n simbolos) sem scans redundantes.
- Persistencia por simbolo deve evitar colisao de chaves e suportar restart com estado parcial invalido.
- Semi-auto exige consistencia temporal: contexto salvo no sinal pronto precisa sobreviver ate clique BUY/SELL ou CANCEL.

### 3) Riscos e mitigacoes

- **Risco:** regressao por mistura de `_Symbol` e simbolo de trabalho.  
  **Mitigacao:** checklist de grep para `_Symbol` em `Analysis/Concepts/Trade` e substituicao por parametro explicito.
- **Risco:** restore reativar setup vencido/invalido.  
  **Mitigacao:** revalidar TTL, janela SB e precondicoes de filtro no bootstrap antes de recolocar estado ativo.
- **Risco:** clique semi-auto disparar ordem com contexto stale.  
  **Mitigacao:** versionar snapshot pendente por simbolo+timestamp e invalidar no cancel/timeout/mudanca de estado.
- **Risco:** dashboards alterarem estado interno em leitura.  
  **Mitigacao:** separar APIs de consulta (read-only) de APIs de mutacao (state-changing).

## Recommended Implementation Shape

1. **Plan 10-01:** isolamento multi-simbolo completo em Analysis/Concepts/Utils e wiring no EA.
2. **Plan 10-02:** persistencia/recovery por simbolo + chave de execucao por simbolo/janela/dia + new bar por `symbol+timeframe`.
3. **Plan 10-03:** semi-auto real com contexto pendente robusto + hardening de execucao/risco + observabilidade sem side effects.

## Validation Notes for Planning

- Verificacoes automatizadas do plano devem usar `rg` com criterios grepaveis por decisao D-03..D-13.
- Gate de conclusao da fase exige compilacao limpa e backtest estendido multi-ativo com evidencia de recovery e limites por janela.
