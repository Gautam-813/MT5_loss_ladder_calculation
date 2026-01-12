//+------------------------------------------------------------------+
//|                                                 SingleWickEA.mq5 |
//|                        Professional Single-Wick Trading Strategy |
//|                                   With Session & ATR Management  |
//+------------------------------------------------------------------+
#property copyright "Professional Trading EA"
#property link      ""
#property version   "1.00"
#property strict

//--- Input Parameters - Trading Settings
input group "=== Trading Parameters ==="
input double   InpLotSize         = 0.01;           // Lot Size
input int      InpMagicNumber     = 123456;         // Magic Number
input int      InpSlippagePips    = 3;              // Slippage (pips)

//--- Input Parameters - Timeframes
input group "=== Timeframes ==="
input ENUM_TIMEFRAMES InpEntryTimeframe = PERIOD_M5;   // Entry Timeframe
input ENUM_TIMEFRAMES InpATRTimeframe   = PERIOD_M15;  // ATR Calculation Timeframe

//--- Input Parameters - ATR Risk Management
input group "=== ATR Risk Management ==="
input int      InpATRPeriod       = 14;             // ATR Period
input double   InpATRMultiplierSL = 1.5;            // ATR Multiplier for Stop Loss
input double   InpATRMultiplierTP = 1.5;            // ATR Multiplier for Take Profit
input double   InpBufferPips      = 5.0;            // Buffer Distance (pips)

//--- Input Parameters - Single Wick Detection
input group "=== Single Wick Detection ==="
input double   InpWickThresholdPips = 2.5;          // Wick Threshold (pips) - below this = negligible

//--- Input Parameters - Session Configuration
input group "=== Session 1 Settings ==="
input bool     InpSession1Enabled = true;           // Session 1 Enabled
input string   InpSession1Start   = "00:00";        // Session 1 Start Time (HH:MM)
input string   InpSession1End     = "06:00";        // Session 1 End Time (HH:MM)
input bool     InpSession1Reverse = false;          // Session 1 Reverse Mode

input group "=== Session 2 Settings ==="
input bool     InpSession2Enabled = true;           // Session 2 Enabled
input string   InpSession2Start   = "08:00";        // Session 2 Start Time (HH:MM)
input string   InpSession2End     = "12:00";        // Session 2 End Time (HH:MM)
input bool     InpSession2Reverse = false;          // Session 2 Reverse Mode

input group "=== Session 3 Settings ==="
input bool     InpSession3Enabled = true;           // Session 3 Enabled
input string   InpSession3Start   = "13:00";        // Session 3 Start Time (HH:MM)
input string   InpSession3End     = "17:00";        // Session 3 End Time (HH:MM)
input bool     InpSession3Reverse = false;          // Session 3 Reverse Mode

input group "=== Session 4 Settings ==="
input bool     InpSession4Enabled = false;          // Session 4 Enabled
input string   InpSession4Start   = "20:00";        // Session 4 Start Time (HH:MM)
input string   InpSession4End     = "23:59";        // Session 4 End Time (HH:MM)
input bool     InpSession4Reverse = false;          // Session 4 Reverse Mode

//--- Input Parameters - Debugging
input group "=== Debugging ==="
input bool     InpDebugEnabled    = true;           // Enable Debug Logging
input int      InpLogLevel        = 2;              // Log Level (0=ERROR, 1=WARNING, 2=INFO)

//+------------------------------------------------------------------+
//| Global Variables                                                  |
//+------------------------------------------------------------------+
datetime g_lastBarTime = 0;           // Track last processed bar time
int      g_atrHandle = INVALID_HANDLE; // ATR indicator handle
double   g_pointValue = 0.0;          // Point value in currency
double   g_pipSize = 0.0;             // Pip size for the symbol

//--- Enumeration for log levels
enum LOG_LEVEL
{
   LOG_ERROR   = 0,
   LOG_WARNING = 1,
   LOG_INFO    = 2
};

//--- Structure to hold session configuration
struct SessionConfig
{
   bool     enabled;
   int      startHour;
   int      startMinute;
   int      endHour;
   int      endMinute;
   bool     reverse;
};

