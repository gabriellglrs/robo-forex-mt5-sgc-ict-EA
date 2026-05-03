#ifndef SMARTMONEY_MULTI_SYMBOL_CONTEXT_MQH
#define SMARTMONEY_MULTI_SYMBOL_CONTEXT_MQH

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>

class CMultiSymbolContext {
private:
   SSymbolRuntimeState m_states[];

   string Trim(const string value) {
      string result = value;
      StringTrimLeft(result);
      StringTrimRight(result);
      return result;
   }

   int FindIndex(const string symbol) const {
      for (int i = 0; i < ArraySize(m_states); i++) {
         if (m_states[i].symbol == symbol)
            return i;
      }
      return -1;
   }

public:
   bool BuildFromInput(string symbols_csv, bool validate_on_init) {
      ArrayResize(m_states, 0);

      string raw_parts[];
      int parts = StringSplit(symbols_csv, ',', raw_parts);
      if (parts <= 0)
         return false;

      for (int i = 0; i < parts; i++) {
         string normalized = Trim(raw_parts[i]);
         StringToUpper(normalized);
         if (normalized == "")
            continue;
         if (FindIndex(normalized) >= 0)
            continue;

         bool valid = true;
         if (validate_on_init) {
            valid = SymbolSelect(normalized, true);
            if (valid) {
               long trade_mode = 0;
               valid = SymbolInfoInteger(normalized, SYMBOL_TRADE_MODE, trade_mode);
            }
         }

         int next = ArraySize(m_states);
         ArrayResize(m_states, next + 1);
         m_states[next].symbol = normalized;
         m_states[next].enabled = valid;
         m_states[next].last_scan_time = 0;
         m_states[next].last_alert_time = 0;
         m_states[next].fsm_state_snapshot = STATE_IDLE;
         m_states[next].setup_active = false;
      }

      return (ArraySize(m_states) > 0);
   }

   int CountEnabled() {
      int count = 0;
      for (int i = 0; i < ArraySize(m_states); i++) {
         if (m_states[i].enabled)
            count++;
      }
      return count;
   }

   bool ShouldScan(const string symbol, int throttle_sec, datetime now) {
      int idx = FindIndex(symbol);
      if (idx < 0 || !m_states[idx].enabled)
         return false;
      if (throttle_sec <= 0)
         return true;
      if (m_states[idx].last_scan_time == 0)
         return true;
      return ((now - m_states[idx].last_scan_time) >= throttle_sec);
   }

   void MarkScanned(const string symbol, datetime now) {
      int idx = FindIndex(symbol);
      if (idx >= 0)
         m_states[idx].last_scan_time = now;
   }

   int Total() const { return ArraySize(m_states); }

   bool IsEnabled(const int index) const {
      if (index < 0 || index >= ArraySize(m_states))
         return false;
      return m_states[index].enabled;
   }

   string SymbolAt(const int index) const {
      if (index < 0 || index >= ArraySize(m_states))
         return "";
      return m_states[index].symbol;
   }
};

#endif // SMARTMONEY_MULTI_SYMBOL_CONTEXT_MQH
