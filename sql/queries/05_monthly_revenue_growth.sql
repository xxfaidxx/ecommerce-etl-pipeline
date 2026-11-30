WITH calendar_months AS (
    SELECT
        DATE_TRUNC('month', full_date)::DATE AS month_start,
        EXTRACT(YEAR FROM full_date)::INTEGER AS year,
        EXTRACT(MONTH FROM full_date)::INTEGER AS month
    FROM warehouse.dim_date
    GROUP BY
        DATE_TRUNC('month', full_date),
        EXTRACT(YEAR FROM full_date),
        EXTRACT(MONTH FROM full_date)
),

monthly_revenue AS (
    SELECT
        dd.year,
        dd.month,
        SUM(f.price) AS total_revenue
    FROM warehouse.fact_order_items f
    INNER JOIN warehouse.dim_date dd
        ON f.order_date_key = dd.date_key
    GROUP BY
        dd.year,
        dd.month
),

complete_monthly_data AS (
    SELECT
        cm.year,
        cm.month,
        COALESCE(mr.total_revenue, 0) AS total_revenue
    FROM calendar_months cm
    LEFT JOIN monthly_revenue mr
        ON cm.year = mr.year
       AND cm.month = mr.month
),

revenue_with_previous AS (
    SELECT
        year,
        month,
        total_revenue,

        LAG(total_revenue) OVER (
            ORDER BY year, month
        ) AS previous_month_revenue

    FROM complete_monthly_data
)

SELECT
    year,
    month,
    total_revenue,
    previous_month_revenue,

    ROUND(
        (
            (total_revenue - previous_month_revenue)
            / NULLIF(previous_month_revenue, 0)
        ) * 100,
        2
    ) AS revenue_growth_percentage

FROM revenue_with_previous

ORDER BY year, month;