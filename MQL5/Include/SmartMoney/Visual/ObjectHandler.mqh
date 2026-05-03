//+------------------------------------------------------------------+
//|                                                ObjectHandler.mqh |
//|                                  Copyright 2026, SmartMoney_EA   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney_EA"
#property link      "https://www.mql5.com"
#property strict

#include <ChartObjects\ChartObjectsLines.mqh>
#include <ChartObjects\ChartObjectsShapes.mqh>
#include <ChartObjects\ChartObjectsTxtControls.mqh>

//+------------------------------------------------------------------+
//| Class CObjectHandler                                             |
//| Proposito: Facilitar a criacao e gestao de objetos graficos com  |
//|            estetica consistente e prefixos unicos.               |
//+------------------------------------------------------------------+
class CObjectHandler
{
private:
   string            m_prefix;
   long              m_chart_id;
   int               m_sub_window;

public:
                     CObjectHandler(string prefix="SM_", long chart_id=0, int sub_window=0);
                    ~CObjectHandler();

   //--- Metodos de Criacao
   bool              CreateRectangle(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width=1, ENUM_LINE_STYLE style=STYLE_SOLID, bool fill=true, bool back=true);
   bool              CreateTrendLine(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width=1, ENUM_LINE_STYLE style=STYLE_SOLID, bool ray_right=false, bool back=false);
   bool              CreateLabel(string name, int x, int y, string text, int font_size, string font_name, color clr, ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT);
   bool              CreateText(string name, datetime t, double p, string text, int font_size, string font_name, color clr, ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT);
   bool              CreateRectLabel(string name, int x, int y, int width, int height, color bg_clr, color border_clr, ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, int border_width=1);
   bool              CreateFibonacci(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width=1);

   //--- Gestao de Objetos
   bool              Delete(string name);
   void              DeleteAllByPrefix();
   bool              SetText(string name, string text);
   bool              SetColor(string name, color clr);
   bool              SetCoordinates(string name, datetime t1, double p1, datetime t2=0, double p2=0);
   string            GetFullName(string name) { return m_prefix + name; }
   
private:
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CObjectHandler::CObjectHandler(string prefix="SM_", long chart_id=0, int sub_window=0)
   : m_prefix(prefix), m_chart_id(chart_id), m_sub_window(sub_window)
{
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CObjectHandler::~CObjectHandler()
{
}

//+------------------------------------------------------------------+
//| Create a filled rectangle (for OB/FVG)                           |
//+------------------------------------------------------------------+
bool CObjectHandler::CreateRectangle(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width=1, ENUM_LINE_STYLE style=STYLE_SOLID, bool fill=true, bool back=true)
{
   string full_name = GetFullName(name);
   if(!ObjectCreate(m_chart_id, full_name, OBJ_RECTANGLE, m_sub_window, t1, p1, t2, p2))
      return false;

   ObjectSetInteger(m_chart_id, full_name, OBJPROP_COLOR, clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_STYLE, style);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_WIDTH, width);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_FILL, fill);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_BACK, back);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_HIDDEN, true);
   
   return true;
}

//+------------------------------------------------------------------+
//| Create a trend line (for BOS/CHoCH/Liquidity)                   |
//+------------------------------------------------------------------+
bool CObjectHandler::CreateTrendLine(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width=1, ENUM_LINE_STYLE style=STYLE_SOLID, bool ray_right=false, bool back=false)
{
   string full_name = GetFullName(name);
   if(!ObjectCreate(m_chart_id, full_name, OBJ_TREND, m_sub_window, t1, p1, t2, p2))
      return false;

   ObjectSetInteger(m_chart_id, full_name, OBJPROP_COLOR, clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_STYLE, style);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_WIDTH, width);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_RAY_RIGHT, ray_right);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_BACK, back);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_HIDDEN, true);

   return true;
}

//+------------------------------------------------------------------+
//| Create a screen label (for Dashboard)                            |
//+------------------------------------------------------------------+
bool CObjectHandler::CreateLabel(string name, int x, int y, string text, int font_size, string font_name, color clr, ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT)
{
   string full_name = GetFullName(name);
   if(!ObjectCreate(m_chart_id, full_name, OBJ_LABEL, m_sub_window, 0, 0))
      return false;

   ObjectSetInteger(m_chart_id, full_name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_CORNER, corner);
   ObjectSetString(m_chart_id, full_name, OBJPROP_TEXT, text);
   ObjectSetString(m_chart_id, full_name, OBJPROP_FONT, font_name);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_COLOR, clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_HIDDEN, true);

   return true;
}

