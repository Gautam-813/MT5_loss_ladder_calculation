# XAUUSD Trading Tools Suite

A comprehensive collection of professional trading tools for XAUUSD (Gold) trading, including risk modeling and automated trading capabilities.

## 📦 What's Included

This repository contains two professional trading tools:

### 1. XAUUSD Ladder Calculator (Streamlit App)
A sophisticated risk modeling and analysis tool for ladder trading strategies.

### 2. Single Wick EA (MetaTrader 5 Expert Advisor)
A professional algorithmic trading system implementing single-wick candlestick patterns with advanced risk management.

---

## 🎯 Tool 1: XAUUSD Ladder Calculator

### Overview
A Python Streamlit application for modeling XAUUSD ladder strategies, calculating risk metrics, breakeven points, and profit targets.

### Features
- **Custom Ladder Definition**: Define multiple blocks with lot sizes, trade counts, and spacing
- **Risk Analysis**: Calculate total loss, VWAP, breakeven price, and floating P&L
- **Profit Targets**: Configure absolute or per-lot profit targets
- **Visual Analysis**: Interactive P&L vs price charts
- **Export Capability**: Download trade tables as CSV

### Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Run the application
streamlit run app.py
```

The app will open in your browser at `http://localhost:8501`

### Usage
1. Select trade side (BUY/SELL)
2. Enter starting and worst-case prices
3. Define ladder structure (format: `Lot:Trades:Spacing`)
4. Set profit targets (optional)
5. Click "Generate / Update Results"

### Example Ladder Format
```
0.01:5:1
0.02:5:1
0.03:5:1
```
This creates:
- 5 trades of 0.01 lots, spaced 1 point apart
- Then 5 trades of 0.02 lots, spaced 1 point apart
- Then 5 trades of 0.03 lots, spaced 1 point apart

### Technologies
- **Python 3**
- **Streamlit** - Web interface
- **NumPy** - Numerical calculations
- **Pandas** - Data manipulation
- **Math** - Price calculations

---

## 🤖 Tool 2: Single Wick EA (MetaTrader 5)

### Overview
A professional Expert Advisor implementing a single-wick candlestick trading strategy with:
- ATR-based dynamic risk management
- 4 configurable trading sessions
- Session-specific signal reversal
- Comprehensive logging and error handling

### Strategy Logic

**Single-Wick Pattern Detection**:
- **Bullish Signal**: Candle with lower shadow only (upper wick negligible) → BUY
- **Bearish Signal**: Candle with upper shadow only (lower wick negligible) → SELL

**Risk Management**:
- Stop Loss = (ATR × Multiplier) + Buffer
- Take Profit = (ATR × Multiplier) + Buffer
- Adapts to market volatility automatically

**Position Management**:
- Maximum 1 BUY + 1 SELL position simultaneously
- New signals only on new candle formation (M5 default)
- No mid-candle entries

### Quick Start

1. **Installation**:
   - Copy `mt5_ea/SingleWickEA.mq5` to your MT5 `Experts` folder
   - Compile in MetaEditor (F7)

2. **Setup**:
   - Open XAUUSD chart (M5 timeframe)
   - Drag EA onto chart
   - Configure parameters (see Quick Start Guide)
   - Enable AutoTrading (F7)

3. **First Run**:
   - Start with 0.01 lot size on demo account
   - Enable DEBUG logging
   - Monitor for 2-4 weeks before live use

### Documentation

The `mt5_ea/` folder contains comprehensive documentation:

- **📘 [QUICK_START.md](mt5_ea/QUICK_START.md)** - Get running in 5 minutes
- **📗 [README.md](mt5_ea/README.md)** - Complete EA documentation
- **📙 [CONFIGURATION_EXAMPLES.md](mt5_ea/CONFIGURATION_EXAMPLES.md)** - 9 pre-configured setups
- **📕 [PROJECT_OVERVIEW.md](mt5_ea/PROJECT_OVERVIEW.md)** - Technical details and architecture

### Key Features

