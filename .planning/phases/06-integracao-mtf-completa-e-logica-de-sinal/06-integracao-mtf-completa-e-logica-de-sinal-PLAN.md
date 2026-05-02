# PLAN: Fase 6 — Integração MTF Completa e Lógica de Sinal

**Wave:** 1
**Depends on:** Fase 4, Fase 5
**Files modified:** 
- MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh
- MQL5/Include/SmartMoney/Core/Defines.mqh
- MQL5/Include/SmartMoney/Analysis/HTFAnalyzer.mqh
- MQL5/Include/SmartMoney/Analysis/MTFAnalyzer.mqh
- MQL5/Experts/SmartMoney_EA.mq5
- MQL5/Include/SmartMoney/Visual/UIHandler.mqh
- MQL5/Include/SmartMoney/Visual/VisualManager.mqh
**Autonomous:** true

## Objetivo
Implementar a máquina de estados (FSM) que orquestra o fluxo de sinal H4 -> M15 -> LTF, garantindo expiração, invalidação e execução híbrida (Limit/Market).

## Tasks

<task>
<title>Definição de Estados e Estruturas</title>
<read_first>
- MQL5/Include/SmartMoney/Core/Defines.mqh
</read_first>
<action>
Adicionar ENUM_SIGNAL_STATE ao arquivo Defines.mqh com os valores:
- STATE_IDLE
- STATE_WAITING_HTF_BIAS
- STATE_WAITING_M15_SWEEP
- STATE_WAITING_M15_BOS_CHOCH
- STATE_WAITING_LTF_MSS
- STATE_WAITING_POI_RETEST
- STATE_READY_TO_EXECUTE
- STATE_IN_TRADE
- STATE_EXPIRED
- STATE_INVALIDATED
- STATE_BLOCKED_WAITING_FILTER

Também adicionar ENUM_ENTRY_MODE:
- ENTRY_LIMIT_ON_POI
- ENTRY_MARKET_AFTER_CONFIRMATION
- ENTRY_HYBRID
</action>
<acceptance_criteria>
- Defines.mqh compila e contém todos os novos enums.
- Os nomes dos estados correspondem exatamente ao CONTEXT.md.
</acceptance_criteria>
</task>

<task>
<title>Criação do Signal Orchestrator</title>
<read_first>
- MQL5/Include/SmartMoney/Core/Defines.mqh
</read_first>
<action>
Criar MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh.
Implementar a classe CSignalOrchestrator com:
- Membro privado m_state (ENUM_SIGNAL_STATE).
- Método UpdateState(ENUM_BIAS htf_bias, bool m15_setup_found, bool ltf_mss_found).
- Método CheckExpiration(datetime setup_time, int max_candles).
- Método CheckInvalidation(double current_price, double POI_level, bool extreme_broken).
- Método GetStateString() para o Dashboard.
</action>
<acceptance_criteria>
- Arquivo SignalOrchestrator.mqh criado.
- Classe CSignalOrchestrator possui todos os métodos definidos.
- Lógica de expiração baseada em iBarShift do M15 implementada.
</acceptance_criteria>
</task>

<task>
<title>Sincronização MTF nos Analisadores</title>
<read_first>
- MQL5/Include/SmartMoney/Analysis/HTFAnalyzer.mqh
- MQL5/Include/SmartMoney/Analysis/MTFAnalyzer.mqh
</read_first>
<action>
Adicionar método IsDataReady() em ambos os analisadores.
Implementar verificação usando SeriesInfoInteger(_Symbol, _Period, SERIES_BARS_COUNT) ou Bars().
Garantir que os analisadores não retornem sinais se os dados MTF não estiverem sincronizados.
</action>
<acceptance_criteria>
- Métodos IsDataReady() presentes e funcionais.
- Analisadores validam sincronia antes de retornar bias/setup.
</acceptance_criteria>
</task>

<task>
<title>Integração da FSM no EA Principal</title>
<read_first>
- MQL5/Experts/SmartMoney_EA.mq5
- MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh
</read_first>
<action>
Modificar SmartMoney_EA.mq5:
- Instanciar g_orchestrator.
- No OnTick(), atualizar o estado da FSM antes de tentar qualquer execução.
- Implementar switch(g_orchestrator.GetState()) para lidar com transições.
- Se STATE_BLOCKED_WAITING_FILTER, verificar filtros a cada tick.
- Integrar a lógica Hybrid de entrada (gerenciar ordem Limit e possível entrada Market).
</action>
<acceptance_criteria>
- EA compila sem erros.
- OnTick() segue o fluxo da máquina de estados.
- Filtros são validados conforme o estado da FSM.
</acceptance_criteria>
</task>

<task>
<title>Dashboard e Visualização de Estado</title>
<read_first>
- MQL5/Include/SmartMoney/Visual/UIHandler.mqh
- MQL5/Include/SmartMoney/Visual/VisualManager.mqh
</read_first>
<action>
Atualizar UIHandler.mqh para adicionar um campo "Setup Status" no Dashboard.
Atualizar VisualManager.mqh para buscar o estado do g_orchestrator e atualizar a label no gráfico.
Garantir que o motivo de invalidação/expiração apareça brevemente no painel.
</action>
<acceptance_criteria>
- Dashboard exibe o estado atual da FSM (Ex: "Waiting for Retest").
- Informações de expiração aparecem no gráfico.
</acceptance_criteria>
</task>

<task>
<title>Logging de Transições de Estado</title>
<read_first>
- MQL5/Logging/CSVLogger.mqh
</read_first>
<action>
Modificar CCSVLogger para aceitar strings de estado.
No Orchestrator, disparar logs sempre que o estado mudar.
</action>
<acceptance_criteria>
- Arquivo CSV contém as transições de estado com timestamp.
</acceptance_criteria>
</task>

## Verification Criteria

### Automated Tests
- Executar o Strategy Tester no modo "Every Tick".
- Validar se o log mostra a sequência correta: WAITING_BIAS -> WAITING_M15_SETUP -> ... -> READY -> IN_TRADE.
- Verificar se setups expiram após 5 candles do M15 conforme configurado.

### Manual Verification
- Visualizar o Dashboard durante o backtest visual e confirmar se o status reflete a ação do preço (ex: mudando para INVALIDATED ao quebrar o extremo do sweep).

## Must Haves
- Máquina de estados completa integrada.
- Sincronização MTF validada.
- Execução Hybrid funcional.
- Dashboard mostrando o raciocínio em tempo real.
