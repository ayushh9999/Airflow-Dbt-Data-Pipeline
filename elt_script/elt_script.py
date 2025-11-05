"""
ELT Script - Extract, Load, Transform Pipeline
===============================================
This script performs the Extract and Load phases of the ELT process:
1. EXTRACT: Dump data from source PostgreSQL database using pg_dump
2. LOAD: Load the dumped data into destination PostgreSQL database using psql

Note: The TRANSFORM phase is handled separately by dbt (data build tool)
"""

import subprocess  # For running shell commands (pg_dump, psql)
import time        # For adding delays between retry attempts


def wait_for_postgres(host, max_retries=5, delay_seconds=5):
    """
    Wait for PostgreSQL database to become available and ready for connections.
    
    This is crucial because:
    - Docker containers start asynchronously
    - Database needs time to initialize
    - Attempting operations before DB is ready will fail
    
    Args:
        host: Database hostname (e.g., 'source_postgres')
        max_retries: Number of connection attempts before giving up
        delay_seconds: Seconds to wait between retry attempts
    
    Returns:
        True if database is ready, False if max retries reached
    """
    retries = 0
    while retries < max_retries:
        try:
            # pg_isready: PostgreSQL utility to check if server is accepting connections
            result = subprocess.run(
                ["pg_isready", "-h", host], 
                check=True,                   # Raise exception if command fails
                capture_output=True,          # Capture stdout and stderr
                text=True                     # Return output as string (not bytes)
            )
            # Check if output indicates server is ready
            if "accepting connections" in result.stdout:
                print("Successfully connected to PostgreSQL!")
                return True
        except subprocess.CalledProcessError as e:
            # Connection failed, increment retry counter
            print(f"Error connecting to PostgreSQL: {e}")
            retries += 1
            print(f"Retrying in {delay_seconds} seconds... (Attempt {retries}/{max_retries})")
            time.sleep(delay_seconds)  # Wait before next attempt
    
    # Max retries exhausted
    print("Max retries reached. Exiting.")
    return False


# ============================================================================
# STEP 1: WAIT FOR DATABASE AVAILABILITY
# Before attempting any operations, ensure source database is ready
# ============================================================================
if not wait_for_postgres(host="source_postgres"):
    exit(1)  # Exit with error code if database not available

print("Starting ELT script...")

# ============================================================================
# DATABASE CONFIGURATIONS
# Store connection details for both source and destination databases
# ============================================================================

# SOURCE DATABASE - Where the original data lives
source_config = {
    'dbname': 'source_db',      # Database name
    'user': 'postgres',         # Username
    'password': 'secret',       # Password
    'host': 'source_postgres'   # Hostname (Docker service name, NOT localhost)
}

# DESTINATION DATABASE - Where we want to copy the data
destination_config = {
    'dbname': 'destination_db', # Database name
    'user': 'postgres',         # Username
    'password': 'secret',       # Password
    'host': 'destination_postgres'  # Hostname (Docker service name)
}

# ============================================================================
# STEP 2: EXTRACT - Dump source database to SQL file
# pg_dump creates a SQL file containing all schema and data
# ============================================================================
dump_command = [
    'pg_dump',                          # PostgreSQL dump utility
    '-h', source_config['host'],        # -h: Host to connect to
    '-U', source_config['user'],        # -U: Username to connect as
    '-d', source_config['dbname'],      # -d: Database name to dump
    '-f', 'data_dump.sql',              # -f: Output file name
    '-w'                                # -w: Never prompt for password (use env var)
]

# Set password via environment variable (more secure than command line)
# PGPASSWORD is a special PostgreSQL environment variable
subprocess_env = dict(PGPASSWORD=source_config['password'])

# Execute the dump command
# check=True means: raise exception if command fails (non-zero exit code)
subprocess.run(dump_command, env=subprocess_env, check=True)

# ============================================================================
# STEP 3: LOAD - Execute SQL file in destination database
# psql reads the SQL file and executes all commands in destination database
# ============================================================================
load_command = [
    'psql',                             # PostgreSQL client utility
    '-h', destination_config['host'],   # -h: Host to connect to
    '-U', destination_config['user'],   # -U: Username to connect as
    '-d', destination_config['dbname'], # -d: Database to connect to
    '-a',                               # -a: Echo all input from script
    '-f', 'data_dump.sql'               # -f: Execute commands from file
]

# Set password for destination database
subprocess_env = dict(PGPASSWORD=destination_config['password'])

# Execute the load command
# This creates all tables, indexes, and inserts all data in destination
subprocess.run(load_command, env=subprocess_env, check=True)

print("Ending ELT script...")
# At this point:
# ✅ Source database has been dumped to data_dump.sql
# ✅ Data has been loaded into destination database
# ✅ Ready for TRANSFORM phase (handled by dbt)