✅ **Single-Wick Detection** - Identifies clear directional rejection candles  
✅ **4 Trading Sessions** - Fully configurable time windows  
✅ **Reverse Mode** - Per-session signal inversion for counter-trend trading  
✅ **ATR-Based SL/TP** - Dynamic risk management adapting to volatility  
✅ **Position Limits** - Max 1 buy + 1 sell simultaneously  
✅ **New Bar Logic** - No mid-candle entries, no repainting  
✅ **Comprehensive Logging** - 3-level logging system with timestamps  
✅ **Error Handling** - Retry logic with multiple filling types  
✅ **Multi-Broker Compatible** - No hardcoded broker-specific settings  

### Configuration Example

```
Trading Parameters:
  - Lot Size: 0.01
  - Magic Number: 123456
  - Slippage: 3 pips

Risk Management:
  - ATR Period: 14 (on M15)
  - ATR SL Multiplier: 1.5
  - ATR TP Multiplier: 2.0
  - Buffer: 5 pips

Sessions:
  - Session 1: 00:00-06:00 (Asian)
  - Session 2: 08:00-13:00 (London)
  - Session 3: 14:00-19:00 (New York)
  - Session 4: Disabled
```

### Technologies
- **MQL5** - MetaTrader 5 programming language
- **710 lines** of professional-grade code
- **Zero external dependencies** - uses built-in MT5 functions only

---

## 📁 Repository Structure

```
.
├── app.py                          # Streamlit ladder calculator (502 lines)
├── requirements.txt                # Python dependencies
├── README.md                       # This file
├── .gitignore                      # Git ignore patterns
│
└── mt5_ea/                         # MetaTrader 5 Expert Advisor
    ├── SingleWickEA.mq5           # EA source code (710 lines)
    ├── README.md                  # Complete EA documentation
    ├── QUICK_START.md             # 5-minute setup guide
    ├── CONFIGURATION_EXAMPLES.md  # Pre-configured setups
    └── PROJECT_OVERVIEW.md        # Technical architecture
```

---

## 🚀 Getting Started

### For Risk Modeling (Streamlit App)

```bash
# Clone the repository
git clone <repository-url>
cd <repository-name>

# Install Python dependencies
pip install -r requirements.txt

# Run the Streamlit app
streamlit run app.py
```

### For Automated Trading (MT5 EA)

```bash
# Navigate to the MT5 EA folder
cd mt5_ea

# Read the quick start guide
cat QUICK_START.md

# Copy SingleWickEA.mq5 to MT5 Experts folder
# Compile in MetaEditor
# Configure and test on demo account
```

**Important**: Always test the EA thoroughly on a demo account before any live trading.

---

## 📊 Use Cases

### Ladder Calculator
- **Risk Assessment**: Model potential losses before entering ladder trades
- **Breakeven Analysis**: Calculate price levels needed to recover from drawdown
- **Profit Planning**: Set realistic profit targets based on position size
- **Strategy Optimization**: Test different ladder configurations offline

### Single Wick EA
- **Automated Trading**: Execute single-wick strategy 24/5 without manual intervention
- **Session Trading**: Focus on specific market hours (London, New York, Asian)
- **Risk Management**: Consistent ATR-based position sizing and stops
- **Backtesting**: Test strategy performance on historical data

---

## ⚠️ Risk Warnings

### General Trading Risks
- Trading involves substantial risk of loss
- Past performance does not guarantee future results
- Never trade with money you cannot afford to lose
- Always use appropriate risk management
- Consider seeking professional financial advice

### Specific Tool Risks

**Ladder Calculator**:
- Modeling tool only - does not account for spread, commissions, slippage
- Actual market conditions may differ from model
- Use for planning and analysis, not as guarantee of outcomes

**Single Wick EA**:
- Algorithmic trading carries additional technical risks
- EA is a tool, not a guaranteed profit system
- Requires proper configuration and monitoring
- Market conditions change - strategy may need adjustment
- Always test thoroughly on demo before live use

---

## 📚 Documentation Index

### Streamlit App
- Main file: `app.py` (well-commented, self-documenting)
- Run locally to see interactive interface

### MT5 EA Documentation
1. **[Quick Start Guide](mt5_ea/QUICK_START.md)** - Start here for setup
2. **[Complete README](mt5_ea/README.md)** - Full feature documentation
3. **[Configuration Examples](mt5_ea/CONFIGURATION_EXAMPLES.md)** - 9 ready-to-use setups
4. **[Project Overview](mt5_ea/PROJECT_OVERVIEW.md)** - Technical architecture

---

## 🛠️ Development

