SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(payment_value) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment,
    ROUND(AVG(payment_installments), 2) AS average_installments,
    MAX(payment_installments) AS maximum_installments,
    ROUND(
        SUM(payment_value) * 100.0
        / NULLIF(SUM(SUM(payment_value)) OVER (), 0),
        2
    ) AS payment_revenue_percentage
FROM warehouse.fact_order_payments
GROUP BY payment_type
ORDER BY total_payment DESC;