"""
BlinkIT Grocery Data Analytics - Exploratory Data Analysis & KPI Pipeline
Author: Senior Data Analyst & DevOps Engineer
Date: 2026-11-23
Description:
    Production-grade script for data ingestion, cleaning, KPI calculation,
    and visual analytics on BlinkIT grocery sales data.
"""

from __future__ import annotations

import argparse
from pathlib import Path
from typing import Any, Dict, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import seaborn as sns

# Base path resolution (relative to project root)
SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_ROOT = SCRIPT_DIR.parent
DEFAULT_DATA_PATH = PROJECT_ROOT / "data" / "BlinkIT Grocery Data.csv"
DEFAULT_ASSETS_PATH = PROJECT_ROOT / "assets"


def load_data(file_path: Path | str = DEFAULT_DATA_PATH) -> pd.DataFrame:
    """Load grocery dataset from CSV with validation.

    Args:
        file_path: Path to the CSV dataset.

    Returns:
        pd.DataFrame: Loaded dataset.

    Raises:
        FileNotFoundError: If the specified file does not exist.
    """
    path = Path(file_path)
    if not path.is_file():
        raise FileNotFoundError(f"Data file not found at: {path.resolve()}")

    df = pd.read_csv(path)
    return df


def clean_data(df: pd.DataFrame) -> pd.DataFrame:
    """Standardize categorical fields and clean dataset.

    Standardizes 'Item Fat Content' inconsistencies:
    - 'LF', 'low fat' -> 'Low Fat'
    - 'reg' -> 'Regular'

    Args:
        df: Raw DataFrame.

    Returns:
        pd.DataFrame: Cleaned DataFrame copy.
    """
    cleaned_df = df.copy()

    # Standardize Item Fat Content variations
    fat_content_mapping = {
        "LF": "Low Fat",
        "low fat": "Low Fat",
        "reg": "Regular",
    }
    cleaned_df["Item Fat Content"] = (
        cleaned_df["Item Fat Content"]
        .replace(fat_content_mapping)
        .str.strip()
    )

    # Standardize Outlet Size: replace missing/unrecorded with 'Unknown' if needed
    cleaned_df["Outlet Size"] = cleaned_df["Outlet Size"].fillna("Unknown")

    return cleaned_df


def calculate_kpis(df: pd.DataFrame) -> Dict[str, float]:
    """Calculate executive business KPIs.

    Args:
        df: Cleaned DataFrame.

    Returns:
        Dict[str, float]: Dictionary of KPI metrics.
    """
    total_sales = float(df["Total Sales"].sum())
    avg_sales = float(df["Total Sales"].mean())
    total_items = int(df["Total Sales"].count())
    avg_rating = float(df["Rating"].mean())

    return {
        "total_sales": total_sales,
        "avg_sales": avg_sales,
        "total_items": total_items,
        "avg_rating": avg_rating,
    }


def analyze_sales_by_fat_content(df: pd.DataFrame) -> pd.DataFrame:
    """Analyze sales distribution across Item Fat Content.

    Args:
        df: Cleaned DataFrame.

    Returns:
        pd.DataFrame: Aggregated sales and item count by fat content.
    """
    agg_df = (
        df.groupby("Item Fat Content")["Total Sales"]
        .agg(Total_Sales="sum", Total_Items="count", Avg_Sales="mean")
        .reset_index()
    )
    total_revenue = agg_df["Total_Sales"].sum()
    agg_df["Sales_Share_Pct"] = (agg_df["Total_Sales"] / total_revenue) * 100
    return agg_df.sort_values(by="Total_Sales", ascending=False)


def analyze_sales_by_item_type(df: pd.DataFrame) -> pd.DataFrame:
    """Analyze sales performance across product categories (Item Type).

    Args:
        df: Cleaned DataFrame.

    Returns:
        pd.DataFrame: Aggregated sales sorted by Total Sales descending.
    """
    agg_df = (
        df.groupby("Item Type")["Total Sales"]
        .agg(Total_Sales="sum", Total_Items="count", Avg_Sales="mean")
        .reset_index()
    )
    total_revenue = agg_df["Total_Sales"].sum()
    agg_df["Sales_Share_Pct"] = (agg_df["Total_Sales"] / total_revenue) * 100
    return agg_df.sort_values(by="Total_Sales", ascending=False)


