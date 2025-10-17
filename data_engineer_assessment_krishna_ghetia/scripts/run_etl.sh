#!/bin/bash

# ETL Pipeline Execution Script
# Created by: Kinal Patel
# Date: 2025-10-17

echo "=== Property Data ETL Pipeline ==="
echo "Starting ETL process at $(date)"

# Check if Python is available
if ! command -v python3 &> /dev/null; then
    echo "Error: Python3 is not installed or not in PATH"
    exit 1
fi

# Check if MySQL is available (optional check)
echo "Checking MySQL connectivity..."

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "Creating Python virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "Installing Python dependencies..."
pip install -r requirements.txt

# Run the ETL pipeline
echo "Starting ETL data processing..."
cd scripts
python3 etl_pipeline.py

# Check exit status
if [ $? -eq 0 ]; then
    echo "ETL process completed successfully at $(date)"
    echo ""
    echo "To validate the data, run the following SQL queries:"
    echo "mysql -h localhost -u db_user -p home_db < sql/validate_data.sql"
else
    echo "ETL process failed at $(date)"
    exit 1
fi

echo "=== ETL Pipeline Complete ==="
