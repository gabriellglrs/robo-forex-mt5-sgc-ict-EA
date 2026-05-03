# ROADMAP: SmartMoney_EA

## Milestones

- [v1.0 — EA SMC/ICT Completo](file:///c:/DEV/SGC-ICT-EA/.planning/milestones/v1.0-ROADMAP.md) ✅ Shipped 2026-05-02

### Reexecução de qualidade (2026-05-02)
- ✅ Fase 1 replanejada e reexecutada para baseline completo.
- ✅ Plans concluídos: `01-01-PLAN.md`, `01-02-PLAN.md`, `01-03-PLAN.md`.
- ✅ Evidências: `01-01-SUMMARY.md`, `01-02-SUMMARY.md`, `01-03-SUMMARY.md` em `.planning/phases/01-infraestrutura-e-analise-h4-bias/`.

---

## Milestone v2.0 — Expansão e Automação Avançada (Active 🚀)

**Goal:** Transformar o EA em uma ferramenta multi-par com capacidades de alerta remoto e otimização por dados.

### Fase 8 — Multi-Símbolo e Observabilidade Remota ✅ Concluída
- **Goal:** Permitir que uma única instância do EA escaneie múltiplos ativos e envie alertas para Telegram/Mobile.
- **Plans:** 3 plans

Plans:
- [ ] 08-01-PLAN.md — contratos de configuração e estado isolado por símbolo
- [ ] 08-02-PLAN.md — notificador remoto (Telegram/Push) com retry, fallback e cooldown
- [ ] 08-03-PLAN.md — wiring do loop multi-símbolo no EA com throttle e limite de concorrência

### Fase 9 — ICT Advanced Sessions (Silver Bullet) ✅ Concluída
- **Goal:** Implementar o setup Silver Bullet em janelas específicas de tempo.
- **Plans:** 2 plans

Plans:
- [x] 09-01-PLAN.md — contratos de janelas Silver Bullet e gate temporal adicional no FilterManager
- [x] 09-02-PLAN.md — wiring FSM/execução por símbolo com limite de 1 entrada por janela

### Fase 10 — Correcao e Hardening Total do Robo (Active)
- **Goal:** Tornar o EA 100% operacional em conta real com isolamento multi-simbolo, semi-auto funcional e recovery robusto.
- **Plans:** 3 plans

Plans:
- [x] 10-01-PLAN.md — isolamento multi-simbolo de ponta a ponta (Analysis/Concepts/Risk/Logging)
- [x] 10-02-PLAN.md — persistencia e recovery por simbolo + limite durable por janela/dia + new bar por chave composta
- [x] 10-03-PLAN.md — semi-auto real (BUY/SELL/CANCEL), hardening de execucao e consultas dashboard sem side effects

---
*Roadmap updated: 2026-05-02 after v1.0 completion; fase 8 e 9 concluidas; fase 10 repactuada para hardening operacional com 3 planos executaveis*
