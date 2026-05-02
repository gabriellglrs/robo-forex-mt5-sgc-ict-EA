---
wave: 1
depends_on: []
files_modified:
  - MQL5/Include/SmartMoney/Trade/TradeHandler.mqh
  - MQL5/Include/SmartMoney/Core/Defines.mqh
autonomous: true
---

# Wave 1: Resiliência e Tratamento de Erros de Execução

Esta wave foca em tornar a execução de ordens do EA à prova de falhas comuns de corretora, implementando validações proativas e tratamento de erros reativo conforme decidido no `07-CONTEXT.md`.

<task>
<read_first>
- MQL5/Include/SmartMoney/Trade/TradeHandler.mqh
- MQL5/Include/SmartMoney/Core/Defines.mqh
</read_first>
<action>
Implementar a função `OrderCheck()` no `CTradeHandler` antes de cada `OrderSend()`. 
1. Adicionar lógica para capturar `TRADE_RETCODE_NO_MONEY` (Margem Insuficiente).
2. Implementar o recálculo único: se falhar por margem, tentar reduzir o lote para o valor máximo permitido pela margem livre (respeitando o `SYMBOL_VOLUME_MIN`).
3. Se a segunda tentativa (após recálculo) falhar, marcar o setup como `STATE_BLOCKED_ERROR` e emitir alerta.
4. Adicionar um `switch` de erros para `TRADE_RETCODE_INVALID_STOPS`, `TRADE_RETCODE_REQUOTE`, `TRADE_RETCODE_OFF_QUOTES` que invalida o setup imediatamente e loga o motivo.
</action>
<acceptance_criteria>
- `CTradeHandler` utiliza `OrderCheck()` antes de enviar ordens.
- Erros de margem disparam tentativa única de recálculo de lote.
- Erros críticos (Invalid Stops, etc.) resultam em `STATE_INVALIDATED` ou similar, sem loops de reentrada.
- Todos os erros de execução são registrados via `g_logger`.
</acceptance_criteria>
</task>

---
---
wave: 2
depends_on: [1]
files_modified:
  - MQL5/Include/SmartMoney/Core/Persistence.mqh
  - MQL5/Experts/SmartMoney_EA.mq5
  - MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh
autonomous: true
---

# Wave 2: Persistência e Recuperação de Estado (Crash Recovery)

Implementação do sistema de persistência para garantir que o EA não perca o contexto de operações ou setups em andamento após reinícios do terminal ou quedas de conexão.

<task>
<read_first>
- MQL5/Experts/SmartMoney_EA.mq5
- MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh
</read_first>
<action>
1. Criar `MQL5/Include/SmartMoney/Core/Persistence.mqh` com uma `struct SExpertState` contendo: Ticket, Direção, Entrada, SL, TP, Estado da FSM, POI High/Low e Timestamp de Validade.
2. Implementar `CPersistence::Save(SExpertState &state)` gravando em um arquivo binário na pasta `Files/SmartMoney/`.
3. Implementar `CPersistence::Load(SExpertState &state)`.
4. No `OnInit()` de `SmartMoney_EA.mq5`, chamar o Load e sincronizar com o `CSignalOrchestrator`. 
5. Se houver posição aberta (validar com `PositionSelectByTicket`), retomar a gestão. Se houver setup pendente, chamar `Revalidate()` no orchestrator.
</action>
<acceptance_criteria>
- Arquivo `.bin` é criado e atualizado em `MQL5/Files/SmartMoney/`.
- Ao reiniciar o EA com uma posição aberta, o dashboard reflete o estado `IN_TRADE` corretamente.
- Ao reiniciar com um setup pendente, o EA revalida o tempo e os preços antes de permitir a execução.
</acceptance_criteria>
</task>

---
---
wave: 3
depends_on: [2]
files_modified:
  - MQL5/Include/SmartMoney/Core/Config.mqh
  - MQL5/Include/SmartMoney/Visual/UIHandler.mqh
  - MQL5/Include/SmartMoney/Visual/VisualManager.mqh
  - MQL5/Experts/SmartMoney_EA.mq5
autonomous: true
---

# Wave 3: Localização Final e Modo Performance

Padronização da interface para Português (Mercado Alvo) e implementação do modo otimizado para backtests de longo prazo.

<task>
<read_first>
- MQL5/Include/SmartMoney/Core/Config.mqh
- MQL5/Include/SmartMoney/Visual/UIHandler.mqh
- MQL5/Include/SmartMoney/Visual/VisualManager.mqh
</read_first>
<action>
1. Traduzir todos os comentários de `sinput` em `Config.mqh` para Português institucional (ex: "HTF Bias Timeframe" -> "Timeframe de Bias (HTF)").
2. Adicionar `input bool InpPerformanceMode = true; // Modo Performance (Acelera Backtest)`.
3. No `VisualManager.mqh`, se `InpPerformanceMode` for `true` E `MQLInfoInteger(MQL_VISUAL_MODE)` for `false`, desabilitar completamente a criação de objetos gráficos e desenhos.
4. Atualizar labels do dashboard no `UIHandler.mqh` para Português (ex: "Bias", "Status", "Filtros").
</action>
<acceptance_criteria>
- Todos os parâmetros no painel de inputs do MT5 aparecem em Português.
- O dashboard visual (painel no canto) exibe textos em Português.
- Backtests em modo "não-visual" com `InpPerformanceMode = true` são visivelmente mais rápidos.
</acceptance_criteria>
</task>

---
---
wave: 4
depends_on: [3]
files_modified:
  - .planning/REQUIREMENTS.md
  - .planning/phases/07-hardening-backtest-e-entrega-final/walkthrough.md
autonomous: false
---

# Wave 4: Validação Final e Entrega v1.0

Etapa de verificação manual e backtests de benchmark para garantir a conformidade com todos os 56 requisitos.

<task>
<read_first>
- .planning/REQUIREMENTS.md
- .planning/ROADMAP.md
</read_first>
<action>
1. Executar 3 backtests de benchmark (EURUSD, GBPUSD, XAUUSD) de Maio 2025 a Maio 2026.
2. Verificar se o risco por operação foi respeitado em todos os trades.
3. Verificar o log CSV e garantir que todas as decisões estão documentadas.
4. Atualizar o `REQUIREMENTS.md` marcando todos os 56 requisitos como `[x]`.
5. Gerar o `walkthrough.md` final com prints/vídeos dos resultados dos backtests e o checklist de entrega completo.
</action>
<acceptance_criteria>
- Backtests concluídos sem erros críticos no log.
- `REQUIREMENTS.md` totalmente preenchido (56/56).
- `walkthrough.md` documenta a estabilidade da v1.0.
</acceptance_criteria>
</task>
