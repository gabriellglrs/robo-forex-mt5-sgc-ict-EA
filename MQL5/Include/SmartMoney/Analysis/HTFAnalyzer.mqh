#ifndef SMARTMONEY_HTF_ANALYZER_MQH
#define SMARTMONEY_HTF_ANALYZER_MQH

/**
 * @file HTFAnalyzer.mqh
 * @brief High Timeframe structure and bias analysis
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Config.mqh>
#include <SmartMoney/Core/Utils.mqh>

class CHTFAnalyzer {
private:
   ENUM_TIMEFRAMES   m_period;
   int               m_lookback;
   ENUM_BIAS         m_current_bias;
   
   SSwingPoint       m_last_high;
   SSwingPoint       m_prev_high;
   SSwingPoint       m_last_low;
   SSwingPoint       m_prev_low;
   
   SLiquidityZone    m_bsl;      // Buy Side Liquidity (above highs)
   SLiquidityZone    m_ssl;      // Sell Side Liquidity (below lows)
   
   //--- Internal methods
   bool              FindSwingsForSymbol(const string symbol);
   void              UpdateLiquidityForSymbol(const string symbol);
   ENUM_SWING_TYPE   CheckPivotForSymbol(const string symbol, int index, int left, int right);
   ENUM_SWING_TYPE   CheckPivotInRates(const MqlRates &rates[], int index, int left, int right);
   void              UpdateBias();

public:
   CHTFAnalyzer();
   ~CHTFAnalyzer();
   
   bool              Init(ENUM_TIMEFRAMES period, int lookback);
   bool              Update();
   bool              IsDataReady();
   bool              UpdateForSymbol(const string symbol);
   bool              IsDataReadyForSymbol(const string symbol);
   
   ENUM_BIAS         GetCurrentBias()  { return m_current_bias; }
   ENUM_BIAS         GetBias()         { return m_current_bias; }
   SSwingPoint       GetLastHigh()     { return m_last_high; }
   SSwingPoint       GetLastLow()      { return m_last_low; }
   SLiquidityZone    GetBSL()          { return m_bsl; }
   SLiquidityZone    GetSSL()          { return m_ssl; }
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CHTFAnalyzer::CHTFAnalyzer() : m_period(PERIOD_H4), m_lookback(50), m_current_bias(BIAS_NEUTRAL) {
   ZeroMemory(m_last_high);
   ZeroMemory(m_prev_high);
   ZeroMemory(m_last_low);
   ZeroMemory(m_prev_low);
   ZeroMemory(m_bsl);
   ZeroMemory(m_ssl);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CHTFAnalyzer::~CHTFAnalyzer() {}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
bool CHTFAnalyzer::Init(ENUM_TIMEFRAMES period, int lookback) {
   m_period = period;
   m_lookback = lookback;
   EA_Print("HTFAnalyzer initialized for " + EnumToString(period));
   return true;
}

//+------------------------------------------------------------------+
//| Update analysis                                                  |
//+------------------------------------------------------------------+
bool CHTFAnalyzer::Update() {
   return UpdateForSymbol(_Symbol);
}

bool CHTFAnalyzer::UpdateForSymbol(const string symbol) {
   if (!IsDataReadyForSymbol(symbol)) return false;
   if (!FindSwingsForSymbol(symbol)) return false;
   UpdateBias();
   UpdateLiquidityForSymbol(symbol);
   return true;
}

//+------------------------------------------------------------------+
//| Check if data is available for the timeframe                     |
//+------------------------------------------------------------------+
bool CHTFAnalyzer::IsDataReady() {
   return IsDataReadyForSymbol(_Symbol);
}

bool CHTFAnalyzer::IsDataReadyForSymbol(const string symbol) {
   if (iBars(symbol, m_period) < m_lookback + 20) {
      EA_Print("Aguardando dados para " + EnumToString(m_period));
      return false;
   }
   return true;
}

//+------------------------------------------------------------------+
//| Update BSL and SSL levels                                        |
//+------------------------------------------------------------------+
void CHTFAnalyzer::UpdateLiquidityForSymbol(const string symbol) {
   // BSL is the highest high in the recent structure
   if (m_last_high.price > 0) {
      m_bsl.price = m_last_high.price;
      m_bsl.time = m_last_high.time;
      m_bsl.bar_index = m_last_high.bar_index;
      m_bsl.is_bsl = true;
      
      // Check for sweep (wick above, close below)
      double current_high = iHigh(symbol, m_period, 1);
      double current_close = iClose(symbol, m_period, 1);
      if (current_high > m_bsl.price && current_close < m_bsl.price) {
         m_bsl.swept = true;
      } else {
         m_bsl.swept = false;
      }
   }
   
   // SSL is the lowest low in the recent structure
   if (m_last_low.price > 0) {
      m_ssl.price = m_last_low.price;
      m_ssl.time = m_last_low.time;
      m_ssl.bar_index = m_last_low.bar_index;
      m_ssl.is_bsl = false;
      
      // Check for sweep (wick below, close above)
      double current_low = iLow(symbol, m_period, 1);
      double current_close = iClose(symbol, m_period, 1);
      if (current_low < m_ssl.price && current_close > m_ssl.price) {
         m_ssl.swept = true;
      } else {
         m_ssl.swept = false;
      }
   }
}

//+------------------------------------------------------------------+
//| Find Swing Highs and Lows in history                             |
//+------------------------------------------------------------------+
bool CHTFAnalyzer::FindSwingsForSymbol(const string symbol) {
   int left = InpSwingLeftBars;
   int right = InpSwingRightBars;

   MqlRates rates[];
   int bars_to_copy = MathMax(m_lookback + left + right + 10, 80);
   int copied = CopyRates(symbol, m_period, 0, bars_to_copy, rates);
   if (copied <= (left + right + 5)) {
      EA_Print("CopyRates insuficiente para " + symbol + " em " + EnumToString(m_period));
      return false;
   }
   ArraySetAsSeries(rates, true);
   
   // Temporary storage to find the sequence
   SSwingPoint highs[], lows[];
   ArrayResize(highs, 0);
   ArrayResize(lows, 0);
   
   // Iterate from right to left (skipping the immediate bars that might not be confirmed)
    for (int i = MathMax(right + 1, 1); i < MathMin(m_lookback + right + 1, copied - left - 1); i++) {
       ENUM_SWING_TYPE type = CheckPivotInRates(rates, i, left, right);
      
      if (type == SWING_HIGH) {
         int size = ArraySize(highs);
         ArrayResize(highs, size + 1);
          highs[size].price = rates[i].high;
          highs[size].time = rates[i].time;
         highs[size].bar_index = i;
         highs[size].type = SWING_HIGH;
         if (ArraySize(highs) >= 2) break; // Found last two
      }
      else if (type == SWING_LOW) {
         int size = ArraySize(lows);
         ArrayResize(lows, size + 1);
          lows[size].price = rates[i].low;
          lows[size].time = rates[i].time;
         lows[size].bar_index = i;
         lows[size].type = SWING_LOW;
         if (ArraySize(lows) >= 2) break; // Found last two
      }
   }
   
   if (ArraySize(highs) >= 1) m_last_high = highs[0];
   if (ArraySize(highs) >= 2) m_prev_high = highs[1];
   if (ArraySize(lows) >= 1) m_last_low = lows[0];
   if (ArraySize(lows) >= 2) m_prev_low = lows[1];
   
   return (ArraySize(highs) >= 1 && ArraySize(lows) >= 1);
}

ENUM_SWING_TYPE CHTFAnalyzer::CheckPivotInRates(const MqlRates &rates[], int index, int left, int right) {
   double high = rates[index].high;
   double low = rates[index].low;
   bool is_high = true;
   bool is_low = true;

   for (int j = 1; j <= left; j++) {
      if (rates[index + j].high > high) is_high = false;
      if (rates[index + j].low < low) is_low = false;
   }

   for (int j = 1; j <= right; j++) {
      if (rates[index - j].high >= high) is_high = false;
      if (rates[index - j].low <= low) is_low = false;
   }

   if (is_high) return SWING_HIGH;
   if (is_low) return SWING_LOW;
   return SWING_NONE;
}

//+------------------------------------------------------------------+
//| Check if bar at index is a pivot                                 |
//+------------------------------------------------------------------+
ENUM_SWING_TYPE CHTFAnalyzer::CheckPivotForSymbol(const string symbol, int index, int left, int right) {
   double high = iHigh(symbol, m_period, index);
   double low = iLow(symbol, m_period, index);
   bool is_high = true;
   bool is_low = true;
   
   // Check left side
   for (int j = 1; j <= left; j++) {
      if (iHigh(symbol, m_period, index + j) > high) is_high = false;
      if (iLow(symbol, m_period, index + j) < low) is_low = false;
   }
   
   // Check right side
   for (int j = 1; j <= right; j++) {
      if (iHigh(symbol, m_period, index - j) >= high) is_high = false;
      if (iLow(symbol, m_period, index - j) <= low) is_low = false;
   }
   
   if (is_high) return SWING_HIGH;
   if (is_low) return SWING_LOW;
   return SWING_NONE;
}

//+------------------------------------------------------------------+
//| Update Bias based on HH/HL/LH/LL                                 |
//+------------------------------------------------------------------+
void CHTFAnalyzer::UpdateBias() {
   if (m_last_high.price == 0 || m_prev_high.price == 0 || m_last_low.price == 0 || m_prev_low.price == 0) {
      m_current_bias = BIAS_NEUTRAL;
      return;
   }
   
   bool higher_high = (m_last_high.price > m_prev_high.price);
   bool higher_low = (m_last_low.price > m_prev_low.price);
   bool lower_high = (m_last_high.price < m_prev_high.price);
   bool lower_low = (m_last_low.price < m_prev_low.price);
   
   if (higher_high && higher_low) m_current_bias = BIAS_BULLISH;
   else if (lower_high && lower_low) m_current_bias = BIAS_BEARISH;
   else m_current_bias = BIAS_NEUTRAL;
}

#endif // SMARTMONEY_HTF_ANALYZER_MQH
