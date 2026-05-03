# Fase 1 — Research: Infraestrutura e Análise H4 (Bias)

**Fase:** 1 — Infraestrutura e Análise H4 (Bias)
**Data:** 2026-05-02 (regerado)

## Arquitetura Modular MQL5 — Padrões Recomendados

### Estrutura de Pastas Canônica para EA Complexo

```
MQL5/
├── Experts/
│   └── SmartMoney_EA.mq5          ← Arquivo principal (OnInit, OnTick, OnDeinit)
└── Include/
    └── SmartMoney/
        ├── Core/
        │   ├── Defines.mqh         ← Enums, constantes, structs globais
        │   ├── Config.mqh          ← Inputs e parâmetros configuráveis
        │   └── Utils.mqh           ← Funções utilitárias (logs, conversões)
        ├── Analysis/
        │   ├── HTFAnalyzer.mqh     ← Motor H4: bias, estrutura, liquidez
        │   ├── MTFAnalyzer.mqh     ← Motor M15: sweep, BOS, CHoCH
        │   └── LTFAnalyzer.mqh     ← Motor M1/M5: OB, FVG, entrada
        ├── Concepts/
        │   ├── SwingDetector.mqh   ← Detecção de swings (HH/HL/LH/LL)
        │   ├── LiquidityMap.mqh    ← Mapeamento de BSL/SSL
        │   ├── OrderBlock.mqh      ← Identificação de OBs
        │   ├── FVGDetector.mqh     ← Detecção de FVGs
        │   └── FibCalculator.mqh   ← Fibonacci e OTE
        ├── Execution/
        │   ├── TradeManager.mqh    ← Abertura/gestão de ordens
        │   ├── RiskCalc.mqh        ← Cálculo de lote por % de risco
        │   └── PositionManager.mqh ← Gestão de posição (BE, TP parcial, TS)
        ├── Filters/
        │   ├── SessionFilter.mqh   ← Kill Zones (London, NY, Asian)
        │   ├── NewsFilter.mqh      ← Calendário econômico MT5
        │   └── SpreadFilter.mqh    ← Filtro de spread
        ├── Visual/
        │   ├── ChartRenderer.mqh   ← Renderização de todos os objetos
        │   ├── Dashboard.mqh       ← Painel de status no canto do gráfico
        │   └── Styles.mqh          ← Cores, espessuras, estilos
        └── Logging/
            └── CSVLogger.mqh       ← Logging de decisões em CSV
```

### Padrão de Include Guards (obrigatório)

```cpp
#ifndef SMARTMONEY_HTFANALYZER_MQH
#define SMARTMONEY_HTFANALYZER_MQH
// ... código ...
#endif
```

### Padrão de classe para módulos

```cpp
class CHTFAnalyzer {
private:
    MqlRates m_rates[];
    int      m_lookback;
    ENUM_BIAS m_current_bias;
    
public:
    bool     Init(int lookback = 50);
    bool     Update();           // Chamado em nova vela H4
    ENUM_BIAS GetBias()          { return m_current_bias; }
    bool     IsBullish()         { return m_current_bias == BIAS_BULLISH; }
    bool     IsBearish()         { return m_current_bias == BIAS_BEARISH; }
    bool     IsNeutral()         { return m_current_bias == BIAS_NEUTRAL; }
};
```

---

## Detecção de Bias H4 — Algoritmo

### Estrutura de Mercado: HH/HL vs LH/LL

**Abordagem: N-bar pivot method** (mais confiável, sem repaint)

```cpp
// Swing High: High[i] é o maior High em N barras para cada lado
bool IsSwingHigh(int bar_index, int left_bars, int right_bars) {
    int highest = iHighest(_Symbol, PERIOD_H4, MODE_HIGH, 
                           left_bars + right_bars + 1, 
                           bar_index - right_bars);
    return (highest == bar_index);
}

// Swing Low: analogamente
bool IsSwingLow(int bar_index, int left_bars, int right_bars) {
    int lowest = iLowest(_Symbol, PERIOD_H4, MODE_LOW,
                         left_bars + right_bars + 1,
                         bar_index - right_bars);
    return (lowest == bar_index);
}
```

### Classificação de Bias

```
Estado da estrutura:
- Último Swing High > Swing High anterior = HH (tendência alta)
- Último Swing Low  > Swing Low anterior  = HL (tendência alta confirmada)
- BULLISH = HH + HL em sequência

- Último Swing High < Swing High anterior = LH (tendência baixa)
- Último Swing Low  < Swing Low anterior  = LL (tendência baixa confirmada)
- BEARISH = LH + LL em sequência

- Oscilando sem nova estrutura clara = NEUTRAL (range)
```

### Enum de Bias

```cpp
enum ENUM_BIAS {
    BIAS_BULLISH,
    BIAS_BEARISH,
    BIAS_NEUTRAL
};
```

### Otimização: Recalcular só em nova vela H4

```cpp
// Em OnTick():
static datetime last_h4_bar = 0;
MqlRates h4_rates[];
CopyRates(_Symbol, PERIOD_H4, 0, 1, h4_rates);

if (h4_rates[0].time != last_h4_bar) {
    last_h4_bar = h4_rates[0].time;
    htf_analyzer.Update();  // Recalcula bias, swings, liquidez
}
```

