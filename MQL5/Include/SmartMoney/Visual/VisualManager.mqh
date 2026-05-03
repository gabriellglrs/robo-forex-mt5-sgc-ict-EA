//+------------------------------------------------------------------+
//|                                                VisualManager.mqh |
//|                                  Copyright 2026, SmartMoney_EA   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, SmartMoney_EA"
#property link      "https://www.mql5.com"
#property strict

#include <SmartMoney/Visual/ObjectHandler.mqh>
#include <SmartMoney/Analysis/MTFAnalyzer.mqh>
#include <SmartMoney/Analysis/HTFAnalyzer.mqh>

//+------------------------------------------------------------------+
//| Class CVisualManager                                             |
//| Proposito: Gerenciar toda a representacao visual do EA no grafico|
//+------------------------------------------------------------------+
class CVisualManager
{
private:
   CObjectHandler*   m_obj;
   ENUM_TIMEFRAMES   m_period;
   
   //--- Cores e Estilos
   color             m_clr_bull_ob;
   color             m_clr_bear_ob;
   color             m_clr_bull_fvg;
   color             m_clr_bear_fvg;
   color             m_clr_bos;
   color             m_clr_choch;
   
   bool              m_show_mitigated;

public:
                     CVisualManager(ENUM_TIMEFRAMES period=PERIOD_CURRENT);
                    ~CVisualManager();

   void              Init(string prefix="SM_");
   void              Update(CMTFAnalyzer* mtf, CHTFAnalyzer* htf, CFilterManager* filters, ENUM_EA_MODE mode, string fsm_state, double retest_level=0);
   void              Clear() { if(m_obj) m_obj.DeleteAllByPrefix(); }
 
    //--- Configuracao
    void              SetColors(color bull_ob, color bear_ob, color bull_fvg, color bear_fvg);
    void              SetMitigatedVisibility(bool show) { m_show_mitigated = show; }
 
 private:
    void              DrawOBs(COrderBlockManager* ob_mgr);
    void              DrawFVGs(CFVGDetector* fvg_det);
    void              DrawStructure(CMTFAnalyzer* mtf);
    void              DrawLiquidity(CHTFAnalyzer* htf);
    void              DrawFibonacci(CMTFAnalyzer* mtf);
    void              DrawRetestTrigger(double level);
    void              DrawDashboard(CMTFAnalyzer* mtf, CHTFAnalyzer* htf, CFilterManager* filters, ENUM_EA_MODE mode, string fsm_state);
    
