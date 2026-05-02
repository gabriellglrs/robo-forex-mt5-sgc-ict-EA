# ARCHITECTURE.md — SmartMoney_EA

## Design Pattern: State-Driven Multi-Timeframe Analysis

The EA follows a top-down analytical funnel combined with a Finite State Machine (FSM) to manage the trade lifecycle.

### 1. Analytical Funnel
- **HTF (Bias Layer)**: Monitors H4/D1 to determine the dominant institutional direction (Bullish/Bearish/Neutral).
- **MTF (Setup Layer)**: Monitors M15 to identify Points of Interest (POIs) like Order Blocks (OB) and Fair Value Gaps (FVG).
- **LTF (Confirmation Layer)**: Monitors M1/M5 for Market Structure Shifts (MSS) or price action triggers within the MTF POI.

### 2. Finite State Machine (FSM)
Managed by `CSignalOrchestrator`, the state transitions ensure logical progression:
- `STATE_IDLE`: No setup found.
- `STATE_WAITING_FOR_RETEST`: MTF POI identified, waiting for price to enter the zone.
- `STATE_WAITING_FOR_CONFIRMATION`: Price in POI, waiting for LTF MSS.
- `STATE_READY_TO_EXECUTE`: All conditions met, awaiting manual/auto trigger.
- `STATE_IN_TRADE`: Order active, managing position.
- `STATE_EXPIRED / INVALIDATED`: Setup timed out or price broke structural integrity.

### 3. Component Responsibilities
- **SignalOrchestrator**: The "Brain". Manages state transitions and coordinate components.
- **ExecutionEngine**: The "Hands". Handles the technicalities of sending orders and handling broker errors.
- **VisualManager**: The "Eyes". Renders the internal logic onto the chart for user observability.
- **Persistence**: The "Memory". Ensures the EA can recover its state after a crash or terminal restart.

## Data Flow
1. `OnTick` triggers Analyzers.
2. Analyzers update internal structures (OBs, Bias).
3. `SignalOrchestrator` evaluates conditions and updates FSM state.
4. If `STATE_READY_TO_EXECUTE`, `ProcessExecution` is called.
5. `ExecutionEngine` interfaces with the Standard Library to open/modify positions.
