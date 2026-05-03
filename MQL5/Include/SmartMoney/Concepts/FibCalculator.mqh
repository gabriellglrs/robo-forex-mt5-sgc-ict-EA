#ifndef SMARTMONEY_FIB_CALCULATOR_MQH
#define SMARTMONEY_FIB_CALCULATOR_MQH

/**
 * @file FibCalculator.mqh
 * @brief Fibonacci OTE and Premium/Discount calculations
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>

class CFibCalculator {
public:
   //--- Calculate the OTE zone (62% - 79%)
   static void GetOTE(double low, double high, double &out_62, double &out_79, bool bullish = true) {
      double range = high - low;
      if (bullish) {
         out_62 = high - (range * 0.618);
         out_79 = high - (range * 0.786);
      } else {
         out_62 = low + (range * 0.618);
         out_79 = low + (range * 0.786);
      }
   }
   
   //--- Check if price is in Discount (<50%) or Premium (>50%)
   static bool IsInDiscount(double price, double low, double high) {
      double equilibrium = low + (high - low) * 0.5;
      return (price < equilibrium);
   }
   
   static bool IsInPremium(double price, double low, double high) {
      double equilibrium = low + (high - low) * 0.5;
      return (price > equilibrium);
   }
   
   //--- Check if price is within OTE zone
   static bool IsInOTE(double price, double low, double high, bool bullish = true) {
      double ote_62, ote_79;
      GetOTE(low, high, ote_62, ote_79, bullish);
      
      if (bullish) {
         return (price <= ote_62 && price >= ote_79);
      } else {
         return (price >= ote_62 && price <= ote_79);
      }
   }
};

#endif // SMARTMONEY_FIB_CALCULATOR_MQH
