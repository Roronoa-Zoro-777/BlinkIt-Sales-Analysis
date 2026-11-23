# 🛒 BlinkIT Grocery Sales & Inventory Analytics

[![Python](https://img.shields.io/badge/Python-3.10%2B-blue?logo=python&logoColor=white)](https://www.python.org/)
[![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC292B?logo=microsoft-sql-server&logoColor=white)](https://www.microsoft.com/sql-server)
[![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=power-bi&logoColor=black)](https://powerbi.microsoft.com/)
[![Pandas](https://img.shields.io/badge/Pandas-2.0%2B-150458?logo=pandas&logoColor=white)](https://pandas.pydata.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

An end-to-end data analytics project examining retail transactions, product categories, and outlet distribution across BlinkIT grocery hubs. This project pairs exploratory data analysis in **Python**, robust schema modeling and analytical window queries in **T-SQL (SQL Server)**, and an interactive executive report in **Power BI**.

---

## 📑 Table of Contents
- [Executive Summary](#-executive-summary)
- [Business Problem & Objectives](#-business-problem--objectives)
- [Tech Stack](#-tech-stack)
- [Project Architecture](#-project-architecture)
- [Key Insights & Findings](#-key-insights--findings)
- [Visual Analytics](#-visual-analytics)
- [SQL Data Pipeline](#-sql-data-pipeline)
- [Power BI Dashboard Preview](#-power-bi-dashboard-preview)
- [How to Run Locally](#-how-to-run-locally)
- [Contact & Acknowledgments](#-contact--acknowledgments)

---

## 📊 Executive Summary

This project conducts an exhaustive evaluation of **$1.20M in grocery sales** spanning **8,523 distinct retail items** across various outlet types, sizes, and geographical tiers. By combining automated data preprocessing, relational SQL transformations, and visual analytics, the analysis identifies key revenue engines, inventory bottlenecks, and customer purchasing patterns across BlinkIT distribution channels.

| Metric | Value | Business Significance |
| :--- | :--- | :--- |
| **Total Revenue** | **$1,201,681.48** | Total gross merchandise value across all cataloged items |
| **Average Item Sales** | **$140.99** | Healthy basket size across quick-commerce categories |
| **Total Inventory Sold** | **8,523 items** | High transaction volume across 16 primary product categories |
| **Average Customer Rating** | **3.97 / 5.0** | Solid customer satisfaction baseline with room for optimization |

---

## 🎯 Business Problem & Objectives

Quick-commerce businesses operate in hyper-competitive markets with razor-thin margins and strict delivery expectations. To optimize operational margins and inventory turnover, leadership requires clarity on:
1. **Product Mix & Consumer Preference:** Determining whether Low Fat items or Regular items dominate revenue and basket frequency.
2. **Outlet Format Economics:** Evaluating the revenue contribution of Supermarkets vs. neighborhood Grocery Stores.
3. **Geographic Demographics:** Gauging the performance of Tier 1, Tier 2, and Tier 3 cities to prioritize capital expenditure and dark store expansion.
4. **Category Prioritization:** Identifying high-performing anchor categories (e.g., Fresh Produce vs. Household items) to optimize warehouse shelving and supply chain lead times.

---

## 🛠️ Tech Stack

* **Exploratory Data Analysis & Scripting:** Python 3.10+ (`pandas`, `numpy`, `matplotlib`, `seaborn`, `pathlib`)
* **Relational Database & Analytical Queries:** Microsoft SQL Server (T-SQL, Window Functions, Common Table Expressions - CTEs)
* **Business Intelligence & Reporting:** Microsoft Power BI (`DAX` measures, custom KPI cards, donut charts, matrix visuals)
* **DevOps & Version Control:** Git, PEP 8 Compliance, Modular Code Architecture

---

## 📂 Project Architecture

```text
blinkit/
├── assets/                          # Analytical charts & dashboard previews
│   ├── outlet_establishment_trend.png
│   ├── sales_by_fat_content.png
│   ├── sales_by_item_type.png
│   ├── sales_by_outlet_type.png
│   └── dashboard_overview.png       # Placeholder for Power BI report screenshot
├── dashboard/                       # Power BI project templates & reports
│   └── blinkit.pbit                 # Data model & interactive layout template
├── data/                            # Raw and processed datasets
│   └── BlinkIT Grocery Data.csv     # Primary dataset (8,523 rows x 12 columns)
├── scripts/                         # Python analysis pipeline & notebooks
│   ├── blinkit_analysis.py          # Modular, production-grade Python script
│   └── blinkit.ipynb                # Interactive Jupyter exploratory notebook
├── sql/                             # Enterprise database scripts
│   └── blinkit_analysis.sql         # T-SQL: DDL, Data Cleaning, KPIs, Window Queries
├── .gitignore                       # Git exclusions for Python, Jupyter & OS files
├── README.md                        # Portfolio documentation
└── requirements.txt                 # Minimal pinned dependencies
```

---

## 💡 Key Insights & Findings

### 1. Consumer Health Orientation Drives Sales
* **Low Fat** items generated **$776,319.68 (64.6%)** of total revenue across **5,517 products**.
* **Regular Fat** items contributed **$425,361.80 (35.4%)** across **3,006 products**.
* *Takeaway:* Healthier food variants command almost double the transaction volume, signaling that BlinkIT should expand low-fat, organic, and clean-label product selections.

### 2. Tier 3 Cities Outperform Metro Centers
* **Tier 3** locations produced the highest sales volume at **$472,133.03 (39.3%)**, followed by **Tier 2** at **$393,150.64 (32.7%)**, and **Tier 1** at **$336,397.81 (28.0%)**.
* *Takeaway:* Quick-commerce demand is rapidly accelerating in suburban and regional cities where organized modern retail is less saturated.

### 3. Supermarkets Drive Bulk Volume
* **Supermarket Type 1** outlets represent the core revenue channel, generating **$787,549.89 (65.5%)** across **5,577 transactions**.
* Neighborhood **Grocery Stores** accounted for **$151,939.15 (12.6%)**, providing essential high-frequency, low-ticket daily essentials.
* **Supermarket Type 2 & Type 3** each account for ~**10.9%** ($131.5K and $130.7K respectively).

### 4. Top Performing Product Categories
1. **Fruits and Vegetables:** $178,124.08 (1,232 items)
2. **Snack Foods:** $175,433.92 (1,200 items)
3. **Household Essentials:** $135,976.53 (910 items)
4. **Frozen Foods:** $118,558.88 (856 items)
5. **Dairy:** $101,276.46 (682 items)

---

## 📈 Visual Analytics

The Python pipeline (`scripts/blinkit_analysis.py`) generates high-resolution analytical visualizations:

| Sales by Fat Content | Sales by Outlet Type |
| :---: | :---: |
| ![Fat Content](assets/sales_by_fat_content.png) | ![Outlet Type](assets/sales_by_outlet_type.png) |

| Category Sales Performance | Historical Establishment Trend |
| :---: | :---: |
| ![Item Type](assets/sales_by_item_type.png) | ![Establishment Trend](assets/outlet_establishment_trend.png) |

---

## 🗄️ SQL Data Pipeline

The SQL script ([sql/blinkit_analysis.sql](sql/blinkit_analysis.sql)) is written in **Microsoft SQL Server (T-SQL)** syntax and organized into structured operational phases:

1. **Schema DDL & Bulk Ingestion:** Builds `dbo.BlinkIT_Grocery_Data` with verified column data types.
2. **Data Cleansing & Standardization:**
   ```sql
   UPDATE dbo.BlinkIT_Grocery_Data
   SET Item_Fat_Content = CASE 
       WHEN Item_Fat_Content IN ('LF', 'low fat') THEN 'Low Fat'
       WHEN Item_Fat_Content = 'reg' THEN 'Regular'
       ELSE Item_Fat_Content
   END;
   ```
3. **Executive KPI Aggregations:** Computes total gross merchandise value, average item price, and satisfaction ratings.
4. **Advanced Window Functions:**
   * **`DENSE_RANK()` & Running Totals:** Category revenue rankings and cumulative financial contributions.
   * **`LAG()` Window Functions:** Year-over-Year (YoY) store network revenue progression.
   * **`PARTITION BY` Store Rankings:** Top 3 performing outlets within each regional location tier.
   * **Shelf Space Quad-Analysis:** Cross-analyzes item visibility against revenue conversion to spot underperforming shelf space.

---

## 🖥️ Power BI Dashboard Preview

The repository includes a ready-to-use Power BI template ([dashboard/blinkit.pbit](dashboard/blinkit.pbit)) equipped with data model relationships, custom DAX measures, and interactive visual cards.

### Core DAX Measures
```dax
Total Sales = SUM('BlinkIT Grocery Data'[Total Sales])
Avg Sales   = AVERAGE('BlinkIT Grocery Data'[Total Sales])
No Of Items = COUNTROWS('BlinkIT Grocery Data')
Avg Rating  = AVERAGE('BlinkIT Grocery Data'[Rating])
```

### Dashboard Layout & Report Visuals
* **KPI Header Cards:** Live KPI tracking for Total Revenue, Average Sales, Total Units, and Average Customer Rating.
* **Donut Breakdown:** Sales by Fat Content and Outlet Size.
* **Funnel Chart:** Regional Location Tier conversion.
* **Clustered Bar & Line Charts:** Category performance and timeline analysis across outlet establishment years.
* **Interactive Slicers:** Dynamic filters for Outlet Location Type, Outlet Size, and Item Categories.

```
+------------------------------------------------------------------------------------+
|                                DASHBOARD PREVIEW                                   |
|                                                                                    |
|            [ Drop your exported Power BI report screenshot here: ]                 |
|                     assets/dashboard_overview.png                                  |
|                                                                                    |
+------------------------------------------------------------------------------------+
```
*(To add your screenshot: Export your report page as an image or PDF from Power BI Desktop and save it as `assets/dashboard_overview.png`)*

---

## 🚀 How to Run Locally

### Prerequisites
- Python 3.10 or higher
- Git
- Microsoft SQL Server / Azure Data Studio (optional for SQL execution)
- Microsoft Power BI Desktop (for `.pbit` / `.pbix` visualization)

### 1. Clone the Repository
```bash
git clone https://github.com/your-username/blinkit-analytics.git
cd blinkit
```

### 2. Set Up Python Environment
```bash
# Create virtual environment
python -m venv .venv

# Activate virtual environment
# Windows:
.venv\Scripts\activate
# macOS/Linux:
source .venv/bin/activate

# Install required dependencies
pip install -r requirements.txt
```

### 3. Run Exploratory Data Analysis & Asset Generation
```bash
# Run automated analysis pipeline (calculates KPIs and exports charts)
python scripts/blinkit_analysis.py

# Or launch Jupyter notebook
jupyter notebook scripts/blinkit.ipynb
```

### 4. Execute SQL Queries
1. Open **SQL Server Management Studio (SSMS)** or **Azure Data Studio**.
2. Connect to your SQL Server instance.
3. Open and execute `sql/blinkit_analysis.sql`.

### 5. Open Power BI Report
1. Double-click `dashboard/blinkit.pbit` to open in **Power BI Desktop**.
2. When prompted for the dataset path, point to `data/BlinkIT Grocery Data.csv`.
3. Interact with dynamic slicers and inspect pre-configured DAX measures.

---

## 📄 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
