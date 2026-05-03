#ifndef SMARTMONEY_SIGNAL_ORCHESTRATOR_MQH
#define SMARTMONEY_SIGNAL_ORCHESTRATOR_MQH

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>
#include <SmartMoney/Logging/CSVLogger.mqh>

/**
 * @class CSignalOrchestrator
 * @brief Manages the state machine for signal detection and execution flow
 */
class CSignalOrchestrator {
private:
   struct SPerSymbolFSM {
      string symbol;
      ENUM_SIGNAL_STATE state;
      datetime setup_time;
      double poi_level;
      double sweep_extreme;
      ENUM_BIAS setup_bias;
      datetime last_debug_bar_time;
      string last_wait_reason;
   };

   ENUM_SIGNAL_STATE m_state;
   datetime          m_setup_time;
   int               m_expiration_candles;
   double            m_poi_level;
   double            m_sweep_extreme;
   ENUM_BIAS         m_setup_bias;
   CCSVLogger*       m_logger;
   datetime          m_last_debug_bar_time;
   string            m_last_wait_reason;
   int               m_retest_buffer;
   int               m_invalidation_buffer;
   string            m_loaded_symbol;
   SPerSymbolFSM     m_symbol_state[];

   int FindSymbolStateIndex(const string symbol) const {
      for (int i = 0; i < ArraySize(m_symbol_state); i++) {
         if (m_symbol_state[i].symbol == symbol)
            return i;
      }
      return -1;
   }

   void LoadSymbolState(const string symbol) {
      int idx = FindSymbolStateIndex(symbol);
      if (idx < 0) {
         idx = ArraySize(m_symbol_state);
         ArrayResize(m_symbol_state, idx + 1);
         m_symbol_state[idx].symbol = symbol;
         m_symbol_state[idx].state = STATE_IDLE;
         m_symbol_state[idx].setup_time = 0;
         m_symbol_state[idx].poi_level = 0;
         m_symbol_state[idx].sweep_extreme = 0;
         m_symbol_state[idx].setup_bias = BIAS_NEUTRAL;
         m_symbol_state[idx].last_debug_bar_time = 0;
         m_symbol_state[idx].last_wait_reason = "";
      }

      m_state = m_symbol_state[idx].state;
      m_setup_time = m_symbol_state[idx].setup_time;
      m_poi_level = m_symbol_state[idx].poi_level;
      m_sweep_extreme = m_symbol_state[idx].sweep_extreme;
      m_setup_bias = m_symbol_state[idx].setup_bias;
      m_last_debug_bar_time = m_symbol_state[idx].last_debug_bar_time;
      m_last_wait_reason = m_symbol_state[idx].last_wait_reason;
      m_loaded_symbol = symbol;
   }

   void SaveSymbolState(const string symbol) {
      int idx = FindSymbolStateIndex(symbol);
      if (idx < 0) return;

      m_symbol_state[idx].state = m_state;
      m_symbol_state[idx].setup_time = m_setup_time;
      m_symbol_state[idx].poi_level = m_poi_level;
      m_symbol_state[idx].sweep_extreme = m_sweep_extreme;
      m_symbol_state[idx].setup_bias = m_setup_bias;
      m_symbol_state[idx].last_debug_bar_time = m_last_debug_bar_time;
      m_symbol_state[idx].last_wait_reason = m_last_wait_reason;
   }

public:
   CSignalOrchestrator() : m_state(STATE_IDLE), 
                           m_setup_time(0), 
                           m_expiration_candles(40),
                           m_retest_buffer(20),
                           m_invalidation_buffer(15),
                           m_poi_level(0),
                           m_sweep_extreme(0),
                           m_setup_bias(BIAS_NEUTRAL),
                           m_logger(NULL),
                           m_last_debug_bar_time(0),
                           m_last_wait_reason(""),
                           m_loaded_symbol("") {}

   void SetLogger(CCSVLogger* logger) { m_logger = logger; }

   void SetExpiration(int candles) { m_expiration_candles = candles; }
   void SetRetestBuffer(int points) { m_retest_buffer = points; }
   void SetInvalidationBuffer(int points) { m_invalidation_buffer = points; }

   ENUM_SIGNAL_STATE GetState() const { return m_state; }

   ENUM_SIGNAL_STATE GetStateForSymbol(const string symbol) {
      LoadSymbolState(symbol);
      return m_state;
   }

