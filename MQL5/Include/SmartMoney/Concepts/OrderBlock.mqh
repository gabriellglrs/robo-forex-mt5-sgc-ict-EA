#ifndef SMARTMONEY_ORDER_BLOCK_MQH
#define SMARTMONEY_ORDER_BLOCK_MQH

/**
 * @file OrderBlock.mqh
 * @brief Order Block detection and mitigation management
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>

//--- Struct to store Order Block details
struct SOrderBlock {
   string            symbol;     // Symbol that owns this OB
   double            top;        // Upper price boundary
   double            bottom;     // Lower price boundary
   datetime          time;       // Formation time
   ENUM_BIAS         type;       // BULLISH (Buy zone) or BEARISH (Sell zone)
   bool              mitigated;  // true if price touched the zone
   int               bar_index;  // Index on chart
   string            id;         // Unique ID for tracking
};

class COrderBlockManager {
private:
   SOrderBlock       m_obs[];    // Dynamic array of POIs
   int               m_max_obs;  // Max OBs to keep in memory
   
public:
   COrderBlockManager();
   ~COrderBlockManager();
   
   void              Init(int max_obs = 20);
   void              AddForSymbol(const string symbol, double top, double bottom, datetime time, ENUM_BIAS type, int bar_index);
   void              Add(double top, double bottom, datetime time, ENUM_BIAS type, int bar_index);
    void              UpdateForSymbol(const string symbol, ENUM_TIMEFRAMES period);
    void              Update(ENUM_TIMEFRAMES period);
   
   int               Count() { return ArraySize(m_obs); }
   bool              GetOB(int index, SOrderBlock &out_ob);
   bool              GetLastActiveForSymbol(const string symbol, ENUM_BIAS type, SOrderBlock &out_ob);
   bool              GetLastActive(ENUM_BIAS type, SOrderBlock &out_ob);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
COrderBlockManager::COrderBlockManager() : m_max_obs(20) {
   ArrayResize(m_obs, 0);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
COrderBlockManager::~COrderBlockManager() {}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
void COrderBlockManager::Init(int max_obs) {
   m_max_obs = max_obs;
   ArrayResize(m_obs, 0);
}

//+------------------------------------------------------------------+
//| Add a new Order Block                                            |
//+------------------------------------------------------------------+
void COrderBlockManager::AddForSymbol(const string symbol, double top, double bottom, datetime time, ENUM_BIAS type, int bar_index) {
   if (symbol == "") return;
   if (top <= 0 || bottom <= 0 || top == bottom) return;

   // Check if this OB already exists at this time
   for (int i = 0; i < ArraySize(m_obs); i++) {
      if (m_obs[i].symbol == symbol && m_obs[i].time == time && m_obs[i].type == type) return;
   }
   
   int size = ArraySize(m_obs);
   ArrayResize(m_obs, size + 1);
   
   m_obs[size].symbol = symbol;
   m_obs[size].top = top;
   m_obs[size].bottom = bottom;
   m_obs[size].time = time;
   m_obs[size].type = type;
   m_obs[size].mitigated = false;
   m_obs[size].bar_index = bar_index;
   m_obs[size].id = "OB_" + TimeToString(time) + "_" + (type == BIAS_BULLISH ? "B" : "S");
   
   // Keep array within limits
   if (ArraySize(m_obs) > m_max_obs) {
      ArrayRemove(m_obs, 0, 1);
   }
}

void COrderBlockManager::Add(double top, double bottom, datetime time, ENUM_BIAS type, int bar_index) {
   AddForSymbol(_Symbol, top, bottom, time, type, bar_index);
}

//+------------------------------------------------------------------+
//| Update mitigation status                                         |
//+------------------------------------------------------------------+
void COrderBlockManager::UpdateForSymbol(const string symbol, ENUM_TIMEFRAMES period) {
   double current_high = iHigh(symbol, period, 0);
   double current_low = iLow(symbol, period, 0);
   
   for (int i = 0; i < ArraySize(m_obs); i++) {
      if (m_obs[i].mitigated) continue;
      if (m_obs[i].symbol != symbol) continue;
      
      // Mitigation criteria: current candle range overlaps the OB zone.
      // This avoids instant false mitigation just because price is above/below one boundary.
      bool zone_touched = (current_low <= m_obs[i].top && current_high >= m_obs[i].bottom);
      if (zone_touched) {
         m_obs[i].mitigated = true;
      }
   }
}

void COrderBlockManager::Update(ENUM_TIMEFRAMES period) {
   UpdateForSymbol(Symbol(), period);
}

//+------------------------------------------------------------------+
//| Get OB by index                                                  |
//+------------------------------------------------------------------+
bool COrderBlockManager::GetOB(int index, SOrderBlock &out_ob) {
   if (index < 0 || index >= ArraySize(m_obs)) return false;
   out_ob = m_obs[index];
   return true;
}

//+------------------------------------------------------------------+
//| Get the last active (unmitigated) OB of a certain type           |
//+------------------------------------------------------------------+
bool COrderBlockManager::GetLastActiveForSymbol(const string symbol, ENUM_BIAS type, SOrderBlock &out_ob) {
   for (int i = ArraySize(m_obs) - 1; i >= 0; i--) {
      if (m_obs[i].symbol != symbol) continue;
      if (m_obs[i].type == type && !m_obs[i].mitigated && m_obs[i].top > 0 && m_obs[i].bottom > 0 && m_obs[i].top != m_obs[i].bottom) {
         out_ob = m_obs[i];
         return true;
      }
   }
   return false;
}

bool COrderBlockManager::GetLastActive(ENUM_BIAS type, SOrderBlock &out_ob) {
   return GetLastActiveForSymbol(_Symbol, type, out_ob);
}

#endif // SMARTMONEY_ORDER_BLOCK_MQH
