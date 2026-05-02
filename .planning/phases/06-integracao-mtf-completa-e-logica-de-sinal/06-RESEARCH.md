# Phase 6: Integração MTF Completa e Lógica de Sinal - Research

## Objetivo
Pesquisar a melhor arquitetura para integrar os módulos H4, M15 e LTF (M1/M5) através de uma máquina de estados robusta, garantindo sincronização de dados MTF e execução resiliente no MetaTrader 5.

## Descobertas Principais

### 1. Arquitetura da Máquina de Estados (FSM)
- **Implementação Recomendada:** Para o SmartMoney_EA, um modelo centralizado no `OnTick` com uma classe `CSignalOrchestrator` é o mais equilibrado.
- **Estados Definidos:**
    - `STATE_IDLE`: Aguardando Bias H4.
    - `STATE_WAITING_M15_SETUP`: Bias H4 presente, monitorando sweep/BOS/CHoCH no M15.
    - `STATE_WAITING_LTF_CONFIRMATION`: Setup M15 detectado, aguardando MSS no M1/M5.
    - `STATE_WAITING_RETEST`: MSS detectado, aguardando retorno ao POI (OB/FVG).
    - `STATE_READY_TO_EXECUTE`: Condições de entrada (Limit ou Market) satisfeitas.
    - `STATE_IN_TRADE`: Posição aberta, delegando para o motor de gestão.
- **Transições:** As transições devem ser atômicas e registradas no log para auditoria.

### 2. Sincronização e Validação MTF
- **Disponibilidade de Dados:** Antes de processar a máquina de estados, o EA deve verificar se os dados de H4 e M15 estão carregados usando `BarsCalculated()` ou `SeriesInfoInteger()`.
- **Alinhamento Temporal:** Ao buscar o POI do M15 enquanto opera no M1, deve-se usar o tempo do candle atual (`TimeCurrent()` ou `iTime` do M1) para indexar corretamente o M15 via `iBarShift()`.
- **Evitar "Index Assuming":** Nunca assumir que `Rates[1]` no M1 corresponde a um estado específico no M15.

### 3. Lógica de Expiração e Invalidação
- **Expiração por Tempo:** Se o setup M15 expira em 5 candles, calculamos `ExpirationTime = M15_BarOpenTime + (5 * 15 * 60)`.
- **Expiração por Preço:** O setup é invalidado se o preço romper o extremo oposto do sweep que originou o sinal.
- **Distância do POI:** Se o preço se afastar `X` pontos do POI sem ativar o sinal, o estado volta para `STATE_WAITING_M15_SETUP`.

### 4. Execução Hybrid (Limit + Market)
- **Fluxo de Ordem:**
    1. Ao entrar em `STATE_WAITING_RETEST`, coloca-se uma ordem `BuyLimit`/`SellLimit` no nível do OB/FVG.
    2. Se o preço não atingir o Limit mas confirmar continuação (ex: novo BOS no LTF) e ainda estiver em zona de RR aceitável, o EA pode cancelar o Limit e entrar a Market.
- **Segurança:** O EA deve armazenar o `Ticket` da ordem pendente e verificar seu status antes de qualquer nova tentativa de execução.

### 5. Integração com Filtros Temporários
- **Wait Policy:** Se um filtro (ex: Spread ou Notícia) bloquear a entrada, o estado muda para `STATE_BLOCKED`.
- **Polling:** A cada tick no estado `STATE_BLOCKED`, o EA verifica se o filtro liberou. Se liberar e o setup ainda for tecnicamente válido (preço/tempo), a transição para `STATE_READY` ocorre.

## Recomendações Técnicas

1. **Classe Orchestrator:** Criar `CSignalOrchestrator.mqh` para centralizar a `ENUM_SIGNAL_STATE` e a lógica de transição.
2. **OnTimer para Timeouts:** Usar o `OnTimer` (1s ou 5s) para limpar estados expirados, evitando depender apenas de ticks em mercados lentos.
3. **Persistência de Estado:** Embora a V1 não exija, considerar salvar o estado atual em `GlobalVariables` para recuperação após reinicialização do terminal.
4. **Visual Debug:** O Dashboard deve exibir o estado da máquina de forma textual e clara.

## Referências
- MQL5 Documentation: `iBarShift`, `CopyRates`, `CTrade`.
- Padrões de Design: Finite State Machine (FSM) em sistemas de trading.

---
*Research completed: 2026-05-02*
