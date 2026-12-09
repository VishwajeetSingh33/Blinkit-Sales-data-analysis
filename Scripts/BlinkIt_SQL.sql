-- ============================================================================
-- BlinkIT Grocery Sales & Outlet Performance Analysis
-- SQL Script (Compatible with MS SQL Server / T-SQL & PostgreSQL/MySQL notes)
-- Author: Vishwajeet Singh
-- Dataset: BlinkIT Grocery Data (8,523 records, 10 outlets, 16 item categories)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. DATABASE & TABLE SETUP
-- ----------------------------------------------------------------------------
-- CREATE DATABASE blinkit_db;
-- USE blinkit_db;

/*
CREATE TABLE blinkit_grocery_data (
    item_fat_content          VARCHAR(20),
    item_identifier           VARCHAR(20),
    item_type                 VARCHAR(50),
    outlet_establishment_year INT,
    outlet_identifier         VARCHAR(20),
    outlet_location_type      VARCHAR(20),
    outlet_size               VARCHAR(20),
    outlet_type               VARCHAR(50),
    item_visibility           DECIMAL(10, 6),
    item_weight               DECIMAL(10, 2) NULL,
    sales                     DECIMAL(12, 4),
    rating                    DECIMAL(4, 2)
);
*/

-- Inspect raw row count and sample records
SELECT COUNT(*) AS total_records
FROM blinkit_grocery_data;

SELECT TOP 10 *
FROM blinkit_grocery_data;


-- ----------------------------------------------------------------------------
-- 2. DATA CLEANING & STANDARDIZATION
-- ----------------------------------------------------------------------------
-- Audit inconsistent labels in item_fat_content ('LF', 'low fat', 'reg')
SELECT
    item_fat_content,
    COUNT(*) AS record_count
FROM blinkit_grocery_data
GROUP BY item_fat_content
ORDER BY record_count DESC;

-- Standardize item_fat_content values
UPDATE blinkit_grocery_data
SET item_fat_content = CASE
    WHEN LOWER(TRIM(item_fat_content)) IN ('lf', 'low fat') THEN 'Low Fat'
    WHEN LOWER(TRIM(item_fat_content)) IN ('reg', 'regular') THEN 'Regular'
    ELSE item_fat_content
END;

-- Audit missing item_weight and zero item_visibility records
SELECT
    SUM(CASE WHEN item_weight IS NULL THEN 1 ELSE 0 END) AS missing_weight_count,
    SUM(CASE WHEN item_visibility = 0 THEN 1 ELSE 0 END) AS zero_visibility_count
FROM blinkit_grocery_data;

-- Impute zero visibility with the category average visibility (non-zero)
WITH avg_vis_by_type AS (
    SELECT
        item_type,
        AVG(NULLIF(item_visibility, 0)) AS mean_visibility
    FROM blinkit_grocery_data
    GROUP BY item_type
)
UPDATE b
SET b.item_visibility = a.mean_visibility
FROM blinkit_grocery_data b
JOIN avg_vis_by_type a ON b.item_type = a.item_type
WHERE b.item_visibility = 0;


-- ----------------------------------------------------------------------------
-- 3. EXECUTIVE KPIs
-- ----------------------------------------------------------------------------
SELECT
    CAST(SUM(sales) / 1000000.0 AS DECIMAL(10, 2)) AS total_sales_millions,
    CAST(SUM(sales) AS DECIMAL(12, 2))             AS total_sales,
    CAST(AVG(sales) AS DECIMAL(10, 2))             AS avg_sales_per_item,
    COUNT(*)                                       AS no_of_items,
    CAST(AVG(rating) AS DECIMAL(10, 2))            AS avg_rating
FROM blinkit_grocery_data;


-- ----------------------------------------------------------------------------
-- 4. GRANULAR BUSINESS ANALYSIS
-- ----------------------------------------------------------------------------

-- A. Performance by Fat Content
SELECT
    item_fat_content,
    CAST(SUM(sales) AS DECIMAL(12, 2))   AS total_sales,
    CAST(AVG(sales) AS DECIMAL(10, 2))   AS avg_sales,
    COUNT(*)                             AS no_of_items,
    CAST(AVG(rating) AS DECIMAL(10, 2))  AS avg_rating,
    CAST(SUM(sales) * 100.0 / SUM(SUM(sales)) OVER () AS DECIMAL(5, 2)) AS sales_share_pct
FROM blinkit_grocery_data
GROUP BY item_fat_content
ORDER BY total_sales DESC;

-- B. Performance by Item Type (All 16 Categories)
SELECT
    item_type,
    CAST(SUM(sales) AS DECIMAL(12, 2))   AS total_sales,
    CAST(AVG(sales) AS DECIMAL(10, 2))   AS avg_sales,
    COUNT(*)                             AS no_of_items,
    CAST(AVG(rating) AS DECIMAL(10, 2))  AS avg_rating,
    CAST(SUM(sales) * 100.0 / SUM(SUM(sales)) OVER () AS DECIMAL(5, 2)) AS sales_share_pct