   void Reset() {
      m_state = STATE_IDLE;
      m_setup_time = 0;
      m_poi_level = 0;
      m_sweep_extreme = 0;
      m_setup_bias = BIAS_NEUTRAL;
      m_last_debug_bar_time = 0;
      m_last_wait_reason = "";
   }

   void ResetForSymbol(const string symbol) {
      LoadSymbolState(symbol);
      Reset();
      SaveSymbolState(symbol);
   }

   //--- Update logic based on external inputs
   void Update(ENUM_BIAS htf_bias, bool m15_setup_found, bool ltf_mss_found, bool filter_blocking, bool sb_window_active=true,
               bool poi_valid=false, double poi_level=0.0, double poi_extreme=0.0) {
      UpdateForSymbol(_Symbol, htf_bias, m15_setup_found, ltf_mss_found, filter_blocking, sb_window_active, poi_valid, poi_level, poi_extreme);
   }

   void UpdateForSymbol(const string symbol, ENUM_BIAS htf_bias, bool m15_setup_found, bool ltf_mss_found, bool filter_blocking, bool sb_window_active=true,
                        bool poi_valid=false, double poi_level=0.0, double poi_extreme=0.0) {
      LoadSymbolState(symbol);

      bool has_valid_poi = (poi_valid && poi_level > 0 && poi_extreme > 0 && poi_level != poi_extreme);
      bool effective_m15_setup = (m15_setup_found && has_valid_poi);

      if (has_valid_poi) {
         m_poi_level = poi_level;
         m_sweep_extreme = poi_extreme;
      }

      // Terminal states must recover before any stale setup can be re-evaluated.
      if (m_state == STATE_EXPIRED || m_state == STATE_INVALIDATED) {
         Reset();
         SaveSymbolState(symbol);
         return;
      }

      bool setup_active = (m_setup_time > 0 && (m_state == STATE_WAITING_M15_BOS_CHOCH ||
                                                m_state == STATE_WAITING_POI_RETEST ||
                                                m_state == STATE_BLOCKED_WAITING_FILTER ||
                                                m_state == STATE_READY_TO_EXECUTE));

      // 1. Invalidation Check (only while an actual setup is active)
      if (setup_active) {
         if (CheckInvalidationForSymbol(symbol)) {
            TransitionTo(STATE_INVALIDATED, "Price breached extreme or too far");
            SaveSymbolState(symbol);
            return;
         }
         if (CheckExpirationForSymbol(symbol)) {
            TransitionTo(STATE_EXPIRED, "Setup timeout");
            SaveSymbolState(symbol);
            return;
         }
      }

      // 2. State Machine Transitions
      if(!sb_window_active && (m_state == STATE_WAITING_M15_BOS_CHOCH || m_state == STATE_WAITING_POI_RETEST || m_state == STATE_BLOCKED_WAITING_FILTER)) {
         TransitionTo(STATE_INVALIDATED, "Janela Silver Bullet fechou antes da confirmacao final");
         SaveSymbolState(symbol);
         return;
      }

      switch (m_state) {
         case STATE_IDLE:
            if (htf_bias != BIAS_NEUTRAL) {
               m_setup_bias = htf_bias;
               TransitionTo(STATE_WAITING_HTF_BIAS, "Bias defined: " + EnumToString(htf_bias));
            }
            break;

         case STATE_WAITING_HTF_BIAS:
              if (htf_bias == BIAS_NEUTRAL) Reset();
              else if (effective_m15_setup) {
                 if (m_poi_level > 0) {
                    if (CheckInvalidationForSymbol(symbol)) {
                       LogWaitReasonForSymbol(symbol, "Setup M15 ignorado: POI ja invalidado pelo preco atual");
                       m_poi_level = 0;
                       m_sweep_extreme = 0;
                       break;
                    }
                    m_setup_time = TimeCurrent();
                    TransitionTo(STATE_WAITING_M15_BOS_CHOCH, "M15 Setup found");
                    LogWaitReasonForSymbol(symbol, StringFormat("POI_SET: symbol=%s poi=%.5f extreme=%.5f", symbol, m_poi_level, m_sweep_extreme));
                }
                else {
                   LogWaitReasonForSymbol(symbol, "Setup M15 detectado, mas POI ainda nao definido - aguardando POI valido");
                }
             }
             else {
                LogWaitReasonForSymbol(symbol, "Aguardando setup M15 alinhado ao bias " + EnumToString(m_setup_bias));
             }
             break;

         case STATE_WAITING_M15_BOS_CHOCH:
             if (ltf_mss_found) {
                if (m_poi_level > 0) {
                   TransitionTo(STATE_WAITING_POI_RETEST, "LTF MSS detected");
                }
                else {
                   LogWaitReasonForSymbol(symbol, "MSS detectado, mas POI ainda nao definido - aguardando POI valido");
                }
             }
             else {
                LogWaitReasonForSymbol(symbol, "Aguardando LTF MSS para confirmar estrutura");
             }
             break;

         case STATE_WAITING_POI_RETEST:
             if (IsPriceAtPOIForSymbol(symbol)) {
               if (filter_blocking) {
                  TransitionTo(STATE_BLOCKED_WAITING_FILTER, "Filtro bloqueando entrada");
               } else {
                  TransitionTo(STATE_READY_TO_EXECUTE, "Pronto para execução");
               }
            }
            else {
                LogWaitReasonForSymbol(symbol, BuildPOIWaitReasonForSymbol(symbol));
            }
            break;

         case STATE_BLOCKED_WAITING_FILTER:
              if (!filter_blocking) {
                 TransitionTo(STATE_READY_TO_EXECUTE, "Filtro liberado");
              }
              else {
                 LogWaitReasonForSymbol(symbol, "Setup pronto, mas filtros operacionais ainda bloqueando entrada");
                 SaveSymbolState(symbol);
              }
              break;

         case STATE_READY_TO_EXECUTE:
            // This state is handled by the EA to send orders
            break;

         case STATE_EXPIRED:
         case STATE_INVALIDATED:
              Reset();
              break;
      }
      SaveSymbolState(symbol);
   }

