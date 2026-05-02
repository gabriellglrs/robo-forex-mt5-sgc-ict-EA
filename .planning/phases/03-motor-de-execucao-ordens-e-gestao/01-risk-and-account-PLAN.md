---
wave: 1
depends_on: []
files_modified:
  - MQL5/Include/SmartMoney/Trade/RiskManager.mqh
  - MQL5/Include/SmartMoney/Trade/AccountTypeHandler.mqh
autonomous: true
requirements:
  - EXEC-01
  - EXEC-09
---

# Plan 03-01: Risk and Account Infrastructure

Implementa o cálculo de risco por lote e a detecção automática do tipo de conta (Hedge/Netting) para garantir que o EA opere corretamente em qualquer ambiente.

## Tasks

<task id="3-01-01" type="execute">
<action>
Criar a classe `CAccountTypeHandler` em `MQL5/Include/SmartMoney/Trade/AccountTypeHandler.mqh`.
A classe deve ter um método estático `IsHedge()` que retorna `true` se `ACCOUNT_MARGIN_MODE_RETAIL_HEDGING` for detectado.
Também deve fornecer um método para retornar o modo de margem atual como string para fins de log.
</action>
<read_first>
- c:\DEV\SGC-ICT-EA\.planning\phases\03-motor-de-execucao-ordens-e-gestao\03-CONTEXT.md
</read_first>
<acceptance_criteria>
- Arquivo `MQL5/Include/SmartMoney/Trade/AccountTypeHandler.mqh` existe.
- Método `IsHedge()` retorna o estado correto usando `AccountInfoInteger(ACCOUNT_MARGIN_MODE)`.
- Compila sem erros.
</acceptance_criteria>
</task>

<task id="3-01-02" type="execute">
<action>
Criar a classe `CRiskManager` em `MQL5/Include/SmartMoney/Trade/RiskManager.mqh`.
Implementar o método `CalculateLot(double riskPercent, double slDistancePoints)`:
1. Obter o balanço da conta via `AccountInfoDouble(ACCOUNT_BALANCE)`.
2. Obter o `SYMBOL_TRADE_TICK_VALUE` e `SYMBOL_TRADE_TICK_SIZE`.
3. Aplicar a fórmula: `Lote = (Balanço * riskPercent/100) / (slDistancePoints * TickValue / TickSize)`.
4. Normalizar o lote usando `SYMBOL_VOLUME_MIN`, `SYMBOL_VOLUME_MAX` e `SYMBOL_VOLUME_STEP`.
</action>
<read_first>
- c:\DEV\SGC-ICT-EA\.planning\phases\03-motor-de-execucao-ordens-e-gestao\03-RESEARCH.md
</read_first>
<acceptance_criteria>
- Arquivo `MQL5/Include/SmartMoney/Trade/RiskManager.mqh` existe.
- Método `CalculateLot` retorna o volume correto e normalizado.
- O código trata divisão por zero e volume inválido.
- Compila sem erros.
</acceptance_criteria>
</task>

## Verification

### Automated
- Compilar os arquivos `.mqh` usando o MetaEditor CLI (se disponível) ou via script stub `TestExecution.mq5`.

### Manual
- Verificar os prints do `AccountTypeHandler` em uma conta Demo para confirmar a detecção correta de Hedge/Netting.
