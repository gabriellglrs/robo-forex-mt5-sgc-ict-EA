#ifndef SMARTMONEY_CONFIG_MQH
#define SMARTMONEY_CONFIG_MQH

/**
 * @file Config.mqh
 * @brief EA Input parameters and configuration
 */

#include <SmartMoney/Core/Defines.mqh>

//--- EA Inputs
sinput group "=== GERENCIAMENTO DE RISCO ==="
input double   InpRiscPercent    = 1.0;                  // Risco por operação (% do Saldo)
input int      InpMaxOpenTrades  = 1;                    // Máximo de ordens simultâneas por símbolo
input ulong    InpMagic          = 20260502;             // Número Mágico
input int      InpDeviation      = 10;                   // Desvio (Slippage) em Points

sinput group "=== MODO DE OPERAÇÃO ==="
input ENUM_EA_MODE InpEAMode     = MODE_AUTO;            // Modo de Execução
input ENUM_TRADE_DIRECTION InpDirMode = DIR_BOTH;        // Direção Operacional Manual
input int      InpRetestBuffer   = 20;                   // Buffer de Reteste (Points)
input int      InpRetestTimeout  = 40;                   // Expiração do Setup (Barras M15)

sinput group "=== FILTROS OPERACIONAIS ==="
input bool     InpUseNewsFilter  = false;                // Usar filtro de notícias
input bool     InpBlockHighNews  = true;                 // Bloquear notícias de Alto Impacto
input bool     InpBlockMedNews   = false;                // Bloquear notícias de Médio Impacto
input int      InpMinBeforeNews  = 30;                   // Minutos antes da notícia
input int      InpMinAfterNews   = 30;                   // Minutos depois da notícia
input bool     InpUseSpreadFilter = false;               // Usar filtro de Spread
input int      InpMaxSpread      = 20;                   // Spread máximo permitido (Points)

sinput group "=== SESSÕES (KILL ZONES) ==="
input bool     InpUseKillZones   = false;                // Usar Filtro de Kill Zones (Master)
input bool     InpUseAsianKZ     = true;                 // Ativar Asian Kill Zone
input string   InpAsianStart     = "20:00";              // Asian: Início (NY Time)
input string   InpAsianEnd       = "00:00";              // Asian: Fim (NY Time)
input bool     InpUseLondonKZ    = true;                 // Ativar London Kill Zone
input string   InpLondonStart    = "02:00";              // London: Início (NY Time)
input string   InpLondonEnd      = "05:00";              // London: Fim (NY Time)
input bool     InpUseNYAMKZ      = true;                 // Ativar NY AM Kill Zone
input string   InpNYAMStart      = "07:00";              // NY AM: Início (NY Time)
input string   InpNYAMEnd        = "10:00";              // NY AM: Fim (NY Time)
input bool     InpUseNYPMKZ      = true;                 // Ativar NY PM Kill Zone
input string   InpNYPMStart      = "13:00";              // NY PM: Início (NY Time)
input string   InpNYPMEnd        = "16:00";              // NY PM: Fim (NY Time)
input bool     InpAutoOffset     = true;                 // Detectar UTC Offset automaticamente
input int      InpManualOffset   = 0;                    // Offset manual do servidor (se Auto=false)

sinput group "=== ANÁLISE HTF (BIAS) ==="
input ENUM_TIMEFRAMES InpHTFPeriod = PERIOD_H4;           // Alias explícito para timeframe HTF (compat fase 1)
input ENUM_TIMEFRAMES InpHTF     = PERIOD_H4;            // Timeframe para Bias
input int      InpHTFLookback    = 50;                   // Barras para análise de estrutura
input double   InpRiskPercent    = 1.0;                  // Alias explícito para risco (compat fase 1)
input int      InpSwingLeftBars  = 2;                    // Barras à esquerda do pivô
input int      InpSwingRightBars = 2;                    // Barras à direita do pivô

sinput group "=== LOGGING E AUDITORIA ==="
input bool     InpEnableCSVLog   = true;                 // Habilitar Registro CSV
input string   InpLogFileName    = "SmartMoney_Decisions"; // Nome do Arquivo de Log
input bool     InpPerformanceMode = false;               // Modo Performance (Desativa Gráficos no Backtest)

sinput group "=== MULTI-SIMBOLO ==="
input string   InpSymbolsList            = "EURUSD,GBPUSD,XAUUSD"; // Lista de símbolos para varredura
input int      InpMaxConcurrentSymbols   = 3;                       // Máximo de símbolos ativos por ciclo
input int      InpSymbolScanThrottleSec  = 2;                       // Intervalo mínimo (segundos) entre scans por símbolo
input bool     InpValidateSymbolsOnInit  = true;                    // Validar símbolos na inicialização

sinput group "=== ALERTAS REMOTOS ==="
input bool     InpEnableTelegram         = false;                   // Habilitar alertas via Telegram
input string   InpTelegramBotToken       = "";                      // Token do bot Telegram
input string   InpTelegramChatId         = "";                      // Chat ID de destino no Telegram
input bool     InpEnablePush             = true;                    // Habilitar push nativo MT5
input int      InpAlertCooldownSec       = 60;                      // Cooldown de alertas por símbolo/evento

sinput group "=== SILVER BULLET (SERVER TIME) ==="
input bool     InpUseSBLondon            = true;                    // Ativar janela Silver Bullet London
input string   InpSBLondonStart          = "10:00";                 // London SB: inicio (horario do servidor)
input string   InpSBLondonEnd            = "11:00";                 // London SB: fim (horario do servidor)
input bool     InpUseSBAM                = true;                    // Ativar janela Silver Bullet AM
input string   InpSBAMStart              = "15:00";                 // AM SB: inicio (horario do servidor)
input string   InpSBAMEnd                = "16:00";                 // AM SB: fim (horario do servidor)
input bool     InpUseSBPM                = true;                    // Ativar janela Silver Bullet PM
input string   InpSBPMStart              = "20:00";                 // PM SB: inicio (horario do servidor)
input string   InpSBPMEnd                = "21:00";                 // PM SB: fim (horario do servidor)
// Se start/end estiverem vazios, a janela correspondente e tratada como desativada.


sinput group "=== CONFIGURAÇÕES VISUAIS ==="
input bool     InpShowVisuals    = true;                 // Mostrar Painel e Objetos
input bool     InpShowMitigated  = false;                // Mostrar Zonas Mitigadas
input color    InpClrBullOB      = C'0x10,0x40,0x10';    // Cor de Order Block (Alta)
input color    InpClrBearOB      = C'0x40,0x10,0x10';    // Cor de Order Block (Baixa)
input color    InpClrBullFVG     = C'0x20,0x30,0x20';    // Cor de FVG (Alta)
input color    InpClrBearFVG     = C'0x30,0x20,0x20';    // Cor de FVG (Baixa)

#endif // SMARTMONEY_CONFIG_MQH
