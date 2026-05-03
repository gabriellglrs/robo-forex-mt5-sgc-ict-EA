#ifndef SMARTMONEY_CSV_LOGGER_MQH
#define SMARTMONEY_CSV_LOGGER_MQH

/**
 * @file CSVLogger.mqh
 * @brief Logging decisions and states to CSV files
 */

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Config.mqh>
#include <SmartMoney/Core/Utils.mqh>

class CCSVLogger {
private:
   string   m_filename;
   bool     m_enabled;
   
public:
   CCSVLogger();
   ~CCSVLogger();
   
   void     Init(string filename, bool enabled);
    void     Log(ENUM_BIAS bias, double bsl, double ssl, string note = "");
    void     LogForSymbol(string symbol, ENUM_BIAS bias, double bsl, double ssl, string note = "");
    void     LogFSM(string old_state, string new_state, string reason);
    void     LogFSMForSymbol(string symbol, string old_state, string new_state, string reason);
   void     LogEvent(string category, string symbol, string note);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CCSVLogger::CCSVLogger() : m_filename(""), m_enabled(true) {}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CCSVLogger::~CCSVLogger() {}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
void CCSVLogger::Init(string filename, bool enabled) {
   m_filename = filename + "_" + _Symbol + ".csv";
   m_enabled = enabled;
   
   if (m_enabled) {
      // Create header if file doesn't exist
      int handle = FileOpen(m_filename, FILE_CSV | FILE_WRITE | FILE_READ | FILE_ANSI);
      if (handle != INVALID_HANDLE) {
         if (FileSize(handle) == 0) {
            FileWrite(handle, "DateTime", "Symbol", "Bias", "BSL", "SSL", "Note");
         }
         FileClose(handle);
      }
   }
}

//+------------------------------------------------------------------+
//| Log a line to CSV                                                |
//+------------------------------------------------------------------+
void CCSVLogger::Log(ENUM_BIAS bias, double bsl, double ssl, string note = "") {
   if (!m_enabled) return;
   
   int handle = FileOpen(m_filename, FILE_CSV | FILE_WRITE | FILE_READ | FILE_ANSI);
   if (handle != INVALID_HANDLE) {
      FileSeek(handle, 0, SEEK_END);
      FileWrite(handle, 
                TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES | TIME_SECONDS),
                Symbol(),
                EnumToString(bias),
                DoubleToString(bsl, _Digits),
                DoubleToString(ssl, _Digits),
                note);
      FileClose(handle);
   } else {
      EA_Print("Failed to open log file: " + m_filename);
   }
}

//+------------------------------------------------------------------+
//| Log FSM state transition                                         |
//+------------------------------------------------------------------+
void CCSVLogger::LogFSM(string old_state, string new_state, string reason) {
   LogFSMForSymbol(Symbol(), old_state, new_state, reason);
}

void CCSVLogger::LogFSMForSymbol(string symbol, string old_state, string new_state, string reason) {
   if (!m_enabled) return;
   
   int handle = FileOpen(m_filename, FILE_CSV | FILE_WRITE | FILE_READ | FILE_ANSI);
   if (handle != INVALID_HANDLE) {
      FileSeek(handle, 0, SEEK_END);
      FileWrite(handle, 
                TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES | TIME_SECONDS),
                symbol,
                "FSM_TRANSITION",
                old_state,
                new_state,
                reason);
      FileClose(handle);
   }
}

void CCSVLogger::LogForSymbol(string symbol, ENUM_BIAS bias, double bsl, double ssl, string note) {
   if (!m_enabled) return;

   int handle = FileOpen(m_filename, FILE_CSV | FILE_WRITE | FILE_READ | FILE_ANSI);
   if (handle != INVALID_HANDLE) {
      FileSeek(handle, 0, SEEK_END);
      FileWrite(handle,
                TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES | TIME_SECONDS),
                symbol,
                EnumToString(bias),
                DoubleToString(bsl, _Digits),
                DoubleToString(ssl, _Digits),
                note);
      FileClose(handle);
   }
}

void CCSVLogger::LogEvent(string category, string symbol, string note) {
   if (!m_enabled) return;

   int handle = FileOpen(m_filename, FILE_CSV | FILE_WRITE | FILE_READ | FILE_ANSI);
   if (handle != INVALID_HANDLE) {
      FileSeek(handle, 0, SEEK_END);
      FileWrite(handle,
                TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES | TIME_SECONDS),
                symbol,
                category,
                "",
                "",
                note);
      FileClose(handle);
   }
}

#endif // SMARTMONEY_CSV_LOGGER_MQH
