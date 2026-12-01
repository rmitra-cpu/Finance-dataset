# Math 144 Personal Dataset Project: Big Tech net profit margins, FY2020-2024
# Run from the repository root:  Rscript analysis.R
# Produces figures/margin_trend.png and prints the summary tables used in the README.

library(ggplot2)

# ---- 1. Load data ---------------------------------------------------------
bt <- read.csv("data/bigtech_profit_margins.csv")

# Recompute the margin from the raw columns as a check on the stored column
bt$Margin_Check <- round(100 * bt$Net_Income_Millions / bt$Revenue_Millions, 2)
stopifnot(all(abs(bt$Margin_Check - bt$Net_Profit_Margin_Pct) < 0.01))

# Fixed company order (highest to lowest average margin) so colors and rows
# always refer to the same company
avg_margin <- sort(tapply(bt$Net_Profit_Margin_Pct, bt$Company, mean), decreasing = TRUE)
bt$Company <- factor(bt$Company, levels = names(avg_margin))

# ---- 2. Visualization: margin over time -----------------------------------
company_colors <- c(Microsoft = "#257de0", Meta = "#f47230", Alphabet = "#00b894",
                    Apple = "#f2a600", Amazon = "#ee7fac")

end_labels <- subset(bt, Fiscal_Year == 2024)

p <- ggplot(bt, aes(Fiscal_Year, Net_Profit_Margin_Pct, color = Company)) +
  geom_hline(yintercept = 0, color = "grey60", linewidth = 0.4) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.6) +
  geom_text(data = end_labels,
            aes(label = paste0(Company, "  ", sprintf("%.1f%%", Net_Profit_Margin_Pct))),
            hjust = 0, nudge_x = 0.12, size = 3.6, color = "grey20",
            show.legend = FALSE) +
  annotate("text", x = 2022, y = -0.53, label = "Amazon 2022: net loss (-0.5%)",
           vjust = 1.8, size = 3.2, color = "grey30") +
  scale_color_manual(values = company_colors) +
  scale_x_continuous(breaks = 2020:2024, limits = c(2020, 2025.1)) +
  scale_y_continuous(labels = function(x) paste0(x, "%"), limits = c(-5, 40),
                     breaks = seq(0, 40, 10)) +
  labs(title = "Net profit margin of the five largest U.S. tech companies, FY2020-2024",
       subtitle = "Net income as a share of revenue. Microsoft and Meta keep the most of each sales dollar; Amazon the least.",
       x = "Fiscal year (as reported by each company)",
       y = "Net profit margin",
       color = NULL,
       caption = "Source: company 10-K filings (SEC EDGAR). Apple's fiscal year ends in September, Microsoft's in June.") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(color = "grey90"),
        legend.position = "top",
        legend.justification = "left",
        plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey30"),
        plot.caption = element_text(color = "grey40", hjust = 0))

dir.create("figures", showWarnings = FALSE)
ggsave("figures/margin_trend.png", p, width = 10, height = 6, dpi = 200, bg = "white")

# ---- 3. Analysis: Tukey five-number summary + IQR outlier rule -------------
five_num <- do.call(rbind, lapply(split(bt$Net_Profit_Margin_Pct, bt$Company), function(x) {
  f <- fivenum(x)
  data.frame(Min = f[1], Q1 = f[2], Median = f[3], Q3 = f[4], Max = f[5],
             Mean = round(mean(x), 2), IQR = round(f[4] - f[2], 2))
}))
cat("\nFive-number summary of net profit margin (%) by company:\n")
print(five_num)

# Pooled across all 25 company-years
all_f <- fivenum(bt$Net_Profit_Margin_Pct)
iqr <- all_f[4] - all_f[2]
fences <- c(lower = all_f[2] - 1.5 * iqr, upper = all_f[4] + 1.5 * iqr)
cat("\nPooled five-number summary:", all_f, "\n")
cat("Tukey fences (1.5 x IQR):", round(fences, 2), "\n")
out <- bt[bt$Net_Profit_Margin_Pct < fences["lower"] | bt$Net_Profit_Margin_Pct > fences["upper"],
          c("Company", "Fiscal_Year", "Net_Profit_Margin_Pct")]
cat("Pooled outliers:\n"); print(out, row.names = FALSE)

# Within-company outliers (each company's own fences)
cat("\nWithin-company outliers:\n")
for (co in levels(bt$Company)) {
  x <- bt[bt$Company == co, ]
  f <- fivenum(x$Net_Profit_Margin_Pct); r <- f[4] - f[2]
  flag <- x$Net_Profit_Margin_Pct < f[2] - 1.5 * r | x$Net_Profit_Margin_Pct > f[4] + 1.5 * r
  if (any(flag)) print(x[flag, c("Company", "Fiscal_Year", "Net_Profit_Margin_Pct")], row.names = FALSE)
}

# ---- 4. Second half of the Big Question: margin vs revenue growth ----------
growth <- do.call(rbind, lapply(split(bt, bt$Company), function(d) {
  r0 <- d$Revenue_Millions[d$Fiscal_Year == 2020]; r1 <- d$Revenue_Millions[d$Fiscal_Year == 2024]
  data.frame(Company = d$Company[1],
             Avg_Margin = round(mean(d$Net_Profit_Margin_Pct), 2),
             Revenue_CAGR_Pct = round(100 * ((r1 / r0)^(1 / 4) - 1), 2))
}))
cat("\nAverage margin vs revenue growth (compound annual, 2020-2024):\n")
print(growth, row.names = FALSE)
cat("Correlation (n = 5):", round(cor(growth$Avg_Margin, growth$Revenue_CAGR_Pct), 3), "\n")
