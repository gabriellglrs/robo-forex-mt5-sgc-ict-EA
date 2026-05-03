#ifndef SMARTMONEY_UI_HANDLER_MQH
#define SMARTMONEY_UI_HANDLER_MQH

/**
 * @file UIHandler.mqh
 * @brief Interactive UI elements (Confirmation buttons for Semi-Auto mode)
 */

#include <SmartMoney/Core/Defines.mqh>

#define BTN_BUY    "SM_BTN_BUY"
#define BTN_SELL   "SM_BTN_SELL"
#define BTN_CANCEL "SM_BTN_CANCEL"

class CUIHandler {
private:
   int               m_chart_id;
   
   void CreateButton(string name, string text, int x, int y, color bg_color, int x_size = 120) {
      if(!ObjectCreate(m_chart_id, name, OBJ_BUTTON, 0, 0, 0)) return;
      
      ObjectSetInteger(m_chart_id, name, OBJPROP_XDISTANCE, x);
      ObjectSetInteger(m_chart_id, name, OBJPROP_YDISTANCE, y);
      ObjectSetInteger(m_chart_id, name, OBJPROP_XSIZE, x_size);
      ObjectSetInteger(m_chart_id, name, OBJPROP_YSIZE, 30);
      ObjectSetInteger(m_chart_id, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetString(m_chart_id, name, OBJPROP_TEXT, text);
      ObjectSetInteger(m_chart_id, name, OBJPROP_BGCOLOR, bg_color);
      ObjectSetInteger(m_chart_id, name, OBJPROP_COLOR, clrWhite);
      ObjectSetInteger(m_chart_id, name, OBJPROP_BORDER_COLOR, clrGray);
      ObjectSetInteger(m_chart_id, name, OBJPROP_FONTSIZE, 10);
      ObjectSetInteger(m_chart_id, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(m_chart_id, name, OBJPROP_HIDDEN, true); // Hidden from object list
      ObjectSetInteger(m_chart_id, name, OBJPROP_ZORDER, 100);
   }

public:
   CUIHandler() : m_chart_id(0) {}
   
   void Init(int chart_id = 0) {
      m_chart_id = chart_id;
      // Botões ficam escondidos por padrão até que um sinal apareça
      HideAll();
   }
   
   void Deinit() {
      ObjectDelete(m_chart_id, BTN_BUY);
      ObjectDelete(m_chart_id, BTN_SELL);
      ObjectDelete(m_chart_id, BTN_CANCEL);
   }

   void ShowConfirmation(ENUM_BIAS signal_type) {
      int x = 20;
      int y = 150; // Abaixo do dashboard
      
      if(signal_type == BIAS_BULLISH) {
         CreateButton(BTN_BUY, "CONFIRMAR COMPRA", x, y, clrGreen);
         CreateButton(BTN_CANCEL, "CANCELAR", x + 130, y, clrRed, 80);
      } else if(signal_type == BIAS_BEARISH) {
         CreateButton(BTN_SELL, "CONFIRMAR VENDA", x, y, clrDarkRed);
         CreateButton(BTN_CANCEL, "CANCELAR", x + 130, y, clrRed, 80);
      }
      ChartRedraw();
   }

   void HideAll() {
      ObjectDelete(m_chart_id, BTN_BUY);
      ObjectDelete(m_chart_id, BTN_SELL);
      ObjectDelete(m_chart_id, BTN_CANCEL);
      ChartRedraw();
   }

   //--- Retorna o tipo de ação se um botão for clicado
   bool OnButtonClick(string sparam, string &action) {
      if(sparam == BTN_BUY) {
         action = "BUY";
         ObjectSetInteger(m_chart_id, BTN_BUY, OBJPROP_STATE, false);
         return true;
      }
      if(sparam == BTN_SELL) {
         action = "SELL";
         ObjectSetInteger(m_chart_id, BTN_SELL, OBJPROP_STATE, false);
         return true;
      }
      if(sparam == BTN_CANCEL) {
         action = "CANCEL";
         ObjectSetInteger(m_chart_id, BTN_CANCEL, OBJPROP_STATE, false);
         return true;
      }
      return false;
   }
};

#endif // SMARTMONEY_UI_HANDLER_MQH
