//+------------------------------------------------------------------+
//|                                              SmartMoney_EA.mq5   |
//|                                  Copyright 2026, SmartMoney Dev  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney Dev"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict

//--- Include core files
#include "Include/SmartMoney/Core/Config.mqh"
#include "Include/SmartMoney/Core/Utils.mqh"
#include "Include/SmartMoney/Analysis/HTFAnalyzer.mqh"
#include "Include/SmartMoney/Logging/CSVLogger.mqh"

//--- Global instances
CHTFAnalyzer g_htf_analyzer;
CCSVLogger   g_logger;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   EA_Print("Initializing SmartMoney_EA Phase 1...");
   
   //--- Initialize HTF Analyzer
   if (!g_htf_analyzer.Init(InpHTF, InpHTFLookback)) {
      EA_Print("Failed to initialize HTF Analyzer.");
      return(INIT_FAILED);
   }
   
   //--- Initialize Logger
   g_logger.Init(InpLogFileName, InpEnableCSVLog);
   
   EA_Print("Phase 1 initialization complete. Monitoring H4 Bias.");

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
   //--- Check for new HTF bar to update analysis
   if (IsNewBar(InpHTF)) {
      EA_Print("New HTF bar detected. Updating analysis...");
      
      if (g_htf_analyzer.Update()) {
         ENUM_BIAS current_bias = g_htf_analyzer.GetCurrentBias();
         double bsl = g_htf_analyzer.GetBSL().price;
         double ssl = g_htf_analyzer.GetSSL().price;
         
         EA_Print("Current Bias: " + EnumToString(current_bias));
         EA_Print("Liquidity - BSL: " + DoubleToString(bsl, _Digits) + " | SSL: " + DoubleToString(ssl, _Digits));
         
         // Log the decision state
         g_logger.Log(current_bias, bsl, ssl, "Periodic HTF Update");
      } else {
         EA_Print("Failed to update HTF analysis.");
      }
   }
}
//+------------------------------------------------------------------+
