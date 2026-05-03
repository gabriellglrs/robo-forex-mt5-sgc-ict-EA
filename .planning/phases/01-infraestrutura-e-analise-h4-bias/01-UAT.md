---
status: testing
phase: 01-infraestrutura-e-analise-h4-bias
source:
  - 01-SUMMARY.md
  - 01-01-SUMMARY.md
  - 01-02-SUMMARY.md
  - 01-03-SUMMARY.md
started: 2026-05-02T18:53:09.8354595-03:00
updated: 2026-05-02T18:53:09.8354595-03:00
---

## Current Test

number: 1
name: H4 Recalculation Gate
expected: |
  With the EA running, HTF analysis and decision logging update only when a new H4 candle opens, not on every tick.
awaiting: user response

## Tests

### 1. H4 Recalculation Gate
expected: With the EA running, HTF analysis and decision logging update only when a new H4 candle opens, not on every tick.
result: [pending]

### 2. Bias Classification Visibility
expected: The current H4 market bias is classified and visible in logs as Bullish, Bearish, or Neutral.
result: [pending]

### 3. Liquidity Zones and Sweep Tracking
expected: Latest macro liquidity levels (BSL/SSL) are tracked and sweep events are reflected in runtime/log outputs.
result: [pending]

### 4. Neutral Bias Entry Block
expected: When bias is Neutral, the EA blocks entry logic and records that block event.
result: [pending]

### 5. CSV Audit Trail
expected: A CSV log file is generated in MQL5 Files and includes timestamp, symbol, bias, BSL/SSL, and event notes for HTF updates.
result: [pending]

## Summary

total: 5
passed: 0
issues: 0
pending: 5
skipped: 0
blocked: 0

## Gaps

[none yet]
