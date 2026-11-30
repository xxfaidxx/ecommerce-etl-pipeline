WITH category_revenue AS (
    SELECT
        COALESCE(dp.product_category_name_english, 'Unknown') AS product_category,
        COUNT(*) AS total_items_sold,
        COUNT(DISTINCT foi.order_id) AS total_orders,
        SUM(foi.price) AS total_revenue,
        SUM(foi.freight_value) AS total_freight,
        ROUND(AVG(foi.price), 2) AS average_item_price
    FROM warehouse.fact_order_items foi
    INNER JOIN warehouse.dim_product dp
        ON foi.product_key = dp.product_key
    GROUP BY COALESCE(dp.product_category_name_english, 'Unknown')
),

ranked_categories AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM category_revenue
)

SELECT
    revenue_rank,
    product_category,
    total_items_sold,
    total_orders,
    total_revenue,
    total_freight,
    average_item_price
FROM ranked_categories
ORDER BY revenue_rank
LIMIT 10;