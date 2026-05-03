//+------------------------------------------------------------------+
//|                                              RiskManager.mqh     |
//|                                  Copyright 2026, SmartMoney EA   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney EA"
#property link      "https://www.mql5.com"
#property strict

/*
   Classe: CRiskManager
   Responsabilidade: Calcular o lote proporcional ao risco e distância do SL.
*/
class CRiskManager
{
public:
   // Calcula o lote com base no risco (%) e distância do SL (em pontos)
   static double CalculateLotForSymbol(const string symbol, double riskPercent, double slDistancePoints)
   {
      if(riskPercent <= 0 || slDistancePoints <= 0)
         return 0;

      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      double tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
      double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      double point = SymbolInfoDouble(symbol, SYMBOL_POINT);

      if(tickValue <= 0 || tickSize <= 0 || point <= 0)
         return 0;

      // Valor de risco monetário
      double riskAmount = balance * (riskPercent / 100.0);

      // Valor de um ponto no símbolo atual
      double valuePerPoint = tickValue * (point / tickSize);

      // Lote teórico
      double lot = riskAmount / (slDistancePoints * valuePerPoint);

      // Normalização do lote
      return NormalizeLotForSymbol(symbol, lot);
   }

   static double CalculateLot(double riskPercent, double slDistancePoints)
   {
      return CalculateLotForSymbol(Symbol(), riskPercent, slDistancePoints);
   }

private:
   // Normaliza o lote de acordo com as regras da corretora
   static double NormalizeLotForSymbol(const string symbol, double lot)
   {
      double minLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      double maxLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      double stepLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

      double normalizedLot = MathFloor(lot / stepLot) * stepLot;

      if(normalizedLot < minLot) normalizedLot = 0; // Risco muito baixo para o lote mínimo
      if(normalizedLot > maxLot) normalizedLot = maxLot;

      return normalizedLot;
   }
};
