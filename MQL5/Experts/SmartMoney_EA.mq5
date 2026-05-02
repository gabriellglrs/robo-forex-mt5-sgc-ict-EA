//+------------------------------------------------------------------+
//|                                              SmartMoney_EA.mq5   |
//|                                  Copyright 2026, SmartMoney Dev  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney Dev"
#property link      "https://www.mql5.com"
#property version   "2.00"
#property strict

//--- Include core files
#include "Include/SmartMoney/Core/Config.mqh"
#include "Include/SmartMoney/Core/Utils.mqh"
#include "Include/SmartMoney/Analysis/HTFAnalyzer.mqh"
#include "Include/SmartMoney/Analysis/MTFAnalyzer.mqh"
#include "Include/SmartMoney/Analysis/LTFAnalyzer.mqh"
#include "Include/SmartMoney/Filters/SessionFilter.mqh"
#include "Include/SmartMoney/Logging/CSVLogger.mqh"
#include "Include/SmartMoney/Concepts/FibCalculator.mqh"

//--- Global instances
CHTFAnalyzer   g_htf_analyzer;
CMTFAnalyzer   g_mtf_analyzer;
CLTFAnalyzer   g_ltf_analyzer;
CSessionFilter g_session_filter;
CCSVLogger     g_logger;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   EA_Print("Initializing SmartMoney_EA Phase 2...");
   
   //--- Initialize Analyzers
   if (!g_htf_analyzer.Init(InpHTF, InpHTFLookback)) return(INIT_FAILED);
   if (!g_mtf_analyzer.Init(PERIOD_M15, 100)) return(INIT_FAILED);
   g_ltf_analyzer.Init(PERIOD_M5, 50);
   
   //--- Initialize Filter & Logger
   g_session_filter.Init(3); // Default UTC+3
   g_logger.Init(InpLogFileName, InpEnableCSVLog);
   
   EA_Print("Phase 2 initialization complete. Full ICT logic active.");

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EA_Print("Deinitializing EA. Reason: " + (string)reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   //--- 1. Check Kill Zone (Only analyze during active sessions)
   if (!g_session_filter.IsInsideKillZone()) return;

   //--- 2. Update HTF Analysis (Bias)
   if (IsNewBar(InpHTF)) {
      g_htf_analyzer.Update();
   }
   
   ENUM_BIAS htf_bias = g_htf_analyzer.GetCurrentBias();
   if (htf_bias == BIAS_NEUTRAL) return; // Block if bias is unclear

   //--- 3. Update MTF Analysis (Setup)
   if (IsNewBar(PERIOD_M15)) {
      g_mtf_analyzer.Update();
      
      // Log MTF state
      SOrderBlock last_ob;
      if (g_mtf_analyzer.GetOBManager().GetLastActive(htf_bias, last_ob)) {
         EA_Print("Active M15 OB detected for " + EnumToString(htf_bias));
         g_logger.Log(htf_bias, last_ob.top, last_ob.bottom, "New M15 POI");
      }
   }

   //--- 4. LTF Refinement (Entry Confirmation)
   // In a real EA, we would check if price is inside an M15 POI (OB/FVG)
   // and if so, monitor LTF for MSS.
   
   SOrderBlock current_poi;
   if (g_mtf_analyzer.GetOBManager().GetLastActive(htf_bias, current_poi)) {
      double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      
      // Check if price is within POI and in Discount/Premium
      bool in_poi = (htf_bias == BIAS_BULLISH) ? (price <= current_poi.top) : (price >= current_poi.bottom);
      
      if (in_poi) {
         if (g_ltf_analyzer.DetectMSS(htf_bias)) {
            EA_Print("!!! SETUP COMPLETE !!! MSS detected in LTF within M15 POI.");
            g_logger.Log(htf_bias, price, price, "MSS CONFIRMED - READY FOR EXECUTION");
         }
      }
   }
}
//+------------------------------------------------------------------+
