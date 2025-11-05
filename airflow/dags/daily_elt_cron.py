"""
Simple ELT DAG with CRON Schedule
Runs every day at 2 AM
"""

from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    'owner': 'data_engineer',
    'depends_on_past': False,
    'start_date': datetime(2024, 1, 1),
    'email': ['admin@example.com'],
    'email_on_failure': True,
    'email_on_retry': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}

# Create DAG with CRON schedule (every day at 2 AM)
with DAG(
    'daily_elt_job',
    default_args=default_args,
    description='Daily ELT job that runs at 2 AM',
    schedule_interval='0 2 * * *',  # CRON: At 2:00 AM every day
    catchup=False,
    tags=['elt', 'cron', 'daily'],
) as dag:
    
    extract_load = BashOperator(
        task_id='extract_and_load',
        bash_command='''
            echo "Starting ELT process..."
            cd /opt/airflow/elt_script
            python elt_script.py
            echo "ELT completed!"
        ''',
    )
    
    transform = BashOperator(
        task_id='dbt_transform',
        bash_command='''
            echo "Running dbt transformations..."
            cd /opt/airflow/dbt
            dbt run --profiles-dir /opt/airflow/dbt
            echo "Transformations completed!"
        ''',
    )
    
    test = BashOperator(
        task_id='dbt_test',
        bash_command='''
            echo "Running dbt tests..."
            cd /opt/airflow/dbt
            dbt test --profiles-dir /opt/airflow/dbt
            echo "Tests completed!"
        ''',
    )
    
    extract_load >> transform >> test
