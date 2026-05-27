# In-Depth Analytical Report
# Product Sales Data Analysis

**Author:** Muhammad Shaheryar Wasim  
**Program:** MS Business Analytics, Mercy University New York  
**Tools:** R (RStudio), Power BI  
**Period Covered:** December 2025  

---

## 1. Introduction

### 1.1 Project Background

Retail businesses generate vast volumes of transactional data that, when properly analyzed, can unlock substantial competitive advantage. This project applies the full data analysis lifecycle — from raw data ingestion through statistical testing and interactive dashboard delivery — to a real-world retail sales dataset containing 51,289 transactions recorded between 2011 and 2014.

The analysis is motivated by three business-critical questions that directly impact profitability and strategic resource allocation:

1. Which products are performing well, and which are not?
2. Which geographic regions generate the highest and lowest returns?
3. What macro-level trends are shaping sales and profit trajectories?

### 1.2 Relevance to MS Business Analytics

This project operationalizes core competencies from the MS Business Analytics curriculum:

- **Descriptive analytics** — summarizing historical performance through statistical measures
- **Diagnostic analytics** — identifying root causes of underperformance (e.g., discount-driven losses)
- **Inferential statistics** — hypothesis testing to validate findings with statistical confidence
- **Data visualization** — communicating results to non-technical business stakeholders via interactive dashboards
- **Business intelligence** — translating analytical findings into prioritized, actionable recommendations

---

## 2. Methodology

### 2.1 Data Collection and Loading

The dataset was loaded into RStudio using the `readr` package. The raw file contained 51,290 rows and 21 columns spanning customer orders, products, geographies, and financial metrics including sales, profit, discount, and shipping cost.

### 2.2 Data Cleaning

The cleaning phase followed a systematic checklist:

| Check | Result | Action Taken |
|-------|--------|--------------|
| Missing values | 0 | None required |
| Duplicate rows | 0 | None required |
| Data types | Mixed | Converted dates, categories to factors |
| Privacy column | customer_name present | Dropped |
| Outliers | Present across all numeric vars | Retained (legitimate business data) |

The decision to retain outliers was deliberate. In a business analytics context, extreme values — both high-revenue orders and loss-generating transactions — represent real market behavior critical for decision-making. Removing them would have artificially smoothed the data and hidden important signals.

### 2.3 Feature Engineering

Twenty-three new variables were created across three categories:

**Temporal features (8):** year, month, quarter, day_of_week, season, is_quarter_end, is_year_end, is_weekend

**Performance features (9):** profit_margin, profit_category, has_discount, discount_pct, shipping_ratio, order_value_bracket, days_to_ship, revenue_per_unit, profit_per_unit

**Classification features (6):** region_performance, market_size, segment_type, product_margin_profile, category_type

### 2.4 Statistical Approach

All numeric variables failed Shapiro-Wilk normality tests (p < 0.0001), which is expected for real-world business transaction data. This required using non-parametric statistical tests throughout the inferential analysis:

- **Mann-Whitney U Test** — for two-group comparisons (discount vs. no discount)
- **Kruskal-Wallis Test** — for multi-group comparisons (regions, categories)

---

## 3. Results

### 3.1 Descriptive Statistics

| Variable | Mean | Median | Std Dev | Min | Max | Skewness |
|----------|------|--------|---------|-----|-----|----------|
| Sales ($) | 246.50 | 85.00 | 487.57 | 1 | 22,638 | 8.14 (high right-skew) |
| Profit ($) | 28.64 | 9.24 | 174.43 | −6,600 | 8,400 | 4.16 |
| Quantity | 3.48 | 3.00 | 2.28 | 1 | 14 | 1.36 |
| Discount | 0.14 | 0.00 | 0.21 | 0% | 85% | 1.39 (zero-inflated) |
| Shipping Cost ($) | 26.38 | 7.79 | 57.30 | 0 | 933.57 | 5.86 |

The large gap between mean and median sales ($246 vs. $85) confirms the right-skewed nature of order values — most orders are small, with a long tail of high-value transactions. This is a standard pattern in B2B/B2C retail environments.

### 3.2 Question 1 — Product Performance

#### Top 5 Products by Revenue

| Rank | Product | Revenue | Category |
|------|---------|---------|----------|
| 1 | Apple Smart Phone | $86,936 | Technology |
| 2 | Cisco Smart Phone | $76,441 | Technology |
| 3 | Motorola Smart Phone | $73,159 | Technology |
| 4 | Nokia Smart Phone | $71,904 | Technology |
| 5 | Canon imageCLASS 2200 Copier | $61,600 | Technology |

Technology dominates the top revenue rankings, reflecting higher unit prices and strong demand across all markets.

#### Top 5 Products by Profit

