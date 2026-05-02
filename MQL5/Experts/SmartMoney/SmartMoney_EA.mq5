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
#include <SmartMoney/Core/Config.mqh>
#include <SmartMoney/Core/Utils.mqh>
#include <SmartMoney/Analysis/HTFAnalyzer.mqh>
#include <SmartMoney/Analysis/MTFAnalyzer.mqh>
#include <SmartMoney/Analysis/LTFAnalyzer.mqh>
#include <SmartMoney/Filters/FilterManager.mqh>
#include <SmartMoney/Logging/CSVLogger.mqh>
#include <SmartMoney/Concepts/FibCalculator.mqh>
#include <SmartMoney/Visual/VisualManager.mqh>
#include <SmartMoney/Visual/UIHandler.mqh>
#include <SmartMoney/Core/SignalOrchestrator.mqh>
#include <SmartMoney/Core/MultiSymbolContext.mqh>
#include <SmartMoney/Core/Persistence.mqh>
#include <SmartMoney/Integrations/RemoteNotifier.mqh>
#include <SmartMoney/Trade/ExecutionEngine.mqh>
#include <SmartMoney/Trade/RiskManager.mqh>

//--- Global instances
CHTFAnalyzer   g_htf_analyzer;
CMTFAnalyzer   g_mtf_analyzer;
CLTFAnalyzer   g_ltf_analyzer;
CFilterManager g_filters;
CCSVLogger     g_logger;
CVisualManager g_visual_manager;
CUIHandler     g_ui;
CSignalOrchestrator g_orchestrator;
CExecutionEngine    g_execution;
CPersistence        g_persistence;
CRemoteNotifier     g_notifier;
CMultiSymbolContext g_symbol_context;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   EA_Print("Initializing SmartMoney_EA Phase 5...");
   
   //--- Initialize Analyzers
   if (!g_htf_analyzer.Init(InpHTF, InpHTFLookback)) return(INIT_FAILED);
   if (!g_mtf_analyzer.Init(PERIOD_M15, 100)) return(INIT_FAILED);
   g_ltf_analyzer.Init(PERIOD_M5, 50);
   
   //--- Initialize Filters, UI & Logger
   g_filters.Init();
   g_ui.Init(0);
   g_logger.Init(InpLogFileName, InpEnableCSVLog);
   g_orchestrator.SetLogger(&g_logger);
   g_notifier.Init(InpEnableTelegram, InpTelegramBotToken, InpTelegramChatId, InpEnablePush, InpAlertCooldownSec, &g_logger);
   if (!g_symbol_context.BuildFromInput(InpSymbolsList, InpValidateSymbolsOnInit)) {
      EA_Print("Falha ao construir contexto multi-simbolo. Verifique InpSymbolsList.");
      return(INIT_FAILED);
   }
   if (g_symbol_context.CountEnabled() <= 0) {
      EA_Print("Nenhum simbolo valido/habilitado para monitorar.");
      return(INIT_FAILED);
   }
   g_orchestrator.SetRetestBuffer(InpRetestBuffer);
   g_orchestrator.SetExpiration(InpRetestTimeout);
   
   //--- Initialize Visuals
   if (InpShowVisuals) {
      g_visual_manager.Init();
      g_visual_manager.SetColors(InpClrBullOB, InpClrBearOB, InpClrBullFVG, InpClrBearFVG);
      g_visual_manager.SetMitigatedVisibility(InpShowMitigated);
   }
   
   //--- Initialize Execution
   g_execution.Init(InpMagic, InpDeviation);
   
   //--- Crash Recovery
   SExpertState saved_state = {};
   if(g_persistence.Load(saved_state)) {
      g_orchestrator.ImportState(saved_state);
      // Aqui poderíamos validar se o ticket ainda existe e retomar gestão
   }
   
   //--- Set timer for signal expiration check
   EventSetTimer(5); // Check every 5 seconds
   
   EA_Print("Phase 7 Hardening: Execution resilience active.");

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Salvar estado antes de sair (exceto se removido pelo usuário)
   if(reason != REASON_REMOVE) {
      SExpertState state_to_save = {};
      g_orchestrator.ExportState(state_to_save);
      g_persistence.Save(state_to_save);
   } else {
      g_persistence.Clear();
   }

   g_visual_manager.Clear();
   g_ui.Deinit();
   EventKillTimer();
   EA_Print("Deinitializing EA. Reason: " + (string)reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   bool is_new_h4_bar = IsNewBar(PERIOD_H4);

   //--- 0. Visual Update (Live dashboard)
   if (InpShowVisuals) {
      g_visual_manager.Update(&g_mtf_analyzer, &g_htf_analyzer, &g_filters, InpEAMode, g_orchestrator.GetStateString(), g_orchestrator.GetRetestLevel());
   }

   int active_processed = 0;
   datetime now = TimeCurrent();

   for (int i = 0; i < g_symbol_context.Total(); i++) {
      string symbol = g_symbol_context.SymbolAt(i);
      if (!g_symbol_context.IsEnabled(i))
         continue;
      if (!g_symbol_context.ShouldScan(symbol, InpSymbolScanThrottleSec, now))
         continue;
      if (active_processed >= InpMaxConcurrentSymbols)
         break;

      if (!g_htf_analyzer.IsDataReadyForSymbol(symbol) || !g_mtf_analyzer.IsDataReadyForSymbol(symbol)) {
         g_symbol_context.MarkScanned(symbol, now);
         continue;
      }

       if (is_new_h4_bar) {
          g_htf_analyzer.UpdateForSymbol(symbol);
       }
       ENUM_BIAS htf_bias = g_htf_analyzer.GetCurrentBias();
       if (htf_bias == BIAS_NEUTRAL) {
          g_logger.Log(htf_bias, g_htf_analyzer.GetBSL().price, g_htf_analyzer.GetSSL().price, "Bias neutral - entry flow blocked");
          g_symbol_context.MarkScanned(symbol, now);
          active_processed++;
          continue;
       }
       if (is_new_h4_bar) {
          g_logger.Log(htf_bias, g_htf_analyzer.GetBSL().price, g_htf_analyzer.GetSSL().price, "HTF updated");
       }
       g_mtf_analyzer.UpdateForSymbol(symbol);

      bool m15_setup = false;
      SOrderBlock active_ob;
      if (g_mtf_analyzer.GetOBManager().GetLastActive(htf_bias, active_ob)) {
         m15_setup = true;
         g_orchestrator.SetPOI(active_ob.top, active_ob.bottom);
      }

      bool ltf_mss = g_ltf_analyzer.DetectMSSForSymbol(symbol, htf_bias);
      bool blocked = !g_filters.IsTradeAllowed(htf_bias, InpDirMode);

      g_orchestrator.UpdateForSymbol(symbol, htf_bias, m15_setup, ltf_mss, blocked);

      ENUM_SIGNAL_STATE state = g_orchestrator.GetState();
      if (state == STATE_READY_TO_EXECUTE) {
         string direction = (htf_bias == BIAS_BULLISH) ? "BUY" : (htf_bias == BIAS_BEARISH ? "SELL" : "NEUTRAL");
         double ref_price = (htf_bias == BIAS_BULLISH) ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
         g_notifier.NotifySetupReady(symbol, direction, EnumToString(PERIOD_M15), ref_price, now);
         ProcessExecution(htf_bias, symbol);
      } else if (state == STATE_EXPIRED || state == STATE_INVALIDATED) {
         g_ui.HideAll();
      }

      g_symbol_context.MarkScanned(symbol, now);
      active_processed++;
   }
}

