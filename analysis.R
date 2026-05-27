# =============================================================================
# Product Sales Data Analysis
# Author: Muhammad Shaheryar Wasim
# GitHub: MSW-yar
# Description: Comprehensive analysis of retail sales data (2011-2014) to
#              identify top-performing products, regional sales patterns,
#              and trends affecting business profitability.
# =============================================================================

# -----------------------------------------------------------------------------
# 1. LOAD LIBRARIES
# -----------------------------------------------------------------------------

library(tidyverse)      # Data manipulation and visualization
library(lubridate)      # Date handling
library(corrplot)       # Correlation matrix visualization
library(scales)         # Axis formatting
library(gridExtra)      # Multi-panel plots
library(ggplot2)        # Visualization
library(dplyr)          # Data wrangling
library(readr)          # CSV reading
library(knitr)          # Reporting


# -----------------------------------------------------------------------------
# 2. LOAD DATA
# -----------------------------------------------------------------------------

# Load the dataset (update path as needed)
df_raw <- read_csv("data/sales_data.csv")

cat("Dataset loaded successfully.\n")
cat("Rows:", nrow(df_raw), "\n")
cat("Columns:", ncol(df_raw), "\n")


# -----------------------------------------------------------------------------
# 3. DATA CLEANING & PREPARATION
# -----------------------------------------------------------------------------

# 3.1 Inspect structure
glimpse(df_raw)
summary(df_raw)

# 3.2 Check missing values
cat("\nMissing values per column:\n")
colSums(is.na(df_raw))

# 3.3 Check duplicates
cat("\nDuplicate rows:", sum(duplicated(df_raw)), "\n")

# 3.4 Convert data types
df_clean <- df_raw %>%
  mutate(
    order_date  = as.Date(order_date, format = "%Y-%m-%d"),
    ship_date   = as.Date(ship_date,  format = "%Y-%m-%d"),
    category    = as.factor(category),
    sub_category = as.factor(sub_category),
    segment     = as.factor(segment),
    region      = as.factor(region),
    market      = as.factor(market)
  ) %>%
  # Drop customer_name for privacy
  select(-any_of("customer_name"))

# 3.5 Engineer temporal features
df_clean <- df_clean %>%
  mutate(
    year          = year(order_date),
    month         = month(order_date),
    quarter       = quarter(order_date),
    day_of_week   = wday(order_date, label = TRUE),
    season        = case_when(
      month %in% c(12, 1, 2) ~ "Winter",
      month %in% c(3, 4, 5)  ~ "Spring",
      month %in% c(6, 7, 8)  ~ "Summer",
      TRUE                    ~ "Fall"
    ),
    is_quarter_end = month %in% c(3, 6, 9, 12),
    is_year_end    = month == 12
  )

# 3.6 Engineer performance features
df_clean <- df_clean %>%
  mutate(
    profit_margin     = ifelse(sales > 0, profit / sales * 100, NA),
    has_discount      = discount > 0,
    discount_pct      = discount * 100,
    shipping_ratio    = ifelse(sales > 0, shipping_cost / sales, NA),
    revenue_per_unit  = ifelse(quantity > 0, sales / quantity, NA),
    profit_per_unit   = ifelse(quantity > 0, profit / quantity, NA),
    order_value_bracket = case_when(
      sales < 100  ~ "Low (<$100)",
      sales < 500  ~ "Medium ($100-$500)",
      sales < 1000 ~ "High ($500-$1K)",
      TRUE         ~ "Premium (>$1K)"
    ),
    profit_category = case_when(
      profit < 0   ~ "Loss",
      profit < 50  ~ "Low Profit",
      profit < 200 ~ "Medium Profit",
      TRUE         ~ "High Profit"
    )
  )

cat("\nFinal clean dataset: ", nrow(df_clean), "rows x", ncol(df_clean), "columns\n")


# -----------------------------------------------------------------------------
# 4. DESCRIPTIVE STATISTICS
# -----------------------------------------------------------------------------

