import math
from typing import List, Dict, Any

import numpy as np
import pandas as pd
import streamlit as st


def trim_lot_string(raw: str) -> float:
    s = raw.strip()
    if not s:
        return 0.0
    if "." in s:
        integer, decimals = s.split(".", 1)
        decimals = decimals[:2]
        if decimals:
            s = f"{integer}.{decimals}"
        else:
            s = integer
    return float(s)


def parse_ladder_string(ladder_str: str) -> List[Dict[str, Any]]:
    blocks: List[Dict[str, Any]] = []
    if not ladder_str.strip():
        return blocks

    raw_parts = []
    for line in ladder_str.splitlines():
        line = line.strip()
        if not line:
            continue
        for part in line.split(","):
            part = part.strip()
            if part:
                raw_parts.append(part)

    for part in raw_parts:
        pieces = part.split(":")
        if len(pieces) != 3:
            raise ValueError(f"Invalid ladder block: '{part}'. Expected format Lot:Trades:Spacing")
        lot_raw, trades_raw, spacing_raw = pieces
        lot = trim_lot_string(lot_raw)
        if lot <= 0:
            raise ValueError(f"Lot size must be positive in block '{part}'")
        try:
            num_trades = int(trades_raw.strip())
        except ValueError as exc:
            raise ValueError(f"Number of trades must be integer in block '{part}'") from exc
        if num_trades <= 0:
            raise ValueError(f"Number of trades must be positive in block '{part}'")
        try:
            spacing = float(spacing_raw.strip())
        except ValueError as exc:
            raise ValueError(f"Spacing must be numeric in block '{part}'") from exc
        if spacing <= 0:
            raise ValueError(f"Spacing must be positive in block '{part}'")
        blocks.append({"lot": lot, "num_trades": num_trades, "spacing": spacing})

    return blocks


