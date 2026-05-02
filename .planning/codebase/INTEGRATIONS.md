# INTEGRATIONS.md — SmartMoney_EA

## External Systems

### MetaTrader 5 Terminal
- **Interface**: MQL5 API
- **Purpose**: Order execution, price data streaming, account state monitoring.
- **Dependencies**: 
  - `SymbolInfo` for tick data and contract specifications.
  - `AccountInfo` for balance/equity and margin checks.

### Broker Execution API
- **Filling Modes**: Supports FOK (Fill-or-Kill) and IOC (Immediate-or-Cancel) depending on broker.
- **Order Types**: Market and Limit orders (Limit execution planned for refinement).
- **Protocol**: MT5 Gateway.

### Economic Calendar (Planned/Partial)
- **Source**: MT5 Built-in Calendar or External API.
- **Integration**: `CNewsFilter` evaluates upcoming events to block trading during high volatility.

## Internal Component Communication
- **Analyzers ↔ Orchestrator**: Analyzers push POIs and structure events; Orchestrator polls for data readiness.
- **Orchestrator ↔ Execution**: Orchestrator triggers execution when FSM reaches `STATE_READY_TO_EXECUTE`.
- **UI ↔ Orchestrator**: UI displays FSM state; User clicks on UI (Semi-Auto) trigger Orchestrator state transitions.
