WITH seller_performance AS (
    SELECT
        ds.seller_id,
        ds.seller_city,
        ds.seller_state,
        COUNT(*) AS total_items_sold,
        COUNT(DISTINCT f.order_id) AS total_orders,
        SUM(f.price) AS total_revenue,
        SUM(f.freight_value) AS total_freight,
        ROUND(AVG(f.price), 2) AS average_item_price
    FROM warehouse.fact_order_items f
    INNER JOIN warehouse.dim_seller ds
        ON f.seller_key = ds.seller_key
    GROUP BY
        ds.seller_id,
        ds.seller_city,
        ds.seller_state
),
ranked_sellers AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM seller_performance
)
SELECT
    revenue_rank,
    seller_id,
    seller_city,
    seller_state,
    total_items_sold,
    total_orders,
    total_revenue,
    total_freight,
    average_item_price
FROM ranked_sellers
ORDER BY revenue_rank
LIMIT 10;