# ROADMAP: SmartMoney_EA

**Milestone:** v1.0 — EA SMC/ICT Completo
**Total de fases:** 7
**Requisitos v1 cobertos:** 56/56 ✓

---

## Fase 1 — Infraestrutura e Análise H4 (Bias)

**Goal:** Montar a estrutura modular do projeto MQL5 e implementar o motor de análise HTF (H4) que define o bias institucional, detecta estrutura de mercado (HH/HL, LH/LL) e mapeia as zonas de liquidez macro (BSL/SSL).

**Requisitos cobertos:** MTF-01, MTF-02, MTF-03, INFRA-01, INFRA-03, INFRA-04

**Critérios de sucesso:**
1. O projeto MQL5 compila sem erros com estrutura de pastas modular (Include/, Experts/, etc.)
2. O robô lê o H4 e classifica corretamente o bias (bullish/bearish/neutro) com base em HH/HL ou LH/LL
3. Quando o bias é neutro, uma flag interna bloqueia entradas — verificável no log/prints
4. As zonas BSL e SSL do H4 são detectadas e armazenadas com preço e timestamp corretos
5. O motor HTF não bloqueia o OnTick() — execução assíncrona ou por evento de novo candle

**Planos:**
- 1.1 — Estrutura de pastas e arquivos base do projeto MQL5 (CoreConfig, Utils, Enums)
- 1.2 — Motor de análise H4: leitura de swings, classificação de estrutura (HH/HL/LH/LL), bias
- 1.3 — Detecção de liquidez macro no H4 (BSL acima de topos, SSL abaixo de fundos)
- 1.4 — Sistema de logging CSV (decisões, bias, zonas detectadas)

**Depends on:** —

---

## Fase 2 — Detecção de Conceitos ICT/SMC (M15 + LTF)

**Goal:** Implementar os detectores de todos os conceitos ICT obrigatórios: Order Blocks, FVG, BOS, CHoCH, sweep de liquidez, OTE Fibonacci, Premium/Discount, Inducement e MSS — nos timeframes M15 e M1/M5.

**Requisitos cobertos:** MTF-04, MTF-05, MTF-06, MTF-07, MTF-08, ICT-01 a ICT-12

**Critérios de sucesso:**
1. O robô detecta OB bullish e bearish no M15 com critérios corretos (último candle contrário antes de impulso)
2. O robô detecta FVG no M15 e M1/M5 e invalida zonas já mitigadas
3. BOS e CHoCH são detectados corretamente após sweep de liquidez no M15
4. O Fibonacci é calculado e desenhado automaticamente após swing relevante, com OTE (62–79%) identificado
5. A zona Premium/Discount é calculada corretamente com base no range HTF
6. O Inducement é identificado evitando entrada prematura em falso sinal
7. MSS é detectado como confirmação adicional de inversão estrutural
8. Kill Zones (London, NY, Asian) são calculadas corretamente em UTC

**Planos:**
- 2.1 — Detector de Order Blocks (bullish + bearish) com validação de mitigação
- 2.2 — Detector de FVG (bullish + bearish) com invalidação por preenchimento
- 2.3 — Detector de BOS e CHoCH no M15
- 2.4 — Detector de sweep de liquidez (BSL/SSL) no M15
- 2.5 — Calculadora Fibonacci automática + identificação de OTE + Premium/Discount
- 2.6 — Detector de Inducement e MSS

**Depends on:** Fase 1

---

## Fase 3 — Motor de Execução (Ordens e Gestão)

**Goal:** Implementar o motor completo de execução de ordens: abertura via Limit ou mercado, cálculo automático de lote por % de risco, SL posicionado atrás do sweep, TP parcial em 1:1, Break Even, Trailing Stop e suporte a Hedge/Netting.

**Requisitos cobertos:** EXEC-01 a EXEC-09

