//+------------------------------------------------------------------+
//|                                              ExecutionEngine.mqh |
//|                                  Copyright 2026, SmartMoney EA   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney EA"
#property link      "https://www.mql5.com"
#property strict

#include <Trade\Trade.mqh>

/*
   Classe: CExecutionEngine
   Responsabilidade: Executar ordens Limit e a Mercado com tratamento de erros.
*/
class CExecutionEngine
{
private:
   CTrade            m_trade;
   ulong             m_magic;
   int               m_deviation;

    bool IsFillingModeSupportedForSymbol(const string symbol, const ENUM_ORDER_TYPE_FILLING mode)
    {
      int filling_flags = (int)SymbolInfoInteger(symbol, SYMBOL_FILLING_MODE);
      long exec_mode = SymbolInfoInteger(symbol, SYMBOL_TRADE_EXEMODE);

      if(mode == ORDER_FILLING_FOK)
         return ((filling_flags & SYMBOL_FILLING_FOK) != 0);

      if(mode == ORDER_FILLING_IOC)
         return ((filling_flags & SYMBOL_FILLING_IOC) != 0);

      if(mode == ORDER_FILLING_RETURN)
         return (exec_mode != SYMBOL_TRADE_EXECUTION_MARKET);

      return false;
   }

    bool SelectBestFillingModeForSymbol(const string symbol, ENUM_ORDER_TYPE_FILLING &selected)
   {
      ENUM_ORDER_TYPE_FILLING priority[] = {ORDER_FILLING_IOC, ORDER_FILLING_FOK, ORDER_FILLING_RETURN};

      for(int i = 0; i < ArraySize(priority); i++)
      {
         if(IsFillingModeSupportedForSymbol(symbol, priority[i]))
         {
            selected = priority[i];
            return true;
         }
      }

      return false;
   }

public:
   CExecutionEngine(ulong magic = 0, int deviation = 10)
   {
      m_magic = magic;
      m_deviation = deviation;
      m_trade.SetExpertMagicNumber(m_magic);
      m_trade.SetDeviationInPoints(m_deviation);
      // O modo de preenchimento será detectado no Init() chamado no OnInit do EA
   }

   // Inicialização explícita (chamada no OnInit do EA)
   void Init(ulong magic, int deviation)
   {
      m_magic = magic;
      m_deviation = deviation;
      m_trade.SetExpertMagicNumber(m_magic);
      m_trade.SetDeviationInPoints(m_deviation);

      ENUM_ORDER_TYPE_FILLING filling_mode = ORDER_FILLING_IOC;
       if(SelectBestFillingModeForSymbol(Symbol(), filling_mode))
      {
         m_trade.SetTypeFilling(filling_mode);
      }
       else if(!m_trade.SetTypeFillingBySymbol(Symbol()))
      {
         m_trade.SetTypeFilling(ORDER_FILLING_RETURN);
      }

       int filling_flags = (int)SymbolInfoInteger(Symbol(), SYMBOL_FILLING_MODE);
       long exec_mode = SymbolInfoInteger(Symbol(), SYMBOL_TRADE_EXEMODE);

      PrintFormat("[ExecutionEngine] Initialized | Magic: %I64u | Deviation: %d | Filling: %s | FillFlags: %d | ExecMode: %d",
                  m_magic, m_deviation, EnumToString(m_trade.RequestTypeFilling()), filling_flags, (int)exec_mode);
   }

   // Abre uma ordem pendente (Limit)
   bool OpenLimitOrder(ENUM_ORDER_TYPE type, double price, double sl, double tp, double volume, string comment)
   {
      MqlTradeRequest request = {};
      MqlTradeCheckResult check_result = {};
      
      request.action       = TRADE_ACTION_PENDING;
      request.symbol       = _Symbol;
      request.magic        = m_magic;
      request.type         = type;
      request.price        = price;
      request.sl           = sl;
      request.tp           = tp;
      request.volume       = volume;
      request.deviation    = m_deviation;
      request.type_filling = m_trade.RequestTypeFilling();
      request.type_time    = ORDER_TIME_GTC;
      request.comment      = comment;

      // 1. Proactive Check
      if(!OrderCheck(request, check_result)) {
         return HandleCheckError(check_result, request, comment);
      }

      bool result = false;
      if(type == ORDER_TYPE_BUY_LIMIT)
         result = m_trade.BuyLimit(volume, price, _Symbol, sl, tp, ORDER_TIME_GTC, 0, comment);
      else if(type == ORDER_TYPE_SELL_LIMIT)
         result = m_trade.SellLimit(volume, price, _Symbol, sl, tp, ORDER_TIME_GTC, 0, comment);

      if(!result)
         HandleExecutionError(m_trade.ResultRetcode(), m_trade.ResultRetcodeDescription());

      return result;
   }

   // Abre uma ordem a mercado
   bool OpenMarketOrder(ENUM_POSITION_TYPE type, double sl, double tp, double volume, string comment)
   {
      return OpenMarketOrderForSymbol(_Symbol, type, sl, tp, volume, comment);
   }