def generate_ladder(start_price: float, worst_price: float, blocks: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    trades: List[Dict[str, Any]] = []
    if not blocks:
        return trades
    if math.isclose(start_price, worst_price):
        return trades

    dir_price = -1.0 if worst_price < start_price else 1.0
    current_price = start_price
    trade_index = 1
    block_index = 0
    trades_used_in_block = 0
    last_block_index = len(blocks) - 1

    while True:
        if block_index < len(blocks):
            block = blocks[block_index]
            effective_block_index = block_index
        else:
            block = blocks[last_block_index]
            effective_block_index = last_block_index

        lot = block["lot"]
        spacing = block["spacing"]

        trades.append(
            {
                "trade_no": trade_index,
                "block_index": effective_block_index,
                "lot": lot,
                "entry_price": current_price,
            }
        )

        trade_index += 1

        if block_index < len(blocks):
            trades_used_in_block += 1
            if trades_used_in_block >= block["num_trades"]:
                block_index += 1
                trades_used_in_block = 0

        next_price = current_price + dir_price * spacing

        if dir_price < 0 and next_price < worst_price:
            break
        if dir_price > 0 and next_price > worst_price:
            break

        if math.isclose(next_price, current_price):
            break

        current_price = next_price

    return trades


def compute_metrics(
    trades: List[Dict[str, Any]],
    side: str,
    start_price: float,
    worst_price: float,
    abs_profit_target: float,
    per_001_profit_target: float,
) -> Dict[str, Any]:
    if not trades:
        return {
            "trades": [],
            "block_stats": [],
            "summary": {},
            "targets": {},
            "path_df": None,
        }

    dir_side = 1.0 if side.upper() == "BUY" else -1.0

    enriched_trades: List[Dict[str, Any]] = []
    block_stats: Dict[int, Dict[str, Any]] = {}

    total_lot = 0.0
    total_weighted_price = 0.0
    total_loss = 0.0

    for t in trades:
        entry = float(t["entry_price"])
        lot = float(t["lot"])
        block_idx = int(t["block_index"])

        if side.upper() == "BUY":
            dollar_move = max(0.0, entry - worst_price)
        else:
            dollar_move = max(0.0, worst_price - entry)

        loss = dollar_move * lot * 100.0

        enriched = dict(t)
        enriched["dollar_drop"] = dollar_move
        enriched["loss"] = loss
        enriched_trades.append(enriched)

        total_lot += lot
        total_weighted_price += entry * lot
        total_loss += loss

        if block_idx not in block_stats:
            block_stats[block_idx] = {
                "block_index": block_idx,
                "trades": 0,
                "total_lot": 0.0,
                "total_loss": 0.0,
            }
        block_stats[block_idx]["trades"] += 1
        block_stats[block_idx]["total_lot"] += lot
        block_stats[block_idx]["total_loss"] += loss

    if total_lot > 0:
        vwap = total_weighted_price / total_lot
    else:
        vwap = float("nan")

    if total_lot > 0:
        pnl_wc = dir_side * 100.0 * total_lot * (worst_price - vwap)
    else:
        pnl_wc = 0.0

    be_price = vwap
    reversal_to_be = abs(be_price - worst_price) if total_lot > 0 else None

    targets: Dict[str, Any] = {}

    if total_lot > 0 and abs_profit_target not in (0.0, None):
        p_target_abs = be_price + abs_profit_target / (dir_side * 100.0 * total_lot)
        reversal_abs = abs(p_target_abs - worst_price)
        targets["absolute"] = {
            "target_price": p_target_abs,
            "reversal": reversal_abs,
            "profit": abs_profit_target,
        }

    if total_lot > 0 and per_001_profit_target not in (0.0, None):
        units_001 = total_lot * 100.0
        total_profit_perlot = per_001_profit_target * units_001
        p_target_perlot = be_price + total_profit_perlot / (dir_side * 100.0 * total_lot)
        reversal_perlot = abs(p_target_perlot - worst_price)
        targets["per_001"] = {
            "target_price": p_target_perlot,
            "reversal": reversal_perlot,
            "profit": total_profit_perlot,
            "per_001_input": per_001_profit_target,
        }

    prices = np.linspace(start_price, worst_price, num=100)
    pnls = dir_side * 100.0 * total_lot * (prices - vwap) if total_lot > 0 else np.zeros_like(prices)
    path_df = pd.DataFrame({"price": prices, "pnl": pnls})

    summary = {
        "total_trades": len(trades),
        "total_lot": total_lot,
        "total_loss": total_loss,
        "vwap": vwap,
        "breakeven_price": be_price,
        "floating_pnl_at_worst": pnl_wc,
        "reversal_to_breakeven": reversal_to_be,
    }

    block_stats_list = [block_stats[k] for k in sorted(block_stats.keys())]

    return {
        "trades": enriched_trades,
        "block_stats": block_stats_list,
        "summary": summary,
        "targets": targets,
        "path_df": path_df,
    }


def format_price(value: float) -> str:
    return f"{value:.2f}" if value is not None and not math.isnan(value) else "-"


def format_lot(value: float) -> str:
    return f"{value:.2f}" if value is not None and not math.isnan(value) else "-"


def main() -> None:
    st.set_page_config(
        page_title="XAUUSD Ladder Loss, Breakeven & Recovery Calculator",
        layout="wide",
    )

    # Dark theme styling
    st.markdown(
        """
<style>
    :root {
        color-scheme: dark;
    }
    body, .stApp {
        background-color: #050509;
        color: #f5f5f5 !important;
    }
    [data-testid="stSidebar"] {
        background-color: #080812;
        color: #f5f5f5 !important;
    }
    /* General text elements */
    h1, h2, h3, h4, h5, h6,
    p, span, label, div,
    .stMarkdown, .stTextInput, .stNumberInput, .stSelectbox,
    [data-testid="stMetricLabel"], [data-testid="stMetricValue"],
    [data-testid="stCaption"] {
        color: #f5f5f5 !important;
    }
    /* Tables */
    table, th, td {
        color: #f5f5f5 !important;
        background-color: transparent !important;
    }
    
    /* NEW: Style for the specific Results div */
    .st-emotion-cache-1lads1q.e1q4kxr422 {
        background-color: #000000 !important; /* Black background */
        border: 2px solid #ffffff !important; /* White border line */
        border-radius: 8px !important; /* Optional: rounded corners */
        padding: 12px 12px !important; /* Optional: add some padding */
    }
    
    /* Also fix the paragraph color inside that div */
    .st-emotion-cache-1lads1q.e1q4kxr422 p {
        color: #f5f5f5 !important; /* Make sure text is visible on black */
        margin: 0 !important; /* Remove default margins */
    }
    /* Fix Dropdowns to match Dark Theme */
    div[role="listbox"], 
    div[role="listbox"] div,
    div[data-baseweb="popover"],
    div[data-baseweb="popover"] div,
    div[data-baseweb="menu"],
    div[role="option"] {
        background-color: #080812 !important;
        color: #f5f5f5 !important;
    }
    
    div[role="option"]:hover,
    div[role="option"]:active,
    li[role="option"]:hover {
        background-color: #1e1e24 !important;
        color: #ffffff !important;
    }
    
    /* Ensure the selected value in the box is visible */
    div[data-baseweb="select"] div {
        color: #f5f5f5 !important;
    }
    
    /* Remove any specific black color forcing */
    .st-emotion-cache-qiev7j, 
    .st-emotion-cache-16idsys p {
        color: #f5f5f5 !important;
    }
    div[data-baseweb="select"] div {
    color: #1a0303 !important;
}
</style>
        """,
        unsafe_allow_html=True,
    )

    if "results" not in st.session_state:
        st.session_state["results"] = None
        st.session_state["input_error"] = ""

    st.title("XAUUSD Ladder Loss, Breakeven & Recovery Calculator")

    with st.sidebar:
        st.header("Scenario Inputs")

        side = st.selectbox("Side", ["BUY", "SELL"], index=0)

        start_price = st.number_input(
            "Starting price",
            value=4200.0,
            step=1.0,
            format="%.2f",
        )

        worst_price = st.number_input(
            "Worst-case price",
            value=4100.0,
            step=1.0,
            format="%.2f",
        )

        ladder_str_default = "0.01:5:1\n0.02:5:1\n0.03:5:1"
        ladder_str = st.text_area(
            "Custom lot ladder (Lot:Trades:Spacing)",
            value=ladder_str_default,
            height=120,
        )

        abs_profit_target = st.number_input(
            "Absolute profit target ($, optional)",
            value=0.0,
            step=100.0,
            format="%.2f",
        )

        per_001_profit_target = st.number_input(
            "Profit target per 0.01 lot ($, optional)",
            value=0.0,
            step=1.0,
            format="%.2f",
        )

        generate_clicked = st.button("Generate / Update Results")

    results = st.session_state.get("results")

    if 'generate_clicked' in locals() and generate_clicked:
        error_msg = ""
        new_results = None

        if math.isclose(start_price, worst_price):
            error_msg = "Starting price and worst-case price are equal; no adverse move to model."
        else:
            try:
                blocks = parse_ladder_string(ladder_str)
                if not blocks:
                    error_msg = "Please define at least one ladder block in the format Lot:Trades:Spacing."
                else:
                    trades = generate_ladder(start_price, worst_price, blocks)
                    if not trades:
                        error_msg = "No trades generated for the given ladder and price range."
                    else:
                        new_results = compute_metrics(
                            trades=trades,
                            side=side,
                            start_price=start_price,
                            worst_price=worst_price,
                            abs_profit_target=abs_profit_target,
                            per_001_profit_target=per_001_profit_target,
                        )
            except ValueError as e:
                error_msg = str(e)

        st.session_state["input_error"] = error_msg
        if new_results is not None:
            st.session_state["results"] = new_results
            results = new_results
        else:
            results = st.session_state.get("results")

    if st.session_state.get("input_error"):
        st.error(st.session_state["input_error"])

    results = st.session_state.get("results")
    if not results:
        st.info("Adjust inputs and click **Generate** to calculate the ladder and risk metrics.")
        return

    df_trades = pd.DataFrame(results["trades"])
    df_trades_display = df_trades.copy()
    df_trades_display["lot"] = df_trades_display["lot"].map(format_lot)
    df_trades_display["entry_price"] = df_trades_display["entry_price"].map(format_price)
    df_trades_display["dollar_drop"] = df_trades_display["dollar_drop"].map(format_price)
    df_trades_display["loss"] = df_trades_display["loss"].map(format_price)

    st.subheader("Full Loss Table (StartPrice  EndPrice)")
    st.dataframe(
        df_trades_display.rename(
            columns={
                "trade_no": "Trade",
                "lot": "Lot",
                "entry_price": "Entry",
                "dollar_drop": "Drop ($)",
                "loss": "Loss ($)",
            }
        ),
        use_container_width=True,
    )

    csv_data = df_trades.to_csv(index=False).encode("utf-8")
    st.download_button(
        label="Download loss table as CSV",
        data=csv_data,
        file_name="xauusd_ladder_loss_table.csv",
        mime="text/csv",
    )

    if results["block_stats"]:
        st.subheader("Subtotals per Ladder Block")
        df_blocks = pd.DataFrame(results["block_stats"])
        df_blocks_display = df_blocks.copy()
        df_blocks_display["total_lot"] = df_blocks_display["total_lot"].map(format_lot)
        df_blocks_display["total_loss"] = df_blocks_display["total_loss"].map(format_price)
        df_blocks_display = df_blocks_display.rename(
            columns={
                "block_index": "Block",
                "trades": "Trades",
                "total_lot": "Total Lot",
                "total_loss": "Total Loss ($)",
            }
        )
        st.dataframe(df_blocks_display, use_container_width=True)

    summary = results["summary"]

    st.subheader("Aggregated Metrics")
    col1, col2, col3 = st.columns(3)

    with col1:
        st.metric("Total trades", summary.get("total_trades", 0))
        st.metric("Total lots", format_lot(summary.get("total_lot", float("nan"))))
        st.metric("Total floating loss ($)", format_price(summary.get("total_loss", float("nan"))))

    with col2:
        st.metric("VWAP / Breakeven price", format_price(summary.get("breakeven_price", float("nan"))))
        st.metric("Worst-case price", format_price(worst_price))
        st.metric("Reversal to breakeven ($)", format_price(summary.get("reversal_to_breakeven", None)))

    with col3:
        st.metric("Floating PnL at worst ($)", format_price(summary.get("floating_pnl_at_worst", float("nan"))))

        targets = results["targets"]
        abs_target = targets.get("absolute")
        if abs_target:
            st.metric("Target price (absolute profit)", format_price(abs_target["target_price"]))
        perlot_target = targets.get("per_001")
        if perlot_target:
            st.metric("Target price (per 0.01 lot profit)", format_price(perlot_target["target_price"]))

    if results["path_df"] is not None:
        st.subheader("Loss / PnL vs Price")
        path_df = results["path_df"].copy()
        st.line_chart(path_df.set_index("price"))


if __name__ == "__main__":
    main()