def analyze_sales_by_outlet(df: pd.DataFrame) -> Dict[str, pd.DataFrame]:
    """Analyze sales across outlet location, size, and type.

    Args:
        df: Cleaned DataFrame.

    Returns:
        Dict[str, pd.DataFrame]: Breakdown DataFrames for location, size, and outlet type.
    """
    total_revenue = df["Total Sales"].sum()

    def _summarize(column: str) -> pd.DataFrame:
        summary = (
            df.groupby(column)["Total Sales"]
            .agg(Total_Sales="sum", Total_Items="count", Avg_Sales="mean")
            .reset_index()
        )
        summary["Sales_Share_Pct"] = (summary["Total_Sales"] / total_revenue) * 100
        return summary.sort_values(by="Total_Sales", ascending=False)

    return {
        "by_location_tier": _summarize("Outlet Location Type"),
        "by_outlet_size": _summarize("Outlet Size"),
        "by_outlet_type": _summarize("Outlet Type"),
        "by_establishment_year": (
            df.groupby("Outlet Establishment Year")["Total Sales"]
            .agg(Total_Sales="sum", Total_Items="count", Avg_Sales="mean")
            .reset_index()
            .sort_values(by="Outlet Establishment Year")
        ),
    }


def generate_visualizations(
    df: pd.DataFrame,
    output_dir: Path | str = DEFAULT_ASSETS_PATH,
    show_plots: bool = False,
) -> None:
    """Generate high-resolution analytical charts and export to assets directory.

    Args:
        df: Cleaned DataFrame.
        output_dir: Directory to save generated plot images.
        show_plots: Whether to invoke plt.show() interactively.
    """
    output_path = Path(output_dir)
    output_path.mkdir(parents=True, exist_ok=True)

    # Plot styling
    sns.set_theme(style="whitegrid", palette="muted")
    plt.rcParams.update({"font.size": 11, "figure.autolayout": True})

    # 1. Sales by Fat Content (Donut Chart)
    fat_summary = analyze_sales_by_fat_content(df)
    fig, ax = plt.subplots(figsize=(7, 7))
    colors = ["#2b5c8f", "#d95f02"]
    wedges, texts, autotexts = ax.pie(
        fat_summary["Total_Sales"],
        labels=fat_summary["Item Fat Content"],
        autopct="%1.1f%%",
        startangle=90,
        pctdistance=0.75,
        colors=colors,
        wedgeprops=dict(width=0.4, edgecolor="white", linewidth=2),
    )
    for autotext in autotexts:
        autotext.set_color("white")
        autotext.set_weight("bold")
    ax.set_title("Sales Distribution by Fat Content", fontsize=14, weight="bold", pad=20)
    plt.savefig(output_path / "sales_by_fat_content.png", dpi=300)
    if show_plots:
        plt.show()
    plt.close()

    # 2. Sales by Item Type (Horizontal Bar Chart)
    item_summary = analyze_sales_by_item_type(df)
    fig, ax = plt.subplots(figsize=(10, 8))
    bars = sns.barplot(
        data=item_summary,
        x="Total_Sales",
        y="Item Type",
        hue="Item Type",
        legend=False,
        palette="viridis",
        ax=ax,
    )
    ax.set_title("Total Sales by Item Type (USD)", fontsize=14, weight="bold", pad=15)
    ax.set_xlabel("Total Sales ($)", fontsize=12)
    ax.set_ylabel("Item Category", fontsize=12)
    for bar in bars.patches:
        width = bar.get_width()
        ax.text(
            width + 1000,
            bar.get_y() + bar.get_height() / 2,
            f"${width:,.0f}",
            va="center",
            ha="left",
            fontsize=9,
        )
    ax.set_xlim(0, item_summary["Total_Sales"].max() * 1.15)
    plt.savefig(output_path / "sales_by_item_type.png", dpi=300)
    if show_plots:
        plt.show()
    plt.close()

    # 3. Sales by Outlet Type
    outlet_breakdown = analyze_sales_by_outlet(df)
    outlet_type_df = outlet_breakdown["by_outlet_type"]
    fig, ax = plt.subplots(figsize=(9, 5))
    bars = sns.barplot(
        data=outlet_type_df,
        x="Outlet Type",
        y="Total_Sales",
        hue="Outlet Type",
        legend=False,
        palette="Blues_r",
        ax=ax,
    )
    ax.set_title("Total Sales by Outlet Type", fontsize=14, weight="bold", pad=15)
    ax.set_xlabel("Outlet Format", fontsize=12)
    ax.set_ylabel("Total Sales ($)", fontsize=12)
    for bar in bars.patches:
        height = bar.get_height()
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            height + 5000,
            f"${height:,.0f}",
            ha="center",
            va="bottom",
            fontsize=10,
            weight="bold",
        )
    ax.set_ylim(0, outlet_type_df["Total_Sales"].max() * 1.12)
    plt.savefig(output_path / "sales_by_outlet_type.png", dpi=300)
    if show_plots:
        plt.show()
    plt.close()

    # 4. Outlet Establishment Year Trend
    year_df = outlet_breakdown["by_establishment_year"]
    fig, ax = plt.subplots(figsize=(10, 5))
    ax.plot(
        year_df["Outlet Establishment Year"],
        year_df["Total_Sales"],
        marker="o",
        linewidth=2.5,
        color="#006699",
        markersize=7,
    )
    for _, row in year_df.iterrows():
        ax.annotate(
            f"${row['Total_Sales']:,.0f}",
            (row["Outlet Establishment Year"], row["Total_Sales"]),
            textcoords="offset points",
            xytext=(0, 10),
            ha="center",
            fontsize=9,
            weight="bold",
        )
    ax.set_title("Sales by Outlet Establishment Year", fontsize=14, weight="bold", pad=15)
    ax.set_xlabel("Establishment Year", fontsize=12)
    ax.set_ylabel("Total Sales ($)", fontsize=12)
    ax.set_ylim(0, year_df["Total_Sales"].max() * 1.18)
    plt.savefig(output_path / "outlet_establishment_trend.png", dpi=300)
    if show_plots:
        plt.show()
    plt.close()


