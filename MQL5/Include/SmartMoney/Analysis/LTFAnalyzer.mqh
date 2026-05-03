#ifndef SMARTMONEY_LTF_ANALYZER_MQH
#define SMARTMONEY_LTF_ANALYZER_MQH

/**
 * @file LTFAnalyzer.mqh
 * @brief Low Timeframe (M1/M5) entry refinement and MSS detection
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>
#include <SmartMoney/Concepts/OrderBlock.mqh>

class CLTFAnalyzer {
private:
   ENUM_TIMEFRAMES   m_period;
   int               m_lookback;
   
   SSwingPoint       m_last_high;
   SSwingPoint       m_last_low;
   
   bool              UpdateSwingsForSymbol(const string symbol);
   ENUM_SWING_TYPE   CheckPivotForSymbol(const string symbol, int index, int left, int right);

public:
   CLTFAnalyzer();
   ~CLTFAnalyzer();
   
   void              Init(ENUM_TIMEFRAMES period, int lookback);
   bool              DetectMSS(ENUM_BIAS direction);
   bool              DetectMSSForSymbol(const string symbol, ENUM_BIAS direction);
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
   return DetectMSSForSymbol(Symbol(), direction);
}

bool CLTFAnalyzer::DetectMSSForSymbol(const string symbol, ENUM_BIAS direction) {
   if (!UpdateSwingsForSymbol(symbol)) return false;

   // Bar 1 = ultimo candle fechado no LTF
   double close = iClose(symbol, m_period, 1);
   double high = iHigh(symbol, m_period, 1);
   double low = iLow(symbol, m_period, 1);
   
   if (direction == BIAS_BULLISH) {
      // Bullish MSS: Price breaks a short-term high after a sweep
      if (m_last_high.price > 0 && m_last_high.bar_index > 1 && (close > m_last_high.price || high > m_last_high.price)) return true;
   } else if (direction == BIAS_BEARISH) {
      // Bearish MSS: Price breaks a short-term low
      if (m_last_low.price > 0 && m_last_low.bar_index > 1 && (close < m_last_low.price || low < m_last_low.price)) return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Update Swings (Simplified for LTF)                               |
//+------------------------------------------------------------------+
bool CLTFAnalyzer::UpdateSwingsForSymbol(const string symbol) {
    int left = 2, right = 1; // More sensitive for LTF
    int start = right + 1; // evita usar o candle 1 como proprio pivot de comparacao

    m_last_high.price = 0;
    m_last_high.bar_index = -1;
    m_last_low.price = 0;
    m_last_low.bar_index = -1;

    for (int i = start; i < m_lookback; i++) {
       ENUM_SWING_TYPE type = CheckPivotForSymbol(symbol, i, left, right);
       if (type == SWING_HIGH) {
          m_last_high.price = iHigh(symbol, m_period, i);
          m_last_high.bar_index = i;
          break;
       }
    }
    for (int i = start; i < m_lookback; i++) {
       ENUM_SWING_TYPE type = CheckPivotForSymbol(symbol, i, left, right);
       if (type == SWING_LOW) {
          m_last_low.price = iLow(symbol, m_period, i);
         m_last_low.bar_index = i;
         break;
      }
   }
   return (m_last_high.price > 0 && m_last_low.price > 0);
}

ENUM_SWING_TYPE CLTFAnalyzer::CheckPivotForSymbol(const string symbol, int index, int left, int right) {
   double h = iHigh(symbol, m_period, index), l = iLow(symbol, m_period, index);
   bool is_h = true, is_l = true;
   for (int j = 1; j <= left; j++) {
      if (iHigh(symbol, m_period, index + j) > h) is_h = false;
      if (iLow(symbol, m_period, index + j) < l) is_l = false;
   }
   for (int j = 1; j <= right; j++) {
      if (iHigh(symbol, m_period, index - j) >= h) is_h = false;
      if (iLow(symbol, m_period, index - j) <= l) is_l = false;
   }
   if (is_h) return SWING_HIGH;
   if (is_l) return SWING_LOW;
   return SWING_NONE;
}

#endif // SMARTMONEY_LTF_ANALYZER_MQH