### Python Environment
```bash
# Create virtual environment
python -m venv venv

# Activate (Windows)
venv\Scripts\activate

# Activate (Mac/Linux)
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

### MQL5 Development
- Use MetaEditor (included with MT5)
- Press F4 in MT5 to open MetaEditor
- F7 to compile
- Follow MQL5 best practices (see EA documentation)

---

## 🤝 Contributing

### Code Style
- **Python**: Follow existing patterns in `app.py`
- **MQL5**: Follow strict MQL5 standards (see EA code comments)

### Testing
- **Streamlit App**: Manual testing via UI
- **MT5 EA**: Strategy Tester + demo account (minimum 2 weeks)

---

## 📝 License

This project is provided as-is for educational and research purposes.

**No Warranty**: The software is provided without warranty of any kind.  
**No Liability**: Creators are not liable for any trading losses.  
**No Financial Advice**: This is not financial advice.  
**Use At Your Own Risk**: All trading decisions are your responsibility.

---

## 🔄 Version History

### Current Release
- **Streamlit App**: Production ready
- **Single Wick EA**: v1.00 (Production ready)

### Streamlit App Features
✅ Ladder parsing and generation  
✅ Risk metric calculation  
✅ Breakeven and target price analysis  
✅ Interactive P&L charting  
✅ CSV export functionality  
✅ Dark theme UI  

### Single Wick EA v1.00
✅ Core single-wick detection  
✅ 4 session management  
✅ ATR-based risk management  
✅ Position limits (1 buy + 1 sell max)  
✅ Comprehensive logging  
✅ Error handling with retries  
✅ Multi-broker compatibility  

---

## 📧 Support

### Getting Help

**For Streamlit App**:
- Code is well-commented and self-documenting
- Check inline comments in `app.py`
- UI is intuitive and provides error messages

**For MT5 EA**:
1. Read the [Quick Start Guide](mt5_ea/QUICK_START.md) first
2. Check [troubleshooting sections](mt5_ea/README.md#troubleshooting)
3. Review EA logs (Experts tab in MT5)
4. Ensure demo testing before asking questions

### Reporting Issues

When reporting issues, please provide:
- Tool name (Streamlit App or MT5 EA)
- Version information
- Detailed description of the problem
- Steps to reproduce
- Screenshots/logs if applicable
- What you expected vs what happened

---

## ✅ Final Checklist

### Before Using Streamlit App
- [ ] Python 3 installed
- [ ] Dependencies installed (`pip install -r requirements.txt`)
- [ ] Understand this is a modeling tool, not a trading system
- [ ] Know the difference between model and real trading conditions

### Before Using Single Wick EA
- [ ] Read the [Quick Start Guide](mt5_ea/QUICK_START.md)
- [ ] Understand the single-wick strategy
- [ ] Have MetaTrader 5 installed
- [ ] Have access to a demo account
- [ ] Compiled EA successfully
- [ ] Tested on demo for at least 2 weeks
- [ ] Understand all input parameters
- [ ] Have proper risk management plan
- [ ] Accept all risks of algorithmic trading
- [ ] Will not risk money you cannot afford to lose

---

## 🎯 Project Goals

1. **Streamlit App**: Provide professional risk modeling for ladder strategies
2. **Single Wick EA**: Offer a robust, well-documented algorithmic trading system
3. **Education**: Help traders understand risk, patterns, and automation
4. **Quality**: Maintain high code standards and comprehensive documentation
5. **Safety**: Emphasize risk management and responsible trading practices

---

## 🌟 Key Highlights

### Professional Quality
- Clean, well-structured code
- Comprehensive documentation
- Multiple examples and guides
- Error handling and validation

### Educational Value
- Detailed strategy explanation
- Configuration examples for different styles
- Learning path from beginner to advanced
- Risk warnings and best practices

### Production Ready
- Tested and validated
- Multi-broker compatible (EA)
- Robust error handling
- Extensive logging for troubleshooting

---

## 🙏 Acknowledgments

Built for traders who value:
- **Systematic approaches** to trading
- **Risk management** above all
- **Transparency** in strategy and code
- **Education** and continuous improvement
- **Responsible trading** practices

---

**Remember**: Always test thoroughly, use proper risk management, and never trade with money you cannot afford to lose.

**Trade Smart. Trade Safe. Trade Responsibly.** 🎯
