# SMC/ICT EA - Diagnostico real e plano V2

Este documento substitui a versao anterior com base em leitura do codigo atual do robo, separando o que ja existe do que ainda falta.

## Escopo analisado

- `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5`
- `MQL5/Include/SmartMoney/Core/Config.mqh`
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh`
- `MQL5/Include/SmartMoney/Trade/RiskManager.mqh`
- `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh`
- `MQL5/Include/SmartMoney/Logging/CSVLogger.mqh`
- Estruturas de analise e orquestracao (HTF/MTF/LTF + FSM)

## 1) Ja implementado no robo

### 1.1 Estrutura SMC/ICT base

- Analise HTF/MTF/LTF com fluxo de bias -> setup -> execucao.
- Uso de conceitos BOS/CHOCH/MSS/OB/FVG no pipeline.
- Orquestracao por estados (FSM) para controlar transicao de sinal.

Evidencias:
- `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5:128`
- `MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh:81`
- `MQL5/Include/SmartMoney/Analysis/LTFAnalyzer.mqh:46`

### 1.2 Filtros operacionais

- Filtro de sessao (kill zones) implementado.
- Filtro de noticias implementado.
- Filtro de direcao manual vs bias implementado.

Evidencias:
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:27`
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:41`
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:50`

### 1.3 Risco e execucao

- Calculo de lote por percentual de risco e distancia do SL.
- Engine de execucao com `OrderCheck`, tentativa de ajuste de filling mode e fallback em margem baixa.

Evidencias:
- `MQL5/Include/SmartMoney/Trade/RiskManager.mqh:18`
- `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh:145`
- `MQL5/Include/SmartMoney/Trade/ExecutionEngine.mqh:195`

### 1.4 Logging e observabilidade

- Logger CSV ativo com log de decisoes e transicoes FSM.
- Dashboard/visual com estado e spread em tela.

Evidencias:
- `MQL5/Include/SmartMoney/Logging/CSVLogger.mqh:59`
- `MQL5/Include/SmartMoney/Logging/CSVLogger.mqh:81`
- `MQL5/Include/SmartMoney/Visual/VisualManager.mqh:302`

## 2) Faltante (gaps reais) e prioridade

## Alta prioridade

### 2.1 Reativar filtro de spread no gate principal

Situacao:
- O bloco de spread no `FilterManager` esta comentado.

Impacto:
- Entradas podem ocorrer em condicoes ruins de custo/execution.

Evidencia:
- `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:32`

### 2.2 SL/TP estrutural (hoje esta simplificado)

Situacao:
- SL/TP estao fixos por pontos (ex.: 200 points), sem usar estrutura atual do setup.

Impacto:
- RR inconsistente com SMC/ICT e pior aderencia por ativo/sessao.

Evidencia:
- `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5:170`

### 2.3 Limite de perda diaria e kill switch

Situacao:
- Nao ha bloqueio diario por drawdown realizado no dia.

Impacto:
- Risco de sobre-exposicao em dias ruins.

## Media prioridade

### 2.4 Score de setup (0-100)

Situacao:
- Nao ha camada de pontuacao para filtrar qualidade minima.

Impacto:
- Mais sinais marginais entram na fila de execucao.

### 2.5 Gestao ativa de posicao

Situacao:
- Nao ha fluxo claro de parcial, break-even estrutural e trailing por swing/FVG.

Impacto:
- Menor eficiencia na captura de R e protecao do capital.

### 2.6 Jornaling tecnico avancado

Situacao:
- Logger atual e util, mas nao registra MAE/MFE, tipo de liquidez e taxonomia completa de setup.

Impacto:
- Dificulta otimizar edge com base estatistica.

## Baixa prioridade

### 2.7 Modulo de validacao de backtest/walk-forward orientado por metas

Situacao:
- O processo pode existir operacionalmente, mas nao esta formalizado no robo com criterios de corte.

Impacto:
- Iteracao mais lenta na melhoria continua.

## 3) Plano V2 (ordem recomendada de implementacao)

1. Reativar e validar filtro de spread no `FilterManager`.
2. Trocar SL/TP fixo por logica estrutural baseada em swing/POI/FVG.
3. Adicionar limite diario de perda e kill switch de sessao/dia.
4. Implementar score de setup com threshold (ex.: operar apenas >= 75).
5. Adicionar gestao ativa (parcial, BE estrutural, trailing).
6. Expandir logger para MAE/MFE e tags de setup/liquidez.

## 4) Especificacao objetiva (if/then) para V2

