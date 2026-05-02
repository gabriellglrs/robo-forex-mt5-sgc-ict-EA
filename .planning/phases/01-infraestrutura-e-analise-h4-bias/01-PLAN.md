---
phase: 1
name: Infraestrutura e Análise H4 (Bias)
padded_phase: 01
slug: infraestrutura-e-analise-h4-bias
requirements: [MTF-01, MTF-02, MTF-03, INFRA-01, INFRA-02, INFRA-03, INFRA-04, INFRA-05]
---

# Plan: Phase 1 — Infraestrutura e Análise H4 (Bias)

Implementar a estrutura básica do projeto SmartMoney_EA e o motor de análise do timeframe H4 para determinar o Bias institucional e níveis de liquidez macro.

## Waves

- **Wave 1: Esqueleto e Configuração** — Criação da estrutura de pastas e arquivos base de definição.
- **Wave 2: Motor de Análise H4** — Implementação da detecção de estrutura e liquidez no H4.
- **Wave 3: Logging e Validação** — Implementação do log CSV e integração no Expert Advisor principal.

## Tasks

### Wave 1: Esqueleto e Configuração

#### [1.1] Criar estrutura de pastas e arquivos base
<read_first>
- .planning/phases/01-infraestrutura-e-analise-h4-bias/01-RESEARCH.md
</read_first>
<acceptance_criteria>
- Pasta `Include/SmartMoney/Core/` criada
- Pasta `Include/SmartMoney/Analysis/` criada
- Pasta `Include/SmartMoney/Logging/` criada
- Arquivos `Defines.mqh`, `Config.mqh`, `Utils.mqh` criados com include guards
</acceptance_criteria>
<action>
Criar a estrutura de diretórios e os arquivos de cabeçalho base em `MQL5/Include/SmartMoney/`.
- `Defines.mqh`: Definir `ENUM_BIAS` (BULLISH, BEARISH, NEUTRAL) e structs `SSwingPoint`, `SLiquidityZone`.
- `Config.mqh`: Adicionar inputs básicos (Risco%, Periodo_HTF=H4, Lookback_HTF=50).
- `Utils.mqh`: Implementar função `IsNewBar(ENUM_TIMEFRAMES period)`.
</action>

#### [1.2] Criar arquivo principal do Expert Advisor
<read_first>
- .planning/phases/01-infraestrutura-e-analise-h4-bias/01-CONTEXT.md
</read_first>
<acceptance_criteria>
- `Experts/SmartMoney_EA.mq5` criado
- Inclui os arquivos da Wave 1.1
- Compila sem erros (mesmo que vazio)
</acceptance_criteria>
<action>
Criar `MQL5/Experts/SmartMoney_EA.mq5` com as funções de evento padrão (`OnInit`, `OnDeinit`, `OnTick`). Incluir os arquivos de cabeçalho criados na tarefa anterior.
</action>

---

### Wave 2: Motor de Análise H4

#### [2.1] Implementar HTFAnalyzer para Bias e Estrutura
<read_first>
- .planning/phases/01-infraestrutura-e-analise-h4-bias/01-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Analysis/HTFAnalyzer.mqh` criado
- Classe `CHTFAnalyzer` detecta Swing High/Low usando pivot de 5 barras
- Identifica HH/HL e LH/LL corretamente
- Define o Bias de acordo com a sequência de swings
</acceptance_criteria>
<action>
Implementar a lógica de detecção de estrutura no arquivo `HTFAnalyzer.mqh`. Usar `CopyRates` para obter dados de H4 e processar os últimos N candles para encontrar pivots. Implementar a máquina de estados para transição de Bias baseada nos últimos dois swings de alta e dois de baixa.
</action>

#### [2.2] Implementar Detecção de Liquidez (BSL/SSL)
<read_first>
- .planning/phases/01-infraestrutura-e-analise-h4-bias/01-RESEARCH.md
</read_first>
<acceptance_criteria>
- `CHTFAnalyzer` armazena os níveis de BSL e SSL mais recentes
- Detecta sweeps (rompimento falso) de liquidez no H4
</acceptance_criteria>
<action>
Adicionar lógica à classe `CHTFAnalyzer` para mapear os topos e fundos mais significativos como zonas de BSL (Buy Side Liquidity) e SSL (Sell Side Liquidity). Marcar zonas como "swept" quando o preço ultrapassa o nível mas fecha dentro do range.
</action>

---

### Wave 3: Logging e Validação

#### [3.1] Implementar Logger CSV
<read_first>
- .planning/phases/01-infraestrutura-e-analise-h4-bias/01-RESEARCH.md
</read_first>
<acceptance_criteria>
- `Include/SmartMoney/Logging/CSVLogger.mqh` criado
- Escreve linha no CSV com Timestamp, Símbolo, Bias, BSL e SSL
</acceptance_criteria>
<action>
Implementar a classe `CCSVLogger` para gerenciar a escrita de logs em arquivo. Garantir o uso correto de `FileOpen`, `FileSeek` e `FileWrite` para evitar corrupção de dados.
</action>

#### [3.2] Integração Final e Teste de Compilação
<read_first>
- Experts/SmartMoney_EA.mq5
</read_first>
<acceptance_criteria>
- EA instancia `CHTFAnalyzer` e `CCSVLogger`
- No `OnTick`, o Bias é atualizado e logado a cada nova vela de H4
- Compilação limpa (0 erros, 0 warnings)
</acceptance_criteria>
<action>
Finalizar o `SmartMoney_EA.mq5` instanciando as classes globais. No `OnInit`, inicializar os motores. No `OnTick`, verificar se há uma nova vela de H4; se sim, disparar o `Update()` do analyzer e logar o resultado.
</action>

---

## Verification Plan

### Automated Tests
- Executar compilação via CLI (se disponível) ou MetaEditor.
- Verificar existência dos arquivos no diretório `MQL5/`.

### Manual Verification
1. Abrir MetaTrader 5 e carregar o `SmartMoney_EA` em um gráfico (ex: EURUSD).
2. Verificar na aba "Experts" se o robô inicializa sem erros.
3. Aguardar nova vela ou forçar atualização para ver o log CSV sendo criado em `MQL5/Files`.
4. Abrir o CSV e conferir se o Bias detectado condiz com a estrutura visual do gráfico de H4.
5. Verificar se as mensagens de log aparecem corretamente ao detectar BSL/SSL.