**Crítico:** `ArraySetAsSeries(h4_rates, true)` deve ser chamado antes de `CopyRates`.

---

## Liquidez Macro H4 — BSL e SSL

### Definição Algorítmica

- **BSL (Buy Side Liquidity):** Preços acima dos topos (Swing Highs) de H4 — onde stops de vendedores ficam
- **SSL (Sell Side Liquidity):** Preços abaixo dos fundos (Swing Lows) de H4 — onde stops de compradores ficam

### Struct de Zona de Liquidez

```cpp
struct SLiquidityZone {
    double    price;           // Nível de preço
    datetime  time;            // Tempo do swing
    bool      is_bsl;          // true = BSL, false = SSL
    bool      swept;           // true = já foi varrida
    int       bar_index;       // Índice da barra de origem
};
```

### Regra de Sweep

```
BSL swept: High[i] > BSL.price && Close[i] < BSL.price (wick above, close below)
SSL swept: Low[i]  < SSL.price && Close[i] > SSL.price (wick below, close above)
```

---

## Logging CSV — Padrão de Implementação

### Colunas do CSV

```
DateTime | Symbol | Timeframe | Event | Bias | SwingHigh | SwingLow | BSL | SSL | Note
```

### Padrão de append seguro

```cpp
void LogEvent(string event, string note = "") {
    string filename = "SmartMoney_" + _Symbol + "_log.csv";
    int fh = FileOpen(filename, FILE_CSV | FILE_WRITE | FILE_READ | FILE_ANSI);
    if (fh == INVALID_HANDLE) return;
    FileSeek(fh, 0, SEEK_END);
    FileWrite(fh, TimeToString(TimeCurrent()), _Symbol, 
              EnumToString(_Period), event, EnumToString(g_bias),
              DoubleToString(g_last_high, _Digits),
              DoubleToString(g_last_low, _Digits), note);
    FileClose(fh);
}
```

---

## Pontos de Atenção (Pitfalls)

| Risco | Prevenção |
|-------|-----------|
| Repaint de swings | Confirmar pivot com `right_bars` completos — nunca usar barra 0 como pivot |
| CopyRates falha em timeframe sem histórico | Verificar `copied > 0` sempre; solicitar carregamento de história no OnInit |
| Cálculo de bias em barra incompleta | Usar `bar_index >= 1` (barra fechada), nunca barra 0 (aberta) |
| OnTick() bloqueado por loops longos | Detectar nova vela por timestamp antes de recalcular |
| CSV corrompido por crash | Abrir/fechar por evento, não manter handle aberto |
| Enum não compilando | Declarar enums em Defines.mqh antes de qualquer include que os use |

---

## Arquivos a Criar na Fase 1

| Arquivo | Responsabilidade |
|---------|-----------------|
| `Experts/SmartMoney_EA.mq5` | Arquivo principal: OnInit, OnTick, OnDeinit |
| `Include/SmartMoney/Core/Defines.mqh` | Enums (ENUM_BIAS, ENUM_SIGNAL), structs (SSwingPoint, SLiquidityZone), constantes |
| `Include/SmartMoney/Core/Config.mqh` | Todos os inputs configuráveis do EA |
| `Include/SmartMoney/Core/Utils.mqh` | Funções utilitárias: nova vela, TimeToString, normalização |
| `Include/SmartMoney/Analysis/HTFAnalyzer.mqh` | Classe CHTFAnalyzer: bias, swings, liquidez macro H4 |
| `Include/SmartMoney/Logging/CSVLogger.mqh` | Classe CCSVLogger: append de eventos em CSV |

---

## Matriz de Cobertura de Requisitos (Fase 1)

| Requisito | Implementação alvo |
|-----------|--------------------|
| MTF-01 | `CHTFAnalyzer` classifica `BIAS_BULLISH`, `BIAS_BEARISH`, `BIAS_NEUTRAL` com pivots confirmados |
| MTF-02 | `SmartMoney_EA.mq5` bloqueia fluxo de entrada quando bias neutro (gating no loop principal) |
| MTF-03 | `CHTFAnalyzer` mantém níveis macro de BSL/SSL e marca sweep |
| INFRA-01 | Estrutura modular `Include/SmartMoney/{Core,Analysis,Logging}` com includes explícitos |
| INFRA-02 | `CCSVLogger` append-only com campos de auditoria |
| INFRA-03 | Recalcular análise apenas em nova barra H4 (`IsNewBar`) |
| INFRA-04 | Verificação de compilação limpa em MetaEditor/CLI |
| INFRA-05 | Preparação para backtest sem crash (init defensivo + validações de CopyRates) |

## Restrições de Implementação

- Não usar barra 0 para classificar estrutura (barra aberta).
- Não deixar loops de varredura sem limite de lookback configurável.
- Não manter handle de arquivo CSV aberto permanentemente.
- Não criar lógica de M15/M5 nesta fase (deferido por escopo).

## RESEARCH COMPLETE
