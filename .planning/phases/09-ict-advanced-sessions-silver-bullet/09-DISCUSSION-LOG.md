# Phase 9: ICT Advanced Sessions (Silver Bullet) - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md; this log preserves selected defaults used for autonomous progression.

**Date:** 2026-05-02
**Phase:** 09-ict-advanced-sessions-silver-bullet
**Areas discussed:** Definicao das janelas, Gate de elegibilidade, Convivencia com filtros, Politica de entrada na janela

---

## Definicao das janelas

| Option | Description | Selected |
|--------|-------------|----------|
| Tres janelas configuraveis no horario do servidor | London, AM e PM com 60 minutos e validacao de formato | ✓ |
| Janela unica fixa hardcoded | Menos flexivel e mais dificil de adaptar por corretora | |

**User's choice:** Autonomous default selected: Tres janelas configuraveis no horario do servidor
**Notes:** Default seguro para ambiente MT5 real, com menor risco operacional de timezone inconsistente.

---

## Gate de elegibilidade

| Option | Description | Selected |
|--------|-------------|----------|
| Setup so avanca dentro da janela ativa | Silver Bullet atua como gate temporal estrito | ✓ |
| Permitir confirmacao fora da janela e executar depois | Aumenta ambiguidade e descaracteriza a regra de sessao | |

**User's choice:** Autonomous default selected: Setup so avanca dentro da janela ativa
**Notes:** Mantem aderencia ao objetivo da fase e facilita validacao do comportamento.

---

## Convivencia com filtros

| Option | Description | Selected |
|--------|-------------|----------|
| Silver Bullet como gate adicional | Preserva spread/noticias/sessao ja existentes | ✓ |
| Silver Bullet substitui filtros legados | Alto risco de regressao funcional | |

**User's choice:** Autonomous default selected: Silver Bullet como gate adicional
**Notes:** Reaproveita arquitetura atual e evita regressao no pipeline ja estabilizado.

---

## Politica de entrada na janela

| Option | Description | Selected |
|--------|-------------|----------|
| Maximo 1 entrada por simbolo por janela | Controle de overtrading e risco por bloco temporal | ✓ |
| Entradas ilimitadas ate fechar janela | Pode amplificar risco e ruido de execucao | |

**User's choice:** Autonomous default selected: Maximo 1 entrada por simbolo por janela
**Notes:** Alinha com perfil conservador das fases de hardening e consistencia operacional.

---

## Claude's Discretion

- Modelo interno de dados para representar janelas e cooldown por simbolo.
- Formato exato de mensagem visual/log para estados da janela.

## Deferred Ideas

- Suporte nativo a DST/fusos por calendario externo.
- Fracionamento multi-entrada dentro da mesma janela.
- Relatorios comparativos por janela Silver Bullet.
