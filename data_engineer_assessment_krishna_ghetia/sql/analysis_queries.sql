-- Business Analysis Queries for Normalized Property Data
-- Created by: Kinal Patel
-- Date: 2025-10-17

USE home_db;

-- Query 1: Property Market Analysis
-- Analyze average property values and characteristics by market
SELECT 
    p.market,
    COUNT(*) as property_count,
    AVG(v.list_price) as avg_list_price,
    AVG(v.arv) as avg_arv,
    AVG(v.expected_rent) as avg_expected_rent,
    AVG(p.year_built) as avg_year_built,
    AVG(p.bed) as avg_bedrooms,
    AVG(p.bath) as avg_bathrooms
FROM property p
LEFT JOIN valuation v ON p.property_id = v.property_id
WHERE p.market IS NOT NULL
GROUP BY p.market
ORDER BY property_count DESC
LIMIT 10;

-- Query 2: Property Type Distribution and Valuation
-- Compare different property types by valuation metrics
SELECT 
    p.property_type,
    COUNT(DISTINCT p.property_id) as property_count,
    AVG(v.list_price) as avg_list_price,
    MIN(v.list_price) as min_list_price,
    MAX(v.list_price) as max_list_price,
    AVG(v.arv) as avg_arv,
    COUNT(v.valuation_id) as total_valuations
FROM property p
LEFT JOIN valuation v ON p.property_id = v.property_id
WHERE p.property_type IS NOT NULL
GROUP BY p.property_type
HAVING property_count > 1000
ORDER BY avg_list_price DESC;

-- Query 3: Lead Status Analysis
-- Analyze lead conversion and status distribution
SELECT 
    l.most_recent_status,
    l.source,
    COUNT(*) as lead_count,
    AVG(l.net_yield) as avg_net_yield,
    AVG(l.irr) as avg_irr,
    AVG(v.list_price) as avg_property_value
FROM leads l
JOIN property p ON l.property_id = p.property_id
LEFT JOIN valuation v ON p.property_id = v.property_id
WHERE l.most_recent_status IS NOT NULL
GROUP BY l.most_recent_status, l.source
ORDER BY lead_count DESC;

-- Query 4: Geographic Analysis
-- Top performing cities by average property value and yield
SELECT 
    p.city,
    p.state,
    COUNT(DISTINCT p.property_id) as property_count,
    AVG(v.list_price) as avg_list_price,
    AVG(l.net_yield) as avg_net_yield,
    AVG(l.irr) as avg_irr,
    AVG(p.school_average) as avg_school_rating,
    AVG(t.taxes) as avg_annual_taxes
FROM property p
LEFT JOIN valuation v ON p.property_id = v.property_id
LEFT JOIN leads l ON p.property_id = l.property_id
LEFT JOIN taxes t ON p.property_id = t.property_id
WHERE p.city IS NOT NULL AND p.state IS NOT NULL
GROUP BY p.city, p.state
HAVING property_count >= 100
ORDER BY avg_net_yield DESC
LIMIT 20;

-- Query 5: Rehab Cost Analysis
-- Properties requiring significant rehabilitation
SELECT 
    p.city,
    p.state,
    p.property_type,
    p.year_built,
    r.underwriting_rehab,
    r.rehab_calculation,
    v.list_price,
    v.arv,
    (v.arv - v.list_price - r.underwriting_rehab) as potential_profit,
    CASE 
        WHEN r.foundation_flag = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN r.roof_flag = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN r.hvac_flag = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN r.kitchen_flag = 'Yes' THEN 1 ELSE 0 END +
        CASE WHEN r.bathroom_flag = 'Yes' THEN 1 ELSE 0 END as major_repair_count
FROM property p
JOIN rehab r ON p.property_id = r.property_id
LEFT JOIN valuation v ON p.property_id = v.property_id
WHERE r.underwriting_rehab > 50000
ORDER BY potential_profit DESC
LIMIT 25;

-- Query 6: HOA Impact Analysis
-- Analyze how HOA affects property values and rental income
SELECT 
    CASE 
        WHEN h.hoa_amount = 0 THEN 'No HOA'
        WHEN h.hoa_amount <= 100 THEN 'Low HOA ($1-100)'
        WHEN h.hoa_amount <= 300 THEN 'Medium HOA ($101-300)'
        ELSE 'High HOA ($300+)'
    END as hoa_category,
    COUNT(DISTINCT p.property_id) as property_count,
    AVG(v.list_price) as avg_list_price,
    AVG(v.expected_rent) as avg_expected_rent,
    AVG(h.hoa_amount) as avg_hoa_amount,
    AVG(l.net_yield) as avg_net_yield
FROM property p
LEFT JOIN hoa h ON p.property_id = h.property_id
LEFT JOIN valuation v ON p.property_id = v.property_id
LEFT JOIN leads l ON p.property_id = l.property_id
GROUP BY hoa_category
ORDER BY avg_net_yield DESC;

-- Query 7: Property Age and Value Correlation
-- Analyze relationship between property age and valuation
SELECT 
    CASE 
        WHEN p.year_built >= 2010 THEN 'New (2010+)'
        WHEN p.year_built >= 2000 THEN 'Recent (2000-2009)'
        WHEN p.year_built >= 1980 THEN 'Mature (1980-1999)'
        WHEN p.year_built >= 1950 THEN 'Older (1950-1979)'
        ELSE 'Historic (Pre-1950)'
    END as age_category,
    COUNT(DISTINCT p.property_id) as property_count,
    AVG(p.year_built) as avg_year_built,
    AVG(v.list_price) as avg_list_price,
    AVG(v.arv) as avg_arv,
    AVG(r.underwriting_rehab) as avg_rehab_cost,
    AVG(l.net_yield) as avg_net_yield
FROM property p
LEFT JOIN valuation v ON p.property_id = v.property_id  
LEFT JOIN rehab r ON p.property_id = r.property_id
LEFT JOIN leads l ON p.property_id = l.property_id
WHERE p.year_built IS NOT NULL
GROUP BY age_category
ORDER BY avg_year_built DESC;

-- Query 8: Complete Property Profile (Sample Record)
-- Show the power of normalized structure - complete property information
SELECT 
    p.property_id,
    p.property_title,
    p.address,
    p.city,
    p.state,
    p.property_type,
    p.bed,
    p.bath,
    p.year_built,
    l.most_recent_status,
    l.source,
    l.net_yield,
    l.irr,
    v.list_price,
    v.arv,
    v.expected_rent,
    h.hoa_amount,
    r.underwriting_rehab,
    t.taxes
FROM property p
LEFT JOIN leads l ON p.property_id = l.property_id
LEFT JOIN valuation v ON p.property_id = v.property_id
LEFT JOIN hoa h ON p.property_id = h.property_id
LEFT JOIN rehab r ON p.property_id = r.property_id
LEFT JOIN taxes t ON p.property_id = t.property_id
WHERE p.property_id <= 5
ORDER BY p.property_id;
