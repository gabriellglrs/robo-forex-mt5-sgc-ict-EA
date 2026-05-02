# TESTING.md — SmartMoney_EA

## Testing Strategy

### Strategy Tester (Backtesting)
- **Primary Tool**: MT5 Strategy Tester.
- **Data Quality**: 100% Every Tick (based on real ticks) is required for LTF/MSS validation.
- **Visual Mode**: Used for verifying POI detection and FSM transitions.
- **Optimization**: Used for finding optimal Kill Zone buffers and OB sensitivity.

### Manual Validation (Forward Testing)
- **Demo Accounts**: Used to verify latency and broker execution (Filling Modes).
- **Semi-Auto Mode**: Allows the developer to "approve" signals to verify the logic matches institutional concepts in real-time.

### Logging Analysis
- **CSV Logs**: Produced by `CSVLogger` during backtests for post-mortem analysis in Excel/Python.
- **Terminal Journal**: Monitors for execution errors (10000+ codes).

### Unit Testing (Mocked)
- Currently no formal unit test framework is used.
- Component-level validation is done through diagnostic `Print()` statements during development.

## Common Test Scenarios
1. **Bias Alignment**: H4 Bullish + M15 Bullish OB Retest.
2. **Signal Invalidation**: Price breaks the high/low of the OB before entry.
3. **News Blocking**: Verify EA stays idle during high-impact news events.
4. **Crash Recovery**: Restart terminal while in `STATE_WAITING_FOR_RETEST` and verify state restoration.