**Critérios de sucesso:**
1. O robô abre ordens Limit (ou mercado, conforme config) com lote calculado corretamente pelo % de risco
2. O SL é posicionado automaticamente além da mínima/máxima do sweep de liquidez
3. O TP parcial fecha 50% da posição ao atingir 1:1 RR
4. O Break Even é ativado automaticamente após o TP parcial
5. O Trailing Stop funciona corretamente após BE com distância configurável
6. O TP final é direcionado para a próxima liquidez relevante ou RR configurável
7. O robô detecta automaticamente contas Hedge vs Netting e adapta a lógica de gestão
8. O motor de execução funciona em EURUSD, GBPUSD, XAUUSD, US30, NAS100 sem modificações

**Planos:**
- 3.1 — Calculadora de lote por % de risco (capital × risco% / distância SL em pontos)
- 3.2 — Abertura de ordens (Limit e mercado) com SL/TP calculados
- 3.3 — Gestão de TP parcial (1:1) e Break Even automático
- 3.4 — Trailing Stop configurável após BE
- 3.5 — Detecção de Hedge/Netting e adaptação da lógica de posição

**Depends on:** Fase 2

---

## Fase 4 — Visual Premium no Gráfico

**Goal:** Implementar todos os elementos visuais no gráfico do MT5: retângulos de OB, zonas de FVG, linhas BOS/CHoCH, liquidez BSL/SSL, sweep markers, Fibonacci, setas de entrada/SL/TP e o dashboard de status no canto do gráfico.

**Requisitos cobertos:** VIS-01 a VIS-11

**Critérios de sucesso:**
1. OBs são desenhados como retângulos coloridos semi-transparentes (verde bullish, vermelho bearish) e removidos após mitigação
2. FVGs são exibidos como zonas sombreadas e removidos após preenchimento
3. BOS e CHoCH têm labels visíveis e cores diferentes para distinção clara
4. BSL/SSL são exibidos como linhas horizontais tracejadas com labels
5. O Fibonacci é desenhado com todos os níveis; OTE (62–79%) destacado em cor diferente
6. A seta de entrada, nível de SL e TP estão claramente marcados no gráfico ao abrir uma ordem
7. O dashboard no canto exibe: bias H4, setup ativo, filtros ativos, modo, último sinal
8. Ao trocar de símbolo ou timeframe, todos os objetos são limpos e recriados sem duplicação

**Planos:**
- 4.1 — Funções de desenho de OB (retângulos) e FVG (zonas) com controle de ciclo de vida
- 4.2 — Funções de desenho de BOS, CHoCH, BSL/SSL e sweep markers
- 4.3 — Funções de desenho do Fibonacci automático com destaque OTE
- 4.4 — Funções de desenho de entrada (setas, SL, TP) e limpeza de objetos
- 4.5 — Dashboard de status (painel informativo no canto do gráfico)
- 4.6 — Modo visual discreto vs destacado (configurável via input)

**Depends on:** Fase 2, Fase 3

---

## Fase 5 — Filtros e Painel de Configurações

**Goal:** Implementar todos os filtros configuráveis (sessão, notícias, spread, direção, horário) e expor todos os parâmetros do EA no painel de inputs do MT5 de forma organizada e documentada.

**Requisitos cobertos:** FILT-01 a FILT-11

**Critérios de sucesso:**
1. O filtro de sessão bloqueia entradas fora das Kill Zones selecionadas (London, NY, Asian)
2. O filtro de notícias bloqueia operações X min antes e Y min depois de eventos de alto impacto
3. O filtro de spread não abre ordem se spread atual > limite configurado
4. O modo semi-automático analisa e desenha mas não abre ordens — aguarda confirmação manual
5. Todos os 11 filtros/configurações são expostos no painel de inputs do MT5 com descrições claras
6. O dashboard visual reflete em tempo real o estado de cada filtro (ativo/bloqueado)
7. Os inputs estão organizados em grupos lógicos no painel do MT5 (Risco, Filtros, Visual, Execução)

**Planos:**
- 5.1 — Filtro de sessão (Kill Zones) com cálculo correto de UTC
- 5.2 — Filtro de notícias via calendário econômico MT5 (MQL5 Economic Calendar)
- 5.3 — Filtro de spread e filtro de horário personalizado
- 5.4 — Modo semi-automático e filtro de direção (só compra/venda/ambos)
- 5.5 — Organização e documentação completa dos inputs no painel do MT5

