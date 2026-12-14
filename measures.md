# DAX measures

Create each measure on its own (Home -> New measure).

## Overview page
```DAX
Avg Return % = AVERAGE(total_return[total_return_pct])
```
```DAX
Avg Volatility % = AVERAGE(volatility[volatility_pct])
```
```DAX
Avg Volume = AVERAGE(stocks[volume])
```
```DAX
Subtitle =
CONCATENATEX(VALUES(stocks[ticker]), stocks[ticker], " | ") &
"  -  " & FORMAT(MIN(Dates[trade_date]), "MMM d") &
" to " & FORMAT(MAX(Dates[trade_date]), "MMM d, yyyy") &
"  -  " & DISTINCTCOUNT(Dates[trade_date]) & " trading days"
```
```DAX
Best Return Note =
"▲ " & FORMAT(
    MAXX(VALUES(total_return[ticker]),
         CALCULATE(SUM(total_return[total_return_pct]))),
    "+0.0;-0.0") & "% total return"
```
```DAX
Worst Return Note =
"▼ " & FORMAT(
    MINX(VALUES(total_return[ticker]),
         CALCULATE(SUM(total_return[total_return_pct]))),
    "+0.0;-0.0") & "% total return"
```

## Stock detail page (MSFT by default)
```DAX
Active Ticker =
IF(HASONEVALUE(stocks[ticker]), VALUES(stocks[ticker]), "MSFT")
```
```DAX
Stock Return =
CALCULATE(SUM(total_return[total_return_pct]),
          TREATAS({[Active Ticker]}, total_return[ticker]))
```
```DAX
Return Rank =
RANKX(ALL(total_return[ticker]),
      CALCULATE(SUM(total_return[total_return_pct])))
```
```DAX
Active Rank Text =
VAR r = CALCULATE([Return Rank], TREATAS({[Active Ticker]}, total_return[ticker]))
RETURN "#" & r & " of " & COUNTROWS(ALL(total_return[ticker]))
```
```DAX
Group Avg Return =
CALCULATE(AVERAGE(total_return[total_return_pct]),
          REMOVEFILTERS(total_return[ticker]))
```
```DAX
Active Vs Group pts = [Stock Return] - [Group Avg Return]
```
```DAX
Active Volume =
CALCULATE(SUM(stocks[volume]), TREATAS({[Active Ticker]}, stocks[ticker]))
```
```DAX
Active Close =
CALCULATE(AVERAGE(moving_avg[close_price]), TREATAS({[Active Ticker]}, moving_avg[ticker]))
```
```DAX
Active MA7 =
CALCULATE(AVERAGE(moving_avg[ma_7]), TREATAS({[Active Ticker]}, moving_avg[ticker]))
```
```DAX
Active MA20 =
CALCULATE(AVERAGE(moving_avg[ma_20]), TREATAS({[Active Ticker]}, moving_avg[ticker]))
```
```DAX
Active Cumulative =
CALCULATE(AVERAGE(cumulative_return[cumulative_return_pct]),
          TREATAS({[Active Ticker]}, cumulative_return[ticker]))
```
```DAX
Group Avg Cumulative =
CALCULATE(AVERAGE(cumulative_return[cumulative_return_pct]),
          REMOVEFILTERS(cumulative_return[ticker]))
```
```DAX
Detail Title = [Active Ticker] & " price with 7- and 20-day moving average"
```
