
-- =====================================================
-- PROJECT: GOVERNMENT BUDGET PERFORMANCE ANALYSIS
-- AUTHOR: Gebi Ajeng Harun
-- PURPOSE: Financial Performance & Budget Monitoring
-- =====================================================

-- 1. BUDGET PERFORMANCE OVERVIEW

SELECT
    COUNT(*) AS total_records,
    SUM(budget_allocation) AS total_budget,
    SUM(actual_expenditure) AS total_expenditure,
    SUM(budget_allocation - actual_expenditure) AS budget_variance,
    ROUND(
        SUM(actual_expenditure) * 100.0 /
        NULLIF(SUM(budget_allocation), 0), 2
    ) AS budget_execution_rate
FROM government_budget_sample;


-- 2. PERFORMANCE ANALYSIS BY DIVISION

SELECT
    division,
    SUM(budget_allocation) AS total_budget,
    SUM(actual_expenditure) AS total_expenditure,
    SUM(budget_allocation - actual_expenditure) AS variance,
    ROUND(
        SUM(actual_expenditure) * 100.0 /
        NULLIF(SUM(budget_allocation), 0), 2
    ) AS execution_rate
FROM government_budget_sample
GROUP BY division
ORDER BY execution_rate DESC;


-- 3. IDENTIFY SIGNIFICANT BUDGET VARIANCES

SELECT
    division,
    budget_category,
    budget_allocation,
    actual_expenditure,
    budget_allocation - actual_expenditure AS variance,
    ROUND(
        (budget_allocation - actual_expenditure) * 100.0 /
        NULLIF(budget_allocation, 0), 2
    ) AS variance_percentage
FROM government_budget_sample
WHERE ABS(budget_allocation - actual_expenditure) > 0
ORDER BY ABS(budget_allocation - actual_expenditure) DESC;


-- 4. RANK DIVISION PERFORMANCE

SELECT
    division,
    SUM(budget_allocation) AS total_budget,
    SUM(actual_expenditure) AS total_expenditure,
    ROUND(
        SUM(actual_expenditure) * 100.0 /
        NULLIF(SUM(budget_allocation), 0), 2
    ) AS execution_rate,
    RANK() OVER (
        ORDER BY
        SUM(actual_expenditure) * 100.0 /
        NULLIF(SUM(budget_allocation), 0) DESC
    ) AS performance_rank
FROM government_budget_sample
GROUP BY division;


-- 5. BUDGET MONITORING STATUS

SELECT
    division,
    budget_category,
    budget_allocation,
    actual_expenditure,
    CASE
        WHEN actual_expenditure > budget_allocation
            THEN 'OVER BUDGET'
        WHEN actual_expenditure / NULLIF(budget_allocation, 0) >= 0.90
            THEN 'HIGH EXECUTION'
        WHEN actual_expenditure / NULLIF(budget_allocation, 0) >= 0.70
            THEN 'MODERATE EXECUTION'
        ELSE 'LOW EXECUTION'
    END AS monitoring_status
FROM government_budget_sample;