    string            TranslateState(string state);
    string            GetColorName(color clr);
 };
 
 //+------------------------------------------------------------------+
 //| Constructor                                                      |
 //+------------------------------------------------------------------+
 CVisualManager::CVisualManager(ENUM_TIMEFRAMES period=PERIOD_CURRENT)
    : m_period(period),
      m_clr_bull_ob(C'0x10,0x40,0x10'), // Verde escuro profundo
      m_clr_bear_ob(C'0x40,0x10,0x10'), // Vermelho escuro profundo
      m_clr_bull_fvg(C'0x20,0x30,0x20'),
      m_clr_bear_fvg(C'0x30,0x20,0x20'),
      m_clr_bos(clrGray),
      m_clr_choch(clrSlateBlue),
      m_show_mitigated(false)
 {
    m_obj = new CObjectHandler();
 }
 
 //+------------------------------------------------------------------+
 //| Destructor                                                       |
 //+------------------------------------------------------------------+
 CVisualManager::~CVisualManager()
 {
    if(CheckPointer(m_obj) == POINTER_DYNAMIC)
       delete m_obj;
 }
 
 //+------------------------------------------------------------------+
 //| Initialization                                                   |
 //+------------------------------------------------------------------+
 void CVisualManager::Init(string prefix="SM_")
 {
    if(m_obj)
    {
       m_obj.DeleteAllByPrefix();
       // Re-instanciar se o prefixo mudar
    }
 }
 
 //+------------------------------------------------------------------+
 //| Main Update Loop                                                 |
 //+------------------------------------------------------------------+
 void CVisualManager::Update(CMTFAnalyzer* mtf, CHTFAnalyzer* htf, CFilterManager* filters, ENUM_EA_MODE mode, string fsm_state, double retest_level=0)
 {
    if(!mtf || !htf) return;
    
    // Modo Performance: Desativa desenhos se estiver em backtest não-visual
    if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE)) return;
    
    DrawOBs(mtf.GetOBManager());
    DrawFVGs(mtf.GetFVGDetector());
    DrawStructure(mtf);
    DrawLiquidity(htf);
    DrawFibonacci(mtf);
    DrawRetestTrigger(retest_level);
    DrawDashboard(mtf, htf, filters, mode, fsm_state);
 }
 
 //+------------------------------------------------------------------+
 //| Draw Order Blocks                                                |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawOBs(COrderBlockManager* ob_mgr)
 {
    if(!ob_mgr) return;
    
    for(int i=0; i<ob_mgr.Count(); i++)
    {
       SOrderBlock ob;
       if(!ob_mgr.GetOB(i, ob)) continue;
       
       if(ob.mitigated && !m_show_mitigated)
       {
          m_obj.Delete("OB_" + ob.id);
          continue;
       }
       
       color clr = (ob.type == BIAS_BULLISH) ? m_clr_bull_ob : m_clr_bear_ob;
       if(ob.mitigated) clr = clrSilver; // Fade out se mitigado mas visivel
       
       // Estender retangulo ate o tempo atual para visualizacao prospectiva
       datetime end_time = TimeCurrent() + PeriodSeconds(m_period) * 10;
       
       m_obj.CreateRectangle("OB_" + ob.id, ob.time, ob.top, end_time, ob.bottom, clr);
    }
 }
 
 //+------------------------------------------------------------------+
 //| Draw Fair Value Gaps                                             |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawFVGs(CFVGDetector* fvg_det)
 {
    if(!fvg_det) return;
    
    for(int i=0; i<fvg_det.Count(); i++)
    {
       SFairValueGap fvg;
       if(!fvg_det.GetFVG(i, fvg)) continue;
       
       string name = "FVG_" + TimeToString(fvg.time) + "_" + (fvg.type == BIAS_BULLISH ? "B" : "S");
       
       if(fvg.mitigated && !m_show_mitigated)
       {
          m_obj.Delete(name);
          continue;
       }
       
       color clr = (fvg.type == BIAS_BULLISH) ? m_clr_bull_fvg : m_clr_bear_fvg;
       if(fvg.mitigated) clr = clrLightGray;
       
       datetime end_time = TimeCurrent() + PeriodSeconds(m_period) * 5;
       m_obj.CreateRectangle(name, fvg.time, fvg.top, end_time, fvg.bottom, clr, 1, STYLE_DOT);
    }
 }
 
 //+------------------------------------------------------------------+
 //| Draw Market Structure (BOS/CHoCH)                                |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawStructure(CMTFAnalyzer* mtf)
 {
    if(!mtf) return;
    
    SSwingPoint high = mtf.GetLastHigh();
    SSwingPoint low = mtf.GetLastLow();
    
    if(high.price > 0)
    {
       m_obj.CreateTrendLine("LastHigh", high.time, high.price, TimeCurrent() + 3600, high.price, clrGray, 1, STYLE_DASH);
       m_obj.CreateText("LastHighText", high.time, high.price, "MTF High", 7, "Arial", clrGray, (ENUM_ANCHOR_POINT)ANCHOR_BOTTOM);
    }
    
    if(low.price > 0)
    {
       m_obj.CreateTrendLine("LastLow", low.time, low.price, TimeCurrent() + 3600, low.price, clrGray, 1, STYLE_DASH);
       m_obj.CreateText("LastLowText", low.time, low.price, "MTF Low", 7, "Arial", clrGray, (ENUM_ANCHOR_POINT)ANCHOR_TOP);
    }
 }
 
 //+------------------------------------------------------------------+
 //| Draw HTF Liquidity (BSL/SSL)                                     |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawLiquidity(CHTFAnalyzer* htf)
 {
    if(!htf) return;
    
    SLiquidityZone bsl = htf.GetBSL();
    SLiquidityZone ssl = htf.GetSSL();
    
    if(bsl.price > 0)
    {
       color clr = bsl.swept ? clrSilver : clrOrange;
       m_obj.CreateTrendLine("BSL", bsl.time, bsl.price, TimeCurrent() + 7200, bsl.price, clr, 1, STYLE_DOT, true);
       m_obj.CreateText("BSLText", bsl.time, bsl.price, "HTF BSL " + (bsl.swept ? " (SWEPT)" : ""), 8, "Arial Bold", clr, (ENUM_ANCHOR_POINT)ANCHOR_BOTTOM);
    }
    
    if(ssl.price > 0)
    {
       color clr = ssl.swept ? clrSilver : clrOrange;
       m_obj.CreateTrendLine("SSL", ssl.time, ssl.price, TimeCurrent() + 7200, ssl.price, clr, 1, STYLE_DOT, true);
       m_obj.CreateText("SSLText", ssl.time, ssl.price, "HTF SSL " + (ssl.swept ? " (SWEPT)" : ""), 8, "Arial Bold", clr, (ENUM_ANCHOR_POINT)ANCHOR_TOP);
    }
 }
 
 //+------------------------------------------------------------------+
 //| Draw Fibonacci OTE                                               |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawFibonacci(CMTFAnalyzer* mtf)
 {
    if(!mtf) return;
    
    SSwingPoint h = mtf.GetLastHigh();
    SSwingPoint l = mtf.GetLastLow();
    
    if(h.price > 0 && l.price > 0)
    {
       // Desenhar Fibo do swing mais recente (do mais antigo para o mais novo)
       if(h.time > l.time) // Swing de alta
          m_obj.CreateFibonacci("FibOTE", l.time, l.price, h.time, h.price, clrSlateBlue, 1);
       else // Swing de baixa
          m_obj.CreateFibonacci("FibOTE", h.time, h.price, l.time, l.price, clrSlateBlue, 1);
    }
 }
 
 //+------------------------------------------------------------------+
 //| Draw Retest Trigger Line                                         |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawRetestTrigger(double level)
 {
    if(level <= 0)
    {
       m_obj.Delete("RetestTrigger");
       m_obj.Delete("RetestTriggerText");
       return;
    }
    
    m_obj.CreateTrendLine("RetestTrigger", TimeCurrent(), level, TimeCurrent() + 7200, level, clrGray, 1, STYLE_DOT, true);
    m_obj.CreateText("RetestTriggerText", TimeCurrent(), level, "Gatilho de Reteste", 7, "Arial", clrGray, (ENUM_ANCHOR_POINT)ANCHOR_BOTTOM);
 }
 
 //+------------------------------------------------------------------+
 //| Draw Status Dashboard                                            |
 //+------------------------------------------------------------------+
 void CVisualManager::DrawDashboard(CMTFAnalyzer* mtf, CHTFAnalyzer* htf, CFilterManager* filters, ENUM_EA_MODE mode, string fsm_state)
 {
    int x_base = 10, y_base = 20;
    int width = 230;  // Largura ideal para evitar qualquer sobreposição
    int height = 155;
    color text_clr = clrWhite;
    color bg_clr = C'0x10,0x10,0x10'; // Fundo mais profundo
    
    // Background - ZOrder alto para ficar na frente
    m_obj.CreateRectLabel("DashBG", x_base, y_base, width, height, bg_clr, clrGray, CORNER_RIGHT_UPPER);
    ObjectSetInteger(0, m_obj.GetFullName("DashBG"), OBJPROP_ZORDER, 100);
    
    // Header
    m_obj.CreateLabel("DashTitle", x_base + width - 10, y_base + 5, "SMARTMONEY MONITOR", 8, "Verdana Bold", clrCyan, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    
    // Colunas
    int col_label = x_base + width - 10; 
    int col_value = x_base + 15; // Mais espaço da borda direita
    int row = y_base + 30;
    int step = 15;

    // Bias
    string bias_str = "Neutro";
    color bias_clr = clrGray;
    if(htf.GetCurrentBias() == BIAS_BULLISH) { bias_str = "ALTA (BULL)"; bias_clr = clrLime; }
    else if(htf.GetCurrentBias() == BIAS_BEARISH) { bias_str = "BAIXA (BEAR)"; bias_clr = clrRed; }
    
    m_obj.CreateLabel("DashBiasL", col_label, row, "Tendência HTF:", 8, "Verdana", text_clr, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    m_obj.CreateLabel("DashBiasV", col_value, row, bias_str, 8, "Verdana Bold", bias_clr, CORNER_RIGHT_UPPER, ANCHOR_RIGHT);
    
    // Mode
    row += step;
    string mode_str = (mode == MODE_AUTO) ? "AUTOMÁTICO" : (mode == MODE_SEMI_AUTO ? "SEMI-AUTO" : "VISUAL");
    m_obj.CreateLabel("DashModeL", col_label, row, "Modo EA:", 8, "Verdana", text_clr, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    m_obj.CreateLabel("DashModeV", col_value, row, mode_str, 8, "Verdana Bold", clrYellow, CORNER_RIGHT_UPPER, ANCHOR_RIGHT);
 
    // Session
    row += step;
    string sess = (filters != NULL) ? filters.GetCurrentSession() : "N/A";
    m_obj.CreateLabel("DashSessL", col_label, row, "Sessão:", 8, "Verdana", text_clr, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    m_obj.CreateLabel("DashSessV", col_value, row, sess, 8, "Verdana", clrCyan, CORNER_RIGHT_UPPER, ANCHOR_RIGHT);
 
    // Spread
    row += step;
    int spread = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
    m_obj.CreateLabel("DashSprL", col_label, row, "Spread:", 8, "Verdana", text_clr, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    m_obj.CreateLabel("DashSprV", col_value, row, (string)spread, 8, "Verdana", (spread > 20 ? clrRed : clrLime), CORNER_RIGHT_UPPER, ANCHOR_RIGHT);
 
    // FSM State
    row += 20;
    m_obj.CreateLabel("DashStateL", col_label, row, "Estado do Setup:", 8, "Verdana Bold", text_clr, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    row += 15;
    m_obj.CreateLabel("DashStateV", col_label, row, TranslateState(fsm_state), 8, "Verdana", clrYellow, CORNER_RIGHT_UPPER, ANCHOR_LEFT);

    // System Status
    row += 20;
    bool allowed = (filters != NULL) ? filters.IsTradeAllowed(htf.GetCurrentBias(), InpDirMode) : true;
    string stat_str = allowed ? "OPERACIONAL" : "BLOQUEADO";
    color stat_clr = allowed ? clrLime : clrRed;
    m_obj.CreateLabel("DashStatL", col_label, row, "Sistema:", 8, "Verdana Bold", text_clr, CORNER_RIGHT_UPPER, ANCHOR_LEFT);
    m_obj.CreateLabel("DashStatV", col_value, row, stat_str, 8, "Verdana Bold", stat_clr, CORNER_RIGHT_UPPER, ANCHOR_RIGHT);
    
    // Garantir que todos os labels fiquem no topo
    for(int i=0; i<ObjectsTotal(0, 0, OBJ_LABEL); i++) {
       string name = ObjectName(0, i, 0, OBJ_LABEL);
       if(StringFind(name, "SM_Dash") >= 0) ObjectSetInteger(0, name, OBJPROP_ZORDER, 110);
    }
 }

 string CVisualManager::TranslateState(string state)
 {
    if(state == "Idle") return "Aguardando Bias";
    if(state == "Waiting for Bias H4") return "Aguardando Bias H4";
    if(state == "Waiting for M15 Sweep") return "Aguardando Sweep M15";
    if(state == "Waiting for M15 Structure") return "Aguardando BOS/CHOCH M15";
    if(state == "Waiting for LTF MSS") return "Aguardando MSS LTF";
    if(state == "Waiting for Retest") return "Aguardando Reteste POI";
    if(state == "Ready!") return "Sinal Confirmado!";
    if(state == "In Trade") return "Em Operação";
    if(state == "Expired") return "Expirado";
    if(state == "Invalidated") return "Invalidado";
    if(state == "Blocked by Filter") return "Bloqueado por Filtro";
    if(state == "Blocked by Error") return "Erro de Execução";
    return state;
 }

void CVisualManager::SetColors(color bull_ob, color bear_ob, color bull_fvg, color bear_fvg)
{
   m_clr_bull_ob = bull_ob;
   m_clr_bear_ob = bear_ob;
   m_clr_bull_fvg = bull_fvg;
   m_clr_bear_fvg = bear_fvg;
}
