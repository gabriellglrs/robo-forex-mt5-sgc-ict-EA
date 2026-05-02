# PLAN: Fase 4 — Visual Premium no Gráfico

## Objetivo
Implementar a camada de visualização do SmartMoney_EA, transformando os dados analíticos e de execução em elementos gráficos elegantes e informativos no MetaTrader 5. O foco é uma estética "Premium" que auxilie a tomada de decisão sem poluir o gráfico.

## User Review Required

> [!IMPORTANT]
> **Performance:** O desenho de muitos objetos gráficos pode impactar a performance do terminal. Implementaremos um sistema de cache e atualização baseada em eventos (novo candle ou mudança de estado) para mitigar isso.

> [!NOTE]
> **Paleta de Cores:** Usaremos cores sutis (Alpha simulado) para as zonas para garantir que o preço sempre seja o elemento mais visível.

## Proposto

---

### [Componente] Visual Foundation

#### [NEW] [ObjectHandler.mqh](file:///c:/DEV/SGC-ICT-EA/MQL5/Include/SmartMoney/Visual/ObjectHandler.mqh)
Encapsulamento de funções nativas `ObjectCreate`, `ObjectSetInteger`, etc., para garantir consistência em todos os desenhos (prefixos, cores, estilos).

#### [NEW] [VisualManager.mqh](file:///c:/DEV/SGC-ICT-EA/MQL5/Include/SmartMoney/Visual/VisualManager.mqh)
Orquestrador principal da camada visual. Recebe referências do motor de análise e execução para desenhar o estado atual.

---

### [Componente] Zonas SMC (OB & FVG)

#### [MODIFY] [VisualManager.mqh](file:///c:/DEV/SGC-ICT-EA/MQL5/Include/SmartMoney/Visual/VisualManager.mqh)
- Adicionar lógica para desenhar retângulos de OB (Order Blocks).
- Adicionar lógica para desenhar zonas de FVG (Fair Value Gaps).
- Implementar "Auto-Cleanup": Remover zonas que foram mitigadas ou preenchidas.

---

### [Componente] Estrutura e Liquidez

#### [MODIFY] [VisualManager.mqh](file:///c:/DEV/SGC-ICT-EA/MQL5/Include/SmartMoney/Visual/VisualManager.mqh)
- Desenhar linhas de BOS (Break of Structure) e CHoCH (Change of Character) com labels identificadores.
- Desenhar linhas horizontais tracejadas para BSL (Buy-Side Liquidity) e SSL (Sell-Side Liquidity).
- Implementar o marcador de "Sweep" (varredura de liquidez).

---

### [Componente] Fibonacci & Dashbaord

#### [MODIFY] [VisualManager.mqh](file:///c:/DEV/SGC-ICT-EA/MQL5/Include/SmartMoney/Visual/VisualManager.mqh)
- Implementar desenho automático de Fibonacci no swing atual, com destaque visual para a zona OTE (62-79%).
- Implementar o **Dashboard de Status**: Painel no canto do gráfico mostrando Bias H4, Setup atual, filtros ativos e performance básica.

---

### [Componente] Integração Core

#### [MODIFY] [SmartMoney_EA.mq5](file:///c:/DEV/SGC-ICT-EA/MQL5/Experts/SmartMoney/SmartMoney_EA.mq5)
- Instanciar o `CVisualManager`.
- Chamar `VisualManager.Update()` no `OnTick()` (com throttle) ou no `OnTimer()`.
- Adicionar inputs de usuário para configurar cores e visibilidade (Modo Discreto vs. Premium).

## Plano de Verificação

### Testes Automatizados
- Não aplicável diretamente para UI, mas verificaremos se o número de objetos no gráfico não cresce infinitamente (Memory/Object Leak).

### Verificação Manual
1. Abrir o EA no Strategy Tester em modo visual.
2. Confirmar se OBs e FVGs aparecem e desaparecem corretamente.
3. Verificar se as labels de BOS/CHoCH acompanham a quebra da estrutura.
4. Validar o posicionamento do Dashboard em diferentes resoluções de tela.
5. Testar a troca de símbolo: os objetos antigos devem sumir e os novos aparecer instantaneamente.
