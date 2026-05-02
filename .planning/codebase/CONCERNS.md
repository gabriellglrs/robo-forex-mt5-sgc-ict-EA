# CONCERNS.md — SmartMoney_EA

## Technical Debt & Risks

### 1. Execution Errors (10030)
- **Problem**: "Unsupported filling mode" error during order placement.
- **Cause**: Incompatibility between `CTrade` default filling mode and the broker's required mode (FOK vs IOC).
- **Impact**: Orders are rejected, preventing trade execution.
- **Mitigation**: Implement dynamic filling mode detection in `ExecutionEngine`.

### 2. Log Spam
- **Problem**: `OnTick` logging of FSM states fills the MT5 Journal rapidly.
- **Impact**: Makes debugging difficult and may affect performance.
- **Mitigation**: Implement "State Change" only logging logic.

### 3. Data Synchronization
- **Problem**: `IsDataReady()` might return true before all timeframes are fully synced.
- **Impact**: Signal logic might calculate based on partial bars.
- **Mitigation**: Add retry loops or stricter sync validation in `Analyzers`.

### 4. Risk Management Edge Cases
- **Problem**: Lot calculation might fail on low balance or high leverage accounts.
- **Impact**: `lot <= 0` prevents execution.
- **Mitigation**: Add explicit user alerts and safety minimums.

### 5. Multi-Symbol Support
- **Problem**: Current architecture assumes single-symbol execution.
- **Impact**: Difficult to scale to multi-symbol portfolios.
- **Mitigation**: Future refactor to move global instances into a Symbol-keyed map.
