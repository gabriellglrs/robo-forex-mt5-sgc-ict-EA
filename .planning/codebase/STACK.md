# STACK.md — SmartMoney_EA

## Core Technology
- **Language**: MQL5 (MetaQuotes Language 5)
- **Platform**: MetaTrader 5 (MT5) Build 4250+
- **Paradigm**: Object-Oriented Programming (OOP) with FSM (Finite State Machine)

## Libraries & Dependencies
- **Standard Library**: 
  - `Trade\Trade.mqh` (via ExecutionEngine)
  - `ChartObjects\ChartObjectsTxtControls.mqh` (via UIHandler)
- **Custom Framework**: Modular "SmartMoney" include library
  - **Core**: Orchestration, Persistence, Utils
  - **Analysis**: Multi-timeframe (HTF/MTF/LTF) engines
  - **Concepts**: SMC/ICT detection logic (OB, FVG, MSS)
  - **Trade**: Execution, Risk, and Account management

## Infrastructure
- **Logging**: CSV-based diagnostic logging (`CCSVLogger`)
- **Persistence**: Binary/JSON state saving for crash recovery (`CPersistence`)
- **UI**: Interactive on-chart dashboard and confirmation buttons (`CUIHandler`)

## Requirements
- MetaTrader 5 Terminal
- Active broker connection (symbol info access)
- History data for H4, M15, M5, and M1 timeframes
