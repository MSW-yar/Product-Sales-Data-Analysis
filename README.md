# Product Sales Data Analysis

**Author:** Muhammad Shaheryar Wasim  
**Tools:** R, RStudio, Power BI  
**Domain:** Retail Sales Analytics | Business Intelligence  
**Level:** Beginner — Data Analysis

---

## Overview

This project performs a comprehensive analysis of a retail business's transactional sales data spanning 2011–2014 (51,289 transactions across 13 regions and 3 product categories). The goal is to answer three core business questions:

1. Which products are performing well?
2. Which regions have the highest sales?
3. What trends are affecting sales?

The project culminates in an interactive 3-page Power BI dashboard designed for non-technical stakeholders.

---

## Dataset

| Attribute | Detail |
|-----------|--------|
| Records | 51,289 transactions |
| Period | 2011 – 2014 |
| Columns | 20 (after cleaning) |
| Missing Values | 0 |
| Duplicates | 0 |
| Source | Sample Superstore Dataset |

---

## Project Structure

```
product-sales-data-analysis/
│
├── analysis.R              # Full R analysis script
├── README.md               # This file
├── requirements.txt        # R packages required
├── report.md               # In-depth analytical report
│
├── data/
│   └── sales_data.csv      # Input dataset (place here)
│
└── plots/                  # Auto-generated visualizations
    ├── 01_top_products_revenue.png
    ├── 02_category_profit_margin.png
    ├── 03_regional_profit_margins.png
    ├── 04_annual_sales_growth.png
    ├── 05_discount_impact.png
    ├── 06_quarterly_seasonal_pattern.png
    ├── 07_correlation_matrix.png
    ├── 08_monthly_profit_pattern.png
    ├── 09_sales_vs_profit.png
    └── 10_discount_vs_profit.png
```

---

## How to Run

1. Clone the repository
2. Place `sales_data.csv` in the `data/` folder
3. Create a `plots/` folder in the root directory
4. Open `analysis.R` in RStudio
5. Install required packages (see `requirements.txt`)
6. Run the script top to bottom

```r
# Install all dependencies at once
install.packages(c("tidyverse", "lubridate", "corrplot",
                   "scales", "gridExtra", "knitr"))
```

---

## Key Findings

### Products
| Rank | Product | Revenue | Profit | Margin |
|------|---------|---------|--------|--------|
| 1 | Apple Smart Phone | $86,936 | — | — |
| 2 | Cisco Smart Phone | $76,441 | $17,239 | 22.6% |
| 3 | Canon imageCLASS 2200 Copier | $61,600 | $25,200 | 40.9% |

### Categories
| Category | Sales | Margin | Status |
|----------|-------|--------|--------|
| Technology | $4.7M | 14.0% | ✅ Best |
| Office Supplies | $3.8M | 13.7% | ✅ Stable |
| Furniture | $4.1M | 7.0% | ⚠️ Underperforming |

### Regions
- **Top performer:** Canada (+24.7% margin)
- **Problem regions:** Africa (−14.5%), EMEA (−14.2%), SE Asia (−7.89%)

### Growth
- Revenue grew from **$2.3M (2011) → $4.3M (2014)** — +90% total
- Profit grew **+103%** over same period
- Q4 consistently drives **31.5% of annual revenue**

### Critical Finding — Discount Impact
Discounts reduce average profit by **$74.58 per order** (Mann-Whitney U, p < 0.0001).  
Estimated annual cost: **~$960K/year**.

---

## Visualizations & Dashboard

Ten R/ggplot2 charts were produced covering product rankings, regional margins, seasonal patterns, and discount impact. These were then imported into **Power BI** to build a 3-page interactive dashboard:

- **Page 1:** Executive Overview — 5 KPI cards + profit by region + category pie + annual growth trend + discount impact
- **Page 2:** Geographic Analysis — bubble chart + regional × category profit matrix heatmap
- **Page 3:** Financial Breakdown — profit waterfall chart + discount impact scatter

---

## Statistical Tests

| Test | Method | p-value | Result |
|------|--------|---------|--------|
| Discount → Profit | Mann-Whitney U | < 0.0001 | Discounts significantly reduce profit |
| Regional differences | Kruskal-Wallis | < 0.0001 | Margins significantly differ by region |
| Category differences | Kruskal-Wallis | < 0.0001 | Profit significantly differs by category |

All non-parametric tests used due to non-normal distributions (Shapiro-Wilk p < 0.0001 for all variables).

---

## Business Recommendations

1. **Implement discount controls** — ban discounts on Furniture and Office Supplies; limit Technology discounts to 5–10%; require VP approval for any discount above 5%
2. **Fix or exit problem regions** — conduct root cause analysis on SE Asia, EMEA, and Africa within 30 days
3. **Shift product mix toward Technology** — currently 20% of orders but 51% of profit; increase marketing budget by 30%
4. **Prepare for Q4 seasonality** — pre-position 35% of annual inventory by end of Q3 each year
