# Single Wick EA - MetaTrader 5 Expert Advisor

## Overview

A professional MetaTrader 5 Expert Advisor implementing a single-wick candlestick trading strategy with advanced session management and ATR-based risk controls. The EA identifies candles with exactly one shadow (upper OR lower wick, not both) and generates trading signals accordingly.

## Strategy Logic

### Single-Wick Detection

The EA analyzes each completed candle to detect single-wick patterns:

- **Bullish Single-Wick Candle** (BUY Signal):
  - Green/up candle (close > open)
  - Has a significant lower wick (shadow below the body)
  - Has a negligible or no upper wick
  - Indicates rejection of lower prices and potential upward movement

- **Bearish Single-Wick Candle** (SELL Signal):
  - Red/down candle (close < open)
  - Has a significant upper wick (shadow above the body)
  - Has a negligible or no lower wick
  - Indicates rejection of higher prices and potential downward movement

### Wick Classification

A wick is considered:
- **Significant**: Length exceeds the `InpWickThresholdPips` parameter
- **Negligible**: Length is at or below the `InpWickThresholdPips` parameter

Default threshold: 2.5 pips

## Features

### 1. Session Management

- **4 Fully Configurable Trading Sessions**
  - Each session can be independently enabled/disabled
  - Custom start and end times in HH:MM format (broker server time)
  - Handles sessions that cross midnight
  - Only executes trades during active session windows

- **Reverse Mode**
  - Optional per-session signal inversion
  - When enabled: BUY signals become SELL, SELL signals become BUY
  - Useful for counter-trend strategies or different market conditions

### 2. Position Management

- Maximum 1 BUY position + 1 SELL position simultaneously
- Position checks before opening new trades
- Prevents duplicate entries in the same direction
- Uses magic number to identify EA-managed positions

### 3. ATR-Based Risk Management

- **Dynamic Stop Loss and Take Profit**
  - Calculated using live ATR from configurable timeframe (default: M15)
  - SL Distance = (ATR × SL Multiplier) + Buffer
  - TP Distance = (ATR × TP Multiplier) + Buffer

- **Adaptive to Market Volatility**
  - Wider stops in volatile markets
  - Tighter stops in calm markets
  - Configurable multipliers and buffer

### 4. Signal Timing

- Signals checked only at the opening of new candles (default: M5)
- Uses NewBar detection logic to prevent mid-candle entries
- Analyzes the previous completed candle (index 1)
- No repainting or look-ahead bias

### 5. Comprehensive Logging

- Timestamped log entries with broker time
- Three log levels: ERROR, WARNING, INFO
- Logs include:
  - Trade signals and candle analysis
  - Entry/exit prices, SL, TP levels
  - Position management decisions
  - Order placement results and retries
  - Session activity

## Input Parameters

### Trading Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpLotSize` | 0.01 | Position size in lots |
| `InpMagicNumber` | 123456 | Unique identifier for EA positions |
| `InpSlippagePips` | 3 | Maximum allowed slippage in pips |

### Timeframes

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpEntryTimeframe` | M5 | Timeframe for signal detection |
| `InpATRTimeframe` | M15 | Timeframe for ATR calculation |

### ATR Risk Management

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpATRPeriod` | 14 | ATR indicator period |
| `InpATRMultiplierSL` | 1.5 | ATR multiplier for stop loss |
| `InpATRMultiplierTP` | 1.5 | ATR multiplier for take profit |
| `InpBufferPips` | 5.0 | Additional buffer distance in pips |

### Single Wick Detection

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpWickThresholdPips` | 2.5 | Wick size threshold - below this is negligible |

### Session Configuration

Each of 4 sessions has the following parameters:

| Parameter Pattern | Example | Description |
|-------------------|---------|-------------|
| `InpSessionXEnabled` | true/false | Enable or disable the session |
| `InpSessionXStart` | "00:00" | Session start time in HH:MM format |
| `InpSessionXEnd` | "06:00" | Session end time in HH:MM format |
| `InpSessionXReverse` | true/false | Reverse signals during this session |

**Default Session Times:**
- Session 1: 00:00 - 06:00 (Enabled, No Reverse)
- Session 2: 08:00 - 12:00 (Enabled, No Reverse)
- Session 3: 13:00 - 17:00 (Enabled, No Reverse)
- Session 4: 20:00 - 23:59 (Disabled)

### Debugging

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpDebugEnabled` | true | Enable/disable logging |
| `InpLogLevel` | 2 (INFO) | 0=ERROR, 1=WARNING, 2=INFO |

