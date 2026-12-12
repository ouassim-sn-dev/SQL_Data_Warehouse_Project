
USE DataWarehouse;
GO

/*
============================================================
Silver Layer - Data Quality Checks
============================================================
Purpose:
    Validate data quality in the Silver layer.

Checks:
    1. Duplicate primary keys
    2. NULL values in important columns
    3. Invalid customer identifiers
    4. Invalid product identifiers
    5. Invalid sales values
    6. Invalid dates
    7. Empty or blank strings
============================================================
*/

PRINT '=============================================';
PRINT 'STARTING SILVER DATA QUALITY CHECKS';
PRINT '=============================================';


-- 1. Check duplicate customer IDs
PRINT 'Checking duplicate customer IDs...';

SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;


-- 2. Check NULL customer IDs
PRINT 'Checking NULL customer IDs...';

SELECT *
FROM silver.crm_cust_info
WHERE cst_id IS NULL;


-- 3. Check NULL product IDs
PRINT 'Checking NULL product IDs...';

SELECT *
FROM silver.crm_prd_info
WHERE prd_id IS NULL;


-- 4. Check duplicate product IDs
PRINT 'Checking duplicate product IDs...';

SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1;


-- 5. Check invalid sales values
PRINT 'Checking invalid sales values...';

SELECT *
FROM silver.crm_sales_details
WHERE sls_sales < 0
   OR sls_quantity < 0
   OR sls_price < 0;


-- 6. Check missing customer information
PRINT 'Checking missing customer information...';

SELECT *
FROM silver.crm_cust_info
WHERE cst_firstname IS NULL
   OR cst_lastname IS NULL;


-- 7. Check invalid product cost
PRINT 'Checking invalid product costs...';

SELECT *
FROM silver.crm_prd_info
WHERE prd_cost < 0;


-- 8. Check invalid date values
PRINT 'Checking invalid sales dates...';

SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt IS NOT NULL
  AND sls_order_dt > '9999-12-31';


-- 9. Check blank customer names
PRINT 'Checking blank customer names...';

SELECT *
FROM silver.crm_cust_info
WHERE TRIM(cst_firstname) = ''
   OR TRIM(cst_lastname) = '';


-- 10. Check NULL product names
PRINT 'Checking NULL product names...';

SELECT *
FROM silver.crm_prd_info
WHERE prd_nm IS NULL
   OR TRIM(prd_nm) = '';


SELECT
    'Duplicate customer IDs' AS test_name,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_status
FROM (
    SELECT cst_id
    FROM silver.crm_cust_info
    GROUP BY cst_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'Duplicate product IDs',
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM (
    SELECT prd_id
    FROM silver.crm_prd_info
    GROUP BY prd_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'NULL customer IDs',
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM silver.crm_cust_info
WHERE cst_id IS NULL

UNION ALL

SELECT
    'Negative sales',
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM silver.crm_sales_details
WHERE sls_sales < 0
   OR sls_quantity < 0
   OR sls_price < 0

UNION ALL

SELECT
    'Missing product names',
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM silver.crm_prd_info
WHERE prd_nm IS NULL
   OR TRIM(prd_nm) = '';



PRINT '=============================================';
PRINT 'SILVER DATA QUALITY CHECKS COMPLETED';
PRINT '=============================================';