- Se spread atual > `InpMaxSpread`, bloquear trade.
- Se `daily_loss_R >= max_daily_R`, bloquear novas entradas ate o proximo dia.
- Se `setup_score < min_score`, cancelar setup.
- Se `RR_projetado < RR_min`, cancelar setup.
- Se em `+1R` e estrutura confirmar, mover para BE.
- Se atingir liquidez interna alvo, parcial configurada.
- Se formar novo swing favoravel, atualizar trailing conforme regra.

## 5) Parametros novos sugeridos (inputs)

- `InpUseDailyLossLimit = true`
- `InpMaxDailyLossR = 2.0`
- `InpUseSetupScore = true`
- `InpMinSetupScore = 75`
- `InpMinRR = 2.0`
- `InpEnablePartials = true`
- `InpPartialAtR = 1.0`
- `InpPartialClosePct = 50.0`
- `InpUseStructureBE = true`
- `InpUseSwingTrailing = true`

## 6) Criterios de aceite da V2

- Nenhuma entrada ocorre com spread acima do limite.
- Nenhuma entrada nova apos bater perda diaria maxima.
- 100% das entradas registram score e motivo de aprovacao/reprovacao.
- SL/TP deixam de ser fixos e passam a ser derivados da estrutura.
- Relatorio CSV permite analise por MAE/MFE e tipo de setup.

## 7) Matriz de conceitos SMC/ICT (status atual)

Legenda de status:
- `OK`: presente no robo.
- `PARCIAL`: existe, mas sem cobertura completa ou sem gate forte.
- `NAO`: nao encontrado de forma implementada no fluxo de decisao.

- `BOS/CHOCH`: `PARCIAL` - estrutura M15 detectada, CHOCH dedicado nao esta explicito em toda a cadeia. Evidencia: `MQL5/Include/SmartMoney/Analysis/MTFAnalyzer.mqh:106`
- `MSS (LTF)`: `OK` - detectado no refinamento de entrada. Evidencia: `MQL5/Include/SmartMoney/Analysis/LTFAnalyzer.mqh:46`
- `Order Block (OB)`: `OK` - manager e uso no setup. Evidencia: `MQL5/Include/SmartMoney/Concepts/OrderBlock.mqh`
- `Fair Value Gap (FVG)`: `OK` - detector integrado no MTF. Evidencia: `MQL5/Include/SmartMoney/Concepts/FVGDetector.mqh`
- `Liquidity sweep`: `PARCIAL` - sweep existe em partes do fluxo/FSM, mas sem modulo amplo de pools. Evidencia: `MQL5/Include/SmartMoney/Core/SignalOrchestrator.mqh:208`
- `BSL/SSL basico`: `OK` - zonas de liquidez compradora/vendedora no HTF. Evidencia: `MQL5/Include/SmartMoney/Analysis/HTFAnalyzer.mqh:100`
- `Equal Highs / Equal Lows`: `NAO` - nao encontrado detector dedicado para EQH/EQL.
- `Premium / Discount (PD arrays)`: `NAO` - nao encontrado gate claro de premium/discount no filtro de entrada.
- `Kill Zones`: `OK` - filtro de sessao implementado. Evidencia: `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:41`
- `News filter`: `OK` - bloqueio por noticia configuravel. Evidencia: `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:50`
- `Spread filter`: `PARCIAL` - existe, mas comentado no manager. Evidencia: `MQL5/Include/SmartMoney/Filters/FilterManager.mqh:32`
- `SL/TP estrutural`: `NAO` - execucao atual usa modelo simplificado por pontos. Evidencia: `MQL5/Experts/SmartMoney/SmartMoney_EA.mq5:172`
- `Parcial + BE estrutural + trailing`: `NAO` - nao encontrado fluxo completo de gestao ativa.
- `Score de confluencia`: `NAO` - nao encontrado motor de score 0-100.
- `Limite de perda diaria / kill switch diario`: `NAO` - nao encontrado bloqueio diario por drawdown.
- `Journaling avancado (MAE/MFE/tags)`: `PARCIAL` - CSV existe, mas sem taxonomia completa. Evidencia: `MQL5/Include/SmartMoney/Logging/CSVLogger.mqh:59`

## 8) Proxima entrega sugerida (objetiva)

Para cobrir o que falta de SMC/ICT com maior impacto, implementar em sequencia:
1. `PD arrays` + `EQH/EQL` + pools de liquidez de dia/semana.
2. `SL/TP estrutural` com RR minimo e validacao pre-ordem.
3. `Gestao ativa` (parcial, BE estrutural, trailing por swing/FVG).
4. `Score de setup` e `limite diario de perda`.
