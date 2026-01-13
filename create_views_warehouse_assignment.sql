-- 创建仓库分配相关视图
-- 按依赖顺序创建：base_data -> detail -> summary

-- 1. 创建仓库分配基础数据视图
DROP VIEW IF EXISTS warehouse_assignment_base_data;
CREATE VIEW warehouse_assignment_base_data AS
SELECT zipcode, 'CA' as state_code, CA as days 
FROM shipping_days 
WHERE CA IS NOT NULL AND CA <> 999
UNION ALL
SELECT zipcode, 'GA' as state_code, GA as days 
FROM shipping_days 
WHERE GA IS NOT NULL AND GA <> 999
UNION ALL
SELECT zipcode, 'NJ' as state_code, NJ as days 
FROM shipping_days 
WHERE NJ IS NOT NULL AND NJ <> 999
UNION ALL
SELECT zipcode, 'TX' as state_code, TX as days 
FROM shipping_days 
WHERE TX IS NOT NULL AND TX <> 999
UNION ALL
SELECT zipcode, 'CHI' as state_code, CHI as days 
FROM shipping_days 
WHERE CHI IS NOT NULL AND CHI <> 999;

-- 2. 创建仓库分配明细视图
DROP VIEW IF EXISTS warehouse_assignment_detail;
CREATE VIEW warehouse_assignment_detail AS
SELECT DISTINCT zipcode, result 
FROM (
    SELECT zipcode, 
           GROUP_CONCAT(state_code ORDER BY days ASC, 
                       CASE state_code 
                           WHEN 'CA' THEN 1 
                           WHEN 'NJ' THEN 2 
                           WHEN 'GA' THEN 3 
                           WHEN 'TX' THEN 4 
                           WHEN 'CHI' THEN 5 
                       END ASC 
                       SEPARATOR '-') AS result
    FROM warehouse_assignment_base_data 
    GROUP BY zipcode
) temp_result;

-- 3. 创建仓库分配汇总视图（包含仓库名称）
DROP VIEW IF EXISTS warehouse_assignment_summary;
CREATE VIEW warehouse_assignment_summary AS
SELECT 
    GROUP_CONCAT(DISTINCT d.zipcode ORDER BY d.zipcode SEPARATOR '\n') AS zipcodes,
    REPLACE(d.result, '-', ' → ') AS priority_sequence,
    (SELECT GROUP_CONCAT(w.warehouse_name ORDER BY w.num SEPARATOR '\n')
     FROM warehouse w 
     WHERE w.state_code IN (
         SUBSTRING_INDEX(d.result, '-', 1),
         SUBSTRING_INDEX(SUBSTRING_INDEX(d.result, '-', 2), '-', -1),
         SUBSTRING_INDEX(SUBSTRING_INDEX(d.result, '-', 3), '-', -1),
         SUBSTRING_INDEX(SUBSTRING_INDEX(d.result, '-', 4), '-', -1),
         SUBSTRING_INDEX(d.result, '-', -1)
     )
    ) AS warehouses
FROM warehouse_assignment_detail d
GROUP BY d.result
ORDER BY MIN(d.zipcode);
