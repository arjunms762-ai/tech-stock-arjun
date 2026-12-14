# Tech Stock Performance Dashboard (SQL + Power BI)

An end-to-end data analysis project. **MySQL** is used to check, clean-check and analyse daily stock prices with window functions, and a two-page **Power BI** dashboard presents the results.

**Stocks:** AAPL, MSFT, GOOG, NFLX
**Period:** Feb 7 to May 5, 2023 (62 trading days)

## Dashboard preview

**Overview page**

![Overview page](images/01-overview.png)

**Stock detail page**

![Stock detail page](images/02-stock-detail.png)

## Questions the project answers
- Which stock performed best and worst over the period?
- How risky was each stock (volatility)?
- How does trading volume compare across stocks?
- How does one stock's price move against its 7- and 20-day moving averages?
- Which were the best and worst trading days, and which days had unusual volume?

## Key findings
- MSFT was the best performer (about +16.1% total return) and NFLX the worst (about -11.1%).
- AAPL had the highest trading volume (about 3.7bn).
- The average return across the four stocks was 3.89%.

## Step 1: SQL analysis (MySQL)

Full script: [`sql/tech_stock_project_SQL.sql`](sql/tech_stock_project_SQL.sql)
Database: `stock_project` | Table: `stocks` (ticker, trade_date, high_price, low_price, close_price, volume)

| # | Task | SQL techniques |
|---|---|---|
| 1 | **Data quality checks:** row count, days and date range per ticker, null prices and volumes, impossible prices (high below low, close outside the day's range) | `COUNT`, `MIN/MAX`, `GROUP BY`, conditional checks |
| 2 | **Daily returns** (`v_daily_returns`) | `LAG`, view |
| 3 | **7-day and 20-day moving averages** (`v_moving_avg`) | `AVG ... OVER (ROWS BETWEEN ...)` |
| 4 | **Total return and rank** (`v_total_return`) | CTE, `FIRST_VALUE` (ascending and descending), `ROW_NUMBER`, `RANK` |
| 5 | **Volatility:** average daily return and standard deviation per stock | `STDDEV_SAMP`, `GROUP BY` |
| 6 | **Highest and lowest close** per stock | self-join on `MAX` / `MIN` |
| 7 | **Monthly summary:** average close, average volume, monthly high and low | `DATE_FORMAT`, `GROUP BY` |
| 8 | **Best and worst 5 trading days** | `UNION ALL`, `ORDER BY ... LIMIT` |
| 9 | **Unusual volume days** (volume above 1.5x the stock's average) | window `AVG`, subquery |
| 10 | **Cumulative return** since the first day (`v_cumulative_return`) | `FIRST_VALUE` |

**SQL screenshot: total return and ranking**

![SQL total return view](images/03-sql-total-return.png)

## Step 2: Power BI (analysis and visuals)
- The SQL results (total return, cumulative return, moving averages and volatility) are loaded into Power BI and related by ticker and date.
- DAX measures for average return, average volatility, return rank and the difference from the group average: [`dax/measures.md`](dax/measures.md).
- Custom dark theme: [`powerbi/themes/Tech-Stocks-Pro-Dark-theme.json`](powerbi/themes/Tech-Stocks-Pro-Dark-theme.json).
- Design: 1920x1080 grid layout, one color per stock in every chart, KPI cards, and a single-stock detail page.

## Repository structure
```
tech-stock-arjun/
├── README.md
├── sql/
│   └── tech_stock_project_SQL.sql
├── dax/
│   └── measures.md
├── powerbi/
│   ├── sql_bi_DA_project.pbix
│   └── themes/
│       └── Tech-Stocks-Pro-Dark-theme.json
├── assets/
│   ├── logo/
│   └── icons/
└── images/
```

## How to run
1. Create the database and load the `stocks` table in MySQL.
2. Run `sql/tech_stock_project_SQL.sql` in MySQL Workbench (it starts with `use stock_project;`).
3. Open `powerbi/sql_bi_DA_project.pbix` in Power BI Desktop.
4. To use the theme in another report: View -> Themes -> Browse for themes.

## Tools
MySQL (views, CTEs, window functions), Power BI, DAX, dashboard design.

## Author
Arjun Ms
GitHub: https://github.com/arjunms762-ai
LinkedIn: [your LinkedIn link]
Portfolio: [your portfolio link]
