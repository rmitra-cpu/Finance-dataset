# Big Tech Net Profit Margins, FY2020–2024

Math 144 Personal Dataset Project

## Motivation

The five largest U.S. tech companies (Apple, Microsoft, Alphabet, Amazon and Meta) each generate hundreds of billions of dollars in revenue, but revenue alone doesn't show which company makes the most money. I am interested in how much profit a company keeps after it makes a sale.

**Big Question:** Does each of the largest U.S. tech companies keep a different share of its sales as profit? And is there a relationship between a company's net profit margin and how quickly its revenue grew from 2020 to 2024?

## Data Process

**Source.** Every number in the dataset comes from the companies' 10-K filings. These filings are reviewed by auditors and submitted to the SEC for transparency and regulatory compliance. All of the original documents are free to access on the [SEC EDGAR website](https://www.sec.gov/edgar/search/).

For every company and every fiscal year from 2020 to 2024, I recorded the following numbers:

- **Total revenue** (called "total net sales" by Amazon)
- **Net income**

**Cleaning and transformations.**

1. All values were saved in **millions of U.S. dollars**, the unit used throughout the 10-Ks.
2. The dataset contains one row for each company for each year, giving 5 × 5 = 25 observations in total.
3. I calculated `Net_Profit_Margin_Pct = 100 × Net_Income / Revenue` and rounded the values to two decimal places. `analysis.R` recalculates this column from the original columns every time it runs and flags any value that doesn't match.
4. **Fiscal year differences.** Apple's fiscal year ends in September and Microsoft's ends in June, while the other three companies follow the calendar year. I did not shift the fiscal years, so each row reflects the period the company actually reported. This means a "2022" entry covers a slightly different twelve-month period for each company.
5. **Negative values were kept.** Amazon reported a net loss in 2022 (−$2,722M), mainly because of a drop in the value of its investment in Rivian.

**Final dataset:** [`data/bigtech_profit_margins.csv`](data/bigtech_profit_margins.csv)

**To reproduce:** clone the repository and run `Rscript analysis.R` from the top folder (this requires the `ggplot2` package). The script saves the figure to `figures/` and prints every table shown below.

## Visualization

![Line chart of net profit margin by company, FY2020–2024](figures/margin_trend.png)

**Figure 1.** Net profit margin (net income as a percentage of revenue) for each company and year. Each line is one company, and its 2024 value is labeled at the right end. The gray line marks 0%; anything below it is a loss.

## Analysis

**Method:** Tukey's five-number summary and the 1.5 × IQR outlier rule.

| Company | Min | Q1 | Median | Q3 | Max | Mean | IQR |
|---|---|---|---|---|---|---|---|
| Microsoft | 30.96 | 34.15 | 35.96 | 36.45 | 36.69 | 34.84 | 2.30 |
| Meta | 19.90 | 28.98 | 33.38 | 33.90 | 37.91 | 30.81 | 4.92 |
| Alphabet | 21.20 | 22.06 | 24.01 | 28.60 | 29.51 | 25.08 | 6.54 |
| Apple | 20.91 | 23.97 | 25.31 | 25.31 | 25.88 | 24.28 | 1.34 |
| Amazon | −0.53 | 5.29 | 5.53 | 7.10 | 9.29 | 5.34 | 1.81 |

*Net profit margin (%), FY2020–2024.*

1. **Yes, the companies differ greatly in how they convert revenue into profit.** Microsoft's *minimum* margin (31.0%) is more than 20 percentage points higher than Amazon's *maximum* margin (9.3%). This is because Amazon is mainly a retail and shipping business, which typically has low margins. Microsoft and Meta, on the other hand, focus largely on software and advertising, where the cost of each additional sale is minimal.
2. **Variability also differs.** Apple and Microsoft show the least variability, with IQRs of 1.3 and 2.3. Alphabet and Meta show the most: Alphabet's IQR is 6.5, and Meta's range is about 18 percentage points.
3. **Outliers.** When all 25 company-years are considered together, the quartiles are Q1 = 20.91 and Q3 = 33.38, which puts the fences at 2.2% and 52.1%. The only value outside the fences is **Amazon 2022 (−0.5%)**, which corresponds to Amazon's net loss that year. Within each company's own data, the rule also flags **Meta 2022 (19.9%)** and **Apple 2020 (20.9%)** as outliers.

### Second Half of the Big Question: Margin vs. Revenue Growth

| Company | Avg. Margin (%) | Yearly Revenue Growth, 2020–2024 (%) |
|---|---|---|
| Microsoft | 34.84 | 14.42 |
| Meta | 30.81 | 17.61 |
| Alphabet | 25.08 | 17.68 |
| Apple | 24.28 | 9.25 |
| Amazon | 5.34 | 13.38 |

The correlation between average margin and revenue growth is **r = 0.27**, a weak relationship. Apple had the lowest growth but a mid-range margin, while Amazon grew at about the same pace as Microsoft with a margin almost seven times smaller. With only five companies, this correlation cannot be considered statistically significant.

**Limitations and next steps.** Five companies over five years is a small sample. For the final report, I want to add more large companies (e.g. Tesla or IBM) or break down a large company's revenue into its segments, such as Amazon Web Services and Amazon retail.
