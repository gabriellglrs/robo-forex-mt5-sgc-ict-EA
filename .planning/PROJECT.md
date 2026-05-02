# SmartMoney_EA

## What This Is

SmartMoney_EA é um Expert Advisor para MetaTrader 5 que implementa de forma completa as metodologias SMC (Smart Money Concepts) e ICT (Inner Circle Trader). O robô analisa o mercado em três timeframes (H4, M15, M1/M5), detecta estruturas institucionais — Order Blocks, FVG, BOS, CHoCH, sweeps de liquidez — e executa operações de forma totalmente automática em pares Forex e exóticos (XAUUSD, US30, NAS100). O visual do robô é premium e institucional, exibindo todas as marcações no gráfico de forma clara e configurável.

## Core Value

O robô deve identificar corretamente o bias institucional (H4), confirmar o setup de liquidez (M15) e refinar a entrada na zona de confluência OB/FVG/OTE (M1/M5) — se essa cadeia de três timeframes não funcionar com precisão, tudo o mais é secundário.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. -->

(Nenhum ainda — será validado após entrega)

### Active

#### Análise Multi-Timeframe (MTF)
- [ ] HTF H4: detecta tendência, bias (bullish/bearish/neutro) e zonas de liquidez macro
- [ ] MTF M15: detecta sweep de BSL/SSL, confirma BOS e CHoCH
- [ ] LTF M1/M5: refina entrada em OB ou FVG dentro da zona OTE do Fibonacci
- [ ] Bias neutro/range no H4 bloqueia entradas automaticamente

#### Conceitos ICT/SMC Obrigatórios
- [ ] Order Blocks (OB) bullish e bearish — identificação e validação
- [ ] Fair Value Gap (FVG/Imbalance) — identificação e monitoramento de mitigação
- [ ] Break of Structure (BOS) — detecção em M15
- [ ] Change of Character (CHoCH) — detecção em M15
- [ ] Fibonacci OTE (Optimal Trade Entry 62–79%) — calculado automaticamente após swing
- [ ] Liquidity Sweeps (BSL/SSL) — varredura de liquidez acima/abaixo de topos e fundos
- [ ] Premium/Discount Zones — identificação de metade do range para direção de entrada
- [ ] Kill Zones (sessões London 8h–10h UTC, NY 13h–15h UTC, Asian)
- [ ] Market Structure Shift (MSS) — confirmação de inversão estrutural
- [ ] Inducement — identificação de armadilha antes do movimento real

#### Execução Automática
- [ ] Entradas via ordens pendentes (Limit) ou a mercado — configurável
- [ ] Stop Loss posicionado atrás do sweep/liquidez (abaixo do OB ou da mínima do sweep)
- [ ] TP parcial em 1:1 (50% da posição)
- [ ] TP final na próxima zona de liquidez relevante ou RR configurável
- [ ] Break Even automático após parcial ou após RR mínimo configurável
- [ ] Trailing Stop configurável após BE

#### Visual Premium no Gráfico
- [ ] OB bullish/bearish em retângulos coloridos suaves (verde/vermelho semi-transparente)
- [ ] FVG em zonas sombreadas semi-transparentes
- [ ] BOS e CHoCH com labels visíveis e linhas horizontais
- [ ] Liquidez BSL/SSL com linhas horizontais tracejadas
- [ ] Sweep marcado com seta ou ícone específico
- [ ] Fibonacci desenhado automaticamente (OTE 62–79% destacado)
- [ ] Setas de entrada, nível de SL e TP no gráfico
- [ ] Painel (dashboard) no canto do gráfico: bias HTF, último sinal, modo ativo, status dos filtros
- [ ] Estilo configurável: modo destacado (padrão) ou discreto

#### Filtros e Configurações Obrigatórios
- [ ] Filtro de sessão: ativar/desativar London, NY e Asian Kill Zone individualmente
- [ ] Filtro de notícias: bloquear X minutos antes/depois de eventos de alto impacto (Economic Calendar MT5)
- [ ] Filtro de spread: não entrar se spread > X pontos (configurável)
- [ ] Modo de operação: só compra / só venda / ambos
- [ ] Modo automático / semi-automático (só analisa e desenha, aguarda confirmação manual)
- [ ] Risco por operação em % do capital (ex: 1%, 2%)
- [ ] Máximo de operações abertas por ativo e por dia
- [ ] Horário permitido para operar (hora início / hora fim)
- [ ] RR mínimo configurável para TP final (ex: 2:1, 3:1)