cat("\n===== NUMERIC SUMMARY =====\n")
df_clean %>%
  select(sales, profit, quantity, discount, shipping_cost) %>%
  summary() %>%
  print()

# Distribution shape
cat("\n===== SKEWNESS CHECK =====\n")
numeric_vars <- c("sales", "profit", "quantity", "discount", "shipping_cost")
for (v in numeric_vars) {
  sk <- (mean(df_clean[[v]], na.rm=TRUE) - median(df_clean[[v]], na.rm=TRUE)) /
        sd(df_clean[[v]], na.rm=TRUE)
  cat(v, "- Pearson Skewness:", round(sk, 3), "\n")
}

# Outlier detection using IQR
cat("\n===== OUTLIER SUMMARY =====\n")
for (col in numeric_vars) {
  Q1  <- quantile(df_clean[[col]], 0.25, na.rm=TRUE)
  Q3  <- quantile(df_clean[[col]], 0.75, na.rm=TRUE)
  IQR <- Q3 - Q1
  lower <- Q1 - 1.5 * IQR
  upper <- Q3 + 1.5 * IQR
  n_out <- sum(df_clean[[col]] < lower | df_clean[[col]] > upper, na.rm=TRUE)
  pct   <- round(n_out / nrow(df_clean) * 100, 2)
  cat(sprintf("%s: %d outliers (%.2f%%) | Range: [%.2f, %.2f]\n",
              col, n_out, pct, lower, upper))
}
cat("All outliers retained - represent legitimate business data\n")


# -----------------------------------------------------------------------------
# 5. QUESTION 1 — WHICH PRODUCTS ARE PERFORMING WELL?
# -----------------------------------------------------------------------------

cat("\n===== TOP 15 PRODUCTS BY TOTAL SALES REVENUE =====\n")
top_products_revenue <- df_clean %>%
  group_by(product_name) %>%
  summarise(
    total_sales       = sum(sales, na.rm=TRUE),
    num_orders        = n(),
    avg_order_value   = mean(sales, na.rm=TRUE),
    category          = first(category),
    .groups = "drop"
  ) %>%
  arrange(desc(total_sales)) %>%
  head(15)
print(top_products_revenue)

cat("\n===== TOP 15 PRODUCTS BY TOTAL PROFIT =====\n")
top_products_profit <- df_clean %>%
  group_by(product_name) %>%
  summarise(
    total_profit      = sum(profit, na.rm=TRUE),
    total_sales       = sum(sales, na.rm=TRUE),
    num_orders        = n(),
    profit_margin_pct = sum(profit, na.rm=TRUE) / sum(sales, na.rm=TRUE) * 100,
    category          = first(category),
    .groups = "drop"
  ) %>%
  arrange(desc(total_profit)) %>%
  head(15)
print(top_products_profit)

cat("\n===== CATEGORY PERFORMANCE SUMMARY =====\n")
category_performance <- df_clean %>%
  group_by(category) %>%
  summarise(
    total_sales       = sum(sales, na.rm=TRUE),
    total_profit      = sum(profit, na.rm=TRUE),
    num_orders        = n(),
    avg_order_value   = mean(sales, na.rm=TRUE),
    profit_margin_pct = sum(profit, na.rm=TRUE) / sum(sales, na.rm=TRUE) * 100,
    .groups = "drop"
  ) %>%
  arrange(desc(total_profit))
print(category_performance)


# -----------------------------------------------------------------------------
# 6. QUESTION 2 — WHICH REGIONS HAVE HIGHEST SALES?
# -----------------------------------------------------------------------------

cat("\n===== SALES BY REGION (All 13 regions) =====\n")
region_sales <- df_clean %>%
  group_by(region) %>%
  summarise(
    total_sales       = sum(sales, na.rm=TRUE),
    total_profit      = sum(profit, na.rm=TRUE),
    num_orders        = n(),
    avg_order_value   = mean(sales, na.rm=TRUE),
    profit_margin_pct = sum(profit, na.rm=TRUE) / sum(sales, na.rm=TRUE) * 100,
    loss_rate         = mean(profit < 0, na.rm=TRUE) * 100,
    .groups = "drop"
  ) %>%
  arrange(desc(total_sales))
