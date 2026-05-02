# Phase 7: Hardening, Backtest e Entrega Final - Validation Strategy

**Date:** 2026-05-02
**Phase:** 07

## 1. Unit & Integration Testing (Dimension 1 & 2)

### 1.1 Persistence Engine
- **Test Case:** Save state with active signal and open position. Restart EA.
- **Expected:** `CSignalOrchestrator` must reload the exact same state, ticket IDs, and POI levels.
- **Verification:** Compare log timestamps and state values before/after restart.

### 1.2 Error Handling
- **Test Case:** Simulate `TRADE_RETCODE_NO_MONEY` via `OrderCheck()`.
- **Expected:** EA logs error, updates dashboard alert, attempts 1 lot recalculation if applicable, then blocks setup.
- **Verification:** Check Experts Journal and EA Dashboard visual feedback.

## 2. Robustness Testing (Dimension 3)

### 2.1 Reconnection Handling
- **Test Case:** Disconnect internet during an open trade. Wait 5 mins. Reconnect.
- **Expected:** EA resumes tracking the position without errors or duplicate orders.

### 2.2 Spread & Slippage Spikes
- **Test Case:** Run in Strategy Tester with "Random Delay" and variable spread.
- **Expected:** `CFilterManager` blocks entries during high spread; execution engine handles slippage gracefully.

## 3. Backtest Protocol (Dimension 4 & 5)

### 3.1 Multi-Pair Benchmark
- **Pairs:** EURUSD, GBPUSD, XAUUSD.
- **Timeframe:** H4 (Bias) + M15 (Setup) + M5 (Entry).
- **History:** 12 months (May 2025 - May 2026).
- **Mode:** "Every tick based on real ticks" (Crucial for SMC/ICT precision).

### 3.2 Performance Optimization
- **Test Case:** Run 12-month backtest with `ModoPerformanceBacktest = true` vs `false`.
- **Expected:** Significant reduction in execution time (at least 30%) with visual mode objects disabled.

## 4. Final UAT Checklist (Dimension 6)

- [ ] Compilation: 0 Errors, 0 Warnings.
- [ ] Language: All inputs and dashboard labels are in Portuguese.
- [ ] Logging: CSV log matches Strategy Tester results perfectly.
- [ ] Semi-Auto Mode: Confirmation button appears and expires correctly.
- [ ] Visual: No overlapping objects or artifacts after symbol switch.
- [ ] Safety: Risk % never exceeds configured limit regardless of SL distance.

---
*Created for Phase 07 Validation*
