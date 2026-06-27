-- ==================================================================
-- SOKO MARKETPLACE — PART A: COMMON TABLE EXPRESSIONS (CTEs)
-- ==================================================================
-- This script demonstrates 5 distinct CTE patterns using the
-- Soko Marketplace multi-vendor e-commerce database.
-- Each query is commented with business value interpretation.
-- ==================================================================

-- ==================================================================
-- QUERY 1: Simple CTE — Basic filtered data
-- Business Value: Platform managers can quickly identify high-value
--                 premium vendors for partnership or feature promotion.
-- ==================================================================
WITH premium_vendors AS (
    SELECT
        vendor_id,
        vendor_name,
        city,
        tier,
        rating,
        total_products
    FROM vendors
    WHERE tier = 'premium'
      AND account_status = 'active'
)
SELECT *
FROM premium_vendors
ORDER BY rating DESC;


-- ==================================================================
-- QUERY 2: Multiple CTEs — Chaining two CTEs together
-- Business Value: Operations team can monitor inventory health
--                 by identifying low-stock products per active vendor.
-- ==================================================================
WITH active_vendors AS (
    SELECT vendor_id, vendor_name, city
    FROM vendors
    WHERE account_status = 'active'
),
low_stock_products AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.stock_quantity,
        p.vendor_id
    FROM products p
    WHERE p.stock_quantity < 20
      AND p.product_status = 'active'
)
SELECT
    av.vendor_name,
    av.city,
    lsp.product_name,
    lsp.category,
    lsp.stock_quantity
FROM active_vendors av
JOIN low_stock_products lsp ON av.vendor_id = lsp.vendor_id
ORDER BY lsp.stock_quantity ASC;


-- ==================================================================
-- QUERY 3: Recursive CTE — Hierarchical category structure
-- Business Value: Content managers can organize and navigate the
--                 product taxonomy for SEO, merchandising, and
--                 customer-facing category trees.
-- ==================================================================
WITH RECURSIVE category_hierarchy AS (
    -- Anchor: top-level categories (major product categories)
    SELECT DISTINCT
        category AS parent_category,
        category AS category_name,
        0 AS level
    FROM products
    WHERE category IN ('Electronics','Fashion','Food','Handicrafts',
                       'Building','Books','Art','Pet Supplies')

    UNION ALL

    -- Recursive: subcategories under each parent
    SELECT DISTINCT
        ch.category_name AS parent_category,
        p.subcategory     AS category_name,
        ch.level + 1       AS level
    FROM category_hierarchy ch
    JOIN products p ON p.category = ch.parent_category
    WHERE p.subcategory IS NOT NULL
      AND ch.level < 2
)
SELECT DISTINCT
    level,
    CASE WHEN level = 0 THEN 'CATEGORY'
         ELSE '  └─ SUBCATEGORY'
    END AS type,
    CASE WHEN level = 0 THEN parent_category
         ELSE '     ' || category_name
    END AS category_path
FROM category_hierarchy
ORDER BY level, parent_category, category_name;


-- ==================================================================
-- QUERY 4: CTE with Aggregation — Total sales per vendor
-- Business Value: Finance team can calculate vendor payouts, identify
--                 top earners, and evaluate commission strategies.
-- ==================================================================
WITH vendor_sales AS (
    SELECT
        v.vendor_id,
        v.vendor_name,
        v.tier,
        v.commission_rate,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(o.quantity * o.unit_price_paid) AS gross_revenue,
        SUM(o.quantity * o.unit_price_paid * v.commission_rate) AS commission_earned,
        AVG(o.quantity * o.unit_price_paid) AS avg_order_value
    FROM vendors v
    LEFT JOIN orders o ON v.vendor_id = o.vendor_id
                      AND o.order_status IN ('delivered','shipped')
    GROUP BY v.vendor_id
)
SELECT
    vendor_name,
    tier,
    total_orders,
    ROUND(gross_revenue, 0) AS gross_revenue_rwf,
    ROUND(commission_earned, 0) AS commission_rwf,
    ROUND(avg_order_value, 0) AS avg_order_value_rwf,
    ROUND(gross_revenue - commission_earned, 0) AS net_payout_rwf
FROM vendor_sales
WHERE gross_revenue IS NOT NULL
ORDER BY gross_revenue DESC;


-- ==================================================================
-- QUERY 5: CTE with JOIN — Combining CTE with physical tables
-- Business Value: Marketing team can analyze payment method adoption
--                 and its correlation with order volume and discounts.
-- ==================================================================
WITH payment_stats AS (
    SELECT
        payment_method,
        COUNT(*) AS total_transactions,
        ROUND(AVG(discount_applied), 0) AS avg_discount,
        ROUND(AVG(quantity * unit_price_paid), 0) AS avg_basket_value,
        SUM(quantity * unit_price_paid) AS total_volume
    FROM orders
    WHERE order_status NOT IN ('cancelled')
    GROUP BY payment_method
)
SELECT
    ps.payment_method,
    ps.total_transactions,
    ps.avg_basket_value,
    ps.avg_discount,
    ps.total_volume,
    COALESCE(v.vendor_count, 0) AS unique_vendors_using_method
FROM payment_stats ps
LEFT JOIN (
    SELECT
        o.payment_method,
        COUNT(DISTINCT o.vendor_id) AS vendor_count
    FROM orders o
    WHERE o.order_status NOT IN ('cancelled')
    GROUP BY o.payment_method
) v ON ps.payment_method = v.payment_method
ORDER BY ps.total_volume DESC;
