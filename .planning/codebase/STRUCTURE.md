# STRUCTURE.md — SmartMoney_EA

## File Map

### /MQL5/Experts/SmartMoney/
- `SmartMoney_EA.mq5`: Main entry point. Handles `OnInit`, `OnTick`, `OnDeinit`, and event routing.

### /MQL5/Include/SmartMoney/
#### Analysis/
- `HTFAnalyzer.mqh`: Higher Timeframe bias detection (H4/D1).
- `MTFAnalyzer.mqh`: Setup detection on medium timeframes (M15).
- `LTFAnalyzer.mqh`: Lower Timeframe confirmation (M1/M5).

#### Concepts/
- `OrderBlock.mqh`: Logic for identifying and managing supply/demand zones.
- `FVGDetector.mqh`: Identification of price imbalances (Fair Value Gaps).
- `FibCalculator.mqh`: OTE (Optimal Trade Entry) level calculation.

#### Core/
- `Defines.mqh`: Global enums, structs, and constants.
- `SignalOrchestrator.mqh`: FSM implementation and component coordinator.
- `Persistence.mqh`: Serialization logic for state recovery.
- `Utils.mqh`: Helper functions (Bar detection, logging helpers).

#### Filters/
- `FilterManager.mqh`: Orchestrates session, news, and direction filters.
- `SessionFilter.mqh`: Kill zone detection (Asia, London, NY).
- `NewsFilter.mqh`: Economic event avoidance.

#### Trade/
- `ExecutionEngine.mqh`: Wrapper for `CTrade`. Handles order types and filling modes.
- `RiskManager.mqh`: Lot size calculation and drawdown protection.
- `PositionManager.mqh`: Trailing stops and partial closes.

#### Visual/
- `VisualManager.mqh`: Orchestrates drawing SMC concepts on the chart.
- `UIHandler.mqh`: Manages the interactive dashboard and buttons.
- `ObjectHandler.mqh`: Lower-level MQL5 object creation and styling.

#### Logging/
- `CSVLogger.mqh`: File-based diagnostic logging for backtest analysis.