def print_executive_summary(df: pd.DataFrame, kpis: Dict[str, float]) -> None:
    """Print executive terminal summary.

    Args:
        df: Cleaned DataFrame.
        kpis: Computed KPIs dictionary.
    """
    print("\n" + "=" * 60)
    print("       BLINKIT GROCERY DATA - EXECUTIVE SUMMARY")
    print("=" * 60)
    print(f"Total Revenue:       ${kpis['total_sales']:>14,.2f}")
    print(f"Average Item Sales:  ${kpis['avg_sales']:>14,.2f}")
    print(f"Total Items Sold:    {kpis['total_items']:>15,d}")
    print(f"Average Item Rating: {kpis['avg_rating']:>14.2f} / 5.0")
    print("-" * 60)

    print("\n[Sales by Fat Content]")
    fat_summary = analyze_sales_by_fat_content(df)
    for _, row in fat_summary.iterrows():
        print(
            f"  - {row['Item Fat Content']:<10}: ${row['Total_Sales']:>10,.2f} "
            f"({row['Sales_Share_Pct']:>5.1f}%) | {row['Total_Items']:>5,d} items"
        )

    print("\n[Sales by Location Tier]")
    outlet_breakdown = analyze_sales_by_outlet(df)
    loc_summary = outlet_breakdown["by_location_tier"]
    for _, row in loc_summary.iterrows():
        print(
            f"  - {row['Outlet Location Type']:<10}: ${row['Total_Sales']:>10,.2f} "
            f"({row['Sales_Share_Pct']:>5.1f}%) | {row['Total_Items']:>5,d} items"
        )

    print("\n[Top 5 Item Categories]")
    item_summary = analyze_sales_by_item_type(df).head(5)
    for _, row in item_summary.iterrows():
        print(
            f"  - {row['Item Type']:<22}: ${row['Total_Sales']:>10,.2f} "
            f"({row['Sales_Share_Pct']:>5.1f}%)"
        )
    print("=" * 60 + "\n")


def main() -> None:
    """Script entry point."""
    parser = argparse.ArgumentParser(description="BlinkIT Grocery Data Analysis Pipeline")
    parser.add_argument(
        "--data",
        type=Path,
        default=DEFAULT_DATA_PATH,
        help="Path to BlinkIT raw CSV dataset",
    )
    parser.add_argument(
        "--assets",
        type=Path,
        default=DEFAULT_ASSETS_PATH,
        help="Directory to save generated visual charts",
    )
    parser.add_argument(
        "--no-plots",
        action="store_true",
        help="Skip chart generation",
    )
    args = parser.parse_args()

    # Pipeline execution
    df_raw = load_data(args.data)
    df_clean = clean_data(df_raw)
    kpis = calculate_kpis(df_clean)

    print_executive_summary(df_clean, kpis)

    if not args.no_plots:
        print(f"Generating charts into '{args.assets}'...")
        generate_visualizations(df_clean, output_dir=args.assets)
        print("Charts successfully exported.")


if __name__ == "__main__":
    main()
