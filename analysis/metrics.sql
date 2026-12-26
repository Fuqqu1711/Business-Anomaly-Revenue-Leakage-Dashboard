-- Each row is a sales line. An order can contain profitable and unprofitable lines.
SELECT COUNT(*) AS sales_lines,
       COUNT(DISTINCT line_id) AS distinct_lines,
       COUNT(DISTINCT order_id) AS orders,
       SUM(profit < 0) AS loss_lines,
       COUNT(DISTINCT CASE WHEN profit < 0 THEN order_id END) AS affected_orders,
       ROUND(100.0 * SUM(profit < 0) / COUNT(*), 2) AS loss_line_pct,
       ROUND(-SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END), 2) AS gross_loss,
       ROUND(SUM(profit), 2) AS net_profit,
       SUM((profit < 0) <> (flag = 'Revenue Leakage')) AS flag_mismatches
FROM sales;

-- Compare within each discount band. Count the line once, regardless of quantity.
WITH grouped AS (
    SELECT CASE WHEN discount = 0 THEN '0%'
                WHEN discount < 0.20 THEN 'Above 0% to under 20%'
                WHEN discount < 0.40 THEN '20% to under 40%'
                WHEN discount < 0.50 THEN '40% to under 50%'
                ELSE '50% and above' END AS band,
           discount, profit
    FROM sales
)
SELECT band, COUNT(*) AS lines, SUM(profit < 0) AS loss_lines,
       ROUND(100.0 * SUM(profit < 0) / COUNT(*), 2) AS loss_line_pct
FROM grouped
GROUP BY band
ORDER BY MIN(discount);

-- Gross loss is the magnitude of negative profit before profitable lines offset it.
WITH losses AS (
    SELECT discount, -profit AS loss FROM sales WHERE profit < 0
)
SELECT COUNT(*) AS high_discount_loss_lines,
       ROUND(SUM(loss), 2) AS high_discount_loss,
       ROUND(100.0 * SUM(loss) / (SELECT SUM(loss) FROM losses), 2) AS share_of_loss_pct
FROM losses WHERE discount >= 0.40;

SELECT product_group, COUNT(*) AS loss_lines, ROUND(-SUM(profit), 2) AS gross_loss
FROM sales WHERE profit < 0
GROUP BY product_group
ORDER BY gross_loss DESC LIMIT 3;