print(region_sales)

cat("\n===== MARKET LEVEL PERFORMANCE =====\n")
market_performance <- df_clean %>%
  group_by(market) %>%
  summarise(
    total_sales       = sum(sales, na.rm=TRUE),
    total_profit      = sum(profit, na.rm=TRUE),
    profit_margin_pct = sum(profit, na.rm=TRUE) / sum(sales, na.rm=TRUE) * 100,
    .groups = "drop"
  ) %>%
  arrange(desc(total_sales))
print(market_performance)


# -----------------------------------------------------------------------------
# 7. QUESTION 3 — WHAT TRENDS ARE AFFECTING SALES?
# -----------------------------------------------------------------------------

# 7.1 Year-over-Year Growth
cat("\n===== YEAR-OVER-YEAR GROWTH =====\n")
yoy_growth <- df_clean %>%
  group_by(year) %>%
  summarise(
    total_sales  = sum(sales, na.rm=TRUE),
    total_profit = sum(profit, na.rm=TRUE),
    num_orders   = n(),
    loss_rate    = mean(profit < 0, na.rm=TRUE) * 100,
    .groups = "drop"
  ) %>%
  arrange(year) %>%
  mutate(
    sales_growth  = (total_sales  / lag(total_sales)  - 1) * 100,
    profit_growth = (total_profit / lag(total_profit) - 1) * 100
  )
print(yoy_growth)

# 7.2 Seasonal patterns
cat("\n===== SEASONAL PATTERNS =====\n")
seasonal <- df_clean %>%
  group_by(quarter) %>%
  summarise(
    avg_sales       = mean(sales, na.rm=TRUE),
    total_sales     = sum(sales, na.rm=TRUE),
    avg_profit      = mean(profit, na.rm=TRUE),
    pct_annual_sales = sum(sales, na.rm=TRUE) / sum(df_clean$sales, na.rm=TRUE) * 100,
    .groups = "drop"
  )
print(seasonal)

monthly <- df_clean %>%
  group_by(month) %>%
  summarise(
    avg_profit = mean(profit, na.rm=TRUE),
    .groups = "drop"
  ) %>%
  arrange(month)
print(monthly)

# 7.3 Discount trend
cat("\n===== DISCOUNT ANALYSIS =====\n")
cat("Average discount rate:", round(mean(df_clean$discount, na.rm=TRUE) * 100, 1), "%\n")
cat("Orders with discount:", round(mean(df_clean$has_discount, na.rm=TRUE) * 100, 1), "%\n")


# -----------------------------------------------------------------------------
# 8. CORRELATION ANALYSIS
# -----------------------------------------------------------------------------

cat("\n===== CORRELATION MATRIX =====\n")
corr_vars <- df_clean %>%
  select(sales, quantity, discount, profit, shipping_cost) %>%
  na.omit()

corr_matrix <- cor(corr_vars)
print(round(corr_matrix, 3))

# Discount impact on profit by category
cat("\n===== DISCOUNT IMPACT BY CATEGORY =====\n")
discount_impact <- df_clean %>%
  group_by(category, has_discount) %>%
  summarise(
    avg_profit = mean(profit, na.rm=TRUE),
    n          = n(),
    .groups = "drop"
  ) %>%
  pivot_wider(names_from = has_discount, values_from = c(avg_profit, n),
              names_prefix = "") %>%
  rename(no_discount_profit = `avg_profit_FALSE`,
         with_discount_profit = `avg_profit_TRUE`)
print(discount_impact)


# -----------------------------------------------------------------------------
# 9. INFERENTIAL STATISTICS
# -----------------------------------------------------------------------------