#### Compatibilidade e Robustez
- [ ] Compatível com qualquer broker MT5 (ECN, STP, Market Maker)
- [ ] Suporte a contas Hedge e Netting (detecção automática)
- [ ] Funciona em qualquer par Forex principal e exótico (XAUUSD, US30, NAS100)
- [ ] Logging e diagnóstico: registra decisões em CSV para backtesting e análise

### Out of Scope

- **Copy trading / sinais externos** — o robô analisa e opera de forma autônoma, sem depender de sinais de terceiros
- **Estratégias extras (RSI, MACD, Bollinger)** — puramente SMC/ICT, sem indicadores clássicos como confirmação primária
- **Interface web ou app mobile** — controle exclusivamente pelo painel no MT5
- **Backtesting automatizado via código** — será feito pelo Strategy Tester do MT5, não por engine própria

## Context

- **Plataforma:** MetaTrader 5 — linguagem MQL5
- **Projeto separado** do Fimathe-TDC existente em `c:\DEV\Fimathe-TDC`
- **Localização:** `c:\DEV\SGC-ICT-EA` — projeto greenfield
- **Experiência de referência:** desenvolvedor já tem EA Fimathe em MQL5, conhece a stack
- **Metodologia:** SMC + ICT são estratégias institucionais baseadas em leitura de fluxo de ordens, liquidez e estrutura de mercado — sem indicadores lagging
- **Mercados-alvo:** Forex principais (EURUSD, GBPUSD, USDJPY), XAUUSD, US30, NAS100

## Constraints

- **Stack:** MQL5 (MetaTrader 5) — linguagem obrigatória para EAs nativos na plataforma
- **Compatibilidade:** Deve funcionar em contas Hedge e Netting sem necessidade de configuração manual do tipo de conta
- **Performance:** Cálculos MTF devem ser não-bloqueantes — o robô não pode travar o gráfico durante processamento
- **Visual:** Todos os objetos gráficos devem ser limpos e recriados corretamente ao trocar de timeframe ou símbolo
- **Privacidade:** Sem dependência de APIs externas para dados de mercado (usa apenas feed nativo do MT5)

## Key Decisions

| Decisão | Racional | Resultado |
|---------|----------|-----------|
| Estrutura MTF: H4 → M15 → M1/M5 | Padrão ICT clássico — H4 para bias macro, M15 para setup, M1/M5 para entrada refinada | — Pendente |
| Entrada por ordem Limit (padrão) | Melhor preenchimento de preço, característico da abordagem institucional (OB/FVG como zona de entrada) | — Pendente |
| SL atrás do sweep de liquidez | Proteção pela lógica institucional — o SL fica além do ponto que o mercado "não deveria" voltar | — Pendente |
| TP parcial em 1:1 + TP final na próxima liquidez | Equilibra take profit seguro com captura do movimento maior | — Pendente |
| Dashboard inline no MT5 (sem web/app) | Simplicidade e zero dependências externas — controle total pelo MT5 | — Pendente |
| Projeto separado do Fimathe-TDC | SMC/ICT é uma estratégia completamente diferente; manter bases de código independentes evita conflitos | — Pendente |

## Evolution

Este documento evolui a cada transição de fase e marco de milestone.

**Após cada transição de fase** (via `/gsd-transition`):
1. Requisitos invalidados? → Mover para Out of Scope com motivo
2. Requisitos validados? → Mover para Validated com referência de fase
3. Novos requisitos surgiram? → Adicionar em Active
4. Decisões a registrar? → Adicionar em Key Decisions
5. "What This Is" ainda está preciso? → Atualizar se houver desvio

**Após cada milestone** (via `/gsd-complete-milestone`):
1. Revisão completa de todas as seções
2. Verificação do Core Value — ainda é a prioridade certa?
3. Auditoria do Out of Scope — razões ainda válidas?
4. Atualizar Context com o estado atual

---
*Last updated: 2026-05-02 após inicialização*
