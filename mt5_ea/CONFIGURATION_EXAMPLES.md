# Configuration Examples for Single Wick EA

This document provides pre-configured setups for different trading styles and market conditions.

## Table of Contents

1. [Conservative Trader Setup](#conservative-trader-setup)
2. [Aggressive Trader Setup](#aggressive-trader-setup)
3. [Asian Session Focus](#asian-session-focus)
4. [London Session Focus](#london-session-focus)
5. [New York Session Focus](#new-york-session-focus)
6. [24-Hour Trading](#24-hour-trading)
7. [Reverse Mode Strategy](#reverse-mode-strategy)
8. [Low Volatility Setup](#low-volatility-setup)
9. [High Volatility Setup](#high-volatility-setup)

---

## Conservative Trader Setup

**Goal**: Minimize risk with wider stops and selective session trading

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 5

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 2.0
ATR Multiplier TP: 2.5
Buffer (pips): 10.0

=== Single Wick Detection ===
Wick Threshold: 3.0 pips

=== Sessions ===
Session 1: DISABLED
Session 2: 08:00-12:00, Reverse: OFF (London Morning)
Session 3: 13:00-17:00, Reverse: OFF (NY Open)
Session 4: DISABLED

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**: 
- Wider ATR multipliers provide more breathing room
- Only trades during liquid sessions
- Higher wick threshold filters weak signals

---

## Aggressive Trader Setup

**Goal**: Maximize opportunities with tighter risk parameters

```
=== Trading Parameters ===
Lot Size: 0.02
Magic Number: 123456
Slippage (pips): 3

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 1.2
ATR Multiplier TP: 1.5
Buffer (pips): 3.0

=== Single Wick Detection ===
Wick Threshold: 2.0 pips

=== Sessions ===
Session 1: 00:00-06:00, Reverse: OFF
Session 2: 08:00-12:00, Reverse: OFF
Session 3: 13:00-17:00, Reverse: OFF
Session 4: 20:00-23:59, Reverse: OFF

=== Debugging ===
Debug Enabled: true
Log Level: 1 (WARNING)
```

**Notes**:
- Tighter stops and targets for quick scalps
- All sessions enabled for maximum exposure
- Lower wick threshold captures more signals
- Higher lot size (adjust based on account)

---

## Asian Session Focus

**Goal**: Trade during Asian market hours (low volatility, range-bound)

**Broker Server Time: GMT+2 (adjust based on your broker)**

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 3

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 1.3
ATR Multiplier TP: 1.3
Buffer (pips): 5.0

=== Single Wick Detection ===
Wick Threshold: 2.5 pips

=== Sessions ===
Session 1: 01:00-08:00, Reverse: OFF (Asian Session)
Session 2: DISABLED
Session 3: DISABLED
Session 4: DISABLED

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**:
- Tighter SL/TP for range-bound markets
- Equal SL and TP for symmetric risk/reward
- Single session focus reduces complexity

---

## London Session Focus

**Goal**: Capture volatility during London market hours

**Broker Server Time: GMT+2**

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 5

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 1.8
ATR Multiplier TP: 2.2
Buffer (pips): 8.0

=== Single Wick Detection ===
Wick Threshold: 3.0 pips

=== Sessions ===
Session 1: DISABLED
Session 2: 09:00-13:00, Reverse: OFF (London Open)
Session 3: DISABLED
Session 4: DISABLED

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**:
- Wider stops for increased volatility
- Higher TP multiplier targets bigger moves
- Increased buffer and slippage tolerance

---

## New York Session Focus

**Goal**: Trade during US market hours

**Broker Server Time: GMT+2**

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 5

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 1.7
ATR Multiplier TP: 2.0
Buffer (pips): 7.0

=== Single Wick Detection ===
Wick Threshold: 3.0 pips

=== Sessions ===
Session 1: DISABLED
Session 2: DISABLED
Session 3: 14:30-20:00, Reverse: OFF (NY Session)
Session 4: DISABLED

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**:
- Captures NY open and afternoon trading
- Moderate risk parameters
- Good for strong trending moves

---

## 24-Hour Trading

**Goal**: Trade around the clock across all sessions

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 5

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 1.5
ATR Multiplier TP: 1.8
Buffer (pips): 6.0

=== Single Wick Detection ===
Wick Threshold: 2.5 pips

=== Sessions ===
Session 1: 00:00-06:00, Reverse: OFF (Asian)
Session 2: 08:00-13:00, Reverse: OFF (London)
Session 3: 14:00-19:00, Reverse: OFF (New York)
Session 4: 20:00-23:59, Reverse: OFF (Late US)

=== Debugging ===
Debug Enabled: true
Log Level: 1 (WARNING)
```

**Notes**:
- Maximum market exposure
- Balanced risk parameters for all conditions
- Lower log level to reduce clutter
- Monitor closely for overtrading

---

## Reverse Mode Strategy

**Goal**: Counter-trend trading with signal inversion

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 3

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 2.0
ATR Multiplier TP: 1.5
Buffer (pips): 8.0

=== Single Wick Detection ===
Wick Threshold: 2.5 pips

=== Sessions ===
Session 1: DISABLED
Session 2: 08:00-13:00, Reverse: ON (London)
Session 3: 14:00-19:00, Reverse: ON (NY)
Session 4: DISABLED

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**:
- Reverse mode inverts all signals
- Wider SL, tighter TP for counter-trend
- Use during ranging/choppy markets
- Test thoroughly before live use

---

## Low Volatility Setup

**Goal**: Optimized for calm, low-movement markets

```
=== Trading Parameters ===
Lot Size: 0.02
Magic Number: 123456
Slippage (pips): 3

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 14
ATR Multiplier SL: 1.2
ATR Multiplier TP: 1.2
Buffer (pips): 3.0

=== Single Wick Detection ===
Wick Threshold: 1.5 pips

=== Sessions ===
Session 1: 01:00-07:00, Reverse: OFF
Session 2: DISABLED
Session 3: DISABLED
Session 4: 21:00-23:59, Reverse: OFF

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**:
- Very tight stops for small ranges
- Lower wick threshold captures subtle patterns
- Higher lot size compensates for smaller moves
- Focus on quiet sessions

---

## High Volatility Setup

**Goal**: Adapted for fast-moving, volatile markets

```
=== Trading Parameters ===
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 10

=== Timeframes ===
Entry Timeframe: M5
ATR Timeframe: M15

=== ATR Risk Management ===
ATR Period: 10
ATR Multiplier SL: 2.5
ATR Multiplier TP: 3.0
Buffer (pips): 15.0

=== Single Wick Detection ===
Wick Threshold: 4.0 pips

=== Sessions ===
Session 1: DISABLED
Session 2: 08:00-13:00, Reverse: OFF (London)
Session 3: 13:30-18:00, Reverse: OFF (NY Open)
Session 4: DISABLED

=== Debugging ===
Debug Enabled: true
Log Level: 2 (INFO)
```

**Notes**:
- Wide stops to avoid premature stop-outs
- Shorter ATR period responds faster to volatility
- High slippage tolerance
- Higher wick threshold filters noise
- Targets bigger moves with higher TP multiplier

---

## Session Time Reference

**Common Broker Server Times** (adjust based on your broker):

### GMT+2 (Common European Brokers)
- **Asian Session**: 01:00 - 08:00
- **London Session**: 09:00 - 17:00
- **New York Session**: 14:30 - 21:00
- **Late US / Early Asian**: 21:00 - 01:00

### GMT+0 (UK Brokers)
- **Asian Session**: 23:00 (prev day) - 06:00
- **London Session**: 07:00 - 15:00
- **New York Session**: 12:30 - 19:00
- **Late US / Early Asian**: 19:00 - 23:00

### GMT+3 (Some Eastern European Brokers)
- **Asian Session**: 02:00 - 09:00
- **London Session**: 10:00 - 18:00
- **New York Session**: 15:30 - 22:00
- **Late US / Early Asian**: 22:00 - 02:00

**How to Find Your Broker's Server Time**:
1. Open MT5
2. View → Market Watch
3. Right-click any symbol → Specification
4. Check "Time" or look at current chart time vs your local time

---

## Testing Recommendations

### Before Live Trading

1. **Demo Test** (2-4 weeks minimum)
   - Start with conservative setup
   - Monitor daily performance
   - Check log files for errors
   - Verify session times are correct

2. **Optimization** (if needed)
   - Use Strategy Tester
   - Optimize one parameter at a time
   - Don't over-optimize (curve fitting risk)
   - Validate on out-of-sample data

3. **Live Start** (when ready)
   - Begin with minimum lot size
   - Use conservative setup initially
   - Monitor for 1-2 weeks
   - Gradually increase size if successful

### Parameter Adjustment Guidelines

**If too many losing trades**:
- Increase wick threshold (filter weaker signals)
- Widen ATR multipliers (more breathing room)
- Disable problematic sessions
- Increase buffer distance

**If too few trades**:
- Decrease wick threshold
- Enable more sessions
- Lower ATR multipliers
- Decrease buffer distance

**If hitting stops too often**:
- Increase ATR SL multiplier
- Increase buffer distance
- Check for high slippage periods
- Consider wider stops during volatile hours

**If missing profit targets**:
- Increase ATR TP multiplier
- Check if sessions align with trend periods
- Consider trailing stop (future enhancement)

---

## Risk Management Tips

1. **Never risk more than 1-2% per trade**
   - Adjust lot size based on account balance
   - Consider SL distance when sizing

2. **Account for correlation**
   - EA can have 1 BUY + 1 SELL simultaneously
   - Hedged position = 2x exposure in volatile moves

3. **Monitor drawdown**
   - Set maximum acceptable drawdown
   - Stop EA if threshold reached
   - Analyze what went wrong

4. **Use appropriate leverage**
   - Higher leverage = higher risk
   - Ensure sufficient margin for both positions

5. **Regular performance review**
   - Weekly win rate analysis
   - Average risk/reward per trade
   - Best/worst performing sessions
   - Adjust strategy accordingly

---

## Advanced Configurations

### Mixed Strategy (Normal + Reverse)

Use different modes for different sessions:

```
Session 1: DISABLED
Session 2: 08:00-12:00, Reverse: OFF (London trend following)
Session 3: 12:00-14:00, Reverse: ON (Lunch hour mean reversion)
Session 4: 14:00-18:00, Reverse: OFF (NY trend following)
```

### Asymmetric Risk/Reward

More aggressive profit targets:

```
ATR Multiplier SL: 1.5
ATR Multiplier TP: 3.0
```

### News Avoidance

Disable sessions during major news:
- Check economic calendar
- Disable EA 15 minutes before major news
- Re-enable after market settles (30-60 minutes)

---

## Troubleshooting Common Issues

### Issue: No trades despite signals in log

**Solution**:
- Check position already exists
- Verify sufficient margin
- Check broker trading hours
- Ensure AutoTrading enabled

### Issue: Stops too tight, hitting immediately

**Solution**:
- Increase ATR SL multiplier
- Increase buffer distance
- Check spread isn't too wide
- Consider higher timeframe for ATR

### Issue: Takes profit rarely hit

**Solution**:
- Decrease ATR TP multiplier
- Check if market conditions changed
- Consider trailing stop implementation
- Review session selection

### Issue: Too many trades, overtrading

**Solution**:
- Increase wick threshold
- Disable some sessions
- Increase entry timeframe to M15
- Add additional filters (future)

---

## Conclusion

Start with a conservative setup, test thoroughly, and adjust based on your:
- Risk tolerance
- Account size
- Broker conditions
- Market conditions
- Trading goals

Always prioritize capital preservation over profit maximization.

**Remember**: Past performance does not guarantee future results. Trade responsibly.
