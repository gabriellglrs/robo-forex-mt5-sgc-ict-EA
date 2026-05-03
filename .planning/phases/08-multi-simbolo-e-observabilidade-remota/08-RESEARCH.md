# Phase 8 — Research (Multi-Símbolo e Observabilidade Remota)

**Date:** 2026-05-02  
**Scope:** ADV-01, ADV-02

## Objective

Definir abordagem técnica para operar múltiplos símbolos em uma única instância do EA e emitir alertas remotos (Telegram + Push MT5) sem quebrar a FSM existente.

## Codebase Findings

- `SmartMoney_EA.mq5` hoje processa apenas `_Symbol` no `OnTick`.
- `CSignalOrchestrator` mantém estado único (`m_state`, `m_poi_level`, `m_setup_bias`) e consulta `_Symbol` internamente.
- `CExecutionEngine` e `CCSVLogger` também operam no contexto do símbolo atual.
- Estrutura modular já permite extensão por novos arquivos `Core/` e `Integrations/Notifications`.

## External API Findings (MQL5)

### Telegram via `WebRequest`
- `WebRequest` é síncrono (bloqueia execução enquanto aguarda resposta).
- URL deve estar liberada em **Tools > Options > Expert Advisors > Allow WebRequest for listed URL**.
- Para Telegram, usar endpoint `https://api.telegram.org` (ou URL completa de `sendMessage`).
- Recomenda-se timeout curto (ex.: 1000–3000ms) e retries limitados para não degradar `OnTick`.

### Push MT5 via `SendNotification`
- `SendNotification(string message)` envia para IDs configurados no tab **Notifications** do terminal.
- Retorna `bool`; falha deve ser logada e não pode interromper fluxo da FSM.

## Recommended Architecture

1. **Isolamento por símbolo**
   - Introduzir estrutura de runtime por símbolo (estado FSM, timestamps, cooldown de alerta, handles dos analisadores).
   - Evitar compartilhar `m_state` entre símbolos; cada símbolo deve evoluir independentemente.

2. **Scheduler com throttle**
   - Em `OnTick`, iterar lista de símbolos validada de `InpSymbolsList`.
   - Processar símbolo apenas quando `TimeCurrent() - last_scan_time >= throttle` (D-02).
   - Respeitar `MaxConcurrentSymbols` para não saturar terminal.

3. **Notificador desacoplado**
   - Criar módulo dedicado (`RemoteNotifier`) para Telegram + Push.
   - Integrar via evento de prontidão (`STATE_READY_TO_EXECUTE`) para evitar spam intermediário (D-05, D-07).
   - Implementar deduplicação por símbolo+evento com cooldown configurável (D-08).

4. **Resiliência de envio**
   - Retry curto com backoff incremental para Telegram (D-06).
   - Fallback para CSV/local log quando HTTP falhar.

## Constraints & Pitfalls

- `WebRequest` não roda no Strategy Tester da mesma forma que em live; precisa fallback de simulação/log.
- Alto número de símbolos + timeframes pode elevar custo de CPU; throttle e limite de concorrência são obrigatórios.
- Chamadas de rede dentro de `OnTick` devem ser mínimas; enviar apenas em transição para estado executável.

## Phase Planning Implications

- Plano deve criar primeiro contratos/configuração multi-símbolo, depois notificador, e por fim wiring no loop principal.
- Testes automatizados serão por comandos de validação estática (grep/compilação) com foco em:
  - novos inputs,
  - isolamento por símbolo,
  - gatilho de alerta apenas em estado correto,
  - retries/cooldown implementados.
