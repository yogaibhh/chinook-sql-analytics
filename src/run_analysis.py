"""Chinook SQL analytics runner.

Executes every query in sql/ (in numeric order) against the Chinook SQLite
database, prints each business question with a preview of its result set,
exports every full result to reports/results/<query_name>.csv, and renders
three summary charts to reports/figures/.

Usage:
    python src/run_analysis.py
"""

from __future__ import annotations

import sqlite3
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
import pandas as pd

# Keep accented customer/artist names printable on any console.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "data" / "chinook.sqlite"
SQL_DIR = ROOT / "sql"
RESULTS_DIR = ROOT / "reports" / "results"
FIGURES_DIR = ROOT / "reports" / "figures"

# Chart palette: one accent hue per job, recessive chrome.
SURFACE = "#fcfcfb"
BLUE = "#2a78d6"
GREEN = "#008300"
INK = "#0b0b0b"
INK_SECONDARY = "#52514e"
MUTED = "#898781"
GRIDLINE = "#e1e0d9"
BASELINE = "#c3c2b7"


def extract_question(sql_text: str) -> str:
    """Pull the human-readable business question out of a query header."""
    lines = sql_text.splitlines()
    question_lines: list[str] = []
    capturing = False
    for line in lines:
        stripped = line.strip()
        if stripped.startswith("-- Question:"):
            question_lines.append(stripped.replace("-- Question:", "", 1).strip())
            capturing = True
        elif capturing:
            if stripped.startswith("-- Techniques:") or stripped.startswith("-- ==="):
                break
            if stripped.startswith("--"):
                question_lines.append(stripped.lstrip("- ").strip())
            else:
                break
    return " ".join(question_lines)


def run_queries(connection: sqlite3.Connection) -> dict[str, pd.DataFrame]:
    """Execute every sql/*.sql file in order; print, save, and collect results."""
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    sql_files = sorted(SQL_DIR.glob("*.sql"))
    if not sql_files:
        raise FileNotFoundError(f"No .sql files found in {SQL_DIR}")

    results: dict[str, pd.DataFrame] = {}
    for sql_file in sql_files:
        sql_text = sql_file.read_text(encoding="utf-8")
        question = extract_question(sql_text)

        print("=" * 78)
        print(f"[{sql_file.stem}]")
        print(f"Question: {question}")
        print("-" * 78)

        frame = pd.read_sql_query(sql_text, connection)
        results[sql_file.stem] = frame

        csv_path = RESULTS_DIR / f"{sql_file.stem}.csv"
        frame.to_csv(csv_path, index=False)

        print(frame.head(10).to_string(index=False))
        if len(frame) > 10:
            print(f"... ({len(frame)} rows total)")
        print(f"Saved: {csv_path.relative_to(ROOT)}")
        print()
    return results


def new_figure(width: float = 9.0, height: float = 5.4):
    fig, ax = plt.subplots(figsize=(width, height), dpi=150)
    fig.patch.set_facecolor(SURFACE)
    ax.set_facecolor(SURFACE)
    for spine in ("top", "right", "left"):
        ax.spines[spine].set_visible(False)
    ax.spines["bottom"].set_color(BASELINE)
    ax.tick_params(colors=MUTED, labelsize=9, length=0)
    return fig, ax


def save_figure(fig, filename: str) -> None:
    FIGURES_DIR.mkdir(parents=True, exist_ok=True)
    path = FIGURES_DIR / filename
    fig.savefig(path, bbox_inches="tight", facecolor=SURFACE)
    plt.close(fig)
    print(f"Saved: {path.relative_to(ROOT)}")


def chart_revenue_by_country(frame: pd.DataFrame) -> None:
    top = frame.head(10).iloc[::-1]  # largest bar on top
    fig, ax = new_figure()
    ax.barh(top["country"], top["total_revenue"], color=BLUE, height=0.62)
    ax.spines["bottom"].set_visible(False)
    ax.xaxis.set_visible(False)
    for value, y in zip(top["total_revenue"], range(len(top))):
        ax.text(value + top["total_revenue"].max() * 0.012, y, f"${value:,.0f}",
                va="center", ha="left", fontsize=9, color=INK_SECONDARY)
    ax.set_xlim(0, top["total_revenue"].max() * 1.14)
    ax.tick_params(axis="y", labelcolor=INK, labelsize=10)
    ax.set_title("Top 10 countries by total revenue (2021-2025)",
                 loc="left", fontsize=13, color=INK, pad=14)
    save_figure(fig, "revenue_by_country.png")