   void SetPOI(double price, double extreme) {
      m_poi_level = price;
      m_sweep_extreme = extreme;
   }

   void SetPOIForSymbol(const string symbol, double price, double extreme) {
      int idx = FindSymbolStateIndex(symbol);
      if (idx < 0) {
         idx = ArraySize(m_symbol_state);
         ArrayResize(m_symbol_state, idx + 1);
         m_symbol_state[idx].symbol = symbol;
         m_symbol_state[idx].state = STATE_IDLE;
         m_symbol_state[idx].setup_time = 0;
         m_symbol_state[idx].poi_level = 0;
         m_symbol_state[idx].sweep_extreme = 0;
         m_symbol_state[idx].setup_bias = BIAS_NEUTRAL;
         m_symbol_state[idx].last_debug_bar_time = 0;
         m_symbol_state[idx].last_wait_reason = "";
      }

      m_symbol_state[idx].poi_level = price;
      m_symbol_state[idx].sweep_extreme = extreme;
   }

   void ForceState(ENUM_SIGNAL_STATE new_state, string reason) {
      TransitionTo(new_state, reason);
      if (m_loaded_symbol != "")
         SaveSymbolState(m_loaded_symbol);
   }

   void ForceStateForSymbol(const string symbol, ENUM_SIGNAL_STATE new_state, string reason) {
      LoadSymbolState(symbol);
      TransitionTo(new_state, reason);
      SaveSymbolState(symbol);
   }

   void ExportState(SExpertState &state) {
      state.fsm_state = m_state;
      state.setup_bias = m_setup_bias;
      state.poi_level = m_poi_level;
      state.sweep_extreme = m_sweep_extreme;
      state.setup_time = m_setup_time;
   }

   void ImportState(const SExpertState &state) {
      m_state = state.fsm_state;
      m_setup_bias = state.setup_bias;
      m_poi_level = state.poi_level;
      m_sweep_extreme = state.sweep_extreme;
      m_setup_time = state.setup_time;
      EA_Print("FSM state restored: " + GetStateString());
   }

   double GetRetestLevel() const { 
      if (m_poi_level == 0) return 0;
      double buffer = m_retest_buffer * _Point;
      if (m_setup_bias == BIAS_BULLISH) return m_poi_level + buffer;
      if (m_setup_bias == BIAS_BEARISH) return m_poi_level - buffer;
      return 0;
   }

