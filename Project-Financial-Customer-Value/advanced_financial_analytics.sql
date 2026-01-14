/*
Portfolio Project: E-Commerce Financial & Customer Analysis
Author: Phong Nguyen
Description: End-to-end analysis from Data Cleaning to Advanced Financial Metrics.

Skills Used: 
- CTEs (Common Table Expressions) & Temp Tables
- Window Functions (Partition By, Order By, Rows Between, NTILE, LAG)
- Cohort Analysis (Self-Joins)
- Churn & Risk Calculation
- Pareto Analysis (80/20 Rule)
*/

-- =============================================
-- SECTION 1: DATA STANDARDIZATION
-- =============================================
-- Goal: Ensure strictly valid data for financial reporting (No negative values, valid IDs)
CREATE OR REPLACE VIEW v_clean_transactions AS
SELECT 
    InvoiceNo,
    CAST(InvoiceDate AS DATE) as InvoiceDate,
    CAST(CustomerID AS VARCHAR(50)) as CustomerID,
    Country,
    Quantity,
    UnitPrice,
    (Quantity * UnitPrice) as TotalAmount
FROM ecommerce_data
WHERE CustomerID IS NOT NULL 
  AND Quantity > 0  -- Filter out returns/refunds for gross revenue analysis
  AND UnitPrice > 0;

-- =============================================
-- SECTION 2: FINANCIAL TRENDS (ROLLING & MOVING AVG)
-- =============================================
-- Context: CFOs need to see the trend direction, smoothing out daily spikes.
WITH MonthlySales AS (
    SELECT 
        DATE_TRUNC('month', InvoiceDate) as SalesMonth,
        SUM(TotalAmount) as MonthlyRevenue
    FROM v_clean_transactions
    GROUP BY 1
)
SELECT 
    SalesMonth,
    MonthlyRevenue,
    -- Metric 1: Cumulative Revenue (Year-to-Date view concept)
    SUM(MonthlyRevenue) OVER (ORDER BY SalesMonth) as RunningTotal,
    -- Metric 2: 3-Month Moving Average (Smooths volatility)
    AVG(MonthlyRevenue) OVER (ORDER BY SalesMonth ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) as ThreeMonthMovingAvg
FROM MonthlySales
ORDER BY SalesMonth;

-- =============================================
-- SECTION 3: MONTH-OVER-MONTH (MoM) GROWTH
-- =============================================
-- Context: Investors track growth % more than absolute numbers.
WITH Monthly_Stats AS (
    SELECT 
        DATE_TRUNC('month', InvoiceDate) as ReportMonth,
        SUM(TotalAmount) as Revenue
    FROM v_clean_transactions
    GROUP BY 1
)
SELECT 
    ReportMonth,
    Revenue,
    LAG(Revenue) OVER (ORDER BY ReportMonth) as PreviousMonthRevenue,
    -- Calculation: (Current - Prev) / Prev
    ROUND(
        (Revenue - LAG(Revenue) OVER (ORDER BY ReportMonth)) / NULLIF(LAG(Revenue) OVER (ORDER BY ReportMonth), 0) * 100
    , 2) as MoM_Growth_Percentage
FROM Monthly_Stats;

-- =============================================
-- SECTION 4: PARETO ANALYSIS (THE 80/20 RULE)
-- =============================================
-- Context: Identifying the VIP customers who matter most.
WITH CustomerStats AS (
    SELECT 
        CustomerID,
        SUM(TotalAmount) as LifetimeValue
    FROM v_clean_transactions
    GROUP BY CustomerID
),
RankedCustomers AS (
    SELECT 
        CustomerID,
        LifetimeValue,
        -- Calculate Cumulative Sum of Revenue sorted by LTV
        SUM(LifetimeValue) OVER (ORDER BY LifetimeValue DESC) as CumulativeRevenue,
        SUM(LifetimeValue) OVER () as GlobalRevenue
    FROM CustomerStats
)
SELECT 
    CustomerID,
    LifetimeValue,
    ROUND((CumulativeRevenue / GlobalRevenue) * 100, 2) as PercentContribution,
    CASE 
        WHEN (CumulativeRevenue / GlobalRevenue) <= 80 THEN 'Top 20% (VIP)'
        ELSE 'Standard'
    END as ParetoSegment