//+------------------------------------------------------------------+
//| Timer function for background tasks                              |
//+------------------------------------------------------------------+
void OnTimer()
{
   // Handled by SignalOrchestrator in OnTick for now
}

//--- Helper to handle order execution logic
void ProcessExecution(ENUM_BIAS bias, string symbol) {
   double price = (bias == BIAS_BULLISH) ? SymbolInfoDouble(symbol, SYMBOL_ASK) : SymbolInfoDouble(symbol, SYMBOL_BID);
   
   if(InpEAMode == MODE_VISUAL_ONLY) {
      EA_Print("VISUAL SIGNAL: Setup Ready for " + EnumToString(bias));
      Alert("SmartMoney: Setup Ready for ", EnumToString(bias));
      g_orchestrator.Reset();
      return;
   }
   
   // Calcular SL/TP baseados no POI (simplificado para demonstração)
   // Na v1.0 real, isso vem do SignalOrchestrator/POIManager
   double sl_dist = 200 * _Point; // 200 points SL
   double sl = (bias == BIAS_BULLISH) ? price - sl_dist : price + sl_dist;
   double tp = (bias == BIAS_BULLISH) ? price + sl_dist * 2 : price - sl_dist * 2;
   
   double lot = CRiskManager::CalculateLot(InpRiscPercent, sl_dist / _Point);
   if(lot <= 0) {
      EA_Print("ERROR: Lot calculation failed. Risk too high or balance too low.");
      g_orchestrator.ForceState(STATE_BLOCKED_ERROR, "Lot calculation failed");
      return;
   }

   if(InpEAMode == MODE_AUTO) {
      EA_Print("AUTO EXECUTION: Sending order for " + EnumToString(bias) + " | Lot: " + (string)lot);
      
      bool res = g_execution.OpenMarketOrderForSymbol(symbol, (bias == BIAS_BULLISH ? POSITION_TYPE_BUY : POSITION_TYPE_SELL), sl, tp, lot, "SmartMoney v1.0");
      
      if(res) {
         g_logger.Log(bias, price, sl, "Auto Execution Success");
         g_orchestrator.ForceState(STATE_IN_TRADE, "Order executed successfully");
         
         // Save state immediately
         SExpertState state_to_save = {};
         g_orchestrator.ExportState(state_to_save);
         g_persistence.Save(state_to_save);
      } else {
         g_logger.Log(bias, price, sl, "Auto Execution FAILED");
         g_orchestrator.ForceState(STATE_BLOCKED_ERROR, "Execution failed (Broker/Margin)");
      }
      return;
   }
   
   if(InpEAMode == MODE_SEMI_AUTO) {
      g_ui.ShowConfirmation(bias);
      // Wait for user click in OnChartEvent
   }
}

//+------------------------------------------------------------------+
//| ChartEvent function for interactive UI                           |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_OBJECT_CLICK) {
      string action = "";
      if(g_ui.OnButtonClick(sparam, action)) {
         if(action == "BUY" || action == "SELL") {
            EA_Print("EXECUTION CONFIRMED: " + action);
            g_logger.Log(BIAS_NEUTRAL, 0, 0, "Execution Confirmed by User");
            g_orchestrator.Reset();
            g_ui.HideAll();
         } else if(action == "CANCEL") {
            g_orchestrator.Reset();
            g_ui.HideAll();
         }
      }
   }
}
//+------------------------------------------------------------------+
