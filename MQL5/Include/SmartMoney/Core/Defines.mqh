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

#endif // SMARTMONEY_DEFINES_MQH