SessionConfig g_sessions[4]; // Array to hold 4 session configurations

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   // Initialize symbol properties
   if(!InitializeSymbolInfo())
   {
      LogMessage(LOG_ERROR, "Failed to initialize symbol information");
      return(INIT_FAILED);
   }
   
   // Initialize ATR indicator
   g_atrHandle = iATR(_Symbol, InpATRTimeframe, InpATRPeriod);
   if(g_atrHandle == INVALID_HANDLE)
   {
      LogMessage(LOG_ERROR, "Failed to create ATR indicator handle");
      return(INIT_FAILED);
   }
   
   // Parse and validate session times
   if(!InitializeSessions())
   {
      LogMessage(LOG_ERROR, "Failed to parse session times");
      return(INIT_FAILED);
   }
   
   // Validate input parameters
   if(!ValidateInputs())
   {
      LogMessage(LOG_ERROR, "Invalid input parameters");
      return(INIT_FAILED);
   }
   
   LogMessage(LOG_INFO, "===== Single Wick EA Initialized =====");
   LogMessage(LOG_INFO, StringFormat("Symbol: %s, Lot Size: %.2f, Magic: %d", 
              _Symbol, InpLotSize, InpMagicNumber));
   LogMessage(LOG_INFO, StringFormat("Entry TF: %s, ATR TF: %s", 
              EnumToString(InpEntryTimeframe), EnumToString(InpATRTimeframe)));
   LogMessage(LOG_INFO, StringFormat("ATR SL Mult: %.2f, ATR TP Mult: %.2f, Buffer: %.1f pips", 
              InpATRMultiplierSL, InpATRMultiplierTP, InpBufferPips));
   
   // Log session configurations
   for(int i = 0; i < 4; i++)
   {
      if(g_sessions[i].enabled)
      {
         LogMessage(LOG_INFO, StringFormat("Session %d: %02d:%02d - %02d:%02d, Reverse: %s",
                    i + 1, g_sessions[i].startHour, g_sessions[i].startMinute,
                    g_sessions[i].endHour, g_sessions[i].endMinute,
                    g_sessions[i].reverse ? "YES" : "NO"));
      }
   }
   
   LogMessage(LOG_INFO, "======================================");
   
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Release ATR indicator handle
   if(g_atrHandle != INVALID_HANDLE)
   {
      IndicatorRelease(g_atrHandle);
      g_atrHandle = INVALID_HANDLE;
   }
   
   LogMessage(LOG_INFO, StringFormat("===== Single Wick EA Stopped (Reason: %s) =====", 
              GetDeinitReasonText(reason)));
}

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
{
   // Check if new bar formed on entry timeframe
   if(!IsNewBar(InpEntryTimeframe))
   {
      return; // Wait for new bar
   }
   
   LogMessage(LOG_INFO, "========== New Bar Detected ==========");
   
   // Check if we are in an active trading session
   int activeSession = -1;
   bool reverseMode = false;
   
   if(!IsInTradingSession(activeSession, reverseMode))
   {
      LogMessage(LOG_INFO, "Outside trading session - no action");
      return;
   }
   
   LogMessage(LOG_INFO, StringFormat("Active Session: %d, Reverse Mode: %s", 
              activeSession + 1, reverseMode ? "ON" : "OFF"));
   
   // Detect single-wick candle signal
   int signal = DetectSingleWickCandle(InpEntryTimeframe);
   
   if(signal == 0)
   {
      LogMessage(LOG_INFO, "No single-wick candle detected");
      return;
   }
   
   // Log detected signal
   string signalType = (signal == 1) ? "BULLISH (BUY)" : "BEARISH (SELL)";
   LogMessage(LOG_INFO, StringFormat("Single-wick candle detected: %s", signalType));
   
   // Apply reverse mode if active
   if(reverseMode)
   {
      signal = -signal;
      LogMessage(LOG_INFO, StringFormat("Signal REVERSED to: %s", 
                 (signal == 1) ? "BUY" : "SELL"));
   }
   
   // Execute trade based on signal
   if(signal == 1)
   {
      ExecuteTrade(ORDER_TYPE_BUY);
   }
   else if(signal == -1)
   {
      ExecuteTrade(ORDER_TYPE_SELL);
   }
}

