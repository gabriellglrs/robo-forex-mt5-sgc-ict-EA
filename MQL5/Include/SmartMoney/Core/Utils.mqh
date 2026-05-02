#ifndef SMARTMONEY_UTILS_MQH
#define SMARTMONEY_UTILS_MQH

/**
 * @file Utils.mqh
 * @brief Helper functions and utilities
 */

//--- Check if a new bar has opened for the given period
bool IsNewBar(ENUM_TIMEFRAMES period) {
   static datetime last_time = 0;
   datetime current_time = iTime(_Symbol, period, 0);
   
   if (current_time != last_time) {
      last_time = current_time;
      return true;
   }
   return false;
}

//--- Helper to print formatted messages to terminal
void EA_Print(string msg) {
   Print("[SmartMoney_EA] ", msg);
}

#endif // SMARTMONEY_UTILS_MQH
