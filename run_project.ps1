# Run Custom ELT Project with dbt

Write-Host "🚀 Starting Custom ELT Project with dbt..." -ForegroundColor Green
Write-Host ""

# Start Docker Compose
Write-Host "📦 Starting Docker containers..." -ForegroundColor Cyan
docker-compose up -d

Write-Host ""
Write-Host "⏳ Waiting for services to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host ""
Write-Host "✅ Project is running!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Database Connection Info:" -ForegroundColor Cyan
Write-Host "   Source DB:      localhost:5433 (user: postgres, password: secret)"
Write-Host "   Destination DB: localhost:5434 (user: postgres, password: secret)"
Write-Host ""
Write-Host "📈 Analytics Schema: analytics"
Write-Host "   - analytics.film_analytics"
Write-Host "   - analytics.category_performance"
Write-Host "   - analytics.user_demographics"
Write-Host ""
Write-Host "💡 Useful Commands:" -ForegroundColor Cyan
Write-Host "   View logs:        docker-compose logs -f"
Write-Host "   Stop project:     docker-compose down"
Write-Host "   Restart project:  docker-compose restart"
Write-Host ""
