//+------------------------------------------------------------------+
//|                                         AccountTypeHandler.mqh   |
//|                                  Copyright 2026, SmartMoney EA   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney EA"
#property link      "https://www.mql5.com"
#property strict

/*
   Classe: CAccountTypeHandler
   Responsabilidade: Detectar e abstrair o tipo de conta (Hedge vs Netting)
   e fornecer informações sobre o modo de margem.
*/
class CAccountTypeHandler
{
public:
   // Retorna true se a conta for do tipo Hedge
   static bool IsHedge()
   {
      return ((ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_HEDGING);
   }

   // Retorna a descrição do modo de margem atual
   static string GetMarginModeDescription()
   {
      ENUM_ACCOUNT_MARGIN_MODE mode = (ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE);
      switch(mode)
      {
         case ACCOUNT_MARGIN_MODE_RETAIL_NETTING: return "Retail Netting";
         case ACCOUNT_MARGIN_MODE_EXCHANGE:        return "Exchange";
         case ACCOUNT_MARGIN_MODE_RETAIL_HEDGING: return "Retail Hedging";
         default:                                  return "Unknown";
      }
   }
};
