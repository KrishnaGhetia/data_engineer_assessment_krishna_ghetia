-- Database Schema for Normalized Property Data
-- Created by: Kinal Patel
-- Date: 2025-10-17

USE home_db;

-- Drop tables in reverse dependency order if they exist
DROP TABLE IF EXISTS rehab;
DROP TABLE IF EXISTS hoa;
DROP TABLE IF EXISTS valuation;
DROP TABLE IF EXISTS taxes;
DROP TABLE IF EXISTS leads;
DROP TABLE IF EXISTS property;

-- Create Property table (main entity)
CREATE TABLE property (
    property_id INT PRIMARY KEY AUTO_INCREMENT,
    property_title VARCHAR(255),
    address VARCHAR(255),
    street_address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(10),
    zip VARCHAR(20),
    market VARCHAR(100),
    property_type VARCHAR(50),
    highway VARCHAR(50),
    train VARCHAR(50),
    tax_rate DECIMAL(5,2),
    sqft_basement INT,
    htw VARCHAR(10),
    pool VARCHAR(10),
    commercial VARCHAR(10),
    water VARCHAR(50),
    sewage VARCHAR(50),
    year_built INT,
    sqft_mu INT,
    sqft_total VARCHAR(20),
    parking VARCHAR(50),
    bed INT,
    bath INT,
    basement_yes_no VARCHAR(10),
    layout VARCHAR(50),
    rent_restricted VARCHAR(10),
    neighborhood_rating INT,
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6),
    subdivision VARCHAR(100),
    school_average DECIMAL(4,2),
    flood VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_city_state (city, state),
    INDEX idx_property_type (property_type),
    INDEX idx_market (market)
);

-- Create Leads table
CREATE TABLE leads (
    lead_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    reviewed_status VARCHAR(50),
    most_recent_status VARCHAR(50),
    source VARCHAR(50),
    occupancy VARCHAR(50),
    net_yield DECIMAL(8,2),
    irr DECIMAL(8,2),
    selling_reason VARCHAR(100),
    seller_retained_broker VARCHAR(100),
    final_reviewer VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES property(property_id) ON DELETE CASCADE,
    INDEX idx_status (most_recent_status),
    INDEX idx_source (source)
);

-- Create Valuation table (multiple valuations per property)
CREATE TABLE valuation (
    valuation_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    list_price DECIMAL(12,2),
    previous_rent DECIMAL(10,2),
    zestimate DECIMAL(12,2),
    arv DECIMAL(12,2),
    expected_rent DECIMAL(10,2),
    rent_zestimate DECIMAL(10,2),
    low_fmr DECIMAL(10,2),
    high_fmr DECIMAL(10,2),
    redfin_value DECIMAL(12,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES property(property_id) ON DELETE CASCADE,
    INDEX idx_property_list_price (property_id, list_price),
    INDEX idx_arv (arv)
);

-- Create HOA table (multiple HOA records per property)
CREATE TABLE hoa (
    hoa_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    hoa_amount DECIMAL(8,2),
    hoa_flag VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES property(property_id) ON DELETE CASCADE,
    INDEX idx_property_hoa (property_id, hoa_amount)
);

-- Create Rehab table (multiple rehab estimates per property)
CREATE TABLE rehab (
    rehab_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    underwriting_rehab DECIMAL(12,2),
    rehab_calculation DECIMAL(12,2),
    paint VARCHAR(10),
    flooring_flag VARCHAR(10),
    foundation_flag VARCHAR(10),
    roof_flag VARCHAR(10),
    hvac_flag VARCHAR(10),
    kitchen_flag VARCHAR(10),
    bathroom_flag VARCHAR(10),
    appliances_flag VARCHAR(10),
    windows_flag VARCHAR(10),
    landscaping_flag VARCHAR(10),
    trashout_flag VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES property(property_id) ON DELETE CASCADE,
    INDEX idx_property_rehab (property_id, underwriting_rehab)
);

-- Create Taxes table (property tax information)
CREATE TABLE taxes (
    tax_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT,
    taxes DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES property(property_id) ON DELETE CASCADE,
    INDEX idx_property_taxes (property_id, taxes)
);

-- Create indexes for performance optimization
CREATE INDEX idx_property_location ON property(city, state, zip);
CREATE INDEX idx_property_year_built ON property(year_built);
CREATE INDEX idx_leads_reviewer ON leads(final_reviewer);
CREATE INDEX idx_valuation_price_range ON valuation(list_price, arv);
