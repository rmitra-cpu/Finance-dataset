# Big Tech Net Profit Margins, FY2020–2024

Math 144 Personal Dataset Project

## Motivation

The five largest U.S. tech companies (Apple, Microsoft, Alphabet, Amazon and Meta) all bring in hundreds of billions of dollars in revenue, but revenue alone only tells you which company is biggest. I wanted to know how much of each sales dollar these companies actually keep as profit.

**Big Question:** Do the largest U.S. tech companies turn revenue into profit at different rates? And is a company's net profit margin connected to how fast its revenue grew from 2020 to 2024?

## Data Process

**Source.** Every figure comes from the companies' annual 10-K filings, which are audited and filed with the SEC. They are available for free on [SEC EDGAR](https://www.sec.gov/edgar/search/). For each company and each fiscal year from 2020 to 2024, I recorded two numbers from the income statement:

- **Total revenue** (Amazon calls it "total net sales")
- **Net income** (Alphabet and Meta label it "net income"; Apple and Microsoft use the same term)

**Cleaning and transformation.**

1. All values were recorded in **millions of U.S. dollars**, which is the unit the 10-Ks use.
2. The data was stored in a "long" table with one row per company per year, for 5 × 5 = 25 rows.
3. I added `Net_Profit_Margin_Pct = 100 × Net_Income / Revenue`, rounded to two decimals. `analysis.R` recomputes this column from the raw columns and stops if any value disagrees.
4. **Fiscal years differ.** Apple's fiscal year ends in late September and Microsoft's ends in June, while the other three follow the calendar year. I labeled each row with the fiscal year the company reports instead of shifting dates, so "2022" means slightly different 12-month windows for different companies.
5. **Negative values were kept.** Amazon reported a net loss in 2022 (−$2,722M), mostly because of a write-down of its Rivian investment. That loss is real, so I kept it.

**Final dataset:** [`data/bigtech_profit_margins.csv`](data/bigtech_profit_margins.csv)

| Column | Description |
|---|---|
| `Company` | Apple, Microsoft, Alphabet, Amazon, Meta |
| `Fiscal_Year` | 2020–2024, as reported by the company |
| `Revenue_Millions` | Total revenue, $ millions |
| `Net_Income_Millions` | Net income, $ millions (negative = loss) |
| `Net_Profit_Margin_Pct` | Net income ÷ revenue × 100 |

**To reproduce:** clone the repo and run `Rscript analysis.R` from the top folder (this needs the `ggplot2` package). The script saves the figure to `figures/` and prints every table shown below.

## Visualization

![Line chart of net profit margin by company, FY2020–2024](figures/margin_trend.png)

**Figure 1.** Net profit margin (net income as a percentage of revenue) for each company and year. Each line is one company. Its 2024 value is labeled at the right end, so the lines can be identified without relying on color alone. The gray line marks 0%: anything below it is a loss.

**What it shows:**
- **The companies fall into clear tiers.** Microsoft stays between 31% and 37% every year. Amazon never goes above 10%, even though it has the largest revenue of the five.
- **2022 was a bad year for most of them.** Meta's margin dropped from 33% to 20%, Alphabet's fell from 30% to 21%, and Amazon posted a loss. Microsoft and Apple barely moved.
- **By 2024 margins had recovered,** and Meta passed Microsoft to have the highest margin in the group (37.9%).

I chose a line chart because the data is a time series for a small number of groups. I considered a grouped bar chart, but with 25 bars it was hard to follow any one company across years.

## Analysis

**Method: Tukey's five-number summary and the 1.5 × IQR outlier rule** (exploratory data analysis).

| Company | Min | Q1 | Median | Q3 | Max | Mean | IQR |
|---|---|---|---|---|---|---|---|
| Microsoft | 30.96 | 34.15 | 35.96 | 36.45 | 36.69 | 34.84 | 2.30 |
| Meta | 19.90 | 28.98 | 33.38 | 33.90 | 37.91 | 30.81 | 4.92 |
| Alphabet | 21.20 | 22.06 | 24.01 | 28.60 | 29.51 | 25.08 | 6.54 |
| Apple | 20.91 | 23.97 | 25.31 | 25.31 | 25.88 | 24.28 | 1.34 |
| Amazon | −0.53 | 5.29 | 5.53 | 7.10 | 9.29 | 5.34 | 1.81 |

*Net profit margin, %, FY2020–2024. Quartiles are Tukey's hinges (R's `fivenum()`).*

**What I learned:**

1. **Yes, the companies convert revenue to profit at very different rates.** Microsoft's *lowest* margin (31.0%) is higher than Amazon's *highest* (9.3%) by more than 20 percentage points. Amazon's business is dominated by retail and shipping, which have thin margins, while Microsoft and Meta mostly sell software and advertising, where each extra sale costs very little.
2. **Stability differs too.** Apple (IQR 1.3) and Microsoft (IQR 2.3) are the most consistent. Alphabet (IQR 6.5) and Meta (range of 18 points) swing the most, which makes sense because advertising revenue drops quickly when the economy slows, as it did in 2022.
3. **Outliers.** Pooling all 25 company-years gives Q1 = 20.91, Q3 = 33.38 and fences at 2.2% and 52.1%. The only point outside them is **Amazon 2022 (−0.5%)**, the net loss. Within each company's own data, the rule also flags **Meta 2022 (19.9%)** and **Apple 2020 (20.9%)**. With only five years per company, these within-company flags are a hint rather than strong evidence.

**Second half of the Big Question: margin vs. revenue growth**

| Company | Avg. margin (%) | Revenue growth per year, 2020–24 (%) |
|---|---|---|
| Microsoft | 34.84 | 14.42 |
| Meta | 30.81 | 17.61 |
| Alphabet | 25.08 | 17.68 |
| Apple | 24.28 | 9.25 |
| Amazon | 5.34 | 13.38 |

The correlation between average margin and revenue growth is **r = 0.27**, which is weak. Apple has the slowest growth with a middle-of-the-pack margin, and Amazon grows about as fast as Microsoft with a margin nearly seven times smaller. With only five companies, this data doesn't show a meaningful link between growth and profitability. **Business model** (software and ads vs. retail and hardware) explains the margin gaps much better than growth does.

**Limitations and next steps.** Five companies over five years is a small sample. For the final submission I'd like to add more large tech companies (e.g. Nvidia, Netflix, Salesforce) or break revenue into business segments, such as Amazon Web Services vs. Amazon retail, to test the business-model explanation directly.
