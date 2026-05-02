# CONVENTIONS.md — SmartMoney_EA

## Coding Standards

### Naming Conventions
- **Classes**: Prefix with `C` (e.g., `CSignalOrchestrator`).
- **Structs**: Prefix with `S` (e.g., `SOrderBlock`).
- **Interfaces**: Prefix with `I` (not widely used yet).
- **Global Variables**: Prefix with `g_` (e.g., `g_orchestrator`).
- **Input Variables**: Prefix with `Inp` (e.g., `InpMagic`).
- **Member Variables**: Prefix with `m_` (e.g., `m_state`).
- **Functions/Methods**: PascalCase or snake_case (current codebase uses mixed, tending towards PascalCase for methods and snake_case for local variables).

### File Structure
- Each major component should have its own `.mqh` file.
- Circular dependencies must be avoided by using `Defines.mqh` for shared types.

### Error Handling
- Use `EA_Print` (custom wrapper) for logging.
- Return `bool` or `int` (INIT_FAILED) for initialization.
- Critical execution errors must transition the FSM to `STATE_BLOCKED_ERROR`.

### MQL5 Specifics
- Prefer the Standard Library (`CTrade`) for execution.
- Use `SymbolInfoDouble` and `SymbolInfoInteger` with cache-aware logic where possible.
- Tick handling must be efficient; avoid heavy calculations every tick (use `IsNewBar`).
- Graphical objects should be created with unique names including the EA name to avoid collisions.
