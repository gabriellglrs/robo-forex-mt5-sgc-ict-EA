---
wave: 2
depends_on:
  - 01-risk-and-account-PLAN.md
files_modified:
  - MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh
autonomous: true
requirements:
  - EXEC-02
---

# Plan 03-02: Order Execution

Implementa o motor de abertura de ordens (Limit e Mercado) utilizando a classe `CTrade`, com foco em robustez e tratamento de erros.

## Tasks

<task id="3-02-01" type="execute">
<action>
Criar a classe `CExecutionEngine` em `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh`.
1. Incluir `#include <Trade\Trade.mqh>`.
2. Criar instância de `CTrade`.
3. Implementar `OpenLimitOrder(ENUM_ORDER_TYPE type, double price, double sl, double tp, double volume, string comment)`:
   - Configurar o Magic Number e Deviation.
   - Chamar `trade.BuyLimit()` ou `trade.SellLimit()`.
4. Implementar `OpenMarketOrder(ENUM_POSITION_TYPE type, double sl, double tp, double volume, string comment)`:
   - Chamar `trade.Buy()` ou `trade.Sell()`.
5. Implementar tratamento de erros verificando `trade.ResultRetcode()`.
</action>
<read_first>
- MQL5 standard library `Trade.mqh`
- c:\DEV\SGC-ICT-EA\.planning\phases\03-motor-de-execucao-ordens-e-gestao\03-CONTEXT.md
</read_first>
<acceptance_criteria>
- Arquivo `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh` existe.
- Métodos de abertura de ordens implementados corretamente.
- Logs de sucesso/erro integrados ao sistema de logging (se já existir) ou via `Print`.
- Compila sem erros.
</acceptance_criteria>
</task>

## Verification

### Automated
- Compilar o arquivo `.mqh`.

### Manual
- Abrir o EA no Strategy Tester (Modo Visual) e forçar a abertura de uma ordem Limit para verificar se o preço, SL e TP aparecem corretamente na lista de ordens.
