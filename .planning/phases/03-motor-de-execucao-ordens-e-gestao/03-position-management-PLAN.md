---
wave: 3
depends_on:
  - 02-order-execution-PLAN.md
files_modified:
  - MQL5/Include/SmartMoney/Trade/PositionManager.mqh
autonomous: true
requirements:
  - EXEC-03
  - EXEC-04
  - EXEC-05
---

# Plan 03-03: Position Management

Implementa a lógica de gestão de posições abertas: Take Profit parcial (1:1), Break Even automático e Trailing Stop.

## Tasks

<task id="3-03-01" type="execute">
<action>
Criar a classe `CPositionManager` em `MQL5/Include/SmartMoney/Trade/PositionManager.mqh`.
1. Implementar `ManagePositions()`:
   - Loop em todas as posições com o Magic Number do EA.
2. Implementar `HandlePartialTP(ulong ticket, double rr_target)`:
   - Se o lucro atual atingir 1:1 RR, fechar 50% do volume usando `trade.PositionClosePartial()`.
   - Marcar a posição (via comentário ou flag interna) como "parcial executada".
3. Implementar `HandleBreakEven(ulong ticket)`:
   - Após a parcial, mover o SL para o `PositionGetDouble(POSITION_PRICE_OPEN)` usando `trade.PositionModify()`.
4. Implementar `HandleTrailingStop(ulong ticket, int trailPoints, int trailStep)`:
   - Se a posição já estiver em BE, mover o SL acompanhando o preço a uma distância de `trailPoints`.
   - Só modificar se o movimento for maior que `trailStep`.
</action>
<read_first>
- c:\DEV\SGC-ICT-EA\.planning\phases\03-motor-de-execucao-ordens-e-gestao\03-RESEARCH.md
- MQL5 `PositionInfo` e `Trade` classes.
</read_first>
<acceptance_criteria>
- Arquivo `MQL5/Include/SmartMoney/Trade/PositionManager.mqh` existe.
- Lógica de parcial 1:1 funciona (fecha metade do lote).
- SL é movido para o preço de abertura após parcial.
- Trailing Stop funciona progressivamente sem erros de "Invalid Stops".
- Compila sem erros.
</acceptance_criteria>
</task>

## Verification

### Automated
- Compilar o arquivo `.mqh`.

### Manual
- No Strategy Tester:
  1. Abrir posição com SL de 100 pontos.
  2. Verificar se em 100 pontos de lucro o lote é reduzido pela metade.
  3. Verificar se o SL pula para o preço de entrada.
  4. Verificar se o SL continua subindo (em compra) conforme o preço sobe.
