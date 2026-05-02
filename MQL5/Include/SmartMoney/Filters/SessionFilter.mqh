#ifndef SMARTMONEY_SESSION_FILTER_MQH
#define SMARTMONEY_SESSION_FILTER_MQH

/**
 * @file SessionFilter.mqh
 * @brief ICT Kill Zones time filter (NY reference)
 */

#include "../Core/Defines.mqh"
#include "../Core/Utils.mqh"

class CSessionFilter {
private:
   int               m_broker_utc_offset; // Broker offset from UTC
   
   bool              IsInside(int hour, int start_h, int start_m, int end_h, int end_m) {
      int current_m = hour * 60 + TimeMinute(TimeCurrent());
      int start = start_h * 60 + start_m;
      int end = end_h * 60 + end_m;
      return (current_m >= start && current_m <= end);
   }

public:
   CSessionFilter() : m_broker_utc_offset(3) {} // Default UTC+3
   
   void Init(int broker_offset) {
      m_broker_utc_offset = broker_offset;
   }
   
   //--- Returns true if current time is inside an ICT Kill Zone
   bool IsInsideKillZone() {
      // Get current server time
      MqlDateTime dt;
      TimeCurrent(dt);
      
      // Calculate NY hour (NY is UTC-5 or UTC-4)
      // For simplicity, let's allow user to configure the offset directly
      // but here we check the server hour against typical Kill Zone hours
      
      // London Kill Zone: 02:00 - 05:00 NY Time
      // NY Kill Zone: 07:00 - 10:00 NY Time
      // Asian Kill Zone: 20:00 - 00:00 NY Time
      
      // Assuming Broker is UTC+3 and NY is UTC-4 (6h difference)
      // This logic should be more robust in production, using TimeTradeServer()
      
      int hour = dt.hour;
      
      // Example for UTC+3 Broker:
      // London (02-05 NY) -> (08-11 Broker)
      // NY (07-10 NY) -> (13-16 Broker)
      // Asian (20-00 NY) -> (02-06 Broker)
      
      bool london = (hour >= 8 && hour < 11);
      bool ny = (hour >= 13 && hour < 16);
      bool asian = (hour >= 2 && hour < 6);
      
      return (london || ny || asian);
   }
   
   string GetCurrentSessionName() {
      MqlDateTime dt; TimeCurrent(dt);
      int h = dt.hour;
      if (h >= 8 && h < 11) return "LONDON";
      if (h >= 13 && h < 16) return "NEW YORK";
      if (h >= 2 && h < 6) return "ASIAN";
      return "OUTSIDE";
   }
};

#endif // SMARTMONEY_SESSION_FILTER_MQH
