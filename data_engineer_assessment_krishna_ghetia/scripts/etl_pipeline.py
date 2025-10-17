"""
ETL Pipeline for Property Data Normalization
Created by: Kinal Patel
Date: 2025-10-17

This script reads raw property data from JSON format, cleans and transforms it,
then loads it into normalized MySQL database tables.
"""

import json
import mysql.connector
import logging
import sys
from datetime import datetime
from typing import Dict, List, Any, Optional
import re

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('etl_pipeline.log'),
        logging.StreamHandler(sys.stdout)
    ]
)
logger = logging.getLogger(__name__)

class PropertyETL:
    """ETL pipeline for property data normalization"""
    
    def __init__(self, config: Dict[str, Any]):
        """Initialize ETL pipeline with database configuration"""
        self.config = config
        self.connection = None
        self.cursor = None
        
    def connect_database(self):
        """Establish database connection"""
        try:
            self.connection = mysql.connector.connect(
                host=self.config['host'],
                port=self.config['port'],
                database=self.config['database'],
                user=self.config['user'],
                password=self.config['password']
            )
            self.cursor = self.connection.cursor()
            logger.info("Successfully connected to MySQL database")
        except mysql.connector.Error as e:
            logger.error(f"Error connecting to database: {e}")
            raise
    
    def disconnect_database(self):
        """Close database connection"""
        if self.cursor:
            self.cursor.close()
        if self.connection:
            self.connection.close()
        logger.info("Database connection closed")
    
    def clean_numeric_value(self, value: Any) -> Optional[float]:
        """Clean and convert numeric values"""
        if value is None or value == "":
            return None
        
        if isinstance(value, (int, float)):
            return float(value)
        
        if isinstance(value, str):
            # Remove non-numeric characters except decimal point and negative sign
            cleaned = re.sub(r'[^\d.-]', '', value)
            try:
                return float(cleaned) if cleaned else None
            except ValueError:
                return None
        
        return None
    
    def clean_string_value(self, value: Any) -> Optional[str]:
        """Clean and convert string values"""
        if value is None:
            return None
        
        if isinstance(value, str):
            cleaned = value.strip()
            return cleaned if cleaned and cleaned != "" else None
        
        return str(value).strip()
    
    def extract_sqft_from_total(self, sqft_total: str) -> Optional[int]:
        """Extract numeric value from SQFT_Total field"""
        if not sqft_total:
            return None
        
        match = re.search(r'(\d+)', str(sqft_total))
        if match:
            return int(match.group(1))
        return None
    
    def load_json_data(self, file_path: str) -> List[Dict[str, Any]]:
        """Load and validate JSON data"""
        try:
            logger.info(f"Loading JSON data from {file_path}")
            with open(file_path, 'r', encoding='utf-8') as file:
                data = json.load(file)
            
            logger.info(f"Successfully loaded {len(data)} property records")
            return data
            
        except FileNotFoundError:
            logger.error(f"JSON file not found: {file_path}")
            raise
        except json.JSONDecodeError as e:
            logger.error(f"Invalid JSON format: {e}")
            raise
    
    def insert_property(self, property_data: Dict[str, Any]) -> int:
        """Insert property record and return property_id"""
        
        property_sql = """
        INSERT INTO property (
            property_title, address, street_address, city, state, zip,
            market, property_type, highway, train, tax_rate, sqft_basement,
            htw, pool, commercial, water, sewage, year_built, sqft_mu,
            sqft_total, parking, bed, bath, basement_yes_no, layout,
            rent_restricted, neighborhood_rating, latitude, longitude,
            subdivision, school_average, flood
        ) VALUES (
            %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s,
            %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s,
            %s, %s, %s, %s, %s, %s, %s
        )
        """
        
        property_values = (
            self.clean_string_value(property_data.get('Property_Title')),
            self.clean_string_value(property_data.get('Address')),
            self.clean_string_value(property_data.get('Street_Address')),
            self.clean_string_value(property_data.get('City')),
            self.clean_string_value(property_data.get('State')),
            self.clean_string_value(property_data.get('Zip')),
            self.clean_string_value(property_data.get('Market')),
            self.clean_string_value(property_data.get('Property_Type')),
            self.clean_string_value(property_data.get('Highway')),
            self.clean_string_value(property_data.get('Train')),
            self.clean_numeric_value(property_data.get('Tax_Rate')),
            int(property_data.get('SQFT_Basement', 0)) if property_data.get('SQFT_Basement') else None,
            self.clean_string_value(property_data.get('HTW')),
            self.clean_string_value(property_data.get('Pool')),
            self.clean_string_value(property_data.get('Commercial')),
            self.clean_string_value(property_data.get('Water')),
            self.clean_string_value(property_data.get('Sewage')),
            int(property_data.get('Year_Built', 0)) if property_data.get('Year_Built') else None,
            int(property_data.get('SQFT_MU', 0)) if property_data.get('SQFT_MU') else None,
            self.clean_string_value(property_data.get('SQFT_Total')),
            self.clean_string_value(property_data.get('Parking')),
            int(property_data.get('Bed', 0)) if property_data.get('Bed') else None,
            int(property_data.get('Bath', 0)) if property_data.get('Bath') else None,
            self.clean_string_value(property_data.get('BasementYesNo')),
            self.clean_string_value(property_data.get('Layout')),
            self.clean_string_value(property_data.get('Rent_Restricted')),
            int(property_data.get('Neighborhood_Rating', 0)) if property_data.get('Neighborhood_Rating') else None,
            self.clean_numeric_value(property_data.get('Latitude')),
            self.clean_numeric_value(property_data.get('Longitude')),
            self.clean_string_value(property_data.get('Subdivision')),
            self.clean_numeric_value(property_data.get('School_Average')),
            self.clean_string_value(property_data.get('Flood'))
        )
        
        self.cursor.execute(property_sql, property_values)
        return self.cursor.lastrowid
    
    def insert_leads(self, property_id: int, property_data: Dict[str, Any]):
        """Insert leads record"""
        
        leads_sql = """
        INSERT INTO leads (
            property_id, reviewed_status, most_recent_status, source,
            occupancy, net_yield, irr, selling_reason,
            seller_retained_broker, final_reviewer
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """
        
        leads_values = (
            property_id,
            self.clean_string_value(property_data.get('Reviewed_Status')),
            self.clean_string_value(property_data.get('Most_Recent_Status')),
            self.clean_string_value(property_data.get('Source')),
            self.clean_string_value(property_data.get('Occupancy')),
            self.clean_numeric_value(property_data.get('Net_Yield')),
            self.clean_numeric_value(property_data.get('IRR')),
            self.clean_string_value(property_data.get('Selling_Reason')),
            self.clean_string_value(property_data.get('Seller_Retained_Broker')),
            self.clean_string_value(property_data.get('Final_Reviewer'))
        )
        
        self.cursor.execute(leads_sql, leads_values)
    
    def insert_taxes(self, property_id: int, property_data: Dict[str, Any]):
        """Insert taxes record"""
        
        taxes_sql = """
        INSERT INTO taxes (property_id, taxes)
        VALUES (%s, %s)
        """
        
        taxes_value = self.clean_numeric_value(property_data.get('Taxes'))
        if taxes_value is not None:
            self.cursor.execute(taxes_sql, (property_id, taxes_value))
    
    def insert_valuations(self, property_id: int, valuations: List[Dict[str, Any]]):
        """Insert valuation records"""
        
        if not valuations:
            return
        
        valuation_sql = """
        INSERT INTO valuation (
            property_id, list_price, previous_rent, zestimate, arv,
            expected_rent, rent_zestimate, low_fmr, high_fmr, redfin_value
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """
        
        for valuation in valuations:
            if isinstance(valuation, dict):
                valuation_values = (
                    property_id,
                    self.clean_numeric_value(valuation.get('List_Price')),
                    self.clean_numeric_value(valuation.get('Previous_Rent')),
                    self.clean_numeric_value(valuation.get('Zestimate')),
                    self.clean_numeric_value(valuation.get('ARV')),
                    self.clean_numeric_value(valuation.get('Expected_Rent')),
                    self.clean_numeric_value(valuation.get('Rent_Zestimate')),
                    self.clean_numeric_value(valuation.get('Low_FMR')),
                    self.clean_numeric_value(valuation.get('High_FMR')),
                    self.clean_numeric_value(valuation.get('Redfin_Value'))
                )
                
                self.cursor.execute(valuation_sql, valuation_values)
    
    def insert_hoa_records(self, property_id: int, hoa_records: List[Dict[str, Any]]):
        """Insert HOA records"""
        
        if not hoa_records:
            return
        
        hoa_sql = """
        INSERT INTO hoa (property_id, hoa_amount, hoa_flag)
        VALUES (%s, %s, %s)
        """
        
        for hoa_record in hoa_records:
            if isinstance(hoa_record, dict):
                hoa_values = (
                    property_id,
                    self.clean_numeric_value(hoa_record.get('HOA')),
                    self.clean_string_value(hoa_record.get('HOA_Flag'))
                )
                
                self.cursor.execute(hoa_sql, hoa_values)
    
    def insert_rehab_records(self, property_id: int, rehab_records: List[Dict[str, Any]]):
        """Insert rehab records"""
        
        if not rehab_records:
            return
        
        rehab_sql = """
        INSERT INTO rehab (
            property_id, underwriting_rehab, rehab_calculation, paint,
            flooring_flag, foundation_flag, roof_flag, hvac_flag,
            kitchen_flag, bathroom_flag, appliances_flag, windows_flag,
            landscaping_flag, trashout_flag
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """
        
        for rehab_record in rehab_records:
            if isinstance(rehab_record, dict):
                rehab_values = (
                    property_id,
                    self.clean_numeric_value(rehab_record.get('Underwriting_Rehab')),
                    self.clean_numeric_value(rehab_record.get('Rehab_Calculation')),
                    self.clean_string_value(rehab_record.get('Paint')),
                    self.clean_string_value(rehab_record.get('Flooring_Flag')),
                    self.clean_string_value(rehab_record.get('Foundation_Flag')),
                    self.clean_string_value(rehab_record.get('Roof_Flag')),
                    self.clean_string_value(rehab_record.get('HVAC_Flag')),
                    self.clean_string_value(rehab_record.get('Kitchen_Flag')),
                    self.clean_string_value(rehab_record.get('Bathroom_Flag')),
                    self.clean_string_value(rehab_record.get('Appliances_Flag')),
                    self.clean_string_value(rehab_record.get('Windows_Flag')),
                    self.clean_string_value(rehab_record.get('Landscaping_Flag')),
                    self.clean_string_value(rehab_record.get('Trashout_Flag'))
                )
                
                self.cursor.execute(rehab_sql, rehab_values)
    
    def process_property_record(self, property_data: Dict[str, Any], record_num: int):
        """Process a single property record"""
        try:
            # Insert main property record
            property_id = self.insert_property(property_data)
            
            # Insert related records
            self.insert_leads(property_id, property_data)
            self.insert_taxes(property_id, property_data)
            
            # Insert nested array data
            if 'Valuation' in property_data:
                self.insert_valuations(property_id, property_data['Valuation'])
            
            if 'HOA' in property_data:
                self.insert_hoa_records(property_id, property_data['HOA'])
            
            if 'Rehab' in property_data:
                self.insert_rehab_records(property_id, property_data['Rehab'])
            
            if record_num % 1000 == 0:
                logger.info(f"Processed {record_num} records")
                
        except Exception as e:
            logger.error(f"Error processing record {record_num}: {e}")
            raise
    
    def run_etl(self, json_file_path: str, batch_size: int = 1000):
        """Run the complete ETL pipeline"""
        try:
            # Connect to database
            self.connect_database()
            
            # Load JSON data
            property_records = self.load_json_data(json_file_path)
            
            logger.info(f"Starting ETL process for {len(property_records)} records")
            
            # Process records in batches
            for i, property_record in enumerate(property_records, 1):
                self.process_property_record(property_record, i)
                
                # Commit batch
                if i % batch_size == 0:
                    self.connection.commit()
                    logger.info(f"Committed batch ending at record {i}")
            
            # Final commit
            self.connection.commit()
            logger.info(f"ETL process completed successfully. Processed {len(property_records)} records.")
            
        except Exception as e:
            logger.error(f"ETL process failed: {e}")
            if self.connection:
                self.connection.rollback()
            raise
        
        finally:
            self.disconnect_database()

def main():
    """Main execution function"""
    
    # Database configuration
    db_config = {
        'host': 'localhost',
        'port': 3306,
        'database': 'home_db',
        'user': 'db_user',
        'password': '6equj5_db_user'
    }
    
    # JSON file path
    json_file = '../data/fake_property_data_new.json'
    
    # Initialize and run ETL
    etl = PropertyETL(db_config)
    
    try:
        etl.run_etl(json_file, batch_size=500)
        print("ETL pipeline completed successfully!")
    except Exception as e:
        print(f"ETL pipeline failed: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
