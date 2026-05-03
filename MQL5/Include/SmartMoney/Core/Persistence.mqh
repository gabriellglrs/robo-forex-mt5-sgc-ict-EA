#ifndef SMARTMONEY_PERSISTENCE_MQH
#define SMARTMONEY_PERSISTENCE_MQH

#include <SmartMoney/Core/Defines.mqh>
#include <SmartMoney/Core/Utils.mqh>

/**
 * @struct SExpertState
 * @brief Structure to store EA state for crash recovery
 */

/**
 * @class CPersistence
 * @brief Handles saving and loading EA state to/from a binary file
 */
class CPersistence {
private:
   string BuildFileName(const string symbol) const {
      return "SmartMoney_" + symbol + "_" + IntegerToString((int)Period()) + ".bin";
   }

public:
   CPersistence() {}

   // Saves the state to a binary file
   bool SaveForSymbol(const string symbol, const SExpertState &state) {
      string file_name = BuildFileName(symbol);
      int handle = FileOpen("SmartMoney/" + file_name, FILE_WRITE | FILE_BIN);
      if(handle == INVALID_HANDLE) {
         EA_Print("ERROR: Could not open file for writing: " + file_name);
         return false;
      }

      uint written = FileWriteStruct(handle, state);
      FileClose(handle);

      if(written > 0) {
         EA_Print("State saved successfully to " + file_name);
         return true;
      }
      return false;
   }

   bool Save(const SExpertState &state) {
      return SaveForSymbol(Symbol(), state);
   }

   // Loads the state from a binary file
   bool LoadForSymbol(const string symbol, SExpertState &state) {
      string file_name = BuildFileName(symbol);
      if(!FileIsExist("SmartMoney/" + file_name)) {
         return false;
      }

      int handle = FileOpen("SmartMoney/" + file_name, FILE_READ | FILE_BIN);
      if(handle == INVALID_HANDLE) {
         EA_Print("ERROR: Could not open file for reading: " + file_name);
         return false;
      }

      uint read = FileReadStruct(handle, state);
      FileClose(handle);

      if(read > 0) {
         EA_Print("State loaded successfully from " + file_name);
         return true;
      }
      return false;
   }

   bool Load(SExpertState &state) {
      return LoadForSymbol(Symbol(), state);
   }

   // Deletes the persistence file (e.g. after trade completion)
   void ClearForSymbol(const string symbol) {
      string file_name = BuildFileName(symbol);
      if(FileIsExist("SmartMoney/" + file_name)) {
         FileDelete("SmartMoney/" + file_name);
         EA_Print("Persistence file cleared.");
      }
   }

   void Clear() {
      ClearForSymbol(Symbol());
   }
};

#endif // SMARTMONEY_PERSISTENCE_MQH
