#ifndef SMARTMONEY_FILTER_MANAGER_MQH
#define SMARTMONEY_FILTER_MANAGER_MQH

/**
 * @file FilterManager.mqh
 * @brief Orchestrates all operational filters (News, Session, Spread, Direction)
 */

#include <SmartMoney/Filters/SessionFilter.mqh>
#include <SmartMoney/Filters/NewsFilter.mqh>
#include <SmartMoney/Core/Config.mqh>

class CFilterManager {
private:
   CSessionFilter    m_session;
   CNewsFilter       m_news;
   string            m_active_sb_window;
   
public:
   CFilterManager() : m_active_sb_window("NONE") {}

   void Init() {
      m_session.Init(InpAutoOffset, InpManualOffset);
      m_news.Init(InpBlockHighNews, InpBlockMedNews, InpMinBeforeNews, InpMinAfterNews);
   }

   //--- Verifica se a operação é permitida pelos filtros ativos
   bool IsTradeAllowed(ENUM_BIAS bias, ENUM_TRADE_DIRECTION dir_mode) {
      return IsTradeAllowedForSymbol(_Symbol, bias, dir_mode);
   }

   bool IsTradeAllowedForSymbol(const string symbol, ENUM_BIAS bias, ENUM_TRADE_DIRECTION dir_mode) {
      // 1. Filtro de Direção Manual vs Bias HTF
      if(!CheckDirection(bias, dir_mode)) return false;
      
      /* 
      // 2. Filtro de Spread
      if(InpUseSpreadFilter && SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) > InpMaxSpread) {
         PrintFormat("FilterManager: Bloqueado por Spread alto. Atual: %d, Max: %d", 
                     (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD), InpMaxSpread);
         return false;
      }
      */
      
      // 3. Filtro de Sessão (Kill Zones)
      if(InpUseKillZones && !m_session.IsInsideKillZone(InpUseAsianKZ, InpAsianStart, InpAsianEnd,
                                    InpUseLondonKZ, InpLondonStart, InpLondonEnd,
                                    InpUseNYAMKZ, InpNYAMStart, InpNYAMEnd,
                                    InpUseNYPMKZ, InpNYPMStart, InpNYPMEnd)) {
         Print("FilterManager: Bloqueado fora das Kill Zones.");
         return false;
      }
      
      // 4. Filtro de Notícias
      if(InpUseNewsFilter && m_news.IsNewsBlocking(symbol)) {
         Print("FilterManager: Bloqueado por notícias de alto impacto.");
         return false;
      }

      string active_window = "NONE";
      bool sb_allowed = m_session.IsSilverBulletEligible(
         InpUseSBLondon, InpSBLondonStart, InpSBLondonEnd,
         InpUseSBAM, InpSBAMStart, InpSBAMEnd,
         InpUseSBPM, InpSBPMStart, InpSBPMEnd,
         active_window
      );
      m_active_sb_window = active_window;
      if(!sb_allowed) {
         Print("FilterManager: Bloqueado fora da janela Silver Bullet ativa.");
         return false;
      }
      
      return true;
   }

   bool IsSilverBulletWindowActive() const {
      if(!InpUseSBLondon && !InpUseSBAM && !InpUseSBPM)
         return true;
      return (m_active_sb_window != "NONE");
   }

   string GetActiveSilverBulletWindow() const {
      return m_active_sb_window;
   }

   string GetCurrentSession() {
      return m_session.GetCurrentSessionName(InpUseAsianKZ, InpAsianStart, InpAsianEnd,
                                             InpUseLondonKZ, InpLondonStart, InpLondonEnd,
                                             InpUseNYAMKZ, InpNYAMStart, InpNYAMEnd,
                                             InpUseNYPMKZ, InpNYPMStart, InpNYPMEnd);
   }

private:
   bool CheckDirection(ENUM_BIAS bias, ENUM_TRADE_DIRECTION dir_mode) {
      if(dir_mode == DIR_BOTH) return true;
      if(dir_mode == DIR_BUY_ONLY && bias != BIAS_BULLISH) {
         Print("FilterManager: Bloqueado (Modo Buy Only, mas Bias não é Bullish).");
         return false;
      }
      if(dir_mode == DIR_SELL_ONLY && bias != BIAS_BEARISH) {
         Print("FilterManager: Bloqueado (Modo Sell Only, mas Bias não é Bearish).");
         return false;
      }
      return true;
   }
};

#endif // SMARTMONEY_FILTER_MANAGER_MQH