| Rank | Product | Profit | Margin |
|------|---------|--------|--------|
| 1 | Canon imageCLASS 2200 Copier | $25,200 | 40.9% |
| 2 | Cisco Smart Phone | $17,239 | 22.6% |
| 3 | Motorola Smart Phone | $17,027 | 23.3% |
| 4 | Hoover Stove | $11,808 | 37.3% |
| 5 | Sauder Bookcase | $10,672 | 27.3% |

Notably the Canon Copier generates the highest absolute profit at a 40.9% margin — significantly above the 11.6% overall average — indicating it as a high-priority product for sales focus.

#### Category-Level Performance

| Category | Total Sales | Profit Margin | Orders | Avg Profit/Order |
|----------|-------------|---------------|--------|-----------------|
| Technology | $4.7M | 14.0% | 10,141 | $65.50 |
| Furniture | $4.1M | 7.0% | 9,876 | $29.00 |
| Office Supplies | $3.8M | 13.7% | 31,272 | $16.60 |

**Key insight:** Office Supplies accounts for 61% of all orders but only 20% of total profit. Technology accounts for just 20% of orders but generates 51% of profit. This imbalance represents a significant product mix optimization opportunity.

### 3.3 Question 2 — Regional Performance

#### Top and Bottom Regions

| Region | Sales | Profit | Margin | Loss Rate |
|--------|-------|--------|--------|-----------|
| Canada | — | — | +24.7% | 1.82% |
| West | — | — | +21.9% | — |
| North Asia | — | — | +18.0% | 11.5% |
| Africa | — | — | −14.5% | — |
| EMEA | — | — | −14.2% | — |
| SE Asia | $884K | $18K | −7.89% | 53.6% |

The 39.2 percentage point spread between the best (Canada +24.7%) and worst (Africa −14.5%) regions is remarkably wide and demands immediate strategic attention. Three of 13 regions are operating at negative margins — meaning the business is losing money on more than half of all transactions in SE Asia.

**Market-level leaders:** APAC ($3.6M), EU ($2.9M), US ($2.3M)

### 3.4 Question 3 — Sales Trends

#### Year-over-Year Growth

| Year | Revenue | Profit | Growth (Sales) | Growth (Profit) |
|------|---------|--------|----------------|-----------------|
| 2011 | $2.26M | $249K | — | — |
| 2012 | $2.68M | $307K | +18.5% | +23.5% |
| 2013 | $3.41M | $409K | +27.2% | +32.9% |
| 2014 | $4.30M | $504K | +26.2% | +23.4% |

Consistent 18–27% annual revenue growth over four years is strong performance. More importantly, profit grew faster than revenue (+103% vs. +90% total), indicating improving operational leverage — the business is becoming more efficient at converting revenue to profit over time.

#### Seasonal Patterns

| Quarter | Share of Annual Sales |
|---------|-----------------------|
| Q1 | 21.7% |
| Q2 | 21.2% |
| Q3 | 24.4% |
| Q4 | 31.5% |

Q4 is 43% stronger than the Q1–Q2 average, driven by year-end budget spending and holiday purchases. This pattern is consistent across all four years, making it highly predictable and plannable.

- **Strongest month:** October (avg profit $35.00/order, +22% above average)
- **Weakest month:** April (avg profit $24.00/order, −16% below average)

---

## 4. Inferential Statistics

### 4.1 Discount Impact on Profit (Mann-Whitney U Test)

**Null Hypothesis:** Discounts do NOT affect profit  
**Alternative:** Discounts significantly reduce profit

| Metric | Value |
|--------|-------|
| Mean profit — no discount | $61.04 |
| Mean profit — with discount | −$13.54 |
| Difference | **$74.58 per order** |
| p-value | 0.0000 |
| Decision | **Reject H₀** |

This is the single most impactful finding in the analysis. Discounts flip the average order from profitable (+$61) to loss-making (−$13.54). With approximately 25% of orders discounted over four years, the cumulative estimated loss from discounting is **~$3.8 million**.

Category-specific discount impact:

| Category | No Discount | With Discount |
|----------|-------------|---------------|
| Technology | +$131 | −$6.74 |
| Office Supplies | +$31.70 | −$7.48 |
| Furniture | +$104 | −$33.20 |

Furniture is most severely impacted — it cannot absorb discounts at all.

### 4.2 Regional Profit Differences (Kruskal-Wallis Test)

**p-value:** 0.0000 — Regional differences are statistically significant.  
This validates that the observed regional performance gaps are not due to random variation but reflect genuine structural differences in pricing, discount practices, and cost structures across markets.

### 4.3 Category Profitability Differences (Kruskal-Wallis Test)

**p-value:** 0.0000 — Category differences are statistically significant.  
Technology is confirmed as 4x more profitable per order than Office Supplies, and this difference is not due to chance.

---

## 5. Correlation Analysis