FROM blinkit_grocery_data
GROUP BY item_type
ORDER BY total_sales DESC;

-- C. Fat Content by Outlet Location Tier (Pivoted Comparison)
SELECT
    outlet_location_type,
    CAST(SUM(CASE WHEN item_fat_content = 'Low Fat' THEN sales ELSE 0 END) AS DECIMAL(12, 2)) AS low_fat_sales,
    CAST(SUM(CASE WHEN item_fat_content = 'Regular' THEN sales ELSE 0 END) AS DECIMAL(12, 2)) AS regular_sales,
    CAST(SUM(sales) AS DECIMAL(12, 2)) AS total_sales
FROM blinkit_grocery_data
GROUP BY outlet_location_type
ORDER BY outlet_location_type;

-- D. Total Sales by Outlet Establishment Year (with YoY Cumulative Running Total)
WITH yearly_sales AS (
    SELECT
        outlet_establishment_year,
        CAST(SUM(sales) AS DECIMAL(12, 2))  AS total_sales,
        CAST(AVG(sales) AS DECIMAL(10, 2))  AS avg_sales,
        COUNT(*)                            AS no_of_items,
        CAST(AVG(rating) AS DECIMAL(10, 2)) AS avg_rating
    FROM blinkit_grocery_data
    GROUP BY outlet_establishment_year
)
SELECT
    outlet_establishment_year,
    total_sales,
    avg_sales,
    no_of_items,
    avg_rating,
    SUM(total_sales) OVER (ORDER BY outlet_establishment_year) AS cumulative_sales
FROM yearly_sales
ORDER BY outlet_establishment_year;

-- E. Sales Share by Outlet Size
SELECT
    outlet_size,
    CAST(SUM(sales) AS DECIMAL(12, 2)) AS total_sales,
    CAST(SUM(sales) * 100.0 / SUM(SUM(sales)) OVER () AS DECIMAL(5, 2)) AS sales_percentage,
    COUNT(*)                           AS no_of_items,
    CAST(AVG(sales) AS DECIMAL(10, 2)) AS avg_sales
FROM blinkit_grocery_data
GROUP BY outlet_size
ORDER BY total_sales DESC;

-- F. Sales by Outlet Location Tier
SELECT
    outlet_location_type,
    CAST(SUM(sales) AS DECIMAL(12, 2))  AS total_sales,
    CAST(SUM(sales) * 100.0 / SUM(SUM(sales)) OVER () AS DECIMAL(5, 2)) AS sales_percentage,
    CAST(AVG(sales) AS DECIMAL(10, 2))  AS avg_sales,
    COUNT(*)                            AS no_of_items,
    CAST(AVG(rating) AS DECIMAL(10, 2)) AS avg_rating
FROM blinkit_grocery_data
GROUP BY outlet_location_type
ORDER BY total_sales DESC;

-- G. Comprehensive Outlet Type Breakdown
SELECT
    outlet_type,
    CAST(SUM(sales) AS DECIMAL(12, 2))  AS total_sales,
    CAST(SUM(sales) * 100.0 / SUM(SUM(sales)) OVER () AS DECIMAL(5, 2)) AS sales_percentage,
    CAST(AVG(sales) AS DECIMAL(10, 2))  AS avg_sales,
    COUNT(*)                            AS no_of_items,
    CAST(AVG(rating) AS DECIMAL(10, 2)) AS avg_rating
FROM blinkit_grocery_data
GROUP BY outlet_type
ORDER BY total_sales DESC;


-- ----------------------------------------------------------------------------
-- 5. ADVANCED WINDOW FUNCTIONS & RANKING
-- ----------------------------------------------------------------------------

-- Top 3 Item Types within each Outlet Location Tier
WITH ranked_items AS (
    SELECT
        outlet_location_type,
        item_type,
        CAST(SUM(sales) AS DECIMAL(12, 2)) AS total_sales,
        COUNT(*)                           AS item_count,
        DENSE_RANK() OVER (
            PARTITION BY outlet_location_type
            ORDER BY SUM(sales) DESC
        ) AS category_rank
    FROM blinkit_grocery_data
    GROUP BY outlet_location_type, item_type
)
SELECT
    outlet_location_type,
    category_rank,
    item_type,
    total_sales,
    item_count
FROM ranked_items
WHERE category_rank <= 3
ORDER BY outlet_location_type, category_rank;

-- Outlet-Level Performance Leaderboard
SELECT
    outlet_identifier,
    outlet_type,
    outlet_location_type,
    outlet_size,
    outlet_establishment_year,
    CAST(SUM(sales) AS DECIMAL(12, 2))  AS total_sales,
    CAST(AVG(sales) AS DECIMAL(10, 2))  AS avg_sales,
    COUNT(*)                            AS sku_count,
    CAST(AVG(rating) AS DECIMAL(10, 2)) AS avg_rating,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS revenue_rank
FROM blinkit_grocery_data
GROUP BY
    outlet_identifier,
    outlet_type,
    outlet_location_type,
    outlet_size,
    outlet_establishment_year
ORDER BY revenue_rank;
