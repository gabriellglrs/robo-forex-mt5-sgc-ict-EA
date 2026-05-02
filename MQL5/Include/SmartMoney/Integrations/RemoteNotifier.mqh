#ifndef SMARTMONEY_REMOTE_NOTIFIER_MQH
#define SMARTMONEY_REMOTE_NOTIFIER_MQH

#include <SmartMoney/Core/Utils.mqh>
#include <SmartMoney/Logging/CSVLogger.mqh>

class CRemoteNotifier {
private:
   bool m_enable_telegram;
   string m_bot_token;
   string m_chat_id;
   bool m_enable_push;
   int m_cooldown_sec;
   CCSVLogger *m_logger;

   string m_event_keys[];
   datetime m_event_times[];

   int FindEventKey(const string key) const {
      for (int i = 0; i < ArraySize(m_event_keys); i++) {
         if (m_event_keys[i] == key)
            return i;
      }
      return -1;
   }

   bool InCooldown(const string key, datetime now) {
      if (m_cooldown_sec <= 0)
         return false;
      int idx = FindEventKey(key);
      if (idx < 0)
         return false;
      return ((now - m_event_times[idx]) < m_cooldown_sec);
   }

   void MarkSent(const string key, datetime now) {
      int idx = FindEventKey(key);
      if (idx < 0) {
         int next = ArraySize(m_event_keys);
         ArrayResize(m_event_keys, next + 1);
         ArrayResize(m_event_times, next + 1);
         m_event_keys[next] = key;
         m_event_times[next] = now;
         return;
      }
      m_event_times[idx] = now;
   }

   string UrlEncode(const string value) {
      string result = "";
      for (int i = 0; i < StringLen(value); i++) {
         ushort c = StringGetCharacter(value, i);
         if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.') {
            result += CharToString((uchar)c);
         } else if (c == ' ') {
            result += "%20";
         } else {
            result += StringFormat("%%%02X", (int)c);
         }
      }
      return result;
   }

   bool SendTelegram(const string message, int &retcode, string &response_text) {
      if (!m_enable_telegram || m_bot_token == "" || m_chat_id == "") {
         retcode = -1;
         response_text = "telegram_disabled_or_missing_credentials";
         return false;
      }

      string url = "https://api.telegram.org/bot" + m_bot_token + "/sendMessage";
      string headers = "Content-Type: application/x-www-form-urlencoded\r\n";
      string payload = "chat_id=" + UrlEncode(m_chat_id) + "&text=" + UrlEncode(message);
      char data[];
      StringToCharArray(payload, data, 0, WHOLE_ARRAY, CP_UTF8);

      char result[];
      string result_headers;
      int timeout = 5000;
      int sleeps[3] = {200, 500, 1000};

      for (int i = 0; i < 3; i++) {
         retcode = WebRequest("POST", url, headers, timeout, data, result, result_headers);
         response_text = CharArrayToString(result, 0, WHOLE_ARRAY, CP_UTF8);
         if (retcode == 200)
            return true;
         Sleep(sleeps[i]);
      }

      return false;
   }

   bool SendPush(const string message) {
      if (!m_enable_push)
         return false;
      return SendNotification(message);
   }

public:
   void Init(bool enable_telegram, string bot_token, string chat_id, bool enable_push, int cooldown_sec, CCSVLogger *logger) {
      m_enable_telegram = enable_telegram;
      m_bot_token = bot_token;
      m_chat_id = chat_id;
      m_enable_push = enable_push;
      m_cooldown_sec = cooldown_sec;
      m_logger = logger;
      ArrayResize(m_event_keys, 0);
      ArrayResize(m_event_times, 0);
   }

   bool NotifySetupReady(string symbol, string direction, string timeframe, double ref_price, datetime event_time) {
      string key = symbol + "|setup_ready|" + direction;
      if (InCooldown(key, event_time))
         return false;

      string message = StringFormat("SMC ICT READY | %s | %s | %s | ref=%.5f | %s", symbol, direction, timeframe, ref_price, TimeToString(event_time, TIME_DATE | TIME_MINUTES | TIME_SECONDS));

      int retcode = -1;
      string response = "";
      bool telegram_ok = SendTelegram(message, retcode, response);
      bool push_ok = SendPush(message);

      if (!telegram_ok && m_logger != NULL) {
         m_logger.LogEvent("NOTIFIER_FAIL", symbol, StringFormat("retcode=%d response=%s", retcode, response));
      }
      if ((telegram_ok || push_ok) && m_logger != NULL) {
         m_logger.LogEvent("NOTIFIER_SENT", symbol, "setup_ready dispatched");
      }

      if (telegram_ok || push_ok) {
         MarkSent(key, event_time);
         return true;
      }
      return false;
   }
};

#endif // SMARTMONEY_REMOTE_NOTIFIER_MQH
