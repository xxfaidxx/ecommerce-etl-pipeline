SELECT
    dd.year,
    dd.month,
    dd.month_name,

    COUNT(DISTINCT f.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,

    SUM(f.price) AS total_revenue,
    SUM(f.freight_value) AS total_freight,
    SUM(f.price + f.freight_value) AS total_sales,

    ROUND(AVG(f.price), 2) AS average_item_price,
    ROUND(
        SUM(f.price) / COUNT(DISTINCT f.order_id),
        2
    ) AS average_order_value

FROM warehouse.fact_order_items f

INNER JOIN warehouse.dim_date dd
    ON f.order_date_key = dd.date_key

GROUP BY
    dd.year,
    dd.month,
    dd.month_name

ORDER BY
    dd.year,
    dd.month;