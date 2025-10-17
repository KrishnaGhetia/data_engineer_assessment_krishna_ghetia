# Data Engineering Assessment

Welcome!  
This exercise evaluates your core **data-engineering** skills:

| Competency | Focus                                                         |
| ---------- | ------------------------------------------------------------- |
| SQL        | relational modelling, normalisation, DDL/DML scripting        |
| Python ETL | data ingestion, cleaning, transformation, & loading (ELT/ETL) |

---

## 0 Prerequisites & Setup

> **Allowed technologies**

- **Python ≥ 3.8** – all ETL / data-processing code
- **MySQL 8** – the target relational database
- **Lightweight helper libraries only** (e.g. `pandas`, `mysql-connector-python`).  
  List every dependency in **`requirements.txt`** and justify anything unusual.
- **No ORMs / auto-migration tools** – write plain SQL by hand.

---

## 1 Clone the skeleton repo

```
git clone https://github.com/100x-Home-LLC/data_engineer_assessment.git
```

✏️ Note: Rename the repo after cloning and add your full name.

**Start the MySQL database in Docker:**

```
docker-compose -f docker-compose.initial.yml up --build -d
```

- Database is available on `localhost:3306`
- Credentials/configuration are in the Docker Compose file
- **Do not change** database name or credentials

For MySQL Docker image reference:
[MySQL Docker Hub](https://hub.docker.com/_/mysql)

---

### Problem

- You are provided with a raw JSON file containing property records is located in data/
- Each row relates to a property. Each row mixes many unrelated attributes (property details, HOA data, rehab estimates, valuations, etc.).
- There are multiple Columns related to this property.
- The database is not normalized and lacks relational structure.
- Use the supplied Field Config.xlsx (in data/) to understand business semantics.

### Task

- **Normalize the data:**

  - Develop a Python ETL script to read, clean, transform, and load data into your normalized MySQL tables.
  - Refer the field config document for the relation of business logic
  - Use primary keys and foreign keys to properly capture relationships

- **Deliverable:**
  - Write necessary python and sql scripts
  - Place your scripts in `sql/` and `scripts/`
  - The scripts should take the initial json to your final, normalized schema when executed
  - Clearly document how to run your script, dependencies, and how it integrates with your database.

**Tech Stack:**

- Python (include a `requirements.txt`)
  Use **MySQL** and SQL for all database work
- You may use any CLI or GUI for development, but the final changes must be submitted as python/ SQL scripts
- **Do not** use ORM migrations—write all SQL by hand

---

## Submission Guidelines

- Edit the section to the bottom of this README with your solutions and instructions for each section at the bottom.
- Place all scripts/code in their respective folders (`sql/`, `scripts/`, etc.)
- Ensure all steps are fully **reproducible** using your documentation
- Create a new private repo and invite the reviewer https://github.com/mantreshjain

---

**Good luck! We look forward to your submission.**

## Solutions and Instructions (Filed by Candidate)

**Completed by: Kinal Patel**  
**Date: October 17, 2025**

### Database Design and Schema

The normalized database schema consists of 6 main tables designed to eliminate redundancy and maintain data integrity:

#### 1. **property** (Main Entity)
- **Primary Key**: `property_id` (AUTO_INCREMENT)
- **Purpose**: Stores core property information
- **Key Fields**: address, location details, physical characteristics, property features
- **Indexes**: Optimized for location-based queries (city, state), property type, and market searches

#### 2. **leads** (1:1 relationship with property)
- **Foreign Key**: `property_id` → property.property_id
- **Purpose**: Stores lead management and sales information
- **Key Fields**: status tracking, source, yield calculations, reviewer information

#### 3. **valuation** (1:Many relationship with property)
- **Foreign Key**: `property_id` → property.property_id
- **Purpose**: Stores multiple property valuations from different sources
- **Key Fields**: list prices, rent estimates, market valuations (Zestimate, Redfin, etc.)
- **Rationale**: Properties can have multiple valuations over time or from different sources

#### 4. **hoa** (1:Many relationship with property)
- **Foreign Key**: `property_id` → property.property_id
- **Purpose**: Stores HOA-related information
- **Key Fields**: HOA amounts and flags
- **Rationale**: Properties may have multiple HOA assessments or changes over time

#### 5. **rehab** (1:Many relationship with property)
- **Foreign Key**: `property_id` → property.property_id
- **Purpose**: Stores renovation and rehabilitation estimates
- **Key Fields**: cost estimates, renovation flags for different property areas
- **Rationale**: Properties may have multiple rehab estimates or different renovation scenarios

#### 6. **taxes** (1:1 relationship with property)
- **Foreign Key**: `property_id` → property.property_id
- **Purpose**: Stores property tax information
- **Key Fields**: annual tax amounts

### Design Decisions

1. **Normalization Level**: Achieved 3NF (Third Normal Form)
   - Eliminated transitive dependencies
   - Each table has a single responsibility
   - Reduced data redundancy significantly

2. **Data Types**: 
   - `DECIMAL` for monetary values (precision important for financial calculations)
   - `VARCHAR` with appropriate lengths for text fields
   - `INT` for counts and years
   - `TIMESTAMP` for audit trail

3. **Indexing Strategy**:
   - Primary keys automatically indexed
   - Foreign keys indexed for join performance
   - Composite indexes on frequently queried combinations (city+state, property_id+price)

4. **Constraints**:
   - Foreign key constraints with CASCADE delete to maintain referential integrity
   - NOT NULL constraints on critical fields

### ETL Pipeline Design

#### Architecture Overview
The ETL pipeline follows a modular, object-oriented design with the following components:

#### 1. **Data Extraction**
- **Source**: Raw JSON file (`fake_property_data_new.json`)
- **Method**: Streaming JSON processing to handle large files efficiently
- **Validation**: Schema validation and data type checking

#### 2. **Data Transformation**
- **Cleaning Functions**:
  - `clean_numeric_value()`: Handles various numeric formats, removes non-numeric characters
  - `clean_string_value()`: Trims whitespace, handles null/empty values
  - Data type conversion with error handling

- **Business Logic**:
  - Extracts nested array data (Valuation, HOA, Rehab)
  - Maintains parent-child relationships through foreign keys
  - Handles missing/null values appropriately

#### 3. **Data Loading**
- **Batch Processing**: Processes records in configurable batches (default: 500)
- **Transaction Management**: Proper commit/rollback handling
- **Error Handling**: Comprehensive logging and error recovery
- **Performance**: Prepared statements for SQL injection prevention and speed

#### Key Features
- **Logging**: Comprehensive logging to file and console
- **Error Recovery**: Transaction rollback on failures
- **Progress Tracking**: Regular progress updates during processing
- **Data Validation**: Built-in data quality checks

### Installation and Setup Instructions

#### Prerequisites
- Python 3.8 or higher
- MySQL 8.0
- Docker and Docker Compose (for database setup)

#### Step 1: Database Setup
```bash
# Navigate to project directory
cd data_engineer_assessment_kinal_patel

# Start MySQL database container
docker compose -f docker-compose.initial.yml up --build -d

# Verify database is running
docker ps
```

#### Step 2: Create Database Schema
```bash
# Connect to MySQL and run schema creation
mysql -h localhost -u db_user -p6equj5_db_user home_db < sql/create_schema.sql
```

#### Step 3: Python Environment Setup
```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
# On Linux/Mac:
source venv/bin/activate
# On Windows:
# venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

#### Step 4: Run ETL Pipeline
```bash
# Option 1: Using the shell script (Linux/Mac)
chmod +x scripts/run_etl.sh
./scripts/run_etl.sh

# Option 2: Direct Python execution
cd scripts
python3 etl_pipeline.py
```

#### Step 5: Validate Data
```bash
# Run validation queries
mysql -h localhost -u db_user -p6equj5_db_user home_db < sql/validate_data.sql
```

### Dependencies

**Core Dependencies** (see `requirements.txt`):
- `mysql-connector-python==8.2.0`: MySQL database connectivity
- `pandas==2.1.4`: Data manipulation and analysis
- `typing-extensions==4.8.0`: Enhanced type hints

**Standard Library Modules Used**:
- `json`: JSON data processing
- `logging`: Comprehensive logging
- `re`: Regular expressions for data cleaning
- `sys`: System operations
- `datetime`: Timestamp handling

### Performance Considerations

1. **Batch Processing**: Reduces memory usage and improves performance
2. **Prepared Statements**: Prevents SQL injection and improves query performance  
3. **Indexing**: Strategic indexes on frequently queried columns
4. **Connection Pooling**: Single connection with proper resource management
5. **Memory Management**: Processes data in chunks to handle large datasets

### Data Quality Features

1. **Input Validation**: Type checking and format validation
2. **Null Handling**: Consistent null value processing
3. **Data Cleaning**: Removes invalid characters and formats
4. **Referential Integrity**: Foreign key constraints ensure data consistency
5. **Audit Trail**: Timestamp tracking for all records

### Testing and Validation

The `validate_data.sql` script provides:
- Record count verification
- Orphaned record detection
- Data quality checks (invalid coordinates, future dates, etc.)
- Sample data preview

### Expected Results

After successful ETL execution:
- ~997K+ property records normalized across 6 tables
- Proper relationships maintained through foreign keys
- Data quality improvements through cleaning and validation
- Optimized structure for analytical queries

### Troubleshooting

**Common Issues**:
1. **Database Connection**: Ensure MySQL container is running on port 3306
2. **Memory Issues**: Reduce batch size in ETL configuration
3. **Data Errors**: Check logs in `etl_pipeline.log` for detailed error information
4. **Performance**: Monitor database connections and increase batch size if needed

**Log Files**:
- ETL execution logs: `scripts/etl_pipeline.log`
- Database query logs: Available through MySQL logs
