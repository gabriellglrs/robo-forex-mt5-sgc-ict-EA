#ifndef SMARTMONEY_NEWS_FILTER_MQH
#define SMARTMONEY_NEWS_FILTER_MQH

/**
 * @file NewsFilter.mqh
 * @brief MQL5 Economic Calendar news filter
 */

#include "../Core/Defines.mqh"

class CNewsFilter {
private:
   bool              m_block_high;
   bool              m_block_med;
   int               m_min_before;
   int               m_min_after;

public:
   CNewsFilter() : m_block_high(true), m_block_med(false), m_min_before(30), m_min_after(30) {}

   void Init(bool block_high, bool block_med, int min_before, int min_after) {
      m_block_high = block_high;
      m_block_med = block_med;
      m_min_before = min_before;
      m_min_after = min_after;
   }

   //--- Retorna true se houver notícias bloqueando a operação
   bool IsNewsBlocking(string symbol) {
      MqlCalendarValue values[];
      datetime time_now = TimeTradeServer();
      datetime date_from = time_now - (m_min_after * 60);
      datetime date_to = time_now + (m_min_before * 60);

      // Pegar o código da moeda do símbolo (ex: "EURUSD" -> "EUR" ou "USD")
      string base_currency = SymbolInfoString(symbol, SYMBOL_CURRENCY_BASE);
      string profit_currency = SymbolInfoString(symbol, SYMBOL_CURRENCY_PROFIT);

      // Verificamos notícias para ambas as moedas do par
      if(CheckCurrencyNews(base_currency, date_from, date_to)) return true;
      if(CheckCurrencyNews(profit_currency, date_from, date_to)) return true;

      return false;
   }

private:
   bool CheckCurrencyNews(string currency, datetime from, datetime to) {
      MqlCalendarValue values[];
      // Filtramos por moeda. Se currency for vazia, CalendarValueHistory retorna erro ou tudo.
      int count = CalendarValueHistory(values, from, to, NULL, currency);
      
      if(count <= 0) return false;

      for(int i = 0; i < count; i++) {
         MqlCalendarEvent event;
         if(CalendarEventById(values[i].event_id, event)) {
            // Verificar importância
            if(m_block_high && event.importance == CALENDAR_IMPORTANCE_HIGH) return true;
            if(m_block_med && event.importance == CALENDAR_IMPORTANCE_MODERATE) return true; 
         }
      }
      return false;
   }
};

#endif // SMARTMONEY_NEWS_FILTER_MQH
