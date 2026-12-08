
# BlinkIT Grocery Sales & Outlet Performance Analysis

An end-to-end **Data Analyst Portfolio Project** analyzing quick-commerce grocery sales across **8,523 SKUs**, **10 retail outlets**, and **16 product categories**. This repository demonstrates a complete analytics workflow: **Excel data modeling**, **SQL querying & cleaning**, **Python exploratory data analysis (EDA)**, **executive BI dashboarding**, and **business insight reporting**.

---

## Project Structure

```text
Blinkit-Data-Analysis/
├── BlinkIT Grocery Data.xlsx   # 8,523-row dataset + formula-driven Executive Dashboard
├── BlinkIt_SQL.sql             # T-SQL / SQL Server Express cleaning, KPIs & window functions
├── Blinkit Analysis.ipynb      # Executed Python EDA notebook (pandas, matplotlib, seaborn)
├── BlinkIt Dashboard.pdf       # Executive Power BI–style 1-page visual dashboard
├── Blinkit Insights.pdf        # 3-page Business Insights & Strategic Recommendations report
└── README.md                   # Project documentation, KPIs & Power BI DAX guide
```

> **Note on Power BI (`BlinkIt.pbix`):** Because `.pbix` is a proprietary Windows desktop binary format, open **Power BI Desktop**, load `BlinkIT Grocery Data.xlsx` (`BlinkIT_Data` sheet), paste the DAX measures below, and save as `BlinkIt.pbix` to include the interactive `.pbix` file in your repository.

---

## Executive KPIs

| Metric | Value | Business Context |
| :--- | :--- | :--- |
| **Total Sales** | **$1,197,343.70 ($1.20M)** | Gross revenue across 8,523 item-outlet records |
| **Average Sales** | **$140.48** | Mean revenue per SKU |
| **No. of Items** | **8,523** | 70.5% Low Fat (6,007) / 29.5% Regular (2,516) |
| **Average Rating** | **3.96 / 5.00** | Consistent customer satisfaction across all tiers |

---

## Tools & Technical Stack

- **Microsoft Excel:** Multi-sheet workbook with `SUMIFS`, `COUNTIFS`, `AVERAGEIFS`, dynamic KPI cards, and native bar/column charts.
- **SQL (MS SQL Server / T-SQL):** Data standardization (`CASE` updates for `LF`/`low fat`/`reg`), CTE-based visibility imputation, aggregations, and window functions (`DENSE_RANK()`, `RANK()`, cumulative `SUM() OVER`).
- **Python (Jupyter Notebook):** Data auditing, missing-value imputation (`Item Weight`), zero-visibility correction, and multi-panel visualizations using `pandas`, `numpy`, `matplotlib`, and `seaborn`.
- **Business Intelligence (Power BI / PDF):** Executive dashboard design covering Fat Content, Item Type, Outlet Establishment Year, Outlet Size, Outlet Location Tier, and Outlet Type.

---

## Key Analytical Findings

1. **Top Revenue Categories:** *Fruits and Vegetables* ($177,939.68), *Snack Foods* ($170,196.00), and *Household* ($135,101.19) lead total sales. Together, the top 5 categories generate **59.2% ($708,597.93)** of total revenue.
2. **Outlet Format Unit Economics:** While **Supermarket Type1** drives **65.6%** ($785,726.21) of cumulative sales, **Supermarket Type3** achieves the highest average sales per SKU at **$164.90**—77.3% above **Grocery Stores** ($93.03).
3. **Tier 2 & Tier 3 Growth:** **Tier 3** ($498,293.41 | 41.6%) and **Tier 2** ($384,211.51 | 32.1%) outperform **Tier 1** ($314,838.78 | 26.3%) in both total volume and average item sales ($141.88 and $143.15 vs. $135.30).
4. **Outlet Size Efficiency:** **Medium** outlets deliver the highest average ticket (**$150.27**), whereas **Small** outlets account for **50.7%** of total revenue ($607,257.84) due to higher store count.

---

## Power BI Setup & DAX Measures (For `BlinkIt.pbix`)

Load `BlinkIT Grocery Data.xlsx` → `BlinkIT_Data` into Power BI Desktop, clean `Item Fat Content` in Power Query (`LF`/`low fat` → `Low Fat`, `reg` → `Regular`), and create these measures:

```dax
Total Sales = SUM('BlinkIT_Data'[Sales])

Average Sales = AVERAGE('BlinkIT_Data'[Sales])

No of Items = COUNTROWS('BlinkIT_Data')

Average Rating = AVERAGE('BlinkIT_Data'[Rating])

Sales % Share =
DIVIDE(
    [Total Sales],
    CALCULATE([Total Sales], ALL('BlinkIT_Data')),
    0
)
```

---

## How to Run Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/<your-username>/Blinkit-Data-Analysis.git
   cd Blinkit-Data-Analysis
   ```
2. **Run Python EDA:**
   ```bash
   pip install pandas numpy matplotlib seaborn openpyxl jupyter
   jupyter notebook "Blinkit Analysis.ipynb"
   ```
3. **Run SQL Analysis:** Open `BlinkIt_SQL.sql` in **SQL Server Management Studio (SSMS)** or **Azure Data Studio**, import `BlinkIT_Data`, and execute section by section.

---

## Author

**Vishwajeet Singh**  
Data Analyst & Business Analyst  
[LinkedIn](https://www.linkedin.com/in/vishburnziee) • [Email](mailto:Vishwajeetcr34@gmail.com)

