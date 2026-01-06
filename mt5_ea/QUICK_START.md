# Quick Start Guide - Single Wick EA

Get up and running with the Single Wick EA in 5 minutes.

## Step 1: Installation (2 minutes)

### Option A: Via MetaEditor (Recommended)

1. Open MetaTrader 5
2. Press `F4` to open MetaEditor
3. Click **File → Open Data Folder**
4. Navigate to `MQL5\Experts\`
5. Copy `SingleWickEA.mq5` into this folder
6. In MetaEditor, press `F7` to compile
7. Close MetaEditor

### Option B: Direct Copy

1. Locate your MT5 data folder:
   - **Windows**: `C:\Users\[YourName]\AppData\Roaming\MetaQuotes\Terminal\[InstanceID]\MQL5\Experts\`
   - **Mac**: `~/Library/Application Support/MetaQuotes/Terminal/[InstanceID]/MQL5/Experts/`
2. Copy `SingleWickEA.mq5` to this folder
3. Restart MT5

## Step 2: First Setup (1 minute)

1. Open an **XAUUSD** chart (or your preferred symbol)
2. Set chart timeframe to **M5**
3. In **Navigator** (Ctrl+N), expand **Expert Advisors**
4. **Drag** `SingleWickEA` onto the chart
5. A settings window will appear

## Step 3: Basic Configuration (2 minutes)

For your first test, use these **conservative settings**:

### In the EA Settings Window:

**Trading Parameters:**
```
Lot Size: 0.01
Magic Number: 123456
Slippage (pips): 5
```

**Timeframes:**
```
Entry Timeframe: PERIOD_M5
ATR Timeframe: PERIOD_M15
```

**ATR Risk Management:**
```
ATR Period: 14
ATR Multiplier SL: 1.5
ATR Multiplier TP: 2.0
Buffer (pips): 8.0
```

**Single Wick Detection:**
```
Wick Threshold (pips): 2.5
```

**Session 1 (Asian):**
```
Enabled: false
```

**Session 2 (London):**
```
Enabled: true
Start: 08:00
End: 13:00
Reverse: false
```

**Session 3 (New York):**
```
Enabled: true
Start: 14:00
End: 19:00
Reverse: false
```

**Session 4:**
```
Enabled: false
```

**Debugging:**
```
Debug Enabled: true
Log Level: 2
```

Click **OK** to start the EA.

## Step 4: Enable AutoTrading

1. Click the **AutoTrading** button in MT5 toolbar (or press `F7`)
2. The button should turn **green**
3. You should see a **smiley face** in the top-right corner of your chart

## Step 5: Verify It's Working

### Check the Logs

1. Open **Experts** tab at the bottom of MT5
2. You should see initialization messages like:
   ```
   2024.01.06 12:00:00 [INFO] ===== Single Wick EA Initialized =====
   2024.01.06 12:00:00 [INFO] Symbol: XAUUSD, Lot Size: 0.01, Magic: 123456
   ```

### Wait for a Signal

The EA will:
- Wait for a new M5 candle
- Check if you're in a trading session
- Analyze the previous candle
- Log what it finds

You should see logs like:
```
[INFO] ========== New Bar Detected ==========
[INFO] Active Session: 2, Reverse Mode: OFF
[INFO] Candle Analysis: O=2045.50 H=2046.20 L=2043.80 C=2045.90
[INFO] Upper Wick=0.30 (3.0 pips), Lower Wick=1.70 (17.0 pips)
[INFO] Pattern: BULLISH single-wick (lower shadow only)
```

## What Happens Next?

### If a Valid Signal is Found:

1. EA checks if a position already exists
2. Calculates ATR-based SL and TP
3. Places a market order
4. Logs the trade details

### You'll See:

```
[INFO] Preparing BUY order: Entry=2046.00, SL=2041.82, TP=2050.18, Lot=0.01
[INFO] Order placed successfully (Ticket: 123456789)
[INFO] SUCCESS: BUY order opened successfully
```

### If No Signal:

```
[INFO] No single-wick candle detected
```

This is normal - the EA is selective and waits for the right pattern.

## Common First-Time Issues

### Issue: "EA is not allowed to trade"

**Solution:**
- Go to **Tools → Options → Expert Advisors**
- Check ✓ **Allow algorithmic trading**
- Check ✓ **Allow DLL imports** (if using external libraries)
- Restart MT5

### Issue: "Not enough money"

**Solution:**
- Reduce lot size (try 0.01)
- Check margin requirements
- Ensure sufficient account balance

### Issue: "No trades happening"

**Possible Reasons:**
1. **Outside trading session** - Check log for "Outside trading session"
2. **No single-wick pattern** - EA is waiting for the right setup
3. **Position already exists** - Check if you have an open trade
4. **Weekend** - Markets are closed

**What to Check:**
- Current broker time vs session times
- Enable DEBUG logging to see what EA is analyzing
- Wait for several candles (be patient)

### Issue: "Cannot open chart template"

**Solution:**
- Ignore this if EA is running
- It's a harmless MT5 quirk
- Check for the smiley face on the chart

## Understanding the Display

### Chart Indicators:

- **Smiley Face** = EA is active and running
- **Expert Name** in top corner
- Check **Experts tab** for detailed logs

### Position Info:

- Open **Trade** tab to see active positions
- Shows Entry, SL, TP, Current P/L
- Managed positions show Comment: "SingleWickEA"

## Next Steps

### Day 1-3: Observe

- Watch how the EA detects patterns
- Read the logs to understand decisions
- Note session activity

### Day 4-7: Analyze

- Check win rate
- Review SL/TP hit rates
- Identify best/worst sessions

### Week 2+: Optimize (Optional)

- Adjust ATR multipliers if needed
- Fine-tune session times
- Experiment with wick threshold
- Try reverse mode in ranging markets

## Quick Reference Card

### Important Hotkeys

| Key | Action |
|-----|--------|
| F4 | Open MetaEditor |
| F7 | Compile EA / Toggle AutoTrading |
| Ctrl+N | Open Navigator |
| Ctrl+R | Open Strategy Tester |

### Essential Checks

- [ ] AutoTrading enabled (green button)
- [ ] Smiley face visible on chart
- [ ] Logs showing in Experts tab
- [ ] Within configured session times
- [ ] Sufficient account balance
- [ ] Correct symbol (XAUUSD)
- [ ] M5 timeframe selected

### Default Session Times (Server Time)

Adjust based on your broker's server time:

- **Session 2 (London)**: 08:00 - 13:00
- **Session 3 (New York)**: 14:00 - 19:00

### Key Log Messages

✅ **Good Signs:**
```
"New Bar Detected"
"Active Session"
"Pattern: BULLISH/BEARISH single-wick"
"Order placed successfully"
```

⚠️ **Normal Operations:**
```
"Outside trading session"
"No single-wick candle detected"
"Position limit reached"
```

❌ **Need Attention:**
```
"Failed to get ATR"
"Order placement failed"
"Not enough money"
"Invalid stops"
```

## Safety Tips

1. **Always start on DEMO** account first
2. **Use minimum lot size** (0.01) initially
3. **Set broker-appropriate session times**
4. **Monitor for first week** daily
5. **Check logs** for any errors
6. **Test during low-risk periods** first

## Getting Help

### Information Sources

1. **Logs** - Experts tab shows everything
2. **README.md** - Full documentation
3. **CONFIGURATION_EXAMPLES.md** - Pre-built setups
4. **Journal** - Tools → History Center

### Before Asking for Help

Provide:
1. Your EA input settings
2. Copy of recent logs (last 50 lines)
3. Symbol and broker name
4. What you expected vs what happened
5. Screenshot of chart with EA

## Testing Checklist

Before going live:

- [ ] Tested on demo for at least 2 weeks
- [ ] Positive or break-even results
- [ ] Understand why losses occurred
- [ ] Comfortable with max drawdown
- [ ] Verified session times are correct
- [ ] Tested during different market conditions
- [ ] Read and understood all documentation
- [ ] Know how to stop EA immediately
- [ ] Have a risk management plan

## Emergency Stop

**To Stop Trading Immediately:**

1. Press `F7` to disable AutoTrading (button turns gray)
2. Remove EA from chart (right-click chart → Expert Advisors → Remove)
3. Close any open positions manually if needed

**EA will:**
- Stop opening new trades
- NOT close existing positions automatically
- You must manage open positions yourself

## Final Checklist

✅ **I have:**
- [ ] Installed the EA correctly
- [ ] Configured basic settings
- [ ] Enabled AutoTrading
- [ ] Verified it's running (logs visible)
- [ ] Tested on DEMO account
- [ ] Understood the risk
- [ ] Read this quick start guide
- [ ] Know how to stop the EA

## You're Ready!

The EA is now monitoring the market for single-wick patterns. It will:
- Only trade during your configured sessions
- Manage risk with ATR-based stops
- Never exceed 1 BUY + 1 SELL at a time
- Log all decisions for transparency

**Good luck, and trade responsibly!** 🚀

---

*For advanced configuration, see CONFIGURATION_EXAMPLES.md*  
*For full details, see README.md*
