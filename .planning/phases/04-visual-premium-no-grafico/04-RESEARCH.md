# RESEARCH: Fase 4 — Visual Premium no Gráfico

## Objetivo
Pesquisar as melhores práticas e implementações técnicas para desenhar elementos visuais de Smart Money Concepts (SMC) no MetaTrader 5 (MQL5), garantindo alta performance, estética premium e gerenciamento eficiente do ciclo de vida dos objetos.

## Itens de Pesquisa

### 1. Objetos Gráficos no MQL5
- **Retângulos (OBJ_RECTANGLE):** Para Order Blocks e FVGs. Necessário suporte a transparência (via cores ARGB ou preenchimento).
- **Linhas de Tendência (OBJ_TREND):** Para BOS, CHoCH e Liquidez (BSL/SSL).
- **Rertração de Fibonacci (OBJ_FIBO):** Para OTE, configurando níveis específicos (0.618, 0.705, 0.79).
- **Símbolos e Setas (OBJ_ARROW):** Para marcação de entradas.
- **Labels (OBJ_LABEL / OBJ_TEXT):** Para descrições no gráfico.

### 2. Gerenciamento de Ciclo de Vida (Lifecycle)
- Como rastrear objetos associados a zonas específicas (ex: um OB no M15).
- Lógica de limpeza: `OnDeinit`, `OnChartEvent` (ao mudar timeframe/símbolo).
- Invalidação: Como remover o retângulo quando o preço "mitiga" o OB ou "preenche" o FVG.

### 3. Dashboard no Gráfico
- Opção A: Uso de `OBJ_RECTANGLE_LABEL` + `OBJ_LABEL` (simples, nativo).
- Opção B: `CChartCanvas` (permite transparência total e desenhos complexos, mas é mais pesado).
- Opção C: `CAppDialog` (standard library, mas pode ser "quadrado" demais para um visual premium).

### 4. Estética Premium
- Paleta de cores moderna (Deep Dark, Neon accents).
- Uso de transparência para não poluir o gráfico.
- Fontes modernas (ex: "Segoe UI", "Consolas").

## Resultados e Conclusões

### 1. Objetos SMC no Gráfico (OB, FVG, BOS, CHoCH)
- **Decisão Técnica:** Utilizar objetos nativos do MQL5 (`OBJ_RECTANGLE`, `OBJ_TREND`, `OBJ_TEXT`) em vez de `CCanvas`.
- **Raciocínio:** `CCanvas` oferece transparência real, mas exige mapeamento manual de coordenadas (preço/tempo -> pixel) que é propenso a erros em scrolls rápidos e zooms. Objetos nativos são gerenciados pelo terminal e funcionam perfeitamente com o histórico.
- **Estética:** Para o visual premium, usaremos cores suaves e pastéis com `OBJPROP_BACK = true` para que os candles fiquem à frente das zonas. Exemplo: Bullish OB = `C'0x20,0x40,0x20'` (Verde escuro profundo) ou cores como `clrDarkSlateGrey`.
- **Gerenciamento:** Cada objeto terá um prefixo único (ex: `SM_OB_bull_12345`) contendo o ID da zona ou timestamp para evitar colisões e facilitar a limpeza seletiva.

### 2. Dashboard de Status
- **Decisão Técnica:** Criar um painel usando `OBJ_RECTANGLE_LABEL` (fundo) e `OBJ_LABEL` (texto).
- **Design:** Canto superior direito. Fundo preto com 20-30% de "transparência" simulada (cores escuras). Bordas arredondadas (via pequenos quadrados nos cantos se necessário, ou apenas retângulos simples com bordas contrastantes).
- **Conteúdo:** Bias H4, Status do Setup, Filtros (Sessão, Spread, Notícias), Lucro do Dia, etc.

### 3. Gerenciamento de Ciclo de Vida (VisualManager)
- Criar uma classe `CVisualManager` no diretório `Include/SmartMoney/Visual/`.
- Métodos principais:
  - `UpdateOBs(CZoneArray &zones)`: Sincroniza zonas de OB com objetos no gráfico.
  - `UpdateFVGs(CZoneArray &zones)`: Idem para FVGs.
  - `DrawStructure(CStructureArray &structs)`: Desenha BOS/CHoCH.
  - `DrawLiquidity(CLiquidityArray &zones)`: Desenha BSL/SSL.
  - `ClearAll()`: Remove todos os objetos com o prefixo do EA.
- **Otimização:** Não redesenhar tudo em todo tick. Usar um timer ou evento de novo candle/mudança estrutural.

### 4. Estética de Cores (Paleta Sugerida)
- **Bullish (OB/FVG):** `clrMediumSeaGreen` (sutil) ou `clrDarkSlateGray`.
- **Bearish (OB/FVG):** `clrIndianRed` (sutil) ou `clrMaroon`.
- **Estrutura (BOS/CHoCH):** `clrLightGray` ou `clrSlateBlue`.
- **Dashboard:** Fundo `clrBlack`, Texto `clrWhite` ou `clrCyan`.
