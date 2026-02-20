-- Dummy monthly recurring revenue (MRR) dataset by customer
-- Range: December 2021 through December 2025 (inclusive)

DROP TABLE IF EXISTS customer_mrr;

CREATE TABLE customer_mrr (
  customer_id INTEGER NOT NULL,
  customer_name VARCHAR(100) NOT NULL,
  mrr_month DATE NOT NULL,
  mrr_usd NUMERIC(12,2) NOT NULL,
  PRIMARY KEY (customer_id, mrr_month)
);

WITH customers AS (
  SELECT 1 AS customer_id, 'Acme Corp' AS customer_name, 1200.00::NUMERIC AS base_mrr, 0.010::NUMERIC AS monthly_growth
  UNION ALL SELECT 2, 'Globex Inc',   850.00, 0.008
  UNION ALL SELECT 3, 'Initech',      430.00, 0.012
  UNION ALL SELECT 4, 'Umbrella Co', 1600.00, 0.006
  UNION ALL SELECT 5, 'Soylent Ltd',  720.00, 0.009
  UNION ALL SELECT 6, 'Hooli',       2100.00, 0.007
  UNION ALL SELECT 7, 'Vandelay',     560.00, 0.011
  UNION ALL SELECT 8, 'Stark LLC',   1350.00, 0.010
  UNION ALL SELECT 9, 'Wayne Ent',    980.00, 0.008
  UNION ALL SELECT 10, 'Wonka Ind',   640.00, 0.013
),
months AS (
  SELECT generate_series(DATE '2021-12-01', DATE '2025-12-01', INTERVAL '1 month')::DATE AS mrr_month
)
INSERT INTO customer_mrr (customer_id, customer_name, mrr_month, mrr_usd)
SELECT
  c.customer_id,
  c.customer_name,
  m.mrr_month,
  ROUND(c.base_mrr * POWER(1 + c.monthly_growth, (
    EXTRACT(YEAR FROM age(m.mrr_month, DATE '2021-12-01')) * 12 +
    EXTRACT(MONTH FROM age(m.mrr_month, DATE '2021-12-01'))
  )::NUMERIC), 2) AS mrr_usd
FROM customers c
CROSS JOIN months m
ORDER BY c.customer_id, m.mrr_month;

-- Validation query (optional):
-- SELECT customer_id, customer_name, COUNT(*) AS months, MIN(mrr_month), MAX(mrr_month)
-- FROM customer_mrr
-- GROUP BY 1,2
-- ORDER BY 1;
