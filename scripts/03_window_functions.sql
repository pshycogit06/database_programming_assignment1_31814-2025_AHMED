-- ==================================================================
-- SOKO MARKETPLACE — PART B: SQL WINDOW FUNCTIONS
-- ==================================================================
-- Demonstrates ranking, aggregate, navigation, and distribution
-- window functions for analytical insights.
-- ==================================================================

-- ==================================================================
-- SECTION 1: Ranking Functions
-- Business Value: Sales/Pricing teams can identify top/bottom performers,
--                 understand pricing distribution, and create tiered
--                 vendor rankings for incentive programs.
-- ==================================================================
SELECT
    vendor_name,
    tier,
    total_products,
    rating,
    ROW_NUMBER() OVER (ORDER BY rating DESC) AS row_num,
    RANK()       OVER (ORDER BY rating DESC) AS rank,
    DENSE_RANK() OVER (ORDER BY rating DESC) AS dense_rank,
    ROUND(PERCENT_RANK() OVER (ORDER BY rating DESC), 4) AS pct_rank
FROM vendors
WHERE account_status = 'active'
ORDER BY rating DESC;


-- ==================================================================
-- SECTION 2: Aggregate Window Functions
-- Business Value: Category managers can benchmark product prices
--                 against category averages, find outliers, and
--                 optimize pricing strategies.
-- ==================================================================
SELECT
    p.product_name,
    p.category,
    p.unit_price,
    ROUND(AVG(p.unit_price) OVER (PARTITION BY p.category), 0) AS cat_avg_price,
    ROUND(MIN(p.unit_price) OVER (PARTITION BY p.category), 0) AS cat_min_price,
    ROUND(MAX(p.unit_price) OVER (PARTITION BY p.category), 0) AS cat_max_price,
    ROUND(SUM(p.unit_price) OVER (PARTITION BY p.category), 0) AS cat_total_inventory_value,
    p.stock_quantity
FROM products p
WHERE p.product_status = 'active'
ORDER BY p.category, p.unit_price DESC;


-- ==================================================================
-- SECTION 3: Navigation Functions (LAG / LEAD)
-- Business Value: Operations team can detect order volume seasonality,
--                 revenue gaps, and monthly growth trends for
--                 inventory and staffing planning.
-- ==================================================================
SELECT
    order_month,
    monthly_orders,
    monthly_revenue,
    LAG(monthly_revenue, 1) OVER (ORDER BY order_month) AS prev_month_revenue,
    LEAD(monthly_revenue, 1) OVER (ORDER BY order_month) AS next_month_revenue,
    CASE
        WHEN LAG(monthly_revenue, 1) OVER (ORDER BY order_month) IS NULL THEN 'N/A — first month'
        WHEN monthly_revenue > LAG(monthly_revenue, 1) OVER (ORDER BY order_month)
            THEN '▲ Growth'
        WHEN monthly_revenue < LAG(monthly_revenue, 1) OVER (ORDER BY order_month)
            THEN '▼ Decline'
        ELSE '→ Flat'
    END AS mom_trend,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY order_month))
        / NULLIF(LAG(monthly_revenue, 1) OVER (ORDER BY order_month), 0) * 100,
        1
    ) AS mom_change_pct
FROM (
    SELECT
        strftime('%Y-%m', order_date) AS order_month,
        COUNT(*) AS monthly_orders,
        ROUND(SUM(quantity * unit_price_paid), 0) AS monthly_revenue
    FROM orders
    WHERE order_status NOT IN ('cancelled', 'returned')
    GROUP BY order_month
) monthly
ORDER BY order_month;


-- ==================================================================
-- SECTION 4: Distribution Functions (NTILE / CUME_DIST)
-- Business Value: Marketing team can segment vendors into performance
--                 quartiles for targeted campaigns, loyalty programs,
--                 or tiered subscription upgrades.
-- ==================================================================
SELECT
    vendor_name,
    tier,
    total_orders,
    gross_revenue,
    NTILE(4) OVER (ORDER BY gross_revenue ASC) AS revenue_quartile,
    ROUND(CUME_DIST() OVER (ORDER BY gross_revenue ASC), 4) AS cumulative_dist
FROM (
    SELECT
        v.vendor_name,
        v.tier,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(o.quantity * o.unit_price_paid), 0) AS gross_revenue
    FROM vendors v
    LEFT JOIN orders o ON v.vendor_id = o.vendor_id
                      AND o.order_status IN ('delivered','shipped')
    GROUP BY v.vendor_id
) vendor_perf
ORDER BY gross_revenue DESC;