| Pair | Correlation | Interpretation |
|------|-------------|----------------|
| Sales ↔ Profit | 0.486 | Moderate positive — higher sales drives higher profit |
| Sales ↔ Shipping Cost | 0.768 | Strong positive — larger orders cost more to ship (expected) |
| Discount ↔ Profit | −0.316 | Negative — discounts reduce profit |
| Quantity ↔ Sales | 0.314 | Weak — quantity alone doesn't determine order value |
| Profit ↔ Shipping Cost | 0.357 | Weak positive |

**Important note on causation:** The high Sales ↔ Shipping Cost correlation (0.77) reflects a natural causal relationship — larger monetary orders simply involve more/heavier items. This is not a lever for optimization.

---

## 6. Customer Segment Analysis

| Segment | Orders | Revenue | Profit | Margin |
|---------|--------|---------|--------|--------|
| Consumer | 26,517 | $6.5M | $749K | 11.5% |
| Corporate | 15,429 | $3.8M | $443K | 11.6% |
| Home Office | 9,343 | $2.3M | $277K | 12.0% |

All three segments are nearly equally profitable per order (~$28–$30 average), with marginal differences not statistically meaningful. Consumer drives volume while Home Office has the highest per-order efficiency. This suggests segment strategy should focus on growing the Home Office book rather than competing on price.

---

## 7. Power BI Dashboard

The analytical findings were operationalized into a three-page interactive Power BI dashboard:

**Page 1 — Executive Overview**
Five KPI cards (Total Sales, Total Profit, Profit Margin %, Loss Orders %, Average Order Value) connected to cross-filtering. Bar chart for profit by region, pie chart for profit by category, annual growth trend line, and discount impact comparison chart.

**Page 2 — Geographic Analysis**
Regional sales vs. profit bubble chart (4-dimensional: X=region, Y=avg sales, size=profit, color=category) and regional × category profit matrix heatmap with conditional red/green formatting.

**Page 3 — Financial Breakdown**
Profit waterfall chart tracing how revenue flows to final profit by category, and discount impact scatter plot showing the relationship between discount rate and profit across all transactions.

All pages are fully interactive with cross-filtering by year, region, and category.

---

## 8. Business Recommendations

### Immediate Actions (0–30 Days)

**1. Implement Discount Control Policy**
- Ban discounts on Furniture and Office Supplies entirely
- Limit Technology discounts to maximum 5–10%
- Require VP-level approval for any discount above 5%
- Expected profit recovery: $480,000–$600,000 annually

**2. SE Asia Task Force**
- Conduct 30-day root cause analysis on 53.6% order loss rate
- Decision point: implement pricing correction or exit market
- Cannot sustain −7.89% margin indefinitely

### Short-Term Actions (Next Quarter)

**3. Technology Category Expansion**
- Increase marketing spend allocation to Technology by 30%
- Currently 20% of orders but 51% of profit
- Expected incremental profit: $150,000–$200,000

**4. Q4 Preparation**
- Pre-position 35% of annual inventory by end of Q3
- Plan for 30% staffing increase for peak period

### Long-Term Actions (Year 1)

**5. Product Mix Rebalancing**
- Reduce Office Supplies from 61% → 45% of orders
- Grow Technology from 20% → 25% of orders
- Implement SKU rationalization for loss-making Office Supplies items

**6. Profitability Program**
- Current loss rate: 25.2% of all orders
- Target: <15% loss rate within 12 months
- Methods: pricing corrections, discount elimination, cost management

---

## 9. Limitations and Future Work

**Limitations:**
- Dataset covers 2011–2014 only; market conditions may have shifted significantly
- No demographic or customer lifetime value data available for deeper segmentation
- Causal direction in some correlations cannot be confirmed without additional data

**Future Work:**
- Build a predictive model for order-level profit prediction to proactively flag likely loss orders at point of discount request
- Time series forecasting for Q4 demand planning using ARIMA or Prophet
- Customer cohort analysis to identify high-LTV customer segments
- Geographic expansion analysis using the Canada model (+24.7% margin) as a benchmark

---

## 10. Conclusion

This analysis demonstrates that the business is fundamentally healthy — with consistent 18–27% annual growth and improving operational leverage — but is losing a significant portion of its potential profit to an unconstrained discounting culture. Three regions operate at negative margins, the product mix is heavily skewed toward low-profit items, and the most profitable category (Technology) is systematically underprioritized.

The three highest-impact interventions — discount controls, SE Asia strategic review, and Technology expansion — are estimated to generate $630,000–$800,000 in annual profit improvement, representing a 43–55% uplift on the 2014 profit base of $504,000.

All findings are statistically confirmed at p < 0.0001, providing high confidence for executive decision-making.

---

*Report prepared as part of MS Business Analytics portfolio — Mercy University New York*