# Test 1: Do discounts significantly reduce profit?
cat("\n===== HYPOTHESIS TEST 1: Discount Impact on Profit =====\n")
cat("H0: Discounts do NOT affect profit\n")
cat("H1: Discounts significantly reduce profit\n")

no_disc  <- df_clean$profit[!df_clean$has_discount]
with_disc <- df_clean$profit[df_clean$has_discount]

cat("Mean profit WITHOUT discount: $", round(mean(no_disc, na.rm=TRUE), 2), "\n")
cat("Mean profit WITH discount:    $", round(mean(with_disc, na.rm=TRUE), 2), "\n")
cat("Difference: $", round(mean(no_disc, na.rm=TRUE) - mean(with_disc, na.rm=TRUE), 2), "\n")

result1 <- wilcox.test(no_disc, with_disc, alternative = "greater")
cat("Mann-Whitney U p-value:", result1$p.value, "\n")
if (result1$p.value < 0.05) {
  cat("RESULT: REJECT H0 — Discounts SIGNIFICANTLY reduce profit\n")
}

# Test 2: Regional profit margin differences
cat("\n===== HYPOTHESIS TEST 2: Regional Profit Differences =====\n")
cat("H0: Profit margins are EQUAL across all regions\n")

result2 <- kruskal.test(profit ~ region, data = df_clean)
cat("Kruskal-Wallis p-value:", result2$p.value, "\n")
if (result2$p.value < 0.05) {
  cat("RESULT: REJECT H0 — Profit margins SIGNIFICANTLY differ by region\n")
}

# Test 3: Category profitability differences
cat("\n===== HYPOTHESIS TEST 3: Category Profitability =====\n")
cat("H0: Average profit is EQUAL across all categories\n")

result3 <- kruskal.test(profit ~ category, data = df_clean)
cat("Kruskal-Wallis p-value:", result3$p.value, "\n")
if (result3$p.value < 0.05) {
  cat("RESULT: REJECT H0 — Categories have SIGNIFICANTLY different profit levels\n")
}

# Customer segment analysis
cat("\n===== CUSTOMER SEGMENT ANALYSIS =====\n")
segment_analysis <- df_clean %>%
  group_by(segment) %>%
  summarise(
    total_orders      = n(),
    total_revenue     = sum(sales, na.rm=TRUE),
    total_profit      = sum(profit, na.rm=TRUE),
    avg_profit_order  = mean(profit, na.rm=TRUE),
    profit_margin_pct = sum(profit, na.rm=TRUE) / sum(sales, na.rm=TRUE) * 100,
    .groups = "drop"
  ) %>%
  arrange(desc(total_revenue))
print(segment_analysis)


# -----------------------------------------------------------------------------
# 10. VISUALIZATIONS
# -----------------------------------------------------------------------------

# Plot 1: Top 10 Products by Revenue
p1 <- top_products_revenue %>%
  head(10) %>%
  ggplot(aes(x = reorder(product_name, total_sales), y = total_sales / 1000, fill = category)) +
  geom_col() +
  coord_flip() +
  labs(title = "Top 10 Products by Total Sales Revenue",
       x = NULL, y = "Total Sales ($K)", fill = "Category") +
  scale_y_continuous(labels = dollar_format(suffix = "K", prefix = "$")) +
  theme_minimal(base_size = 11)

ggsave("plots/01_top_products_revenue.png", p1, width = 10, height = 6, dpi = 150)

# Plot 2: Category Profitability
p2 <- category_performance %>%
  ggplot(aes(x = category, y = profit_margin_pct, fill = category)) +
  geom_col() +
  geom_text(aes(label = paste0(round(profit_margin_pct, 1), "%")), vjust = -0.4, size = 4) +
  labs(title = "Profit Margin % by Category",
       x = "Category", y = "Profit Margin (%)") +
  theme_minimal(base_size = 11) +
  theme(legend.position = "none")

ggsave("plots/02_category_profit_margin.png", p2, width = 8, height = 5, dpi = 150)

