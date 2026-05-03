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
string              g_sb_exec_keys[];
struct SPendingExecution {
   string symbol;
   ENUM_BIAS bias;
   double sl;
   double tp;
   double lot;
   datetime created_at;
};
SPendingExecution   g_pending_exec[];

bool AlreadyExecutedInSBWindow(const string symbol, const string sb_window_id)
{
   if(sb_window_id == "" || sb_window_id == "NONE")
      return false;

   MqlDateTime dt;
   TimeToStruct(TimeTradeServer(), dt);
   string key = StringFormat("%s|%s|%04d%02d%02d", symbol, sb_window_id, dt.year, dt.mon, dt.day);

   for(int i = 0; i < ArraySize(g_sb_exec_keys); i++)
   {
      if(g_sb_exec_keys[i] == key)
         return true;
   }

   return false;
}

void MarkExecutedInSBWindow(const string symbol, const string sb_window_id)
{
   if(sb_window_id == "" || sb_window_id == "NONE")
      return;

   MqlDateTime dt;
   TimeToStruct(TimeTradeServer(), dt);
   string key = StringFormat("%s|%s|%04d%02d%02d", symbol, sb_window_id, dt.year, dt.mon, dt.day);

   if(AlreadyExecutedInSBWindow(symbol, sb_window_id))
      return;

   int next = ArraySize(g_sb_exec_keys);
   ArrayResize(g_sb_exec_keys, next + 1);
   g_sb_exec_keys[next] = key;
}

void UpsertPendingExecution(const string symbol, ENUM_BIAS bias, double sl, double tp, double lot)
{
   for(int i = 0; i < ArraySize(g_pending_exec); i++) {
      if(g_pending_exec[i].symbol == symbol) {
         g_pending_exec[i].bias = bias;
         g_pending_exec[i].sl = sl;
         g_pending_exec[i].tp = tp;
         g_pending_exec[i].lot = lot;
         g_pending_exec[i].created_at = TimeCurrent();
         return;
      }
   }

   int idx = ArraySize(g_pending_exec);
   ArrayResize(g_pending_exec, idx + 1);
   g_pending_exec[idx].symbol = symbol;
   g_pending_exec[idx].bias = bias;
   g_pending_exec[idx].sl = sl;
   g_pending_exec[idx].tp = tp;
   g_pending_exec[idx].lot = lot;
   g_pending_exec[idx].created_at = TimeCurrent();
}

bool ConsumePendingExecution(const string action, SPendingExecution &pending)
{
   for(int i = ArraySize(g_pending_exec) - 1; i >= 0; i--) {
      if((TimeCurrent() - g_pending_exec[i].created_at) > (InpRetestTimeout * 60))
         continue;
      if((action == "BUY" && g_pending_exec[i].bias != BIAS_BULLISH) || (action == "SELL" && g_pending_exec[i].bias != BIAS_BEARISH))
         continue;

      pending = g_pending_exec[i];
      ArrayRemove(g_pending_exec, i, 1);
      return true;
   }
   return false;
}

