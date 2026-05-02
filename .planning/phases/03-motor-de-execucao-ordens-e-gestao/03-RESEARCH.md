# Fase 3 — Research: Motor de Execução (Ordens e Gestão)

**Fase:** 3 — Motor de Execução (Ordens e Gestão)
**Data:** 2026-05-02

## 1. Cálculo de Lote por Risco (%)

### Lógica
- O volume da ordem deve ser proporcional ao risco definido pelo usuário e à distância do Stop Loss.
- **Fórmula**: `Lote = (Capital * Risco%) / (Distância SL em Pontos * Valor por Ponto)`
- **Considerações MQL5**:
  - `AccountInfoDouble(ACCOUNT_BALANCE)` ou `ACCOUNT_EQUITY`.
  - `SymbolInfoDouble(Symbol(), SYMBOL_TRADE_TICK_VALUE)` para obter o valor monetário de um tick.
  - `SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN)`, `SYMBOL_VOLUME_MAX` e `SYMBOL_VOLUME_STEP` para normalizar o lote.

---

## 2. Abertura de Ordens (Limit e Mercado)

### Classes Base
- Utilizar a classe standard `CTrade` (`#include <Trade\Trade.mqh>`).
- **Ordem Limit**: `trade.BuyLimit()` ou `trade.SellLimit()`. Usada quando o preço atinge um OB/FVG específico.
- **Ordem a Mercado**: `trade.Buy()` ou `trade.Sell()`. Usada após confirmação LTF (MSS/CHoCH).

### Parâmetros Obrigatórios
- Preço de entrada, SL, TP, Magic Number e Comentário.
- Gestão de erros: Verificar o `retcode` do `MqlTradeResult` para tratar "Price invalid", "Insufficient margin", etc.

---

## 3. Gestão de Posição: Parciais e Break Even

### Take Profit Parcial (1:1 RR)
- **Lógica**: Quando `Preço Atual - Preço Entrada = Distância SL`, fechar 50% do volume.
- **Implementação**:
  - `trade.PositionClosePartial(ticket, volume_to_close)`.
  - Requer que a conta suporte fechamento parcial (Hedge ou Netting).

### Break Even (BE)
- **Lógica**: Após a parcial ser executada, mover o SL para o `PriceOpen` da posição.
- **Implementação**:
  - `trade.PositionModify(ticket, price_open, position_tp)`.
  - Adicionar um pequeno offset (pips/pontos) para cobrir custos de spread/comissão, se desejado.

---

## 4. Trailing Stop

### Lógica
- Ativação apenas após o Break Even ter sido atingido.
- Mover o SL a uma distância fixa `D` do preço atual, sempre que o preço se mover a favor da operação.
- **Passo do Trailing**: Evitar modificações em cada tick para não sobrecarregar o terminal/servidor (usar um passo mínimo de pontos).

---

## 5. Detecção de Hedge vs Netting

### Diferenças
- **Netting**: Apenas uma posição por símbolo. Adicionar volume a uma compra aumenta a posição existente. Uma venda diminui ou inverte.
- **Hedge**: Múltiplas posições independentes por símbolo. Permite estar comprado e vendido simultaneamente.

### Implementação MQL5
- `ENUM_ACCOUNT_MARGIN_MODE margin_mode = (ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE);`
- `ACCOUNT_MARGIN_MODE_RETAIL_HEDGING` indica conta Hedge.
- O motor de execução deve gerenciar tickets individuais (Hedge) ou volumes agregados (Netting) de forma transparente para o resto do EA.

---

## Arquivos a Criar/Modificar na Fase 3

| Arquivo | Responsabilidade |
|---------|-----------------|
| `Include/SmartMoney/Trade/RiskManager.mqh` | Cálculo de lotes e validação de margem |
| `Include/SmartMoney/Trade/ExecutionEngine.mqh` | Abertura de ordens Limit/Market e tratamento de erros |
| `Include/SmartMoney/Trade/PositionManager.mqh` | Gestão de parciais, Break Even e Trailing Stop |
| `Include/SmartMoney/Trade/AccountTypeHandler.mqh` | Abstração para Hedge vs Netting |

## RESEARCH COMPLETE
