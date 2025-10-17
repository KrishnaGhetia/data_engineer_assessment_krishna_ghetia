-- Data Validation Queries
-- Created by: Kinal Patel
-- Date: 2025-10-17

USE home_db;

-- Check record counts in each table
SELECT 'property' as table_name, COUNT(*) as record_count FROM property
UNION ALL
SELECT 'leads' as table_name, COUNT(*) as record_count FROM leads
UNION ALL
SELECT 'valuation' as table_name, COUNT(*) as record_count FROM valuation
UNION ALL
SELECT 'hoa' as table_name, COUNT(*) as record_count FROM hoa
UNION ALL
SELECT 'rehab' as table_name, COUNT(*) as record_count FROM rehab
UNION ALL
SELECT 'taxes' as table_name, COUNT(*) as record_count FROM taxes;

-- Check for orphaned records (referential integrity)
SELECT 'leads_orphaned' as check_name, COUNT(*) as orphaned_count
FROM leads l LEFT JOIN property p ON l.property_id = p.property_id
WHERE p.property_id IS NULL
UNION ALL
SELECT 'valuation_orphaned' as check_name, COUNT(*) as orphaned_count
FROM valuation v LEFT JOIN property p ON v.property_id = p.property_id
WHERE p.property_id IS NULL
UNION ALL
SELECT 'hoa_orphaned' as check_name, COUNT(*) as orphaned_count
FROM hoa h LEFT JOIN property p ON h.property_id = p.property_id
WHERE p.property_id IS NULL
UNION ALL
SELECT 'rehab_orphaned' as check_name, COUNT(*) as orphaned_count
FROM rehab r LEFT JOIN property p ON r.property_id = p.property_id
WHERE p.property_id IS NULL
UNION ALL
SELECT 'taxes_orphaned' as check_name, COUNT(*) as orphaned_count
FROM taxes t LEFT JOIN property p ON t.property_id = p.property_id
WHERE p.property_id IS NULL;

-- Data quality checks
SELECT 
    'property_with_null_address' as check_name,
    COUNT(*) as count
FROM property 
WHERE address IS NULL OR address = '';

SELECT 
    'property_with_invalid_coordinates' as check_name,
    COUNT(*) as count
FROM property 
WHERE (latitude IS NOT NULL AND (latitude < -90 OR latitude > 90))
   OR (longitude IS NOT NULL AND (longitude < -180 OR longitude > 180));

SELECT 
    'property_with_future_year_built' as check_name,
    COUNT(*) as count
FROM property 
WHERE year_built > YEAR(CURDATE());

-- Sample data preview
SELECT 'Sample Property Data' as info;
SELECT 
    property_id,
    property_title,
    city,
    state,
    property_type,
    year_built,
    bed,
    bath
FROM property 
LIMIT 10;

SELECT 'Sample Valuation Data' as info;
SELECT 
    v.valuation_id,
    v.property_id,
    p.city,
    v.list_price,
    v.arv,
    v.expected_rent
FROM valuation v
JOIN property p ON v.property_id = p.property_id
LIMIT 10;