# Plot 3: Regional Profit Margins (Diverging Bar)
p3 <- region_sales %>%
  ggplot(aes(x = reorder(region, profit_margin_pct),
             y = profit_margin_pct,
             fill = profit_margin_pct > 0)) +
  geom_col() +
  coord_flip() +
  scale_fill_manual(values = c("TRUE" = "#2ECC71", "FALSE" = "#E74C3C"),
                    labels = c("Loss", "Profitable")) +
  labs(title = "Regional Profit Margins — Profitable vs Loss Regions",
       x = NULL, y = "Avg Profit Margin (%)", fill = "Status") +
  theme_minimal(base_size = 11)

ggsave("plots/03_regional_profit_margins.png", p3, width = 10, height = 6, dpi = 150)

# Plot 4: Annual Sales Growth
p4 <- yoy_growth %>%
  ggplot(aes(x = year, y = total_sales / 1e6)) +
  geom_col(fill = "#3498DB") +
  geom_text(aes(label = paste0("$", round(total_sales / 1e6, 1), "M")),
            vjust = -0.4, size = 4) +
  labs(title = "Annual Sales Growth 2011–2014",
       x = "Year", y = "Total Sales ($M)") +
  scale_y_continuous(labels = dollar_format(suffix = "M", prefix = "$")) +
  theme_minimal(base_size = 11)

ggsave("plots/04_annual_sales_growth.png", p4, width = 8, height = 5, dpi = 150)

# Plot 5: Discount Impact on Profit
discount_summary <- data.frame(
  Status = c("No Discount", "With Discount"),
  Avg_Profit = c(mean(no_disc, na.rm=TRUE), mean(with_disc, na.rm=TRUE))
)

p5 <- discount_summary %>%
  ggplot(aes(x = Status, y = Avg_Profit, fill = Avg_Profit > 0)) +
  geom_col(width = 0.5) +
  geom_text(aes(label = paste0("$", round(Avg_Profit, 2))),
            vjust = ifelse(discount_summary$Avg_Profit > 0, -0.4, 1.2), size = 5) +
  scale_fill_manual(values = c("TRUE" = "#2ECC71", "FALSE" = "#E74C3C")) +
  labs(title = "Discount Impact on Average Profit per Order",
       subtitle = "Discounting costs ~$75 per order (p < 0.0001)",
       x = NULL, y = "Average Profit ($)") +
  theme_minimal(base_size = 11) +
  theme(legend.position = "none")

ggsave("plots/05_discount_impact.png", p5, width = 7, height = 5, dpi = 150)

# Plot 6: Quarterly Seasonal Pattern
p6 <- seasonal %>%
  ggplot(aes(x = factor(quarter, labels = c("Q1","Q2","Q3","Q4")),
             y = pct_annual_sales, fill = factor(quarter))) +
  geom_col() +
  geom_text(aes(label = paste0(round(pct_annual_sales, 1), "%")),
            vjust = -0.4, size = 4) +
  labs(title = "Seasonal Sales Pattern — Q4 Dominates",
       x = "Quarter", y = "Share of Annual Sales (%)") +
  theme_minimal(base_size = 11) +
  theme(legend.position = "none")

ggsave("plots/06_quarterly_seasonal_pattern.png", p6, width = 7, height = 5, dpi = 150)

# Plot 7: Correlation Matrix
png("plots/07_correlation_matrix.png", width = 700, height = 600, res = 120)
corrplot(corr_matrix,
         method = "circle",
         type   = "upper",
         tl.col = "black",
         tl.srt = 45,
         title  = "Correlation Matrix: Numeric Variables",
         mar    = c(0, 0, 2, 0))
dev.off()