FROM RankedCustomers
WHERE (CumulativeRevenue / GlobalRevenue) <= 85 -- Showing VIPs and borderline
ORDER BY LifetimeValue DESC;

-- =============================================
-- SECTION 5: ADVANCED RFM SEGMENTATION
-- =============================================
-- Context: Automated customer scoring using NTILE stats function.
WITH RFM_Raw AS (
    SELECT 
        CustomerID,
        DATEDIFF('day', MAX(InvoiceDate), (SELECT MAX(InvoiceDate) FROM v_clean_transactions)) as Recency,
        COUNT(DISTINCT InvoiceNo) as Frequency,
        SUM(TotalAmount) as Monetary
    FROM v_clean_transactions
    GROUP BY CustomerID
),
RFM_Score AS (
    SELECT 
        *,
        NTILE(4) OVER (ORDER BY Recency DESC) as R_Score, -- Recent buyers get high score
        NTILE(4) OVER (ORDER BY Frequency ASC) as F_Score,
        NTILE(4) OVER (ORDER BY Monetary ASC) as M_Score
    FROM RFM_Raw
)
SELECT 
    CustomerID,
    (R_Score + F_Score + M_Score) as TotalScore,
    CASE 
        WHEN (R_Score + F_Score + M_Score) >= 10 THEN 'Loyal Champion'
        WHEN (R_Score + F_Score + M_Score) BETWEEN 7 AND 9 THEN 'Potential Loyalist'
        WHEN (R_Score + F_Score + M_Score) BETWEEN 4 AND 6 THEN 'Needs Attention'
        ELSE 'Lost Customer'
    END as CustomerSegment
FROM RFM_Score;

-- =============================================
-- SECTION 6: COHORT ANALYSIS (RETENTION HEATMAP)
-- =============================================
-- Context: Vintage Analysis to measure product stickiness over time.
WITH First_Purchase AS (
    SELECT CustomerID, MIN(DATE_TRUNC('month', InvoiceDate)) as CohortMonth
    FROM v_clean_transactions
    GROUP BY 1
),
User_Activities AS (
    SELECT DISTINCT CustomerID, DATE_TRUNC('month', InvoiceDate) as ActivityMonth
    FROM v_clean_transactions
),
Cohort_Size AS (
    SELECT CohortMonth, COUNT(DISTINCT CustomerID) as OriginalSize
    FROM First_Purchase GROUP BY 1
)
SELECT 
    F.CohortMonth,
    S.OriginalSize,
    DATEDIFF('month', F.CohortMonth, A.ActivityMonth) as Month_Offset,
    COUNT(DISTINCT F.CustomerID) as ActiveUsers,
    ROUND(CAST(COUNT(DISTINCT F.CustomerID) AS FLOAT) / S.OriginalSize * 100, 2) as Retention_Rate
FROM First_Purchase F
JOIN User_Activities A ON F.CustomerID = A.CustomerID
LEFT JOIN Cohort_Size S ON F.CohortMonth = S.CohortMonth
WHERE DATEDIFF('month', F.CohortMonth, A.ActivityMonth) BETWEEN 0 AND 12
GROUP BY 1, 2, 3
ORDER BY 1, 3;

-- =============================================
-- SECTION 7: CHURN RATE & REVENUE AT RISK
-- =============================================
-- Context: Quantifying financial loss from inactive users (>90 days).
WITH CustomerStatus AS (
    SELECT 
        CustomerID,
        SUM(TotalAmount) as LTV,
        DATEDIFF('day', MAX(InvoiceDate), (SELECT MAX(InvoiceDate) FROM v_clean_transactions)) as DaysInactive
    FROM v_clean_transactions
    GROUP BY 1
)
SELECT 
    CASE 
        WHEN DaysInactive > 90 THEN 'Churned (>90 days)'
        WHEN DaysInactive BETWEEN 30 AND 90 THEN 'At Risk (30-90 days)'
        ELSE 'Active (<30 days)'
    END as Status,
    COUNT(CustomerID) as CustomerCount,
    SUM(LTV) as TotalRevenueExposure -- The money we might lose
FROM CustomerStatus
GROUP BY 1
ORDER BY TotalRevenueExposure DESC;