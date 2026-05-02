---
phase: 2
name: Detecção de Conceitos ICT/SMC (M15 + LTF)
padded_phase: 02
slug: deteccao-de-conceitos-ict-smc-m15-ltf
requirements: [MTF-04, MTF-05, MTF-06, MTF-07, MTF-08, ICT-01, ICT-02, ICT-03, ICT-04, ICT-05, ICT-06, ICT-07, ICT-08, ICT-09, ICT-10, ICT-11, ICT-12]
---

# Plan: Phase 2 — Detecção de Conceitos ICT/SMC (M15 + LTF)

Implementar os detectores lógicos para todos os conceitos fundamentais de ICT/SMC nos timeframes de Setup (M15) e Entrada (M1/M5), integrando filtros de sessão (Kill Zones).

## Waves

- **Wave 1: Componentes de Price Action (POIs)** — Classes para Order Blocks, FVG e Fibonacci/OTE.
- **Wave 2: Análise de Setup M15** — Motor de análise de estrutura (BOS/CHoCH) e liquidez no timeframe intermediário.
- **Wave 3: Refinamento e Sessões** — Motor de entrada (LTF), detecção de MSS, Inducement e filtros de horário NY.

## Tasks

### Wave 1: Componentes de Price Action (POIs)

#### [1.1] Implementar Gerenciador de Order Blocks
<read_first>
- .planning/phases/02-deteccao-de-conceitos-ict-smc-m15-ltf/02-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Concepts/OrderBlock.mqh` criado
- Classe `COrderBlock` identifica OBs bullish/bearish com displacement
- Implementa lógica de mitigação (tocar o range invalida o OB)
- Suporta armazenamento de múltiplos OBs em lista/array
</acceptance_criteria>
<action>
Criar a classe `COrderBlock` que monitora os candles passados em busca do padrão: Vela oposta -> Vela de impulso forte. Armazenar o preço High/Low, tempo e status de mitigação.
</action>

#### [1.2] Implementar Detector de Fair Value Gaps (FVG)
<read_first>
- .planning/phases/02-deteccao-de-conceitos-ict-smc-m15-ltf/02-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Concepts/FVGDetector.mqh` criado
- Detecta padrão de 3 velas e mapeia o gap
- Implementa lógica de invalidação por fechamento de corpo além do gap
</acceptance_criteria>
<action>
Criar a classe `CFVGDetector`. Implementar a varredura de histórico para encontrar `Low[i] > High[i-2]` (Bullish) ou `High[i] < Low[i-2]` (Bearish).
</action>

#### [1.3] Implementar Calculadora Fibonacci OTE e Premium/Discount
<read_first>
- .planning/phases/02-deteccao-de-conceitos-ict-smc-m15-ltf/02-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Concepts/FibCalculator.mqh` criado
- Calcula níveis 50%, 62% e 79% de um range dado
- Função para classificar se o preço atual está em Premium ou Discount
</acceptance_criteria>
<action>
Criar a classe `CFibCalculator` com métodos para calcular os níveis de OTE (Optimal Trade Entry) e retornar se o preço está favorável para a direção do bias HTF.
</action>

---

### Wave 2: Análise de Setup M15

#### [2.1] Implementar MTFAnalyzer (Motor M15)
<read_first>
- .planning/phases/01-infraestrutura-e-analise-h4-bias/01-RESEARCH.md
- Include/SmartMoney/Analysis/HTFAnalyzer.mqh
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Analysis/MTFAnalyzer.mqh` criado
- Detecta BOS e CHoCH no M15 usando fechamento de corpo
- Detecta sweeps de liquidez baseados em pavios no M15
- Integra instâncias de OB e FVG para o timeframe M15
</acceptance_criteria>
<action>
Criar a classe `CMTFAnalyzer`. Adaptar a lógica de swings para o timeframe M15 e implementar a detecção de rompimento de estrutura. Integrar os detectores da Wave 1 para mapear POIs ativos no M15.
</action>

---

### Wave 3: Refinamento e Sessões

#### [3.1] Implementar SessionFilter (Kill Zones)
<read_first>
- .planning/phases/02-deteccao-de-conceitos-ict-smc-m15-ltf/02-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Filters/SessionFilter.mqh` criado
- Implementa janelas London (02-05h NY), NY (07-10h NY) e Asian (20-00h NY)
- Função `IsInsideKillZone()` retorna se o horário atual é operável
</acceptance_criteria>
<action>
Criar a classe `CSessionFilter`. Implementar a conversão de horário do servidor para horário NY (considerando UTC offset) para validar as Kill Zones.
</action>

#### [3.2] Implementar LTFAnalyzer (Refinamento M1/M5)
<read_first>
- .planning/phases/02-deteccao-de-conceitos-ict-smc-m15-ltf/02-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Analysis/LTFAnalyzer.mqh` criado
- Identifica MSS (Market Structure Shift) no LTF
- Detecta confluência de OB/FVG entre M15 e LTF
</acceptance_criteria>
<action>
Criar a classe `CLTFAnalyzer`. Esta classe será responsável por monitorar o timeframe de entrada assim que um setup M15 for detectado, buscando a confirmação final via MSS.
</action>

#### [3.3] Integração e Validação de Lógica no EA
<read_first>
- Experts/SmartMoney_EA.mq5
</read_first>
<acceptance_criteria>
- EA instancia todos os novos módulos
- No `OnTick`, o fluxo analítico completo é executado: HTF (Bias) -> MTF (Setup) -> LTF (Confirmação)
- Filtro de sessão bloqueia análise fora das Kill Zones
- Log CSV atualizado para incluir eventos de BOS/CHoCH e POIs detectados
</acceptance_criteria>
<action>
Atualizar o `SmartMoney_EA.mq5` para integrar o `CMTFAnalyzer`, `CLTFAnalyzer` e `CSessionFilter`. Implementar a lógica de decisão em cascata: Só busca setup M15 se houver Bias H4; só busca entrada LTF se houver setup M15 e estiver em Kill Zone.
</action>

---

## Verification Plan

### Automated Tests
- Verificar compilação de cada novo arquivo `.mqh` individualmente.
- Validar cálculos de Fibonacci contra calculadora externa.

### Manual Verification
1. Abrir MT5 e carregar o EA.
2. Observar no terminal (aba Experts) se o robô identifica corretamente BOS/CHoCH ao percorrer o histórico.
3. Verificar se o log CSV registra a criação e mitigação de OBs e FVGs.
4. Validar se o robô "dorme" fora dos horários de Kill Zone configurados.
5. Em backtest, conferir se os MSS ocorrem após sweeps de liquidez conforme a teoria ICT.
