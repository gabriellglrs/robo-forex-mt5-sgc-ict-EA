# Requirements: SmartMoney_EA

**Defined:** 2026-05-02
**Core Value:** Identificar corretamente o bias institucional (H4), confirmar o setup de liquidez (M15) e refinar a entrada na confluência OB/FVG/OTE (M1/M5) — a cadeia MTF completa deve funcionar com precisão.

## v1 Requirements

### MTF — Análise Multi-Timeframe

- [x] **MTF-01**: O robô lê o H4 e classifica o bias como bullish, bearish ou neutro com base na estrutura de mercado (HH/HL ou LH/LL)
- [x] **MTF-02**: Quando o bias H4 é neutro/range, o robô bloqueia automaticamente novas entradas
- [x] **MTF-03**: O robô detecta zonas de liquidez macro (BSL e SSL) no H4
- [ ] **MTF-04**: O robô detecta sweep de BSL ou SSL no M15 alinhado ao bias H4
- [ ] **MTF-05**: O robô confirma BOS (Break of Structure) no M15 após o sweep
- [ ] **MTF-06**: O robô confirma CHoCH (Change of Character) no M15 como alternativa ao BOS
- [ ] **MTF-07**: O robô identifica o ponto de entrada refinado no M1 ou M5 dentro do OB ou FVG após confirmação M15
- [ ] **MTF-08**: O timeframe de entrada (M1 ou M5) é configurável pelo usuário

### ICT — Conceitos e Detecção

- [ ] **ICT-01**: O robô identifica Order Blocks bullish (OB de alta) — último candle de baixa antes de movimento de alta impulsivo
- [ ] **ICT-02**: O robô identifica Order Blocks bearish (OB de baixa) — último candle de alta antes de movimento de baixa impulsivo
- [ ] **ICT-03**: O robô valida se o OB foi mitigado (preço retornou à zona) antes de considerar entrada
- [ ] **ICT-04**: O robô identifica Fair Value Gaps (FVG) bullish e bearish — gaps de 3 candles sem sobreposição
- [ ] **ICT-05**: O robô monitora se o FVG foi preenchido (mitigado) e invalida a zona
- [ ] **ICT-06**: O robô identifica zonas de liquidez (BSL — Buy Side Liquidity acima de topos, SSL — Sell Side Liquidity abaixo de fundos)
- [ ] **ICT-07**: O robô detecta Premium e Discount Zones usando 50% do range HTF como divisor
- [ ] **ICT-08**: O robô calcula e traça automaticamente o Fibonacci após identificar o swing relevante
- [ ] **ICT-09**: O robô destaca a zona OTE (Optimal Trade Entry) entre 62% e 79% do Fibonacci
- [ ] **ICT-10**: O robô detecta Inducement — falso sinal antes do movimento real — e evita entrada prematura
- [ ] **ICT-11**: O robô identifica Market Structure Shift (MSS) como confirmação adicional de inversão
- [ ] **ICT-12**: Kill Zones são detectadas e usadas como filtro de horário (London 8h–10h UTC, NY 13h–15h UTC, Asian 0h–2h UTC)

### EXEC — Execução de Ordens

- [ ] **EXEC-01**: O robô entra via ordem Limit (pendente) posicionada no OB ou FVG — configurável para a mercado
- [ ] **EXEC-02**: O Stop Loss é posicionado automaticamente abaixo/acima do sweep de liquidez (além da mínima/máxima do sweep)
- [ ] **EXEC-03**: O Take Profit parcial é executado em 1:1 RR (50% da posição fechada)
- [ ] **EXEC-04**: O Take Profit final é direcionado para a próxima zona de liquidez relevante ou RR configurável
- [ ] **EXEC-05**: O Break Even é ativado automaticamente após o TP parcial ser atingido
- [ ] **EXEC-06**: O Trailing Stop é ativado após BE — distância configurável
- [ ] **EXEC-07**: O tamanho do lote é calculado automaticamente com base no % de risco do capital e na distância do SL
- [ ] **EXEC-08**: Suporte a contas Hedge e Netting — detectado automaticamente pelo robô
- [ ] **EXEC-09**: O robô funciona em qualquer par Forex principal e exótico (XAUUSD, US30, NAS100)

### VIS — Visual Premium no Gráfico

