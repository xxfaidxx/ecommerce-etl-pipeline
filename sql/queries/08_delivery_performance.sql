SELECT
    dc.customer_state,
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE fo.is_delivered = TRUE
    ) AS delivered_orders,

    COUNT(*) FILTER (
        WHERE fo.delivery_delay_days IS NOT NULL
          AND fo.delivery_delay_days > 0
    ) AS late_orders,

    ROUND(
        COUNT(*) FILTER (
            WHERE fo.delivery_delay_days IS NOT NULL
              AND fo.delivery_delay_days > 0
        ) * 100.0
        / NULLIF(
            COUNT(*) FILTER (
                WHERE fo.delivery_delay_days IS NOT NULL
            ), 0
        ),
        2
    ) AS late_delivery_percentage,

    ROUND(
        AVG(fo.delivery_days) FILTER (
            WHERE fo.delivery_days IS NOT NULL
        ),
        2
    ) AS average_delivery_days

FROM warehouse.fact_orders fo
INNER JOIN warehouse.dim_customer dc
    ON fo.customer_key = dc.customer_key

GROUP BY dc.customer_state
ORDER BY late_delivery_percentage DESC;