   string GetStateString() {
      switch(m_state) {
         case STATE_IDLE: return "Idle";
         case STATE_WAITING_HTF_BIAS: return "Waiting for Bias H4";
         case STATE_WAITING_M15_SWEEP: return "Waiting for M15 Sweep";
         case STATE_WAITING_M15_BOS_CHOCH: return "Waiting for M15 Structure";
         case STATE_WAITING_LTF_MSS: return "Waiting for LTF MSS";
         case STATE_WAITING_POI_RETEST: return "Waiting for Retest";
         case STATE_READY_TO_EXECUTE: return "Ready!";
         case STATE_IN_TRADE: return "In Trade";
         case STATE_EXPIRED: return "Expired";
         case STATE_INVALIDATED: return "Invalidated";
         case STATE_BLOCKED_WAITING_FILTER: return "Blocked by Filter";
         default: return "Unknown";
      }
   }

private:
   void TransitionTo(ENUM_SIGNAL_STATE new_state, string reason) {
      if (m_state != new_state) {
         string old_state_str = GetStateString();
         m_state = new_state;
         string new_state_str = GetStateString();
         
         EA_Print("FSM: " + old_state_str + " -> " + new_state_str + " (" + reason + ")");
         
         if (m_logger != NULL) {
            m_logger.LogFSM(old_state_str, new_state_str, reason);
         }
      }
   }

   string StateToString(ENUM_SIGNAL_STATE state) {
      return EnumToString(state);
   }

   bool CheckExpiration() {
      return CheckExpirationForSymbol(_Symbol);
   }

   bool CheckExpirationForSymbol(const string symbol) {
      if (m_setup_time == 0) return false;
      int candles_passed = iBarShift(symbol, PERIOD_M15, m_setup_time);
      return (candles_passed >= m_expiration_candles);
   }

   bool CheckInvalidation() {
      return CheckInvalidationForSymbol(_Symbol);
   }

   bool CheckInvalidationForSymbol(const string symbol) {
      if (m_sweep_extreme == 0) return false;
      double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
      double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
      if (point <= 0) point = _Point;
      double buffer = m_invalidation_buffer * point;

      if (m_setup_bias == BIAS_BULLISH && bid < (m_sweep_extreme - buffer)) return true;
      if (m_setup_bias == BIAS_BEARISH && ask > (m_sweep_extreme + buffer)) return true;

      return false;
   }

   bool IsPriceAtPOI() {
      return IsPriceAtPOIForSymbol(_Symbol);
   }

     bool IsPriceAtPOIForSymbol(const string symbol) {
      if (m_poi_level == 0) return false;
      double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);

      // Usando buffer configurável
      double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
      if (point <= 0) point = _Point;
      double buffer = m_retest_buffer * point;
      
      if (m_setup_bias == BIAS_BULLISH) return (bid <= m_poi_level + buffer);
      if (m_setup_bias == BIAS_BEARISH) return (ask >= m_poi_level - buffer);
      
      return false;
   }

   string BuildPOIWaitReason() {
      return BuildPOIWaitReasonForSymbol(_Symbol);
   }

   string BuildPOIWaitReasonForSymbol(const string symbol) {
      if (m_poi_level == 0)
         return "Aguardando reteste: POI ainda nao definido";

      double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
      double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
      if (point <= 0) point = _Point;
      double buffer = m_retest_buffer * point;

      if (m_setup_bias == BIAS_BULLISH) {
         double trigger = m_poi_level + buffer;
         double distance_points = (bid - trigger) / point;
         return StringFormat("Aguardando reteste bullish: bid %.5f acima do gatilho %.5f (dist: %.1f pts)", bid, trigger, distance_points);
      }

      if (m_setup_bias == BIAS_BEARISH) {
         double trigger = m_poi_level - buffer;
         double distance_points = (trigger - ask) / point;
         return StringFormat("Aguardando reteste bearish: ask %.5f abaixo do gatilho %.5f (dist: %.1f pts)", ask, trigger, distance_points);
      }

      return "Aguardando reteste: bias indefinido";
   }

   void LogWaitReason(string reason) {
      LogWaitReasonForSymbol(_Symbol, reason);
   }

   void LogWaitReasonForSymbol(const string symbol, string reason) {
      datetime current_bar = iTime(symbol, PERIOD_M15, 0);
      if(current_bar == 0)
         current_bar = TimeCurrent();

      // Extrair o template da mensagem ignorando valores dinâmicos (bid, ask, dist)
      // Se a mensagem começar com "Aguardando reteste", comparamos apenas o prefixo
      string reason_template = reason;
      if (StringFind(reason, "Aguardando reteste") == 0) {
         int pos = StringFind(reason, ":");
         if (pos > 0) reason_template = StringSubstr(reason, 0, pos);
      }

      if(m_last_debug_bar_time == current_bar && m_last_wait_reason == reason_template)
         return;

      m_last_debug_bar_time = current_bar;
      m_last_wait_reason = reason_template;
      EA_Print("FSM aguardando: " + reason);
   }
};

#endif // SMARTMONEY_SIGNAL_ORCHESTRATOR_MQH
