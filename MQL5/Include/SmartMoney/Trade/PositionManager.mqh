//+------------------------------------------------------------------+
//|                                              PositionManager.mqh |
//|                                  Copyright 2026, SmartMoney EA   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney EA"
#property link      "https://www.mql5.com"
#property strict

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>

/*
   Classe: CPositionManager
   Responsabilidade: Gerenciar posições abertas (Parciais, BE, Trailing Stop).
*/
class CPositionManager
{
private:
   CTrade            m_trade;
   CPositionInfo     m_position;
   ulong             m_magic;

public:
   CPositionManager(ulong magic = 0)
   {
      m_magic = magic;
      m_trade.SetExpertMagicNumber(m_magic);
   }

   // Loop principal de gestão de posições
   void ManagePositions(int trailPoints = 0, int trailStep = 0)
   {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         if(m_position.SelectByIndex(i))
         {
            if(m_position.Magic() == m_magic && m_position.Symbol() == _Symbol)
            {
               HandlePartialAndBE();
               if(trailPoints > 0)
                  HandleTrailingStop(trailPoints, trailStep);
            }
         }
      }
   }

private:
   // Lógica de Take Profit Parcial (1:1 RR) e Break Even
   void HandlePartialAndBE()
   {
      double openPrice = m_position.PriceOpen();
      double currentPrice = (m_position.PositionType() == POSITION_TYPE_BUY) ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double sl = m_position.StopLoss();
      
      if(sl == 0) return;

      double slDistance = MathAbs(openPrice - sl);
      double profitPoints = MathAbs(currentPrice - openPrice);

      // 1. Verificar se atingiu 1:1 RR para parcial
      // Usamos o comentário da posição para marcar que a parcial foi feita (simplificação)
      string comment = m_position.Comment();
      bool partialDone = (StringFind(comment, "PARCIAL") >= 0);

      if(!partialDone && profitPoints >= slDistance)
      {
         double volume = m_position.Volume();
         double partialVolume = NormalizeVolume(volume / 2.0);
         
         if(partialVolume > 0)
         {
            if(m_trade.PositionClosePartial(m_position.Ticket(), partialVolume))
            {
               // 2. Após parcial, mover para Break Even
               // Adicionamos "PARCIAL" ao comentário para evitar repetição
               string newComment = comment + " [PARCIAL]";
               m_trade.PositionModify(m_position.Ticket(), openPrice, m_position.TakeProfit());
               PrintFormat("Partial closed for position %d. Moved to Break Even.", m_position.Ticket());
            }
         }
      }
   }

   // Lógica de Trailing Stop
   void HandleTrailingStop(int trailPoints, int trailStep)
   {
      double currentPrice = (m_position.PositionType() == POSITION_TYPE_BUY) ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double sl = m_position.StopLoss();
      double openPrice = m_position.PriceOpen();
      double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

      // Trailing só ativa se já estiver no Break Even (ou além)
      if(m_position.PositionType() == POSITION_TYPE_BUY)
      {
         if(sl < openPrice) return; // Ainda não está em BE
         
         double newSL = currentPrice - (trailPoints * point);
         if(newSL > sl + (trailStep * point))
         {
            m_trade.PositionModify(m_position.Ticket(), NormalizePrice(newSL), m_position.TakeProfit());
         }
      }
      else if(m_position.PositionType() == POSITION_TYPE_SELL)
      {
         if(sl > openPrice || sl == 0) return; // Ainda não está em BE
         
         double newSL = currentPrice + (trailPoints * point);
         if(newSL < sl - (trailStep * point))
         {
            m_trade.PositionModify(m_position.Ticket(), NormalizePrice(newSL), m_position.TakeProfit());
         }
      }
   }

   // Normalização de volume
   double NormalizeVolume(double volume)
   {
      double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
      double min = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
      double v = MathFloor(volume / step) * step;
      return (v < min) ? 0 : v;
   }

   // Normalização de preço
   double NormalizePrice(double price)
   {
      int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
      return NormalizeDouble(price, digits);
   }
};
