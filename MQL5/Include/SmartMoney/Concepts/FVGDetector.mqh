#ifndef SMARTMONEY_FVG_DETECTOR_MQH
#define SMARTMONEY_FVG_DETECTOR_MQH

/**
 * @file FVGDetector.mqh
 * @brief Fair Value Gap (FVG) detection and management
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>

//--- Struct to store FVG details
struct SFairValueGap {
   string            symbol;     // Symbol that owns this FVG
   double            top;        // Upper price boundary
   double            bottom;     // Lower price boundary
   datetime          time;       // Formation time (displacement bar time)
   ENUM_BIAS         type;       // BULLISH (Buy zone) or BEARISH (Sell zone)
   bool              mitigated;  // true if gap is filled
   int               bar_index;  // Index of displacement bar
};

class CFVGDetector {
private:
   SFairValueGap     m_fvgs[];
   int               m_max_fvgs;

public:
   CFVGDetector();
   ~CFVGDetector();

   void              Init(int max_fvgs = 20);
   void              ScanForSymbol(const string symbol, ENUM_TIMEFRAMES period, int start_index, int count);
   void              UpdateForSymbol(const string symbol, ENUM_TIMEFRAMES period);
   void              Scan(ENUM_TIMEFRAMES period, int start_index, int count);
   void              Update(ENUM_TIMEFRAMES period);
   
    int               Count() { return ArraySize(m_fvgs); }
    bool              GetFVG(int index, SFairValueGap &out_fvg);
    bool              GetLastActiveForSymbol(const string symbol, ENUM_BIAS type, SFairValueGap &out_fvg);
    bool              GetLastActive(ENUM_BIAS type, SFairValueGap &out_fvg);
};

//+------------------------------------------------------------------+
//| Get FVG by index                                                 |
//+------------------------------------------------------------------+
bool CFVGDetector::GetFVG(int index, SFairValueGap &out_fvg) {
   if (index < 0 || index >= ArraySize(m_fvgs)) return false;
   out_fvg = m_fvgs[index];
   return true;
}

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CFVGDetector::CFVGDetector() : m_max_fvgs(20) {
   ArrayResize(m_fvgs, 0);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CFVGDetector::~CFVGDetector() {}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
void CFVGDetector::Init(int max_fvgs) {
   m_max_fvgs = max_fvgs;
   ArrayResize(m_fvgs, 0);
}

//+------------------------------------------------------------------+
//| Scan for new FVGs in a range of bars                             |
//+------------------------------------------------------------------+
void CFVGDetector::ScanForSymbol(const string symbol, ENUM_TIMEFRAMES period, int start_index, int count) {
   for (int i = start_index; i < start_index + count; i++) {
      // Need 3 bars: i+1 (prior), i (displacement), i-1 (following)
      // For history scanning, we adjust indices. Let's use 0-indexing relative to history.
      
      double high_prior = iHigh(symbol, period, i + 1);
      double low_prior  = iLow(symbol, period, i + 1);
      double high_next  = iHigh(symbol, period, i - 1);
      double low_next   = iLow(symbol, period, i - 1);
      
      //--- Bullish FVG
      if (low_next > high_prior) {
         SFairValueGap gap;
         gap.symbol = symbol;
         gap.bottom = high_prior;
         gap.top = low_next;
          gap.time = iTime(symbol, period, i);
         gap.type = BIAS_BULLISH;
         gap.mitigated = false;
         gap.bar_index = i;
         
         // Add if not exists
         bool exists = false;
          for(int j=0; j<ArraySize(m_fvgs); j++) if(m_fvgs[j].symbol == gap.symbol && m_fvgs[j].time == gap.time && m_fvgs[j].type == gap.type) { exists=true; break; }
         if(!exists) {
            int size = ArraySize(m_fvgs);
            ArrayResize(m_fvgs, size + 1);
            m_fvgs[size] = gap;
         }
      }
      //--- Bearish FVG
      else if (high_next < low_prior) {
         SFairValueGap gap;
         gap.symbol = symbol;
         gap.bottom = high_next;
         gap.top = low_prior;
          gap.time = iTime(symbol, period, i);
         gap.type = BIAS_BEARISH;
         gap.mitigated = false;
         gap.bar_index = i;
         
         // Add if not exists
         bool exists = false;
          for(int j=0; j<ArraySize(m_fvgs); j++) if(m_fvgs[j].symbol == gap.symbol && m_fvgs[j].time == gap.time && m_fvgs[j].type == gap.type) { exists=true; break; }
         if(!exists) {
            int size = ArraySize(m_fvgs);
            ArrayResize(m_fvgs, size + 1);
            m_fvgs[size] = gap;
         }
      }
   }
   
   // Keep array within limits
   if (ArraySize(m_fvgs) > m_max_fvgs) {
      ArrayRemove(m_fvgs, 0, ArraySize(m_fvgs) - m_max_fvgs);
   }
}

//+------------------------------------------------------------------+
//| Update FVG mitigation status                                     |
//+------------------------------------------------------------------+
void CFVGDetector::UpdateForSymbol(const string symbol, ENUM_TIMEFRAMES period) {
   double current_high = iHigh(symbol, period, 0);
   double current_low = iLow(symbol, period, 0);
   
   for (int i = 0; i < ArraySize(m_fvgs); i++) {
      if (m_fvgs[i].mitigated) continue;
      if (m_fvgs[i].symbol != symbol) continue;
      
      // Mitigation: Price trades into the gap
      // Invalidation: Price body closes beyond the gap
      if (m_fvgs[i].type == BIAS_BULLISH) {
         if (current_low <= m_fvgs[i].bottom) m_fvgs[i].mitigated = true;
      } else if (m_fvgs[i].type == BIAS_BEARISH) {
         if (current_high >= m_fvgs[i].top) m_fvgs[i].mitigated = true;
      }
   }
}

void CFVGDetector::Scan(ENUM_TIMEFRAMES period, int start_index, int count) {
   ScanForSymbol(Symbol(), period, start_index, count);
}

void CFVGDetector::Update(ENUM_TIMEFRAMES period) {
   UpdateForSymbol(Symbol(), period);
}

//+------------------------------------------------------------------+
//| Get the last active FVG of a certain type                        |
//+------------------------------------------------------------------+
bool CFVGDetector::GetLastActive(ENUM_BIAS type, SFairValueGap &out_fvg) {
   return GetLastActiveForSymbol(_Symbol, type, out_fvg);
}

bool CFVGDetector::GetLastActiveForSymbol(const string symbol, ENUM_BIAS type, SFairValueGap &out_fvg) {
   for (int i = ArraySize(m_fvgs) - 1; i >= 0; i--) {
      if (m_fvgs[i].symbol != symbol) continue;
      if (m_fvgs[i].type == type && !m_fvgs[i].mitigated && m_fvgs[i].top > 0 && m_fvgs[i].bottom > 0 && m_fvgs[i].top != m_fvgs[i].bottom) {
         out_fvg = m_fvgs[i];
         return true;
      }
   }
   return false;
}

#endif // SMARTMONEY_FVG_DETECTOR_MQH