def chart_monthly_revenue(frame: pd.DataFrame) -> None:
    months = pd.to_datetime(frame["month"], format="%Y-%m")
    revenue = frame["revenue"]
    rolling = revenue.rolling(window=3, min_periods=1).mean()

    fig, ax = new_figure(9.6, 5.0)
    ax.plot(months, revenue, color=BLUE, linewidth=2.0, label="Monthly revenue")
    ax.plot(months, rolling, color=GREEN, linewidth=2.0, linestyle=(0, (4, 3)),
            label="3-month rolling average")
    ax.grid(axis="y", color=GRIDLINE, linewidth=0.8)
    ax.set_axisbelow(True)
    ax.yaxis.set_major_formatter(mticker.StrMethodFormatter("${x:,.0f}"))
    ax.set_ylim(0, revenue.max() * 1.28)  # headroom so the legend clears the peaks
    ax.margins(x=0.01)
    legend = ax.legend(loc="upper left", frameon=False, fontsize=9)
    for text in legend.get_texts():
        text.set_color(INK_SECONDARY)
    ax.set_title("Monthly revenue, January 2021 - December 2025",
                 loc="left", fontsize=13, color=INK, pad=14)
    save_figure(fig, "monthly_revenue_trend.png")


def chart_genre_revenue_share(frame: pd.DataFrame) -> None:
    top_n = 9
    top = frame.head(top_n).copy()
    other_share = frame["revenue_share_pct"].iloc[top_n:].sum()
    other_revenue = frame["revenue"].iloc[top_n:].sum()
    rows = list(zip(top["genre"], top["revenue"], top["revenue_share_pct"]))
    if other_revenue > 0:
        rows.append((f"Other ({len(frame) - top_n} genres)", other_revenue, other_share))
    rows.reverse()  # largest bar on top

    labels = [r[0] for r in rows]
    values = [r[1] for r in rows]
    shares = [r[2] for r in rows]
    colors = [BLUE] * len(rows)
    if other_revenue > 0:
        colors[0] = MUTED  # the "Other" bucket is not a genre; keep it recessive

    fig, ax = new_figure(9.0, 5.6)
    ax.barh(labels, values, color=colors, height=0.62)
    ax.spines["bottom"].set_visible(False)
    ax.xaxis.set_visible(False)
    for y, (value, share) in enumerate(zip(values, shares)):
        ax.text(value + max(values) * 0.012, y, f"${value:,.0f}  ({share:.1f}%)",
                va="center", ha="left", fontsize=9, color=INK_SECONDARY)
    ax.set_xlim(0, max(values) * 1.24)
    ax.tick_params(axis="y", labelcolor=INK, labelsize=10)
    ax.set_title("Revenue share by genre (2021-2025)",
                 loc="left", fontsize=13, color=INK, pad=14)
    save_figure(fig, "genre_revenue_share.png")


def build_charts(results: dict[str, pd.DataFrame]) -> None:
    print("=" * 78)
    print("Rendering summary charts")
    print("-" * 78)
    chart_revenue_by_country(results["01_revenue_by_country"])
    chart_monthly_revenue(results["05_monthly_revenue_trend"])
    chart_genre_revenue_share(results["03_best_selling_genres"])
    print()


def main() -> int:
    if not DB_PATH.exists():
        print(f"Database not found: {DB_PATH}", file=sys.stderr)
        print("Download Chinook_Sqlite.sqlite (lerocha/chinook-database) "
              "to data/chinook.sqlite first.", file=sys.stderr)
        return 1

    with sqlite3.connect(DB_PATH) as connection:
        results = run_queries(connection)
        build_charts(results)

    print("=" * 78)
    print(f"Done. {len(results)} queries executed, "
          f"{len(list(RESULTS_DIR.glob('*.csv')))} CSV exports, "
          f"{len(list(FIGURES_DIR.glob('*.png')))} figures.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
