# SmartMoney_EA

## What This Is

SmartMoney_EA é um Expert Advisor para MetaTrader 5 que implementa de forma completa as metodologias SMC (Smart Money Concepts) e ICT (Inner Circle Trader). O robô analisa o mercado em três timeframes (H4, M15, M1/M5), detecta estruturas institucionais — Order Blocks, FVG, BOS, CHoCH, sweeps de liquidez — e executa operações de forma totalmente automática em pares Forex e exóticos (XAUUSD, US30, NAS100). O visual do robô é premium e institucional, exibindo todas as marcações no gráfico de forma clara e configurável.

## Core Value

O robô deve identificar corretamente o bias institucional (H4), confirmar o setup de liquidez (M15) e refinar a entrada na zona de confluência OB/FVG/OTE (M1/M5) — se essa cadeia de três timeframes não funcionar com precisão, tudo o mais é secundário.

## Current State

**Milestone v1.0 Shipped ✅** (2026-05-02)
- Pipeline MTF completo (H4/M15/M5) operacional.
- Execução resiliente com tratamento de erros de corretora.
- Crash recovery funcional via persistência binária.
- Interface visual premium localizada em Português.

## Current Milestone: v1.1 — Hardening & Refinamento Operacional

**Goal:** Garantir a estabilidade absoluta do motor SMC/ICT e otimizar a execução para trading em conta real.

**Target features:**
- **FIX-01 (Bug Audit):** Auditoria completa da detecção de BOS/CHoCH e mitigação de Order Blocks.
- **OPT-01 (Performance):** Redução do consumo de recursos no scanner MTF.
- **EXE-01 (Execution):** Refinamento do tratamento de slippage e requotes em alta volatilidade.
- **UI-01 (UX Polish):** Ajustes finos no dashboard visual para melhor legibilidade.

## Next Milestone Goals (v3.0)

- **ADV-01 (Multi-Par):** Escaneamento de múltiplos ativos em uma única instância do EA.
- **ADV-02 (Notificações):** Alertas via Telegram e Push para setups confirmados.
- **ADV-04 (ML Scoring):** Pontuação de qualidade de setups baseada em dados históricos.
- **ADV-06 (Silver Bullet):** Sessões de trading específicas do ICT (Silver Bullet windows).

## Requirements

### Validated

- [x] HTF H4: detecta tendência, bias e zonas de liquidez macro
- [x] MTF M15: detecta sweep de BSL/SSL, confirma BOS e CHoCH
- [x] LTF M1/M5: refina entrada em OB ou FVG dentro da zona OTE
- [x] Bias neutro no H4 bloqueia entradas automaticamente
- [x] Order Blocks (OB) bullish e bearish
- [x] Fair Value Gap (FVG)
- [x] Fibonacci OTE (Optimal Trade Entry)
- [x] Kill Zones (London, NY, Asian)
- [x] Gerenciamento de risco dinâmico e execução resiliente
- [x] Dashboard visual premium localizado em PT-BR
- [x] Crash Recovery e Persistência de Estado

### Out of Scope

- **Copy trading / sinais externos** — o robô analisa e opera de forma autônoma
- **Estratégias extras (RSI, MACD)** — puramente SMC/ICT
- **Interface web ou app mobile** — controle exclusivamente pelo MT5

## Context

- **Plataforma:** MetaTrader 5 — linguagem MQL5
- **Localização:** `c:\DEV\SGC-ICT-EA`
- **Metodologia:** SMC + ICT (Institucional)

---
*Last updated: 2026-05-02 após conclusão do Milestone v1.0*