//+------------------------------------------------------------------+
//| Initialize symbol information                                     |
//+------------------------------------------------------------------+
bool InitializeSymbolInfo()
{
   g_pointValue = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   
   // Calculate pip size (for XAUUSD and similar, 1 pip = 0.1 point typically)
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   if(digits == 3 || digits == 5)
      g_pipSize = g_pointValue * 10.0;
   else
      g_pipSize = g_pointValue;
   
   LogMessage(LOG_INFO, StringFormat("Symbol: %s, Digits: %d, Point: %.5f, Pip: %.5f", 
              _Symbol, digits, g_pointValue, g_pipSize));
   
   return(g_pointValue > 0);
}

//+------------------------------------------------------------------+
//| Initialize session configurations                                 |
//+------------------------------------------------------------------+
bool InitializeSessions()
{
   // Session 1
   g_sessions[0].enabled = InpSession1Enabled;
   if(!ParseTimeString(InpSession1Start, g_sessions[0].startHour, g_sessions[0].startMinute))
      return false;
   if(!ParseTimeString(InpSession1End, g_sessions[0].endHour, g_sessions[0].endMinute))
      return false;
   g_sessions[0].reverse = InpSession1Reverse;
   
   // Session 2
   g_sessions[1].enabled = InpSession2Enabled;
   if(!ParseTimeString(InpSession2Start, g_sessions[1].startHour, g_sessions[1].startMinute))
      return false;
   if(!ParseTimeString(InpSession2End, g_sessions[1].endHour, g_sessions[1].endMinute))
      return false;
   g_sessions[1].reverse = InpSession2Reverse;
   
   // Session 3
   g_sessions[2].enabled = InpSession3Enabled;
   if(!ParseTimeString(InpSession3Start, g_sessions[2].startHour, g_sessions[2].startMinute))
      return false;
   if(!ParseTimeString(InpSession3End, g_sessions[2].endHour, g_sessions[2].endMinute))
      return false;
   g_sessions[2].reverse = InpSession3Reverse;
   
   // Session 4
   g_sessions[3].enabled = InpSession4Enabled;
   if(!ParseTimeString(InpSession4Start, g_sessions[3].startHour, g_sessions[3].startMinute))
      return false;
   if(!ParseTimeString(InpSession4End, g_sessions[3].endHour, g_sessions[3].endMinute))
      return false;
   g_sessions[3].reverse = InpSession4Reverse;
   
   return true;
}

