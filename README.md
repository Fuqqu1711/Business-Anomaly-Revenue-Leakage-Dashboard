# Which discounts put margins at risk?

Discounts of **40% or more** accounted for **80.28% of gross losses**. This retail analysis compares profit across discount bands and identifies the product groups that merit a pricing review.

![Loss rates by discount band and gross loss by product group. Binders have the largest gross loss.](Overview.svg)

[Download interactive dashboard](https://github.com/Fuqqu1711/Business-Anomaly-Revenue-Leakage-Dashboard/raw/refs/heads/main/Dashboard.html) · [Power BI file](Business%20Anomaly%20%26%20Revenue%20Leakage%20Analysis%20Dashboard.pbix) · [SQL analysis](analysis/metrics.sql)

Open the downloaded HTML file in a browser to explore the results by region, switch between charts and tables, or export a CSV. The dashboard runs offline and contains only aggregate figures.

## What the data shows

| Measure | Result |
|---|---:|
| Sales lines across 5,009 orders | 9,994 |
| Lines with negative profit | 1,871 |
| Orders with at least one loss-making line | 1,318 |
| Gross loss before positive profits | 156,131.86 |
| Net profit across the full file | 286,397.79 |

**18.72%** is the share of sales lines with negative profit (1,871 ÷ 9,994). A single order can contain both profitable and loss-making items. The source flag matches the profit test on every line.

## Pricing decision

At discounts of 40% or more, 1,113 of 1,139 lines lost money. Binders, tables and machines accounted for the largest gross losses across all discounts. Start with an approval review for deep discounts in those groups. Compare similar products and fulfilment costs before changing pricing.

## Method

The dashboard compares regions. The SQL checks use the full sample. Gross loss adds the magnitude of negative profits, and net profit includes all lines. Monetary values use the source file’s units.

The two cleaned CSV files in this repository are identical. The analysis reads only `Cleaned.csv` and treats the smaller loss-only export as a subset. Appending the files would double-count records.

## Reproduce the headline figures

The input is the cleaned 9,994-line sales file. Python reads it using Windows-1252 encoding. The [Python script](analysis/check.py) loads selected fields into a temporary SQLite database in memory. Run it from the repository root with Python 3.10 or later.

~~~sh
python analysis/check.py
~~~

## Power BI design

The [report theme](ReportTheme.json) uses the palette and type sizes of the portfolio view. In Power BI Desktop, import it through **View → Themes → Browse for themes**. It sets styling defaults. The interactive HTML view is a separate layout, and the original Power BI file is preserved.

---

**Furqaan Panwala** · [Analytics portfolio](https://github.com/Fuqqu1711/Business-Anomaly-Revenue-Leakage-Dashboard/blob/main/PORTFOLIO.md) · [GitHub](https://github.com/Fuqqu1711)
