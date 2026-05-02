#ifndef SMARTMONEY_CONFIG_MQH
#define SMARTMONEY_CONFIG_MQH

/**
 * @file Config.mqh
 * @brief EA Input parameters and configuration
 */

#include "Defines.mqh"

//--- EA Inputs
sinput group "=== RISK MANAGEMENT ==="
input double   InpRiscPercent    = 1.0;      // Risk per trade (% of balance)
input int      InpMaxOpenTrades  = 1;        // Max simultaneous trades per symbol

sinput group "=== HTF ANALYSIS (BIAS) ==="
input ENUM_TIMEFRAMES InpHTF     = PERIOD_H4; // HTF for Bias detection
input int      InpHTFLookback    = 50;       // Bars to analyze for structure
input int      InpSwingLeftBars  = 2;        // Min bars to the left of pivot
input int      InpSwingRightBars = 2;        // Min bars to the right of pivot (lag)

sinput group "=== LOGGING ==="
input bool     InpEnableCSVLog   = true;     // Enable logging decisions to CSV
input string   InpLogFileName    = "SmartMoney_Decisions"; // Base filename

#endif // SMARTMONEY_CONFIG_MQH
