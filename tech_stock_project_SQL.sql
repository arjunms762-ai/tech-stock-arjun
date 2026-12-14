use stock_project;

SELECT COUNT(*) AS total_rows FROM stocks;   

SELECT ticker, COUNT(*) AS days,
       MIN(trade_date) AS first_day, MAX(trade_date) AS last_day
FROM stocks
GROUP BY ticker;

-- Nulls 
SELECT SUM(close_price IS NULL) AS null_close,
       SUM(volume IS NULL) AS null_volume
FROM stocks;

-- Impossible prices
SELECT * FROM stocks
WHERE high_price < low_price
   OR close_price > high_price
   OR close_price < low_price;
   
   CREATE OR REPLACE VIEW v_daily_returns AS
SELECT ticker, trade_date, close_price, volume,
       LAG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date) AS prev_close,
       ROUND((close_price - LAG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date))
             / LAG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date) * 100, 3) AS daily_return_pct
FROM stocks;

SELECT * FROM v_daily_returns ORDER BY ticker, trade_date;




CREATE OR REPLACE VIEW v_moving_avg AS
SELECT ticker, trade_date, close_price,
       ROUND(AVG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date
             ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2)  AS ma_7,
       ROUND(AVG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date
             ROWS BETWEEN 19 PRECEDING AND CURRENT ROW), 2) AS ma_20
FROM stocks;

SELECT * FROM v_moving_avg ORDER BY ticker, trade_date;



CREATE OR REPLACE VIEW v_total_return AS
WITH ends AS (
    SELECT ticker,
           FIRST_VALUE(close_price) OVER (PARTITION BY ticker ORDER BY trade_date) AS first_close,
           FIRST_VALUE(close_price) OVER (PARTITION BY ticker ORDER BY trade_date DESC) AS last_close,
           ROW_NUMBER() OVER (PARTITION BY ticker ORDER BY trade_date) AS rn
    FROM stocks
)
SELECT ticker, first_close, last_close,
       ROUND((last_close - first_close) / first_close * 100, 2) AS total_return_pct,
       RANK() OVER (ORDER BY (last_close - first_close) / first_close DESC) AS return_rank
FROM ends
WHERE rn = 1;

SELECT * FROM v_total_return ORDER BY return_rank;




SELECT ticker,
       ROUND(AVG(daily_return_pct), 3)         AS avg_daily_return_pct,
       ROUND(STDDEV_SAMP(daily_return_pct), 3) AS volatility_pct
FROM v_daily_returns
WHERE daily_return_pct IS NOT NULL
GROUP BY ticker
ORDER BY volatility_pct DESC;






SELECT s.ticker, s.close_price AS highest_close, s.trade_date
FROM stocks s
JOIN (SELECT ticker, MAX(close_price) AS mx FROM stocks GROUP BY ticker) m
  ON s.ticker = m.ticker AND s.close_price = m.mx;

SELECT s.ticker, s.close_price AS lowest_close, s.trade_date
FROM stocks s
JOIN (SELECT ticker, MIN(close_price) AS mn FROM stocks GROUP BY ticker) m
  ON s.ticker = m.ticker AND s.close_price = m.mn;
  
  
  
  
  
  SELECT ticker,
       DATE_FORMAT(trade_date, '%Y-%m') AS month,
       ROUND(AVG(close_price), 2) AS avg_close,
       ROUND(AVG(volume), 0)      AS avg_volume,
       MAX(high_price)            AS month_high,
       MIN(low_price)             AS month_low
FROM stocks
GROUP BY ticker, DATE_FORMAT(trade_date, '%Y-%m')
ORDER BY ticker, month;







(SELECT 'Best' AS type, ticker, trade_date, daily_return_pct
 FROM v_daily_returns
 WHERE daily_return_pct IS NOT NULL
 ORDER BY daily_return_pct DESC LIMIT 5)
UNION ALL
(SELECT 'Worst', ticker, trade_date, daily_return_pct
 FROM v_daily_returns
 WHERE daily_return_pct IS NOT NULL
 ORDER BY daily_return_pct ASC LIMIT 5);
 
 
 
 SELECT * FROM (
    SELECT ticker, trade_date, volume,
           ROUND(volume / AVG(volume) OVER (PARTITION BY ticker), 2) AS volume_vs_avg
    FROM stocks
) t
WHERE volume_vs_avg > 1.5
ORDER BY volume_vs_avg DESC;



 
  CREATE OR REPLACE VIEW v_cumulative_return AS
SELECT ticker, trade_date, close_price,
       ROUND((close_price / FIRST_VALUE(close_price) OVER (PARTITION BY ticker ORDER BY trade_date) - 1) * 100, 2)
           AS cumulative_return_pct
FROM stocks;

SELECT * FROM v_cumulative_return ORDER BY ticker, trade_date;





   
   