bool HasOpenPositionForSymbol(const string symbol)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) == symbol && PositionGetInteger(POSITION_MAGIC) == InpMagic)
         return true;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   EA_Print("Initializing SmartMoney_EA Phase 5...");
   EA_Print("BUILD TAG: DBG20260502B");
   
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
   g_orchestrator.SetExpiration(InpRetestTimeout * 2);
   g_orchestrator.SetInvalidationBuffer(MathMax(10, InpRetestBuffer));
   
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
   if(g_persistence.LoadForSymbol(Symbol(), saved_state)) {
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
    //--- 0. Visual Update (Live dashboard)
   if (InpShowVisuals) {
      g_visual_manager.Update(&g_mtf_analyzer, &g_htf_analyzer, &g_filters, InpEAMode, g_orchestrator.GetStateString(), g_orchestrator.GetRetestLevel());
   }

   int active_processed = 0;
   datetime now = TimeCurrent();

   for (int i = 0; i < g_symbol_context.Total(); i++) {
      string symbol = g_symbol_context.SymbolAt(i);
      bool is_new_h4_bar = IsNewBarForSymbol(symbol, PERIOD_H4);
      if (!g_symbol_context.IsEnabled(i))
         continue;
      if (!g_symbol_context.ShouldScan(symbol, InpSymbolScanThrottleSec, now))
         continue;
      if (active_processed >= InpMaxConcurrentSymbols)
         break;

      if (g_orchestrator.GetStateForSymbol(symbol) == STATE_IN_TRADE && !HasOpenPositionForSymbol(symbol)) {
         g_orchestrator.ResetForSymbol(symbol);
         g_persistence.ClearForSymbol(symbol);
      }

      if (!g_htf_analyzer.IsDataReadyForSymbol(symbol) || !g_mtf_analyzer.IsDataReadyForSymbol(symbol)) {
         g_symbol_context.MarkScanned(symbol, now);
         continue;
      }

       // IMPORTANT (multi-symbol): refresh HTF state for each symbol scan
       // because analyzer internals are single-instance (not per-symbol cache).
       g_htf_analyzer.UpdateForSymbol(symbol);
       ENUM_BIAS htf_bias = g_htf_analyzer.GetCurrentBias();
       if (htf_bias == BIAS_NEUTRAL) {
           g_logger.LogForSymbol(symbol, htf_bias, g_htf_analyzer.GetBSL().price, g_htf_analyzer.GetSSL().price, "Bias neutral - entry flow blocked");
          g_symbol_context.MarkScanned(symbol, now);
          active_processed++;
          continue;
       }
       if (is_new_h4_bar) {
           g_logger.LogForSymbol(symbol, htf_bias, g_htf_analyzer.GetBSL().price, g_htf_analyzer.GetSSL().price, "HTF updated");
       }
       g_mtf_analyzer.UpdateForSymbol(symbol);

      bool m15_setup = false;
      bool poi_valid = false;
      double poi_level = 0.0;
      double poi_extreme = 0.0;
      SOrderBlock active_ob;
      if (g_mtf_analyzer.GetOBManager().GetLastActiveForSymbol(symbol, htf_bias, active_ob)
          && active_ob.top > 0
          && active_ob.bottom > 0
          && active_ob.top != active_ob.bottom) {
           m15_setup = true;
           poi_valid = true;
           poi_level = active_ob.top;
           poi_extreme = active_ob.bottom;
           g_logger.LogForSymbol(symbol, htf_bias, active_ob.top, active_ob.bottom,
              StringFormat("POI candidate accepted | OB: top=%.5f bottom=%.5f", active_ob.top, active_ob.bottom));
      } else {
           SFairValueGap active_fvg;
           CFVGDetector* fvg_detector = g_mtf_analyzer.GetFVGDetector();
           if (fvg_detector != NULL
               && fvg_detector.GetLastActiveForSymbol(symbol, htf_bias, active_fvg)
               && active_fvg.top > 0
               && active_fvg.bottom > 0
               && active_fvg.top != active_fvg.bottom) {
              poi_valid = true;
              poi_level = active_fvg.top;
              poi_extreme = active_fvg.bottom;
              g_logger.LogForSymbol(symbol, htf_bias, active_fvg.top, active_fvg.bottom,
                 StringFormat("POI candidate accepted | FVG fallback: top=%.5f bottom=%.5f", active_fvg.top, active_fvg.bottom));
           } else {
              SSwingPoint anchor = (htf_bias == BIAS_BULLISH) ? g_mtf_analyzer.GetLastLow() : g_mtf_analyzer.GetLastHigh();
              if (anchor.bar_index > 0) {
                 double zone_top = iHigh(symbol, PERIOD_M15, anchor.bar_index);
                 double zone_bottom = iLow(symbol, PERIOD_M15, anchor.bar_index);
                 if (zone_top > 0 && zone_bottom > 0 && zone_top != zone_bottom) {
                    poi_valid = true;
                    poi_level = zone_top;
                    poi_extreme = zone_bottom;
                    g_logger.LogForSymbol(symbol, htf_bias, zone_top, zone_bottom,
                       StringFormat("POI candidate accepted | Swing fallback: top=%.5f bottom=%.5f idx=%d", zone_top, zone_bottom, anchor.bar_index));
                 }
              }

              if (!poi_valid) {
                 g_logger.LogForSymbol(symbol, htf_bias, 0.0, 0.0,
                    "M15 setup/POI not ready: no active OB/FVG/SWING for current bias");
              }
           }
      }

      // Single source of truth: M15 setup only exists when POI exists.
      m15_setup = poi_valid;

      bool ltf_mss = g_ltf_analyzer.DetectMSSForSymbol(symbol, htf_bias);
      bool blocked = !g_filters.IsTradeAllowedForSymbol(symbol, htf_bias, InpDirMode);
      bool sb_window_active = g_filters.IsSilverBulletWindowActive();
      string sb_window_id = g_filters.GetActiveSilverBulletWindow();

      g_orchestrator.UpdateForSymbol(symbol, htf_bias, m15_setup, ltf_mss, blocked, sb_window_active, poi_valid, poi_level, poi_extreme);

      ENUM_SIGNAL_STATE state = g_orchestrator.GetState();
      if (state == STATE_READY_TO_EXECUTE) {
         string direction = (htf_bias == BIAS_BULLISH) ? "BUY" : (htf_bias == BIAS_BEARISH ? "SELL" : "NEUTRAL");
         double ref_price = (htf_bias == BIAS_BULLISH) ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
         g_notifier.NotifySetupReady(symbol, direction, EnumToString(PERIOD_M15), ref_price, now);
         ProcessExecution(htf_bias, symbol, sb_window_id);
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
void ProcessExecution(ENUM_BIAS bias, string symbol, string sb_window_id) {
   double price = (bias == BIAS_BULLISH) ? SymbolInfoDouble(symbol, SYMBOL_ASK) : SymbolInfoDouble(symbol, SYMBOL_BID);
   
   if(InpEAMode == MODE_VISUAL_ONLY) {
      EA_Print("VISUAL SIGNAL: Setup Ready for " + EnumToString(bias));
      Alert("SmartMoney: Setup Ready for ", EnumToString(bias));
      g_orchestrator.ResetForSymbol(symbol);
      return;
   }
   
   // Calcular SL/TP baseados no POI (simplificado para demonstração)
   // Na v1.0 real, isso vem do SignalOrchestrator/POIManager
   double symbol_point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   if (symbol_point <= 0) symbol_point = _Point;
   double sl_dist = 200 * symbol_point; // 200 points SL
   double sl = (bias == BIAS_BULLISH) ? price - sl_dist : price + sl_dist;
   double tp = (bias == BIAS_BULLISH) ? price + sl_dist * 2 : price - sl_dist * 2;
   
    double lot = CRiskManager::CalculateLotForSymbol(symbol, InpRiscPercent, sl_dist / symbol_point);
   if(lot <= 0) {
      EA_Print("ERROR: Lot calculation failed. Risk too high or balance too low.");
      g_orchestrator.ForceStateForSymbol(symbol, STATE_BLOCKED_ERROR, "Lot calculation failed");
      return;
   }

    if(InpEAMode == MODE_AUTO) {
       if(AlreadyExecutedInSBWindow(symbol, sb_window_id)) {
          EA_Print("AUTO EXECUTION BLOQUEADA: limite de 1 execucao por simbolo/janela Silver Bullet. Symbol=" + symbol + " Window=" + sb_window_id);
          g_orchestrator.ForceStateForSymbol(symbol, STATE_BLOCKED_WAITING_FILTER, "Limite de 1 execucao por janela Silver Bullet");
          return;
       }

       EA_Print("AUTO EXECUTION: Sending order for " + EnumToString(bias) + " | Lot: " + (string)lot);
      
      bool res = g_execution.OpenMarketOrderForSymbol(symbol, (bias == BIAS_BULLISH ? POSITION_TYPE_BUY : POSITION_TYPE_SELL), sl, tp, lot, "SmartMoney v1.0");
      
       if(res) {
          MarkExecutedInSBWindow(symbol, sb_window_id);
           g_logger.LogForSymbol(symbol, bias, price, sl, "Auto Execution Success");
          g_orchestrator.ForceStateForSymbol(symbol, STATE_IN_TRADE, "Order executed successfully");
         
         // Save state immediately
         SExpertState state_to_save = {};
         g_orchestrator.ExportState(state_to_save);
          g_persistence.SaveForSymbol(symbol, state_to_save);
       } else {
          g_logger.LogForSymbol(symbol, bias, price, sl, "Auto Execution FAILED");
          g_orchestrator.ForceStateForSymbol(symbol, STATE_BLOCKED_ERROR, "Execution failed (Broker/Margin)");
       }
      return;
   }
   
    if(InpEAMode == MODE_SEMI_AUTO) {
       UpsertPendingExecution(symbol, bias, sl, tp, lot);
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
            SPendingExecution pending = {};
            if(!ConsumePendingExecution(action, pending)) {
               EA_Print("EXECUTION BLOCKED: no valid pending context for action " + action);
               return;
            }
            bool ok = g_execution.OpenMarketOrderForSymbol(pending.symbol, (action == "BUY" ? POSITION_TYPE_BUY : POSITION_TYPE_SELL), pending.sl, pending.tp, pending.lot, "SmartMoney SemiAuto");
            g_logger.LogForSymbol(pending.symbol, pending.bias, 0, pending.sl, ok ? "Semi-auto execution success" : "Semi-auto execution failed");
            g_orchestrator.ForceStateForSymbol(pending.symbol, ok ? STATE_IN_TRADE : STATE_BLOCKED_ERROR, ok ? "Semi-auto order executed" : "Semi-auto execution failed");
            g_ui.HideAll();
          } else if(action == "CANCEL") {
            ArrayResize(g_pending_exec, 0);
            g_orchestrator.ForceState(STATE_IDLE, "Semi-auto canceled by user");
            g_ui.HideAll();
          }
      }
   }
}
//+------------------------------------------------------------------+
