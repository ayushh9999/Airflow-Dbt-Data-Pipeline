# Complete ELT Pipeline Startup Script
# This script starts all services and provides helpful information

Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   Complete Data Engineering Pipeline                     ║" -ForegroundColor Cyan
Write-Host "║   ELT + dbt + Airflow + CRON                             ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

Write-Host "🚀 Starting all services..." -ForegroundColor Green
Write-Host ""

# Start Docker Compose
docker-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ All services started successfully!" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "⏳ Waiting for services to initialize (30 seconds)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
    
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║              SERVICE INFORMATION                         ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "📊 DATABASES:" -ForegroundColor Magenta
    Write-Host "   Source DB:      localhost:5433 (postgres/secret)" -ForegroundColor White
    Write-Host "   Destination DB: localhost:5434 (postgres/secret)" -ForegroundColor White
    Write-Host "   Airflow DB:     localhost:5435 (airflow/airflow)" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🎯 AIRFLOW UI:" -ForegroundColor Magenta
    Write-Host "   URL:      http://localhost:8080" -ForegroundColor White
    Write-Host "   Username: airflow" -ForegroundColor White
    Write-Host "   Password: airflow" -ForegroundColor White
    Write-Host ""
    
    Write-Host "📈 AVAILABLE DAGS:" -ForegroundColor Magenta
    Write-Host "   1. elt_pipeline_with_dbt  (Complete pipeline)" -ForegroundColor White
    Write-Host "   2. daily_elt_job          (CRON: Daily at 2 AM)" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🎨 ANALYTICS TABLES:" -ForegroundColor Magenta
    Write-Host "   - analytics.film_analytics" -ForegroundColor White
    Write-Host "   - analytics.category_performance" -ForegroundColor White
    Write-Host "   - analytics.user_demographics" -ForegroundColor White
    Write-Host ""
    
    Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║              USEFUL COMMANDS                             ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "📝 View logs:" -ForegroundColor Yellow
    Write-Host "   docker-compose logs -f" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "📝 View Airflow logs:" -ForegroundColor Yellow
    Write-Host "   docker-compose logs -f airflow_webserver" -ForegroundColor Gray
    Write-Host "   docker-compose logs -f airflow_scheduler" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "📝 Trigger DAG manually:" -ForegroundColor Yellow
    Write-Host "   docker exec airflow_webserver airflow dags trigger elt_pipeline_with_dbt" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "📝 Run dbt manually:" -ForegroundColor Yellow
    Write-Host "   docker exec airflow_scheduler bash -c 'cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt'" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "📝 Stop all services:" -ForegroundColor Yellow
    Write-Host "   docker-compose down" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║              NEXT STEPS                                  ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "1️⃣  Open Airflow UI: " -NoNewline -ForegroundColor White
    Write-Host "http://localhost:8080" -ForegroundColor Cyan
    Write-Host "2️⃣  Navigate to DAGs and trigger 'elt_pipeline_with_dbt'" -ForegroundColor White
    Write-Host "3️⃣  Monitor pipeline execution in Airflow" -ForegroundColor White
    Write-Host "4️⃣  Connect to destination DB and query analytics tables" -ForegroundColor White
    Write-Host "5️⃣  Check out COMPLETE_GUIDE.md for detailed documentation" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🎉 Happy Data Engineering! 🎉" -ForegroundColor Green
    Write-Host ""
    
} else {
    Write-Host ""
    Write-Host "❌ Error starting services!" -ForegroundColor Red
    Write-Host "Please check Docker is running and try again." -ForegroundColor Red
    Write-Host ""
}
