# Phase 8: Multi-Simbolo e Observabilidade Remota - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md; this log preserves selected defaults used for autonomous progression.

**Date:** 2026-05-02
**Phase:** 08-multi-simbolo-e-observabilidade-remota
**Areas discussed:** Escopo multi-simbolo, Isolamento de estado, Telegram alerts, Push alerts

---

## Escopo multi-simbolo

| Option | Description | Selected |
|--------|-------------|----------|
| Lista estatica por input | `SymbolsList` definido pelo usuario, validado no init | ✓ |
| Descoberta automatica de Market Watch | Escaneamento dinamico de simbolos disponiveis | |

**User's choice:** Autonomous default selected: Lista estatica por input
**Notes:** Mais seguro para inicio da fase, reduz variabilidade de ambiente e facilita reproducao.

---

## Isolamento de estado

| Option | Description | Selected |
|--------|-------------|----------|
| FSM por simbolo | Estado completo segregado por ativo | ✓ |
| FSM unica global | Um pipeline compartilhado para todos os ativos | |

**User's choice:** Autonomous default selected: FSM por simbolo
**Notes:** Evita interferencia entre setups e preserva previsibilidade da arquitetura existente.

---

## Telegram alerts

| Option | Description | Selected |
|--------|-------------|----------|
| Alertar apenas setup confirmado | Disparo somente em ponto acionavel | ✓ |
| Alertar em cada transicao de estado | Maior granularidade com risco de ruido | |

**User's choice:** Autonomous default selected: Alertar apenas setup confirmado
**Notes:** Reduz spam e melhora sinal/ruido operacional.

---

## Push alerts

| Option | Description | Selected |
|--------|-------------|----------|
| Mesmos gatilhos do Telegram + cooldown | Consistencia de canal e deduplicacao | ✓ |
| Canal independente com regras proprias | Maior flexibilidade com maior complexidade | |

**User's choice:** Autonomous default selected: Mesmos gatilhos do Telegram + cooldown
**Notes:** Mantem semantica unica de evento e simplifica manutencao.

---

## Claude's Discretion

- Estrutura interna para armazenamento por simbolo.
- Formato exato da mensagem de notificacao.

## Deferred Ideas

- Dashboard web externo de monitoramento.
- Priorizacao dinamica de ativos por volatilidade.