- [ ] **VIS-01**: OB bullish desenhado como retângulo verde semi-transparente; OB bearish como retângulo vermelho semi-transparente
- [ ] **VIS-02**: FVG desenhado como zona sombreada entre as três velas (azul claro ou amarelo)
- [ ] **VIS-03**: BOS desenhado com linha horizontal + label "BOS" visível
- [ ] **VIS-04**: CHoCH desenhado com linha horizontal + label "CHoCH" visível, diferenciado do BOS por cor
- [ ] **VIS-05**: Liquidez BSL/SSL desenhada com linhas horizontais tracejadas (ex: azul para BSL, laranja para SSL)
- [ ] **VIS-06**: Sweep marcado com seta ou ícone no candle de rompimento
- [ ] **VIS-07**: Fibonacci desenhado automaticamente com todos os níveis; zona OTE (62–79%) destacada em cor diferente
- [ ] **VIS-08**: Seta de entrada desenhada com direção (compra/venda), nível de SL e TP traçados no gráfico
- [ ] **VIS-09**: Painel (dashboard) no canto do gráfico exibe: bias HTF, setup ativo (sim/não), filtros ativos, último sinal, modo de operação
- [ ] **VIS-10**: Modo visual configurável: destacado (padrão) ou discreto (cores mais suaves, linhas finas)
- [ ] **VIS-11**: Objetos gráficos são limpos e recriados corretamente ao trocar de símbolo ou timeframe

### FILT — Filtros e Configurações

- [ ] **FILT-01**: Filtro de sessão configurável: ativar/desativar London, NY e Asian Kill Zone individualmente
- [ ] **FILT-02**: Filtro de notícias: bloquear operações X minutos antes e Y minutos depois de eventos de alto impacto (via calendário econômico MT5)
- [ ] **FILT-03**: Filtro de spread: não entrar se spread estiver acima de X pontos (configurável)
- [ ] **FILT-04**: Modo de direção: só compra / só venda / ambos (configurável)
- [ ] **FILT-05**: Modo automático/semi-automático: no semi-automático o robô analisa e desenha mas aguarda confirmação manual antes de abrir a ordem
- [ ] **FILT-06**: Risco por operação configurável em % do capital (ex: 0.5%, 1%, 2%)
- [ ] **FILT-07**: Máximo de operações abertas por ativo configurável
- [ ] **FILT-08**: Máximo de operações por dia configurável
- [ ] **FILT-09**: Horário permitido para operar: hora início e hora fim configuráveis
- [ ] **FILT-10**: RR mínimo para TP final configurável (ex: 1.5:1, 2:1, 3:1)
- [ ] **FILT-11**: Tipo de entrada configurável: ordem Limit (padrão) ou mercado

### INFRA — Infraestrutura e Qualidade

- [x] **INFRA-01**: Estrutura modular em MQL5 com arquivos separados por responsabilidade (análise HTF, MTF, LTF, execução, visual, filtros)
- [x] **INFRA-02**: Logging de decisões em arquivo CSV (símbolo, data/hora, bias, setup detectado, entrada, SL, TP, resultado)
- [x] **INFRA-03**: Cálculos MTF são não-bloqueantes — o robô não trava o terminal durante processamento
- [x] **INFRA-04**: O robô compila sem erros/warnings no MetaEditor do MT5
- [x] **INFRA-05**: O robô passa em backtest básico no Strategy Tester do MT5 (sem crash, ordens abertas e fechadas corretamente)

## v2 Requirements

### Avançados (pós-MVP)

- **ADV-01**: Modo multi-par — o robô escaneia múltiplos pares simultaneamente em um único EA
- **ADV-02**: Alertas via Telegram ou push notification quando um setup é detectado
- **ADV-03**: Dashboard externo (HTML/web) com histórico de operações e métricas de performance
- **ADV-04**: Machine Learning para scoring de qualidade do setup (com base em histórico de trades)
- **ADV-05**: Detecção de NWOG/NDOG (New Week/Day Opening Gaps) como zonas de interesse adicionais
- **ADV-06**: Suporte a Silver Bullet (janelas 3h–4h, 10h–11h, 15h–16h NY time) como sessões alternativas

## Out of Scope

| Feature | Motivo |
|---------|--------|
| Sinais externos / copy trading | O robô é autônomo; dependência de terceiros compromete a lógica SMC/ICT |
| Indicadores clássicos (RSI, MACD, Bollinger) | Puramente SMC/ICT — indicadores lagging contradizem a filosofia da estratégia |
| Interface web ou app mobile | Controle exclusivo pelo painel MT5 — sem dependências externas |
| Engine de backtesting própria | Backtesting será feito pelo Strategy Tester nativo do MT5 |
| Scalping < M1 | Abaixo de M1 o ruído é alto demais para leitura de estrutura SMC/ICT |
| Operações em futuros (não-MT5) | EA é exclusivo para MetaTrader 5 |

## Traceability

| Requisito | Fase | Status |
|-----------|------|--------|
| MTF-01 a MTF-08 | Fase 1 e 2 | Completo (H4) |
| ICT-01 a ICT-12 | Fase 2 | Pendente |
| EXEC-01 a EXEC-09 | Fase 3 | Pendente |
| VIS-01 a VIS-11 | Fase 4 | Pendente |
| FILT-01 a FILT-11 | Fase 5 | Pendente |
| INFRA-01 a INFRA-05 | Fase 1 | Completo |

**Cobertura:**
- Requisitos v1: 56 total
- Mapeados para fases: 56
- Não mapeados: 0 ✓

---
*Requirements defined: 2026-05-02*
*Last updated: 2026-05-02 after initial definition*