   bool OpenMarketOrderForSymbol(string symbol, ENUM_POSITION_TYPE type, double sl, double tp, double volume, string comment)
   {
      PrintFormat("[ExecutionEngine] OpenMarketOrderForSymbol | symbol=%s | type=%s | volume=%.2f | comment=%s",
                  symbol, EnumToString(type), volume, comment);

      MqlTradeRequest request = {};
      MqlTradeCheckResult check_result = {};
      
      request.action       = TRADE_ACTION_DEAL;
      request.symbol       = symbol;
      request.magic        = m_magic;
      request.type         = (type == POSITION_TYPE_BUY) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
      request.price        = (type == POSITION_TYPE_BUY) ? SymbolInfoDouble(symbol, SYMBOL_ASK) : SymbolInfoDouble(symbol, SYMBOL_BID);
      request.sl           = sl;
      request.tp           = tp;
      request.volume       = volume;
      request.deviation    = m_deviation;
      request.type_filling = m_trade.RequestTypeFilling();
      request.comment      = comment;

      // 1. Proactive Check
      if(!OrderCheck(request, check_result)) {
         return HandleCheckError(check_result, request, comment);
      }

      bool result = false;
      if(type == POSITION_TYPE_BUY)
         result = m_trade.Buy(volume, symbol, 0, sl, tp, comment);
      else if(type == POSITION_TYPE_SELL)
         result = m_trade.Sell(volume, symbol, 0, sl, tp, comment);

      if(!result)
         HandleExecutionError(m_trade.ResultRetcode(), m_trade.ResultRetcodeDescription());

      return result;
   }

private:
   // Trata erros detectados pelo OrderCheck
   bool HandleCheckError(MqlTradeCheckResult &result, MqlTradeRequest &request, string comment)
   {
      uint retcode = result.retcode;
      PrintFormat("[ExecutionEngine] OrderCheck failed: %d - %s", retcode, result.comment);

      // Erro 10030: Modo de preenchimento não suportado - Tentar correção dinâmica
      if(retcode == TRADE_RETCODE_INVALID_FILL) {
         ENUM_ORDER_TYPE_FILLING modes[] = {ORDER_FILLING_IOC, ORDER_FILLING_FOK, ORDER_FILLING_RETURN};
         Print("[ExecutionEngine] Attempting dynamic filling mode correction...");

         for(int i=0; i<ArraySize(modes); i++) {
            if(modes[i] == request.type_filling) continue;
             if(!IsFillingModeSupportedForSymbol(request.symbol, modes[i])) continue;

            request.type_filling = modes[i];
            if(OrderCheck(request, result)) {
               PrintFormat("[ExecutionEngine] Success! Adjusted filling mode to: %s", EnumToString(modes[i]));
               m_trade.SetTypeFilling(modes[i]);
               
               // Tenta enviar diretamente após ajuste
               MqlTradeResult retry_result = {};
               if(m_trade.OrderSend(request, retry_result)) return true;
               else {
                  HandleExecutionError(retry_result.retcode, retry_result.comment);
                  return false;
               }
            }
         }
         Print("[ExecutionEngine] Failed to find a compatible filling mode.");
      }

      if(retcode == TRADE_RETCODE_NO_MONEY) {
         // D-01: Recalcular lote uma única vez
         double margin_required = result.margin;
         double margin_free = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
          double min_lot = SymbolInfoDouble(request.symbol, SYMBOL_VOLUME_MIN);
         
         // Cálculo simplificado de lote máximo baseado na margem livre
         double new_lot = request.volume * (margin_free / margin_required) * 0.95; // 5% de margem de segurança
         
         // Normalizar
          double step = SymbolInfoDouble(request.symbol, SYMBOL_VOLUME_STEP);
         new_lot = MathFloor(new_lot / step) * step;
         
         if(new_lot >= min_lot) {
            PrintFormat("[ExecutionEngine] Insufficient margin. Retrying with reduced lot: %.2f (Original: %.2f)", new_lot, request.volume);
            request.volume = new_lot;
            
            // Tenta enviar diretamente após ajuste
            MqlTradeResult retry_result = {};
            bool retry_res = m_trade.OrderSend(request, retry_result);
            if(!retry_res) HandleExecutionError(retry_result.retcode, retry_result.comment);
            return retry_res;
         } else {
            PrintFormat("[ExecutionEngine] Insufficient margin even for minimum lot (%.2f). Blocking setup.", min_lot);
            return false;
         }
      }
      
      HandleExecutionError(retcode, result.comment);
      return false;
   }

   // Trata erros após OrderSend
   void HandleExecutionError(uint retcode, string description)
   {
      PrintFormat("[ExecutionEngine] Error executing order: %d - %s", retcode, description);
      
      // D-02: Erros críticos que cancelam o setup
      if(retcode == TRADE_RETCODE_INVALID_STOPS || 
         retcode == TRADE_RETCODE_INVALID_VOLUME ||
         retcode == TRADE_RETCODE_REQUOTE ||
         retcode == TRADE_RETCODE_PRICE_OFF ||
         retcode == TRADE_RETCODE_MARKET_CLOSED) 
      {
         PrintFormat("[ExecutionEngine] Critical error detected. Setup will be invalidated.");
         // O sinal deve ser invalidado pelo chamador usando o retorno bool
      }
   }

public:

   // Setters para configuração dinâmica
   void SetMagic(ulong magic) { m_magic = magic; m_trade.SetExpertMagicNumber(m_magic); }
   void SetDeviation(int dev) { m_deviation = dev; m_trade.SetDeviationInPoints(m_deviation); }
};
