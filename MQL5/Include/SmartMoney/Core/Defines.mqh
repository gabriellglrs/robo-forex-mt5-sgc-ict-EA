#ifndef SMARTMONEY_DEFINES_MQH
#define SMARTMONEY_DEFINES_MQH

/**
 * @file Defines.mqh
 * @brief Global enums, structs and constants for SmartMoney_EA
 */

//--- Market Bias states
enum ENUM_BIAS {
   BIAS_NEUTRAL,  // Range or unclear structure
   BIAS_BULLISH,  // Market making HH and HL
   BIAS_BEARISH   // Market making LH and LL
};

//--- Swing Point types
enum ENUM_SWING_TYPE {
   SWING_NONE,
   SWING_HIGH,
   SWING_LOW
};

//--- Struct to represent a swing point
struct SSwingPoint {
   double            price;      // Pivot price
   datetime          time;       // Pivot time
   int               bar_index;  // Bar index on the timeframe
   ENUM_SWING_TYPE   type;       // High or Low
   bool              broken;     // If market structure broken this level
};

//--- Struct to represent a liquidity zone
struct SLiquidityZone {
   double            price;      // Level price
   datetime          time;       // Origin time
   bool              is_bsl;     // true = Buy Side, false = Sell Side
   bool              swept;      // If already taken by a wick
   int               bar_index;  // Reference bar
};

//--- EA Operation Modes
enum ENUM_EA_MODE {
   MODE_AUTO,        // Automático: Detecta e executa
   MODE_SEMI_AUTO,   // Semi-Automático: Aguarda confirmação
   MODE_VISUAL_ONLY  // Apenas Visual: Sem execução
};

//--- Manual Trade Direction
enum ENUM_TRADE_DIRECTION {
   DIR_BOTH,         // Compra e Venda
   DIR_BUY_ONLY,     // Apenas Compra
   DIR_SELL_ONLY     // Apenas Venda
};

//--- Signal Orchestration States (Phase 6)
enum ENUM_SIGNAL_STATE {
   STATE_IDLE,                      // Waiting for Bias H4
   STATE_WAITING_HTF_BIAS,          // H4 defined, waiting for setup
   STATE_WAITING_M15_SWEEP,         // Watching for liquidity sweep in M15
   STATE_WAITING_M15_BOS_CHOCH,     // Sweep found, waiting for structure break in M15
   STATE_WAITING_LTF_MSS,           // M15 setup confirmed, waiting for MSS in M1/M5
   STATE_WAITING_POI_RETEST,        // MSS found, waiting for retest of OB/FVG
   STATE_READY_TO_EXECUTE,          // Conditions met, ready to send order
   STATE_IN_TRADE,                  // Position active
   STATE_EXPIRED,                   // Setup timed out (5 candles M15)
   STATE_INVALIDATED,               // Price broke sweep extreme or too far from POI
   STATE_BLOCKED_WAITING_FILTER,    // Signal active but blocked by News/Spread/Session
   STATE_BLOCKED_ERROR              // Permanent block due to execution failure (e.g. No Money)
};

//--- Entry Execution Modes
enum ENUM_ENTRY_MODE {
   ENTRY_LIMIT_ON_POI,              // Pendente no OB/FVG
   ENTRY_MARKET_AFTER_CONFIRMATION, // A mercado após MSS
   ENTRY_HYBRID                     // Tenta Limit, permite Market se houver força
};

/**
 * @struct SExpertState
 * @brief Structure to store EA state for crash recovery
 */
struct SExpertState {
   ulong             ticket;           // Active position ticket
   ENUM_SIGNAL_STATE fsm_state;        // Current FSM state
   ENUM_BIAS         setup_bias;       // Bias of the active setup
   double            poi_level;        // POI Price
   double            sweep_extreme;    // Sweep level for invalidation
   datetime          setup_time;       // Time when setup was found
   double            entry_price;      // Actual entry price
   double            sl;               // Stop Loss
   double            tp;               // Take Profit
   int               magic;            // EA Magic number
};

//--- Runtime state isolated per symbol (Phase 8)
struct SSymbolRuntimeState {
   string            symbol;              // Symbol identifier
   bool              enabled;             // If symbol is active in current session
   datetime          last_scan_time;      // Last scan timestamp for throttle control
   datetime          last_alert_time;     // Last alert timestamp (cooldown)
   ENUM_SIGNAL_STATE fsm_state_snapshot;  // Last FSM state snapshot for this symbol
   bool              setup_active;        // Whether symbol currently has active setup
};

#endif // SMARTMONEY_DEFINES_MQH
