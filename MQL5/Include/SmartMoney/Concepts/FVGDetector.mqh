#ifndef SMARTMONEY_FVG_DETECTOR_MQH
#define SMARTMONEY_FVG_DETECTOR_MQH

/**
 * @file FVGDetector.mqh
 * @brief Fair Value Gap (FVG) detection and management
 */

#include "../Core/Defines.mqh"
#include "../Core/Utils.mqh"

//--- Struct to store FVG details
struct SFairValueGap {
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
   void              Scan(ENUM_TIMEFRAMES period, int start_index, int count);
   void              Update(ENUM_TIMEFRAMES period);
   
   int               Count() { return ArraySize(m_fvgs); }
   bool              GetLastActive(ENUM_BIAS type, SFairValueGap &out_fvg);
};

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
void CFVGDetector::Scan(ENUM_TIMEFRAMES period, int start_index, int count) {
   for (int i = start_index; i < start_index + count; i++) {
      // Need 3 bars: i+1 (prior), i (displacement), i-1 (following)
      // For history scanning, we adjust indices. Let's use 0-indexing relative to history.
      
      double high_prior = iHigh(_Symbol, period, i + 1);
      double low_prior  = iLow(_Symbol, period, i + 1);
      double high_next  = iHigh(_Symbol, period, i - 1);
      double low_next   = iLow(_Symbol, period, i - 1);
      
      //--- Bullish FVG
      if (low_next > high_prior) {
         SFairValueGap gap;
         gap.bottom = high_prior;
         gap.top = low_next;
         gap.time = iTime(_Symbol, period, i);
         gap.type = BIAS_BULLISH;
         gap.mitigated = false;
         gap.bar_index = i;
         
         // Add if not exists
         bool exists = false;
         for(int j=0; j<ArraySize(m_fvgs); j++) if(m_fvgs[j].time == gap.time) { exists=true; break; }
         if(!exists) {
            int size = ArraySize(m_fvgs);
            ArrayResize(m_fvgs, size + 1);
            m_fvgs[size] = gap;
         }
      }
      //--- Bearish FVG
      else if (high_next < low_prior) {
         SFairValueGap gap;
         gap.bottom = high_next;
         gap.top = low_prior;
         gap.time = iTime(_Symbol, period, i);
         gap.type = BIAS_BEARISH;
         gap.mitigated = false;
         gap.bar_index = i;
         
         // Add if not exists
         bool exists = false;
         for(int j=0; j<ArraySize(m_fvgs); j++) if(m_fvgs[j].time == gap.time) { exists=true; break; }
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
void CFVGDetector::Update(ENUM_TIMEFRAMES period) {
   double current_high = iHigh(_Symbol, period, 0);
   double current_low = iLow(_Symbol, period, 0);
   double current_close = iClose(_Symbol, period, 0);
   
   for (int i = 0; i < ArraySize(m_fvgs); i++) {
      if (m_fvgs[i].mitigated) continue;
      
      // Mitigation: Price trades into the gap
      // Invalidation: Price body closes beyond the gap
      if (m_fvgs[i].type == BIAS_BULLISH) {
         if (current_low <= m_fvgs[i].bottom) m_fvgs[i].mitigated = true;
      } else if (m_fvgs[i].type == BIAS_BEARISH) {
         if (current_high >= m_fvgs[i].top) m_fvgs[i].mitigated = true;
      }
   }
}

//+------------------------------------------------------------------+
//| Get the last active FVG of a certain type                        |
//+------------------------------------------------------------------+
bool CFVGDetector::GetLastActive(ENUM_BIAS type, SFairValueGap &out_fvg) {
   for (int i = ArraySize(m_fvgs) - 1; i >= 0; i--) {
      if (m_fvgs[i].type == type && !m_fvgs[i].mitigated) {
         out_fvg = m_fvgs[i];
         return true;
      }
   }
   return false;
}

#endif // SMARTMONEY_FVG_DETECTOR_MQH
