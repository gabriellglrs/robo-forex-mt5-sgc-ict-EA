#ifndef SMARTMONEY_MTF_ANALYZER_MQH
#define SMARTMONEY_MTF_ANALYZER_MQH

/**
 * @file MTFAnalyzer.mqh
 * @brief Medium Timeframe (M15) setup and structure analysis
 */

#include "../Core/Defines.mqh"
#include "../Core/Config.mqh"
#include "../Core/Utils.mqh"
#include "../Concepts/OrderBlock.mqh"
#include "../Concepts/FVGDetector.mqh"

class CMTFAnalyzer {
private:
   ENUM_TIMEFRAMES   m_period;
   int               m_lookback;
   
   SSwingPoint       m_last_high;
   SSwingPoint       m_prev_high;
   SSwingPoint       m_last_low;
   SSwingPoint       m_prev_low;
   
   //--- POI Managers
   COrderBlockManager m_ob_manager;
   CFVGDetector      m_fvg_detector;
   
   //--- Internal methods
   bool              UpdateSwings();
   ENUM_SWING_TYPE   CheckPivot(int index, int left, int right);
   void              DetectStructureBreak();

public:
   CMTFAnalyzer();
   ~CMTFAnalyzer();
   
   bool              Init(ENUM_TIMEFRAMES period, int lookback);
   bool              Update();
   
   SSwingPoint       GetLastHigh()     { return m_last_high; }
   SSwingPoint       GetLastLow()      { return m_last_low; }
   
   COrderBlockManager* GetOBManager()  { return &m_ob_manager; }
   CFVGDetector*     GetFVGDetector() { return &m_fvg_detector; }
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CMTFAnalyzer::CMTFAnalyzer() : m_period(PERIOD_M15), m_lookback(100) {
   ZeroMemory(m_last_high);
   ZeroMemory(m_prev_high);
   ZeroMemory(m_last_low);
   ZeroMemory(m_prev_low);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CMTFAnalyzer::~CMTFAnalyzer() {}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
bool CMTFAnalyzer::Init(ENUM_TIMEFRAMES period, int lookback) {
   m_period = period;
   m_lookback = lookback;
   m_ob_manager.Init(20);
   m_fvg_detector.Init(20);
   EA_Print("MTFAnalyzer initialized for " + EnumToString(period));
   return true;
}

//+------------------------------------------------------------------+
//| Update analysis                                                  |
//+------------------------------------------------------------------+
bool CMTFAnalyzer::Update() {
   if (!UpdateSwings()) return false;
   DetectStructureBreak();
   
   // Scan for new POIs
   m_fvg_detector.Scan(m_period, 1, 5); // Scan last 5 bars for gaps
   
   // Update mitigation
   m_ob_manager.Update(m_period);
   m_fvg_detector.Update(m_period);
   
   return true;
}

//+------------------------------------------------------------------+
//| Detect BOS and CHoCH                                             |
//+------------------------------------------------------------------+
void CMTFAnalyzer::DetectStructureBreak() {
   double close = iClose(_Symbol, m_period, 1); // Confirmed bar
   
   //--- Bullish BOS (continuation)
   if (m_last_high.price > 0 && close > m_last_high.price) {
      // Structure broken to the upside
      // Create an Order Block at the last low area
      if (m_last_low.price > 0) {
         // Simplified OB: use the body of the pivot candle
         double top = iHigh(_Symbol, m_period, m_last_low.bar_index);
         double bottom = iLow(_Symbol, m_period, m_last_low.bar_index);
         m_ob_manager.Add(top, bottom, m_last_low.time, BIAS_BULLISH, m_last_low.bar_index);
      }
   }
   
   //--- Bearish BOS (continuation)
   if (m_last_low.price > 0 && close < m_last_low.price) {
      // Structure broken to the downside
      if (m_last_high.price > 0) {
         double top = iHigh(_Symbol, m_period, m_last_high.bar_index);
         double bottom = iLow(_Symbol, m_period, m_last_high.bar_index);
         m_ob_manager.Add(top, bottom, m_last_high.time, BIAS_BEARISH, m_last_high.bar_index);
      }
   }
}

//+------------------------------------------------------------------+
//| Update Swing Highs and Lows                                      |
//+------------------------------------------------------------------+
bool CMTFAnalyzer::UpdateSwings() {
   int left = InpSwingLeftBars;
   int right = InpSwingRightBars;
   
   SSwingPoint highs[], lows[];
   ArrayResize(highs, 0); ArrayResize(lows, 0);
   
   for (int i = right; i < m_lookback + right; i++) {
      ENUM_SWING_TYPE type = CheckPivot(i, left, right);
      if (type == SWING_HIGH) {
         int s = ArraySize(highs); ArrayResize(highs, s + 1);
         highs[s].price = iHigh(_Symbol, m_period, i);
         highs[s].time = iTime(_Symbol, m_period, i);
         highs[s].bar_index = i;
         highs[s].type = SWING_HIGH;
         if (ArraySize(highs) >= 2) break;
      }
      else if (type == SWING_LOW) {
         int s = ArraySize(lows); ArrayResize(lows, s + 1);
         lows[s].price = iLow(_Symbol, m_period, i);
         lows[s].time = iTime(_Symbol, m_period, i);
         lows[s].bar_index = i;
         lows[s].type = SWING_LOW;
         if (ArraySize(lows) >= 2) break;
      }
   }
   
   if (ArraySize(highs) >= 1) m_last_high = highs[0];
   if (ArraySize(highs) >= 2) m_prev_high = highs[1];
   if (ArraySize(lows) >= 1) m_last_low = lows[0];
   if (ArraySize(lows) >= 2) m_prev_low = lows[1];
   
   return (ArraySize(highs) >= 1 && ArraySize(lows) >= 1);
}

//+------------------------------------------------------------------+
//| Helper to check pivot                                            |
//+------------------------------------------------------------------+
ENUM_SWING_TYPE CMTFAnalyzer::CheckPivot(int index, int left, int right) {
   double high = iHigh(_Symbol, m_period, index);
   double low = iLow(_Symbol, m_period, index);
   bool is_high = true, is_low = true;
   for (int j = 1; j <= left; j++) {
      if (iHigh(_Symbol, m_period, index + j) > high) is_high = false;
      if (iLow(_Symbol, m_period, index + j) < low) is_low = false;
   }
   for (int j = 1; j <= right; j++) {
      if (iHigh(_Symbol, m_period, index - j) >= high) is_high = false;
      if (iLow(_Symbol, m_period, index - j) <= low) is_low = false;
   }
   if (is_high) return SWING_HIGH;
   if (is_low) return SWING_LOW;
   return SWING_NONE;
}

#endif // SMARTMONEY_MTF_ANALYZER_MQH