//+------------------------------------------------------------------+
//| Parse time string in HH:MM format                                 |
//+------------------------------------------------------------------+
bool ParseTimeString(string timeStr, int &hour, int &minute)
{
   string parts[];
   int count = StringSplit(timeStr, ':', parts);
   
   if(count != 2)
   {
      LogMessage(LOG_ERROR, StringFormat("Invalid time format: %s (expected HH:MM)", timeStr));
      return false;
   }
   
   hour = (int)StringToInteger(parts[0]);
   minute = (int)StringToInteger(parts[1]);
   
   if(hour < 0 || hour > 23 || minute < 0 || minute > 59)
   {
      LogMessage(LOG_ERROR, StringFormat("Invalid time values: %s", timeStr));
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Validate input parameters                                         |
//+------------------------------------------------------------------+
bool ValidateInputs()
{
   if(InpLotSize <= 0)
   {
      LogMessage(LOG_ERROR, "Lot size must be positive");
      return false;
   }
   
   if(InpATRPeriod <= 0)
   {
      LogMessage(LOG_ERROR, "ATR period must be positive");
      return false;
   }
   
   if(InpATRMultiplierSL <= 0 || InpATRMultiplierTP <= 0)
   {
      LogMessage(LOG_ERROR, "ATR multipliers must be positive");
      return false;
   }
   
   if(InpWickThresholdPips < 0)
   {
      LogMessage(LOG_ERROR, "Wick threshold cannot be negative");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Check if a new bar has formed                                     |
//+------------------------------------------------------------------+
bool IsNewBar(ENUM_TIMEFRAMES timeframe)
{
   datetime currentBarTime = iTime(_Symbol, timeframe, 0);
   
   if(currentBarTime == 0)
      return false;
   
   if(currentBarTime != g_lastBarTime)
   {
      g_lastBarTime = currentBarTime;
      return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Check if current time is within trading session                  |
//+------------------------------------------------------------------+
bool IsInTradingSession(int &activeSession, bool &reverseMode)
{
   MqlDateTime currentTime;
   TimeToStruct(TimeCurrent(), currentTime);
   
   int currentMinutes = currentTime.hour * 60 + currentTime.min;
   
   for(int i = 0; i < 4; i++)
   {
      if(!g_sessions[i].enabled)
         continue;
      
      int startMinutes = g_sessions[i].startHour * 60 + g_sessions[i].startMinute;
      int endMinutes = g_sessions[i].endHour * 60 + g_sessions[i].endMinute;
      
      bool inSession = false;
      
      // Handle sessions that cross midnight
      if(endMinutes < startMinutes)
      {
         if(currentMinutes >= startMinutes || currentMinutes <= endMinutes)
            inSession = true;
      }
      else
      {
         if(currentMinutes >= startMinutes && currentMinutes <= endMinutes)
            inSession = true;
      }
      
      if(inSession)
      {
         activeSession = i;
         reverseMode = g_sessions[i].reverse;
         return true;
      }
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Detect single-wick candle pattern                                |
//| Returns: 1 = Bullish (BUY signal), -1 = Bearish (SELL signal),  |
//|          0 = No signal                                            |
//+------------------------------------------------------------------+
int DetectSingleWickCandle(ENUM_TIMEFRAMES timeframe)
{
   // Get OHLC data for the previous closed candle (index 1)
   double open[], high[], low[], close[];
   
   if(CopyOpen(_Symbol, timeframe, 1, 1, open) <= 0 ||
      CopyHigh(_Symbol, timeframe, 1, 1, high) <= 0 ||
      CopyLow(_Symbol, timeframe, 1, 1, low) <= 0 ||
      CopyClose(_Symbol, timeframe, 1, 1, close) <= 0)
   {
      LogMessage(LOG_ERROR, "Failed to copy price data");
      return 0;
   }
   
   double o = open[0];
   double h = high[0];
   double l = low[0];
   double c = close[0];
   
   // Determine candle body
   double bodyHigh = MathMax(o, c);
   double bodyLow = MathMin(o, c);
   
   // Calculate wick sizes in price units
   double upperWick = h - bodyHigh;
   double lowerWick = bodyLow - l;
   
   // Convert threshold from pips to price units
   double thresholdPrice = InpWickThresholdPips * g_pipSize;
   
   // Log candle data
   LogMessage(LOG_INFO, StringFormat("Candle Analysis: O=%.5f H=%.5f L=%.5f C=%.5f", o, h, l, c));
   LogMessage(LOG_INFO, StringFormat("Upper Wick=%.5f (%.1f pips), Lower Wick=%.5f (%.1f pips)", 
              upperWick, upperWick / g_pipSize, 
              lowerWick, lowerWick / g_pipSize));
   LogMessage(LOG_INFO, StringFormat("Threshold: %.1f pips", InpWickThresholdPips));
   
   // Check for bullish single-wick candle (only lower wick, negligible upper wick)
   bool isBullish = (c > o); // Bullish candle (close > open)
   bool hasSignificantLowerWick = (lowerWick > thresholdPrice);
   bool hasNegligibleUpperWick = (upperWick <= thresholdPrice);
   
   if(isBullish && hasSignificantLowerWick && hasNegligibleUpperWick)
   {
      LogMessage(LOG_INFO, "Pattern: BULLISH single-wick (lower shadow only)");
      return 1; // BUY signal
   }
   
   // Check for bearish single-wick candle (only upper wick, negligible lower wick)
   bool isBearish = (c < o); // Bearish candle (close < open)
   bool hasSignificantUpperWick = (upperWick > thresholdPrice);
   bool hasNegligibleLowerWick = (lowerWick <= thresholdPrice);
   
   if(isBearish && hasSignificantUpperWick && hasNegligibleLowerWick)
   {
      LogMessage(LOG_INFO, "Pattern: BEARISH single-wick (upper shadow only)");
      return -1; // SELL signal
   }
   
   // No single-wick pattern detected
   LogMessage(LOG_INFO, "No single-wick pattern (both wicks present or no significant wick)");
   return 0;
}

//+------------------------------------------------------------------+
//| Execute trade based on order type                                 |
//+------------------------------------------------------------------+
void ExecuteTrade(ENUM_ORDER_TYPE orderType)
{
   // Check if position already exists for this order type
   if(HasOpenPosition(orderType))
   {
      string typeStr = (orderType == ORDER_TYPE_BUY) ? "BUY" : "SELL";
      LogMessage(LOG_WARNING, StringFormat("Position limit reached: %s position already exists", typeStr));
      return;
   }
   
   // Get current ATR value
   double atr = GetATRValue();
   if(atr <= 0)
   {
      LogMessage(LOG_ERROR, "Failed to get valid ATR value");
      return;
   }
   
   LogMessage(LOG_INFO, StringFormat("Current ATR: %.5f (%.2f pips)", atr, atr / g_pipSize));
   
   // Calculate SL and TP distances
   double slDistance = (atr * InpATRMultiplierSL) + (InpBufferPips * g_pipSize);
   double tpDistance = (atr * InpATRMultiplierTP) + (InpBufferPips * g_pipSize);
   
   LogMessage(LOG_INFO, StringFormat("SL Distance: %.5f (%.2f pips), TP Distance: %.5f (%.2f pips)",
              slDistance, slDistance / g_pipSize, tpDistance, tpDistance / g_pipSize));
   
   // Get current prices
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   
   if(ask == 0 || bid == 0)
   {
      LogMessage(LOG_ERROR, "Failed to get current prices");
      return;
   }
   
   // Calculate entry price, SL, and TP based on order type
   double entryPrice, sl, tp;
   string orderTypeStr;
   
   if(orderType == ORDER_TYPE_BUY)
   {
      entryPrice = ask;
      sl = NormalizeDouble(entryPrice - slDistance, _Digits);
      tp = NormalizeDouble(entryPrice + tpDistance, _Digits);
      orderTypeStr = "BUY";
   }
   else // ORDER_TYPE_SELL
   {
      entryPrice = bid;
      sl = NormalizeDouble(entryPrice + slDistance, _Digits);
      tp = NormalizeDouble(entryPrice - tpDistance, _Digits);
      orderTypeStr = "SELL";
   }
   
   LogMessage(LOG_INFO, StringFormat("Preparing %s order: Entry=%.5f, SL=%.5f, TP=%.5f, Lot=%.2f",
              orderTypeStr, entryPrice, sl, tp, InpLotSize));
   
   // Place the order with retry logic
   bool success = PlaceOrderWithRetry(orderType, InpLotSize, entryPrice, sl, tp);
   
   if(success)
   {
      LogMessage(LOG_INFO, StringFormat("SUCCESS: %s order opened successfully", orderTypeStr));
   }
   else
   {
      LogMessage(LOG_ERROR, StringFormat("FAILED: Could not open %s order", orderTypeStr));
   }
}

//+------------------------------------------------------------------+
//| Get current ATR value                                             |
//+------------------------------------------------------------------+
double GetATRValue()
{
   double atrBuffer[];
   ArraySetAsSeries(atrBuffer, true);
   
   if(CopyBuffer(g_atrHandle, 0, 0, 1, atrBuffer) <= 0)
   {
      LogMessage(LOG_ERROR, "Failed to copy ATR buffer");
      return 0.0;
   }
   
   return atrBuffer[0];
}

//+------------------------------------------------------------------+
//| Check if position already exists for given order type            |
//+------------------------------------------------------------------+
bool HasOpenPosition(ENUM_ORDER_TYPE orderType)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket <= 0)
         continue;
      
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      
      if(PositionGetInteger(POSITION_MAGIC) != InpMagicNumber)
         continue;
      
      ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      
      if((orderType == ORDER_TYPE_BUY && posType == POSITION_TYPE_BUY) ||
         (orderType == ORDER_TYPE_SELL && posType == POSITION_TYPE_SELL))
      {
         return true;
      }
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Place order with retry logic                                     |
//+------------------------------------------------------------------+
bool PlaceOrderWithRetry(ENUM_ORDER_TYPE orderType, double lots, double price, 
                         double sl, double tp, int maxRetries = 3)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};
   
   // Fill order request
   request.action = TRADE_ACTION_DEAL;
   request.symbol = _Symbol;
   request.volume = lots;
   request.type = orderType;
   request.price = price;
   request.sl = sl;
   request.tp = tp;
   request.deviation = InpSlippagePips;
   request.magic = InpMagicNumber;
   request.comment = "SingleWickEA";
   request.type_filling = ORDER_FILLING_FOK;
   
   // Try IOC filling if FOK fails
   bool tryIOC = true;
   
   for(int attempt = 1; attempt <= maxRetries; attempt++)
   {
      // Update price for each retry
      if(orderType == ORDER_TYPE_BUY)
         request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      else
         request.price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      
      bool sent = OrderSend(request, result);
      
      if(sent && result.retcode == TRADE_RETCODE_DONE)
      {
         LogMessage(LOG_INFO, StringFormat("Order placed successfully (Ticket: %I64u, Attempt: %d)",
                    result.order, attempt));
         return true;
      }
      else
      {
         // Try IOC filling on first failure if FOK was used
         if(attempt == 1 && tryIOC && request.type_filling == ORDER_FILLING_FOK)
         {
            LogMessage(LOG_WARNING, StringFormat("FOK filling failed (Code: %d), trying IOC", result.retcode));
            request.type_filling = ORDER_FILLING_IOC;
            maxRetries++; // Give one extra chance for IOC
            continue;
         }
         
         LogMessage(LOG_WARNING, StringFormat("Order failed (Code: %d, Attempt: %d/%d): %s",
                    result.retcode, attempt, maxRetries, result.comment));
         
         if(attempt < maxRetries)
         {
            Sleep(500); // Wait before retry
         }
      }
   }
   
   LogMessage(LOG_ERROR, StringFormat("Order placement failed after %d attempts", maxRetries));
   return false;
}

//+------------------------------------------------------------------+
//| Log message with timestamp and level filtering                   |
//+------------------------------------------------------------------+
void LogMessage(LOG_LEVEL level, string message)
{
   if(!InpDebugEnabled)
      return;
   
   if(level > InpLogLevel)
      return;
   
   string prefix = "";
   switch(level)
   {
      case LOG_ERROR:   prefix = "[ERROR]  "; break;
      case LOG_WARNING: prefix = "[WARNING]"; break;
      case LOG_INFO:    prefix = "[INFO]   "; break;
   }
   
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   string timestamp = StringFormat("%04d.%02d.%02d %02d:%02d:%02d",
                                    dt.year, dt.mon, dt.day, dt.hour, dt.min, dt.sec);
   
   Print(timestamp, " ", prefix, " ", message);
}

//+------------------------------------------------------------------+
//| Get deinitialization reason text                                  |
//+------------------------------------------------------------------+
string GetDeinitReasonText(int reason)
{
   switch(reason)
   {
      case REASON_PROGRAM:     return "Program stopped";
      case REASON_REMOVE:      return "EA removed from chart";
      case REASON_RECOMPILE:   return "EA recompiled";
      case REASON_CHARTCHANGE: return "Chart symbol/period changed";
      case REASON_CHARTCLOSE:  return "Chart closed";
      case REASON_PARAMETERS:  return "Input parameters changed";
      case REASON_ACCOUNT:     return "Account changed";
      case REASON_TEMPLATE:    return "Template applied";
      case REASON_INITFAILED:  return "Initialization failed";
      case REASON_CLOSE:       return "Terminal closed";
      default:                 return "Unknown reason";
   }
}

//+------------------------------------------------------------------+
