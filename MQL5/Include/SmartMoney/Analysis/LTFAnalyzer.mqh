#ifndef SMARTMONEY_LTF_ANALYZER_MQH
#define SMARTMONEY_LTF_ANALYZER_MQH

/**
 * @file LTFAnalyzer.mqh
 * @brief Low Timeframe (M1/M5) entry refinement and MSS detection
 */

#include "../Core/Defines.mqh"
#include "../Core/Utils.mqh"
#include "../Concepts/OrderBlock.mqh"

class CLTFAnalyzer {
private:
   ENUM_TIMEFRAMES   m_period;
   int               m_lookback;
   
   SSwingPoint       m_last_high;
   SSwingPoint       m_last_low;
   
   bool              UpdateSwings();
   ENUM_SWING_TYPE   CheckPivot(int index, int left, int right);

public:
   CLTFAnalyzer();
   ~CLTFAnalyzer();
   
   void              Init(ENUM_TIMEFRAMES period, int lookback);
   bool              DetectMSS(ENUM_BIAS direction);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CLTFAnalyzer::CLTFAnalyzer() : m_period(PERIOD_M5), m_lookback(50) {}
CLTFAnalyzer::~CLTFAnalyzer() {}

void CLTFAnalyzer::Init(ENUM_TIMEFRAMES period, int lookback) {
   m_period = period;
   m_lookback = lookback;
}

//+------------------------------------------------------------------+
//| Detect Market Structure Shift (MSS)                              |
//+------------------------------------------------------------------+
bool CLTFAnalyzer::DetectMSS(ENUM_BIAS direction) {
   if (!UpdateSwings()) return false;
   
   double close = iClose(_Symbol, m_period, 1);
   
   if (direction == BIAS_BULLISH) {
      // Bullish MSS: Price breaks a short-term high after a sweep
      if (m_last_high.price > 0 && close > m_last_high.price) return true;
   } else if (direction == BIAS_BEARISH) {
      // Bearish MSS: Price breaks a short-term low
      if (m_last_low.price > 0 && close < m_last_low.price) return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Update Swings (Simplified for LTF)                               |
//+------------------------------------------------------------------+
bool CLTFAnalyzer::UpdateSwings() {
   int left = 2, right = 1; // More sensitive for LTF
   for (int i = right; i < m_lookback; i++) {
      ENUM_SWING_TYPE type = CheckPivot(i, left, right);
      if (type == SWING_HIGH) {
         m_last_high.price = iHigh(_Symbol, m_period, i);
         m_last_high.bar_index = i;
         break;
      }
   }
   for (int i = right; i < m_lookback; i++) {
      ENUM_SWING_TYPE type = CheckPivot(i, left, right);
      if (type == SWING_LOW) {
         m_last_low.price = iLow(_Symbol, m_period, i);
         m_last_low.bar_index = i;
         break;
      }
   }
   return (m_last_high.price > 0 && m_last_low.price > 0);
}

ENUM_SWING_TYPE CLTFAnalyzer::CheckPivot(int index, int left, int right) {
   double h = iHigh(_Symbol, m_period, index), l = iLow(_Symbol, m_period, index);
   bool is_h = true, is_l = true;
   for (int j = 1; j <= left; j++) {
      if (iHigh(_Symbol, m_period, index + j) > h) is_h = false;
      if (iLow(_Symbol, m_period, index + j) < l) is_l = false;
   }
   for (int j = 1; j <= right; j++) {
      if (iHigh(_Symbol, m_period, index - j) >= h) is_h = false;
      if (iLow(_Symbol, m_period, index - j) <= l) is_l = false;
   }
   if (is_h) return SWING_HIGH;
   if (is_l) return SWING_LOW;
   return SWING_NONE;
}

#endif // SMARTMONEY_LTF_ANALYZER_MQH
