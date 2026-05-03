#ifndef SMARTMONEY_SESSION_FILTER_MQH
#define SMARTMONEY_SESSION_FILTER_MQH

/**
 * @file SessionFilter.mqh
 * @brief ICT Kill Zones time filter (NY reference)
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>

class CSessionFilter {
private:
   int               m_broker_utc_offset; // Offset em horas (Broker - GMT)
   string            m_last_sb_warning;
   
   //--- Converte string "HH:MM" para minutos do dia
   int StringToMinutes(string time_str) {
      string parts[];
      if(StringSplit(time_str, ':', parts) != 2) return -1;
      int hour = (int)StringToInteger(parts[0]);
      int minute = (int)StringToInteger(parts[1]);
      if(hour < 0 || hour > 23 || minute < 0 || minute > 59) return -1;
      return hour * 60 + minute;
   }

   bool IsHHMM(const string time_str) {
      if(StringLen(time_str) != 5) return false;
      return (StringGetCharacter(time_str, 2) == ':');
   }

   bool IsDisabledWindow(string start_str, string end_str) {
      StringTrimLeft(start_str);
      StringTrimRight(start_str);
      StringTrimLeft(end_str);
      StringTrimRight(end_str);
      return (start_str == "" || end_str == "");
   }

   //--- Verifica se o tempo atual do servidor está dentro de um range de NY
   bool IsInNYRange(string start_ny, string end_ny) {
      int start_m = StringToMinutes(start_ny);
      int end_m = StringToMinutes(end_ny);
      if(start_m < 0 || end_m < 0) return false;

      // Calcular tempo atual em GMT
      datetime gmt = TimeGMT();
      MqlDateTime dt_gmt;
      TimeToStruct(gmt, dt_gmt);
      
      // Converter GMT para NY (NY é UTC-5 no inverno, UTC-4 no verão)
      // Para simplificar e manter precisão com o que o usuário espera:
      // Calculamos o tempo atual de NY baseado no offset de NY em relação ao GMT
      // Nota: NY AM/PM Killzones são definidas em tempo de NY.
      
      // Offset de NY (padrão -5, considerar -4 se quiser ser ultra preciso com DST, 
      // mas aqui usamos a lógica de offset em relação ao GMT)
      int ny_offset = -5; // Padrão Inverno NY
      
      // Ajuste simplificado de DST (Março a Novembro)
      if(dt_gmt.mon > 3 && dt_gmt.mon < 11) ny_offset = -4;
      
      datetime ny_time = gmt + (ny_offset * 3600);
      MqlDateTime dt_ny;
      TimeToStruct(ny_time, dt_ny);
      
      int current_ny_m = dt_ny.hour * 60 + dt_ny.min;
      
      if(start_m <= end_m)
         return (current_ny_m >= start_m && current_ny_m < end_m);
      else // Caso vire o dia (ex: 22:00 - 02:00)
         return (current_ny_m >= start_m || current_ny_m < end_m);
   }

   bool IsInServerRange(const string start_server, const string end_server) {
      int start_m = StringToMinutes(start_server);
      int end_m = StringToMinutes(end_server);
      if(start_m < 0 || end_m < 0) return false;

      MqlDateTime dt_now;
      TimeToStruct(TimeTradeServer(), dt_now);
      int current_m = dt_now.hour * 60 + dt_now.min;

      if(start_m <= end_m)
         return (current_m >= start_m && current_m < end_m);

      return (current_m >= start_m || current_m < end_m);
   }

   bool ValidateSBWindow(const string window_name, const string start_server, const string end_server) {
      if(IsDisabledWindow(start_server, end_server))
         return true;
      if(!IsHHMM(start_server) || !IsHHMM(end_server)) {
         WarnSBOnce(StringFormat("Silver Bullet %s invalida: formato deve ser HH:MM", window_name));
         return false;
      }

      int start_m = StringToMinutes(start_server);
      int end_m = StringToMinutes(end_server);
      if(start_m < 0 || end_m < 0) {
         WarnSBOnce(StringFormat("Silver Bullet %s invalida: horario fora da faixa 00:00-23:59", window_name));
         return false;
      }

      int duration = (end_m - start_m + 1440) % 1440;
      if(duration != 60) {
         WarnSBOnce(StringFormat("Silver Bullet %s invalida: duracao deve ser 60 minutos", window_name));
         return false;
      }

      return true;
   }

   void WarnSBOnce(const string warning) {
      if(m_last_sb_warning == warning)
         return;
      m_last_sb_warning = warning;
      Print("CSessionFilter: " + warning);
   }

public:
   CSessionFilter() : m_broker_utc_offset(0), m_last_sb_warning("") {}
   
   void Init(bool auto_offset, int manual_offset) {
      if(auto_offset) {
         m_broker_utc_offset = (int)((TimeTradeServer() - TimeGMT()) / 3600);
      } else {
         m_broker_utc_offset = manual_offset;
      }
      PrintFormat("CSessionFilter: Offset detectado = %d", m_broker_utc_offset);
   }
   
   //--- Verifica se estamos em uma Kill Zone ativa
   bool IsInsideKillZone(bool use_asian, string asian_s, string asian_e,
                         bool use_london, string london_s, string london_e,
                         bool use_nyam, string nyam_s, string nyam_e,
                         bool use_nypm, string nypm_s, string nypm_e) {
      
      if(use_asian && IsInNYRange(asian_s, asian_e)) return true;
      if(use_london && IsInNYRange(london_s, london_e)) return true;
      if(use_nyam && IsInNYRange(nyam_s, nyam_e)) return true;
      if(use_nypm && IsInNYRange(nypm_s, nypm_e)) return true;
      
      return false;
   }
   
   string GetCurrentSessionName(bool use_asian, string asian_s, string asian_e,
                                bool use_london, string london_s, string london_e,
                                bool use_nyam, string nyam_s, string nyam_e,
                                bool use_nypm, string nypm_s, string nypm_e) {
      
      if(use_asian && IsInNYRange(asian_s, asian_e)) return "ASIAN";
      if(use_london && IsInNYRange(london_s, london_e)) return "LONDON";
      if(use_nyam && IsInNYRange(nyam_s, nyam_e)) return "NY AM";
      if(use_nypm && IsInNYRange(nypm_s, nypm_e)) return "NY PM";
      
      return "OUTSIDE";
   }

   bool IsSilverBulletEligible(bool use_london, string london_s, string london_e,
                               bool use_am, string am_s, string am_e,
                               bool use_pm, string pm_s, string pm_e,
                               string &active_window) {
      active_window = "NONE";

      bool has_any_enabled = false;
      bool has_active_window = false;

      if(use_london) {
         has_any_enabled = true;
         if(ValidateSBWindow("LONDON", london_s, london_e) && !IsDisabledWindow(london_s, london_e)) {
            if(IsInServerRange(london_s, london_e)) {
               active_window = "LONDON";
               has_active_window = true;
            }
         }
      }

      if(!has_active_window && use_am) {
         has_any_enabled = true;
         if(ValidateSBWindow("AM", am_s, am_e) && !IsDisabledWindow(am_s, am_e)) {
            if(IsInServerRange(am_s, am_e)) {
               active_window = "AM";
               has_active_window = true;
            }
         }
      }

      if(!has_active_window && use_pm) {
         has_any_enabled = true;
         if(ValidateSBWindow("PM", pm_s, pm_e) && !IsDisabledWindow(pm_s, pm_e)) {
            if(IsInServerRange(pm_s, pm_e)) {
               active_window = "PM";
               has_active_window = true;
            }
         }
      }

      if(!has_any_enabled)
         return true;

      return has_active_window;
   }
};

#endif // SMARTMONEY_SESSION_FILTER_MQH