## Installation

### Method 1: Via MetaEditor

1. Open MetaTrader 5
2. Press F4 to open MetaEditor
3. In MetaEditor, go to File → Open Data Folder
4. Navigate to `MQL5\Experts\`
5. Copy `SingleWickEA.mq5` to this folder
6. In MetaEditor, compile the EA (F7)
7. The EA will appear in MT5 Navigator under Expert Advisors

### Method 2: Direct Copy

1. Copy `SingleWickEA.mq5` to your MT5 data folder:
   - Windows: `C:\Users\[YourName]\AppData\Roaming\MetaQuotes\Terminal\[BrokerID]\MQL5\Experts\`
   - Mac: `~/Library/Application Support/MetaQuotes/Terminal/[BrokerID]/MQL5/Experts/`
2. Restart MT5 or refresh Navigator (right-click → Refresh)
3. Compile if needed

## Usage

### Basic Setup

1. Open a chart for your desired symbol (e.g., XAUUSD)
2. Drag the EA from Navigator onto the chart
3. Configure input parameters:
   - Set your desired lot size
   - Adjust ATR multipliers for your risk tolerance
   - Configure trading session times (use your broker's server time)
   - Enable/disable sessions as needed
4. Enable AutoTrading (F7 or the AutoTrading button)
5. Click OK to start the EA

### Recommended Settings for XAUUSD

```
Lot Size: 0.01 (adjust based on account size)
Entry Timeframe: M5
ATR Timeframe: M15
ATR Period: 14
ATR SL Multiplier: 1.5 - 2.0
ATR TP Multiplier: 1.5 - 2.5
Buffer Pips: 5.0 - 10.0
Wick Threshold: 2.5 - 3.0 pips
```

### Session Configuration Tips

1. **Use Broker Server Time**: All session times are in broker server time (check MT5 Market Watch)
2. **Avoid Low Liquidity Periods**: Disable sessions during major news or market open/close
3. **Test Reverse Mode**: Some sessions may benefit from reversed signals
4. **Allow Overlap**: Sessions can overlap - the EA uses the first matching session

### Risk Management

- Always test on a demo account first
- Start with minimum lot sizes
- Use appropriate ATR multipliers for your risk tolerance
- Monitor drawdown and adjust parameters accordingly
- Consider market conditions when enabling sessions

## Trading Workflow

1. **New Bar Detection**: EA waits for a new bar on the entry timeframe (M5)
2. **Session Check**: Verifies current time is within an active trading session
3. **Candle Analysis**: Analyzes the previous completed candle for single-wick pattern
4. **Signal Generation**: Generates BUY (bullish) or SELL (bearish) signal
5. **Signal Modification**: Applies reverse mode if active for current session
6. **Position Check**: Verifies no existing position in the same direction
7. **ATR Calculation**: Retrieves current ATR value from M15 timeframe
8. **Risk Calculation**: Calculates SL and TP distances using ATR
9. **Order Placement**: Places market order with calculated SL/TP
10. **Logging**: Records all decisions and actions to the log

## Error Handling

The EA includes robust error handling:

- **Order Placement Retries**: Up to 3 attempts with 500ms delays
- **Filling Type Fallback**: Tries FOK first, then IOC if FOK fails
- **Price Updates**: Refreshes prices on each retry attempt
- **ATR Validation**: Checks for valid ATR values before trading
- **Session Validation**: Validates time format during initialization
- **Position Verification**: Confirms position counts before opening trades

## Log Interpretation

### Log Levels

- **[ERROR]**: Critical issues requiring attention (failed orders, invalid data)
- **[WARNING]**: Important notices (position limits, order retries, filling changes)
- **[INFO]**: Normal operation logs (signals, sessions, trade details)

### Sample Log Output

```
2024.01.06 08:05:00 [INFO]    ========== New Bar Detected ==========
2024.01.06 08:05:00 [INFO]    Active Session: 2, Reverse Mode: OFF
2024.01.06 08:05:00 [INFO]    Candle Analysis: O=2045.50 H=2046.20 L=2043.80 C=2045.90
2024.01.06 08:05:00 [INFO]    Upper Wick=0.30 (3.0 pips), Lower Wick=1.70 (17.0 pips)
2024.01.06 08:05:00 [INFO]    Threshold: 2.5 pips
2024.01.06 08:05:00 [INFO]    Pattern: BULLISH single-wick (lower shadow only)
2024.01.06 08:05:00 [INFO]    Single-wick candle detected: BULLISH (BUY)
2024.01.06 08:05:00 [INFO]    Current ATR: 2.45 (24.5 pips)
2024.01.06 08:05:00 [INFO]    SL Distance: 4.18 (41.8 pips), TP Distance: 4.18 (41.8 pips)
2024.01.06 08:05:00 [INFO]    Preparing BUY order: Entry=2046.00, SL=2041.82, TP=2050.18, Lot=0.01
2024.01.06 08:05:01 [INFO]    Order placed successfully (Ticket: 123456789, Attempt: 1)
2024.01.06 08:05:01 [INFO]    SUCCESS: BUY order opened successfully
```

## Troubleshooting

### EA Not Trading

1. Check AutoTrading is enabled (F7)
2. Verify you're within a configured trading session
3. Check log for "Outside trading session" messages
4. Ensure no existing position in the signal direction
5. Verify sufficient account balance and margin

### Order Placement Failures

1. Check broker allows algorithmic trading
2. Verify minimum lot size and lot step for the symbol
3. Check for sufficient margin
4. Review slippage settings
5. Check log for specific error codes

### No Signals Detected

1. Verify wick threshold is appropriate for the symbol
2. Check that candles have clear single-wick patterns
3. Enable INFO logging to see candle analysis details
4. Consider lowering the wick threshold
5. Ensure entry timeframe has sufficient volatility

### Unexpected Signal Reversal

1. Check if reverse mode is enabled for the current session
2. Verify session configuration in the inputs
3. Review log for "Signal REVERSED" messages
4. Confirm session times match your broker's server time

## Performance Considerations

- **CPU Usage**: Minimal - only processes on new bar formation
- **Memory**: Low - uses single ATR indicator handle
- **Network**: Standard - only during order placement
- **Latency**: Dependent on broker execution speed

## Broker Compatibility

The EA is designed to work with any MT5 broker, but note:

- Different brokers may have different filling policies (FOK, IOC)
- Server time zones vary by broker
- Symbol specifications (digits, pip size) are auto-detected
- Minimum lot sizes and steps vary by broker

## Backtesting

### Strategy Tester Setup

1. Open Strategy Tester (Ctrl+R)
2. Select Expert Advisor: SingleWickEA
3. Set Symbol: XAUUSD (or your preferred symbol)
4. Choose Period: M5
5. Select date range (recommend at least 3-6 months)
6. Set Model: Every tick (most accurate)
7. Configure inputs as desired
8. Run backtest

### Optimization Tips

- Optimize ATR multipliers first
- Test different session combinations
- Try varying wick thresholds
- Compare reverse mode vs normal mode
- Consider seasonal market patterns

## Disclaimer

This EA is provided for educational and research purposes. Trading involves substantial risk of loss. Past performance does not guarantee future results. Always test thoroughly on a demo account before live trading. Use appropriate risk management and never risk more than you can afford to lose.

## Version History

### v1.00 (Initial Release)
- Single-wick candle detection
- 4 configurable trading sessions
- Session-based reverse mode
- ATR-based SL/TP calculation
- Position management (max 1 buy + 1 sell)
- New bar detection (no mid-candle entries)
- Comprehensive logging system
- Order retry logic with filling type fallback
- Multi-broker compatibility

## Technical Details

- **Language**: MQL5
- **Compilation**: MetaEditor 5
- **Minimum MT5 Build**: 2800+
- **License**: Open source
- **Support**: See repository for updates

## Contact & Support

For questions, bug reports, or feature requests, please refer to the repository documentation.

---

**Remember**: Always test on demo first, use proper risk management, and understand the strategy before live trading.