//+------------------------------------------------------------------+
//| Create text anchored to price/time                               |
//+------------------------------------------------------------------+
bool CObjectHandler::CreateText(string name, datetime t, double p, string text, int font_size, string font_name, color clr, ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT)
{
   string full_name = GetFullName(name);
   if(!ObjectCreate(m_chart_id, full_name, OBJ_TEXT, m_sub_window, t, p))
      return false;

   ObjectSetString(m_chart_id, full_name, OBJPROP_TEXT, text);
   ObjectSetString(m_chart_id, full_name, OBJPROP_FONT, font_name);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_COLOR, clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_HIDDEN, true);

   return true;
}

//+------------------------------------------------------------------+
//| Create a screen rectangle label (for Dashboard Background)       |
//+------------------------------------------------------------------+
bool CObjectHandler::CreateRectLabel(string name, int x, int y, int width, int height, color bg_clr, color border_clr, ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, int border_width=1)
{
   string full_name = GetFullName(name);
   if(!ObjectCreate(m_chart_id, full_name, OBJ_RECTANGLE_LABEL, m_sub_window, 0, 0))
      return false;

   ObjectSetInteger(m_chart_id, full_name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_XSIZE, width);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_YSIZE, height);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_CORNER, corner);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_BGCOLOR, bg_clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_COLOR, border_clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_WIDTH, border_width);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_HIDDEN, true);

   return true;
}

//+------------------------------------------------------------------+
//| Create a Fibonacci object                                        |
//+------------------------------------------------------------------+
bool CObjectHandler::CreateFibonacci(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width=1)
{
   string full_name = GetFullName(name);
   if(!ObjectCreate(m_chart_id, full_name, OBJ_FIBO, m_sub_window, t1, p1, t2, p2))
      return false;

   ObjectSetInteger(m_chart_id, full_name, OBJPROP_COLOR, clr);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_WIDTH, width);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_RAY_RIGHT, true);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_BACK, true);
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_SELECTABLE, false);
   
   // Configurar niveis OTE especificos
   ObjectSetInteger(m_chart_id, full_name, OBJPROP_LEVELS, 3);
   ObjectSetDouble(m_chart_id, full_name, OBJPROP_LEVELVALUE, 0, 0.618);
   ObjectSetString(m_chart_id, full_name, OBJPROP_LEVELTEXT, 0, "61.8 (OTE Start)");
   ObjectSetDouble(m_chart_id, full_name, OBJPROP_LEVELVALUE, 1, 0.705);
   ObjectSetString(m_chart_id, full_name, OBJPROP_LEVELTEXT, 1, "70.5 (OTE Sweet Spot)");
   ObjectSetDouble(m_chart_id, full_name, OBJPROP_LEVELVALUE, 2, 0.786);
   ObjectSetString(m_chart_id, full_name, OBJPROP_LEVELTEXT, 2, "78.6 (OTE End)");
   
   return true;
}

//+------------------------------------------------------------------+
//| Delete an object by name                                         |
//+------------------------------------------------------------------+
bool CObjectHandler::Delete(string name)
{
   return ObjectDelete(m_chart_id, GetFullName(name));
}

//+------------------------------------------------------------------+
//| Delete all objects with the EA's prefix                          |
//+------------------------------------------------------------------+
void CObjectHandler::DeleteAllByPrefix()
{
   ObjectsDeleteAll(m_chart_id, m_prefix, m_sub_window);
}

//+------------------------------------------------------------------+
//| Update text of a label/text object                               |
//+------------------------------------------------------------------+
bool CObjectHandler::SetText(string name, string text)
{
   return ObjectSetString(m_chart_id, GetFullName(name), OBJPROP_TEXT, text);
}

//+------------------------------------------------------------------+
//| Update color of an object                                        |
//+------------------------------------------------------------------+
bool CObjectHandler::SetColor(string name, color clr)
{
   return ObjectSetInteger(m_chart_id, GetFullName(name), OBJPROP_COLOR, clr);
}

//+------------------------------------------------------------------+
//| Update coordinates of a chart object                             |
//+------------------------------------------------------------------+
bool CObjectHandler::SetCoordinates(string name, datetime t1, double p1, datetime t2=0, double p2=0)
{
   string full_name = GetFullName(name);
   bool res = ObjectMove(m_chart_id, full_name, 0, t1, p1);
   if(t2 > 0)
      res &= ObjectMove(m_chart_id, full_name, 1, t2, p2);
   return res;
}