# Plot 8: Monthly Profit Pattern
p8 <- monthly %>%
  ggplot(aes(x = month, y = avg_profit)) +
  geom_line(color = "#3498DB", size = 1.2) +
  geom_point(color = "#E74C3C", size = 3) +
  geom_hline(yintercept = mean(monthly$avg_profit), linetype = "dashed", color = "gray50") +
  scale_x_continuous(breaks = 1:12,
                     labels = month.abb) +
  labs(title = "Monthly Average Profit Pattern",
       subtitle = "October peak, April trough",
       x = "Month", y = "Avg Profit per Order ($)") +
  theme_minimal(base_size = 11)

ggsave("plots/08_monthly_profit_pattern.png", p8, width = 9, height = 5, dpi = 150)

# Plot 9: Sales vs Profit Scatter
p9 <- df_clean %>%
  sample_n(min(5000, nrow(df_clean))) %>%
  ggplot(aes(x = sales, y = profit, color = category)) +
  geom_point(alpha = 0.4, size = 1) +
  geom_smooth(method = "lm", se = FALSE, color = "black", size = 0.8) +
  scale_x_continuous(labels = dollar_format()) +
  scale_y_continuous(labels = dollar_format()) +
  labs(title = "Sales vs Profit Relationship (r = 0.49)",
       subtitle = "Strong positive correlation — sales value drives profit",
       x = "Sales ($)", y = "Profit ($)", color = "Category") +
  theme_minimal(base_size = 11)

ggsave("plots/09_sales_vs_profit.png", p9, width = 9, height = 6, dpi = 150)

# Plot 10: Discount vs Profit
p10 <- df_clean %>%
  sample_n(min(3000, nrow(df_clean))) %>%
  ggplot(aes(x = discount * 100, y = profit, color = category)) +
  geom_point(alpha = 0.3, size = 1) +
  geom_smooth(method = "lm", se = FALSE, size = 1) +
  labs(title = "Discount Rate vs Profit (r = -0.316)",
       subtitle = "Negative correlation — higher discounts destroy profit",
       x = "Discount (%)", y = "Profit ($)", color = "Category") +
  theme_minimal(base_size = 11)

ggsave("plots/10_discount_vs_profit.png", p10, width = 9, height = 6, dpi = 150)

cat("\nAll plots saved to /plots directory\n")


# -----------------------------------------------------------------------------
# 11. KEY FINDINGS SUMMARY
# -----------------------------------------------------------------------------

cat("\n")
cat("============================================================\n")
cat("                  KEY FINDINGS SUMMARY                      \n")
cat("============================================================\n")
cat("\nStatistically Proven (All p < 0.05):\n")
cat("  1. Discounts reduce profit by ~$75/order (Mann-Whitney p=0.0000)\n")
cat("  2. Regional profit differences are significant (Kruskal-Wallis p=0.0000)\n")
cat("  3. Category profit differences are significant (Kruskal-Wallis p=0.0000)\n")
cat("\nTop Products by Revenue:\n")
cat("  1. Apple Smart Phone   - $86,936\n")
cat("  2. Cisco Smart Phone   - $76,441\n")
cat("  3. Motorola Smart Phone - $73,159\n")
cat("\nCategory Performance:\n")
cat("  Technology:     $4.7M sales | 14.0% margin\n")
cat("  Furniture:      $4.1M sales |  7.0% margin (UNDERPERFORMING)\n")
cat("  Office Supplies:$3.8M sales | 13.7% margin\n")
cat("\nRegional Performance:\n")
cat("  Best:    Canada +24.7% | West +21.9% | North Asia +18.0%\n")
cat("  Problem: Africa -14.5% | EMEA -14.2% | SE Asia -7.89%\n")
cat("\nGrowth Trend:\n")
cat("  2011 $2.3M → 2014 $4.3M (+90% total | Profit +103%)\n")
cat("  Average YoY growth: +23.9%\n")
cat("\nBusiness Priorities:\n")
cat("  1. Reduce heavy discounting — costs $75/order = $960K/year\n")
cat("  2. Fix problem regions — SE Asia, EMEA, Africa negative margins\n")
cat("  3. Promote Technology — 4x more profitable than Office Supplies\n")
cat("============================================================\n")
