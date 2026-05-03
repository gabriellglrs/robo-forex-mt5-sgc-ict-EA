#ifndef SMARTMONEY_UTILS_MQH
#define SMARTMONEY_UTILS_MQH

/**
 * @file Utils.mqh
 * @brief Helper functions and utilities
 */

//--- Check if a new bar has opened for the given period
bool IsNewBarForSymbol(const string symbol, ENUM_TIMEFRAMES period) {
   static string keys[];
   static datetime times[];

   string key = symbol + "|" + IntegerToString((int)period);
   datetime current_time = iTime(symbol, period, 0);
   if(current_time <= 0)
      return false;

   int idx = -1;
   for(int i = 0; i < ArraySize(keys); i++) {
      if(keys[i] == key) {
         idx = i;
         break;
      }
   }

   if(idx < 0) {
      idx = ArraySize(keys);
      ArrayResize(keys, idx + 1);
      ArrayResize(times, idx + 1);
      keys[idx] = key;
      times[idx] = current_time;
      return true;
   }

   if(current_time != times[idx]) {
      times[idx] = current_time;
      return true;
   }

   return false;
}

bool IsNewBar(ENUM_TIMEFRAMES period) {
   return IsNewBarForSymbol(Symbol(), period);
}

//--- Helper to print formatted messages to terminal
void EA_Print(string msg) {
   Print("[SmartMoney_EA] ", msg);
}

#endif // SMARTMONEY_UTILS_MQH
