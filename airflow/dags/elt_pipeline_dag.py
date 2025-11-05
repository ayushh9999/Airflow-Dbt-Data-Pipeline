"""
ELT Pipeline DAG with dbt
This DAG orchestrates the complete ELT process:
1. Extract and Load data from source to destination
2. Run dbt transformations
3. Run data quality tests
"""

from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
import subprocess
import time

# Default arguments for the DAG
default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'start_date': datetime(2024, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

def wait_for_postgres(**kwargs):
    """Wait for PostgreSQL to become available."""
    import subprocess
    import time
    
    max_retries = 5
    delay_seconds = 5
    
    for i in range(max_retries):
        try:
            result = subprocess.run(
                ["pg_isready", "-h", "source_postgres", "-U", "postgres"],
                capture_output=True,
                text=True
            )
            if result.returncode == 0:
                print("✅ PostgreSQL is ready!")
                return True
        except Exception as e:
            print(f"⏳ Waiting for PostgreSQL... Attempt {i+1}/{max_retries}")
            time.sleep(delay_seconds)
    
    raise Exception("❌ PostgreSQL did not become available")

def run_elt_script(**kwargs):
    """Run the ELT script to copy data from source to destination."""
    import os
    
    print("🚀 Starting ELT process...")
    
    # Configuration for source and destination
    source_config = {
        'dbname': 'source_db',
        'user': 'postgres',
        'password': 'secret',
        'host': 'source_postgres'
    }
    
    destination_config = {
        'dbname': 'destination_db',
        'user': 'postgres',
        'password': 'secret',
        'host': 'destination_postgres'
    }
    
    # Dump command
    dump_command = [
        'pg_dump',
        '-h', source_config['host'],
        '-U', source_config['user'],
        '-d', source_config['dbname'],
        '-f', '/tmp/data_dump.sql',
        '-w'
    ]
    
    # Set environment for dump
    dump_env = os.environ.copy()
    dump_env['PGPASSWORD'] = source_config['password']
    
    # Execute dump
    print("📦 Dumping source database...")
    subprocess.run(dump_command, env=dump_env, check=True)
    print("✅ Dump completed successfully!")
    
    # Load command
    load_command = [
        'psql',
        '-h', destination_config['host'],
        '-U', destination_config['user'],
        '-d', destination_config['dbname'],
        '-a', '-f', '/tmp/data_dump.sql'
    ]
    
    # Set environment for load
    load_env = os.environ.copy()
    load_env['PGPASSWORD'] = destination_config['password']
    
    # Execute load
    print("📥 Loading into destination database...")
    subprocess.run(load_command, env=load_env, check=True)
    print("✅ Load completed successfully!")
    
    print("🎉 ELT process completed!")

# Create the DAG
with DAG(
    'elt_pipeline_with_dbt',
    default_args=default_args,
    description='Complete ELT pipeline with dbt transformations',
    schedule_interval='@daily',  # Run daily
    catchup=False,
    tags=['elt', 'dbt', 'postgres'],
) as dag:
    
    # Task 1: Wait for PostgreSQL
    wait_for_db = PythonOperator(
        task_id='wait_for_postgres',
        python_callable=wait_for_postgres,
    )
    
    # Task 2: Run ELT script
    run_elt = PythonOperator(
        task_id='run_elt_script',
        python_callable=run_elt_script,
    )
    
    # Task 3: Install dbt dependencies
    dbt_deps = BashOperator(
        task_id='dbt_deps',
        bash_command='cd /opt/airflow/dbt && dbt deps --profiles-dir /opt/airflow/dbt',
    )
    
    # Task 4: Run dbt models
    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command='cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt',
    )
    
    # Task 5: Run dbt tests
    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command='cd /opt/airflow/dbt && dbt test --profiles-dir /opt/airflow/dbt',
    )
    
    # Task 6: Generate dbt documentation
    dbt_docs = BashOperator(
        task_id='dbt_docs_generate',
        bash_command='cd /opt/airflow/dbt && dbt docs generate --profiles-dir /opt/airflow/dbt',
    )
    
    # Define task dependencies
    wait_for_db >> run_elt >> dbt_deps >> dbt_run >> dbt_test >> dbt_docs

# Task flow:
# wait_for_postgres → run_elt_script → dbt_deps → dbt_run → dbt_test → dbt_docs_generate
