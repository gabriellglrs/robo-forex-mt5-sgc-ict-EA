# Fase 2 — Research: Detecção de Conceitos ICT/SMC (M15 + LTF)

**Fase:** 2 — Detecção de Conceitos ICT/SMC (M15 + LTF)
**Data:** 2026-05-02

## 1. Order Blocks (OB) — Detecção e Mitigação

### Identificação de OB
- **Bullish OB**: O último candle de baixa antes de um movimento impulsivo de alta que quebra a estrutura (BOS).
- **Bearish OB**: O último candle de alta antes de um movimento impulsivo de baixa que quebra a estrutura (BOS).
- **Critério de Validação**: O movimento impulsivo deve ter "displacement" (velas grandes, preferencialmente deixando FVGs).

### Lógica de Mitigação
- Um OB é considerado **ativo** assim que formado.
- É considerado **mitigado** (e removido da lista de interesse para novas entradas) quando o preço toca o range do OB.
- Em MQL5, monitoramos `iHigh` e `iLow` do candle atual contra os limites do OB armazenado.

---

## 2. Fair Value Gaps (FVG)

### Identificação (Padrão de 3 Velas)
- **Bullish FVG**: `Low[i] > High[i-2]`. O gap está entre `High[i-2]` e `Low[i]`.
- **Bearish FVG**: `High[i] < Low[i-2]`. O gap está entre `Low[i-2]` e `High[i]`.

### Invalidação e Inversão (IFVG)
- **Mitigado**: Quando o preço preenche o gap.
- **Inversão (IFVG)**: Quando um Bullish FVG é fechado abaixo, ele pode atuar como resistência futura (e vice-versa).
- **Invalidação**: Fechamento de corpo de vela além do limite oposto do FVG.

---

## 3. Market Structure: BOS, CHoCH e MSS

### Conceitos
- **BOS (Break of Structure)**: Continuação da tendência atual. Rompimento do último Swing High (em tendência de alta) ou Swing Low (em tendência de baixa).
- **CHoCH (Change of Character)**: Primeira indicação de mudança de tendência. Ocorre quando o preço rompe o Swing Low que gerou o último HH (em tendência de alta) ou o Swing High que gerou o último LL (em tendência de baixa).
- **MSS (Market Structure Shift)**: Similar ao CHoCH, geralmente usado no timeframe de entrada (LTF) para confirmar a reversão após um sweep de liquidez HTF.

### Implementação MQL5
- Reutilizar o `SwingDetector` da Fase 1, mas aplicado ao M15.
- Monitorar fechamento de corpo (`iClose`) acima/abaixo dos níveis de swing para confirmar BOS/CHoCH. *Nota: Alguns traders usam apenas o wick, mas o fechamento de corpo é mais conservador e confiável.*

---

## 4. Fibonacci OTE e Premium/Discount

### Premium vs Discount
- Definido pelo range do último swing relevante (Swing Low ao Swing High).
- **Discount**: Preço abaixo de 50% do range (Ideal para COMPRAS).
- **Premium**: Preço acima de 50% do range (Ideal para VENDAS).

### OTE (Optimal Trade Entry)
- Zona de confluência entre os níveis **62%** e **79%** do Fibonacci.
- Entradas devem preferencialmente ocorrer nesta zona para maximizar o RR (Risk Reward).

---

## 5. Inducement e Liquidez (LTF)

### Inducement (IDM)
- Uma armadilha de liquidez antes de um ponto de interesse (POI) real (como um OB).
- O robô deve identificar o primeiro swing interno e tratá-lo como liquidez a ser varrida antes da entrada real no OB/FVG.

---

## 6. Kill Zones (Time Filters)

### Janelas Operacionais (NY Time)
- **Asian**: 20:00 - 00:00 (Foco em sweeps de liquidez do topo/fundo da Ásia).
- **London**: 02:00 - 05:00 (Foco em setups de continuação ou reversão).
- **New York**: 07:00 - 10:00 (A sessão mais volátil, ideal para ICT Silver Bullet).

### Implementação MQL5
- Converter horários de NY para o horário do servidor da corretora usando o offset de UTC.
- Usar `TimeCurrent()` e funções de extração de hora/minuto.

---

## Arquivos a Criar/Modificar na Fase 2

| Arquivo | Responsabilidade |
|---------|-----------------|
| `Include/SmartMoney/Analysis/MTFAnalyzer.mqh` | Motor M15: BOS, CHoCH, Sweeps M15 |
| `Include/SmartMoney/Analysis/LTFAnalyzer.mqh` | Motor M1/M5: Refinamento, Inducement, MSS |
| `Include/SmartMoney/Concepts/OrderBlock.mqh` | Classe `COrderBlock`: Detecção e mitigação |
| `Include/SmartMoney/Concepts/FVGDetector.mqh` | Classe `CFVGDetector`: Gaps e Inversões |
| `Include/SmartMoney/Concepts/FibCalculator.mqh` | Cálculo de OTE e Premium/Discount |
| `Include/SmartMoney/Filters/SessionFilter.mqh` | Lógica de Kill Zones baseada em horário NY |

## RESEARCH COMPLETE