**Depends on:** Fase 3, Fase 4

---

## Fase 6 — Integração MTF Completa e Lógica de Sinal

**Goal:** Integrar todos os módulos (análise H4, detecção ICT M15, entrada M1/M5, filtros e visual) no fluxo principal do EA, implementar a lógica de sinal completa da cadeia H4→M15→M1/M5 e garantir que o robô tome decisões corretas de ponta a ponta.

**Requisitos cobertos:** MTF-01 a MTF-08 (integração), todos os EXEC + FILT em fluxo único

**Critérios de sucesso:**
1. O fluxo completo H4→M15→M1/M5 funciona sem falhas: bias define direção, M15 detecta setup, M1/M5 refina entrada
2. Quando qualquer filtro bloqueia, o robô NÃO abre ordem e o motivo aparece no log e no dashboard
3. O robô abre no máximo N operações por ativo e por dia conforme configurado
4. Em conta Netting, o robô gerencia corretamente a posição única por símbolo
5. Em conta Hedge, o robô mantém posições long e short independentes quando aplicável
6. Um backtest de 1 mês no Strategy Tester do MT5 (EURUSD, M15) termina sem crashes ou erros críticos
7. O robô identifica e loga corretamente pelo menos 10 setups válidos em dados históricos

**Planos:**
- 6.1 — Orquestrador principal: integração do fluxo H4→M15→M1/M5 no OnTick()/OnTimer()
- 6.2 — Máquina de estados do sinal (aguardando bias → aguardando sweep → aguardando BOS → refinando entrada → ordem aberta → gestão)
- 6.3 — Validação de filtros no fluxo de sinal + logging de bloqueios
- 6.4 — Testes de integração no Strategy Tester (EURUSD, XAUUSD, US30)

**Depends on:** Fase 4, Fase 5

---

## Fase 7 — Hardening, Backtest e Entrega Final

**Goal:** Realizar o hardening completo do EA: testes em múltiplos pares, validação de edge cases (conexão perdida, spread alto, conta sem margem), ajustes finais de performance, compilação limpa e preparação para uso em conta real ou demo.

**Requisitos cobertos:** INFRA-02 a INFRA-05, validação final de todos os requisitos v1

**Critérios de sucesso:**
1. O EA compila sem erros nem warnings no MetaEditor
2. Backtest de 3 meses em EURUSD, GBPUSD e XAUUSD finalizam sem crashes
3. Edge cases tratados: ordem rejeitada pelo broker, spread acima do limite, margem insuficiente, horário fora do permitido
4. O CSV de logging registra corretamente todas as decisões (bias, setup, entrada, SL, TP, filtros ativos)
5. Todos os 56 requisitos v1 estão marcados como completos no REQUIREMENTS.md
6. O EA está pronto para uso em conta demo com configurações reais

**Planos:**
- 7.1 — Edge case handling: ordens rejeitadas, margem insuficiente, reconexão
- 7.2 — Testes multi-par no Strategy Tester (GBPUSD, XAUUSD, NAS100)
- 7.3 — Revisão final de código, comentários e documentação inline
- 7.4 — Checklist de entrega e validação de todos os 56 requisitos v1

**Depends on:** Fase 6

---

## Backlog (v2)

- **999.1** — Modo multi-par (escaneamento simultâneo de múltiplos símbolos)
- **999.2** — Alertas via Telegram / push notification ao detectar setup
- **999.3** — Dashboard externo HTML com histórico de operações e métricas
- **999.4** — Detecção de NWOG/NDOG (New Week/Day Opening Gaps)
- **999.5** — Silver Bullet sessions (3h–4h, 10h–11h, 15h–16h NY)
- **999.6** — ML scoring de qualidade do setup

---

*Roadmap created: 2026-05-02*
*Last updated: 2026-05-02 after initial definition*
