---
status: testing
phase: 10-correcao-hardening-total-do-robo
source: 10-01-SUMMARY.md, 10-02-SUMMARY.md, 10-03-SUMMARY.md
started: 2026-05-02T22:42:33.9031230-03:00
updated: 2026-05-02T22:50:14.4438163-03:00
---

## Current Test
<!-- OVERWRITE each test - shows where we are -->

number: 2
name: Persistencia e new-bar por simbolo
expected: |
  Reinicie o EA depois de haver estado salvo para multiplos simbolos. O estado deve ser carregado por simbolo, os arquivos persistidos devem ser separados/deterministicos, e a deteccao de nova barra deve destravar por chave simbolo+timeframe sem colisao entre ativos.
awaiting: user response

## Tests

### 1. Isolamento multi-simbolo de analise, risco e logs
expected: Execute o EA com mais de um simbolo configurado. Cada simbolo deve ser analisado com seu proprio contexto: POI/FVG, MTF/LTF, calculo de lote e CSV/logs devem referenciar o simbolo processado, sem usar indevidamente o simbolo do grafico como fonte global.
result: issue
reported: "Strategy Tester com EURUSD/M15 inicializa e encontra setup, mas a FSM entra em loop repetitivo Expired -> Invalidated -> Expired por varios dias, sem recuperar para um ciclo operacional limpo; teste finaliza com saldo inalterado e sem operacao. Log tambem mostra InpSymbolsList=EURUSD e InpMaxConcurrentSymbols=1, entao o cenario nao validou multi-simbolo real."
severity: major
retest: "Apos primeira correcao, o EA deixou de alternar Expired/Invalidated, executou SELL EURUSD, corrigiu filling mode para IOC, bateu TP e fechou com saldo 10201.00. Ainda havia ruido Waiting for Bias H4 -> Invalidated e a FSM permanecia In Trade apos fechamento por TP; ambos foram corrigidos no codigo e aguardam novo reteste."

### 2. Persistencia e new-bar por simbolo
expected: Reinicie o EA depois de haver estado salvo para multiplos simbolos. O estado deve ser carregado por simbolo, os arquivos persistidos devem ser separados/deterministicos, e a deteccao de nova barra deve destravar por chave simbolo+timeframe sem colisao entre ativos.
result: [pending]

### 3. Fluxo semi-auto por simbolo com BUY, SELL e CANCEL
expected: Em modo semi-auto, um setup valido deve criar contexto pendente para o simbolo correto. Clicar BUY ou SELL deve consumir apenas esse contexto dentro do timeout; clicar CANCEL deve limpar o contexto pendente e retornar a FSM para um estado seguro sem executar ordem.
result: [pending]

### 4. Hardening de execucao e dashboard sem efeitos colaterais
expected: A execucao deve respeitar as capacidades de preenchimento do simbolo durante retries. Consultas e atualizacoes do dashboard devem permanecer somente leitura, sem abrir, cancelar ou alterar trades por acidente.
result: [pending]

## Summary

total: 4
passed: 0
issues: 1
pending: 3
skipped: 0
blocked: 0

## Gaps

- truth: "FSM deve recuperar de setups invalidados/expirados para continuar procurando novos setups sem alternancia repetitiva entre estados terminais."
  status: fix_applied_pending_retest
  reason: "User reported: Strategy Tester mostra repeticoes Expired -> Invalidated -> Expired e o EA termina sem operacoes."
  severity: major
  test: 1
  root_cause: "SignalOrchestrator aplicava checagens globais de invalidacao/expiracao em estados sem setup ativo suficiente: primeiro nos terminais STATE_EXPIRED/STATE_INVALIDATED, depois em STATE_WAITING_HTF_BIAS ao receber POI candidato antes de m_setup_time existir. Alem disso, apos TP/SL a FSM permanecia STATE_IN_TRADE sem detectar que nao havia mais posicao aberta."
  artifacts:
    - path: "MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh"
      issue: "Invalidacao podia rodar fora de setup ativo e estados terminais nao eram recuperados antes de reavaliar setup antigo."
    - path: "MQL5/Experts/SmartMoney/SmartMoney_EA.mq5"
      issue: "Estado In Trade nao era resetado quando uma posicao fechava por TP/SL no tester."
  missing:
    - "Resetar estados terminais antes de novas checagens globais."
    - "Aplicar invalidacao/expiracao somente enquanto houver setup ativo com m_setup_time."
    - "Ignorar setup M15 cujo POI ja esteja invalidado pelo preco atual."
    - "Resetar FSM e limpar persistencia quando STATE_IN_TRADE nao tiver mais posicao aberta para o simbolo/magic."
  debug_session: ""
