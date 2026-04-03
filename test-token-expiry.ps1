Write-Host "=== ТЕСТ ИСТЕЧЕНИЯ ТОКЕНА (15 МИНУТ) ===" -ForegroundColor Cyan
Write-Host "=== ВНИМАНИЕ: Этот тест требует изменения кода ===`n" -ForegroundColor Yellow

Write-Host "ПРЕДУПРЕЖДЕНИЕ:" -ForegroundColor Red
Write-Host "Для этого теста нужно временно изменить время жизни токена с 15 минут на 10 секунд." -ForegroundColor Yellow
Write-Host "`nИнструкция:" -ForegroundColor White
Write-Host "1. Откройте файл: src/routes/authRoutes.ts" -ForegroundColor Gray
Write-Host "2. Найдите строку (примерно строка 115):" -ForegroundColor Gray
Write-Host '   { expiresIn: "15m" }' -ForegroundColor Gray
Write-Host "3. Измените на:" -ForegroundColor Gray
Write-Host '   { expiresIn: "10s" }' -ForegroundColor Gray
Write-Host "4. Сохраните файл и перезапустите сервер" -ForegroundColor Gray
Write-Host "5. После теста ВЕРНИТЕ обратно '15m'!" -ForegroundColor Red

Write-Host "`nТестовый сценарий для выполнения ВРУЧНУЮ:" -ForegroundColor White
Write-Host "`nШаг 1: Вход и получение короткоживущего токена" -ForegroundColor Green
Write-Host '$login = Invoke-RestMethod -Uri "http://localhost:3000/api/auth/login" -Method Post -Body (@{username="testuser";password="Password123!"} | ConvertTo-Json) -ContentType "application/json"' -ForegroundColor Gray
Write-Host '$token = $login.token' -ForegroundColor Gray
Write-Host 'Write-Host "Токен получен, действует 10 секунд"' -ForegroundColor Gray

Write-Host "`nШаг 2: Немедленная проверка (должна работать)" -ForegroundColor Green
Write-Host 'Invoke-RestMethod -Uri "http://localhost:3000/api/auth/profile" -Headers @{Authorization="Bearer $token"}' -ForegroundColor Gray

Write-Host "`nШаг 3: Ожидание 12 секунд" -ForegroundColor Green
Write-Host 'Write-Host "Ждем 12 секунд..."' -ForegroundColor Gray
Write-Host 'Start-Sleep -Seconds 12' -ForegroundColor Gray

Write-Host "`nШаг 4: Проверка после истечения времени" -ForegroundColor Green
Write-Host 'try {' -ForegroundColor Gray
Write-Host '    Invoke-RestMethod -Uri "http://localhost:3000/api/auth/profile" -Headers @{Authorization="Bearer $token"} -ErrorAction Stop' -ForegroundColor Gray
Write-Host '    Write-Host "[FAIL] Токен все еще работает!" -ForegroundColor Red' -ForegroundColor Gray
Write-Host '} catch {' -ForegroundColor Gray
Write-Host '    if ($_.Exception.Response.StatusCode -eq 401) {' -ForegroundColor Gray
Write-Host '        Write-Host "[PASS] Токен истек (401) - работает!" -ForegroundColor Green' -ForegroundColor Gray
Write-Host '    } else {' -ForegroundColor Gray
Write-Host '        Write-Host "[FAIL] Другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red' -ForegroundColor Gray
Write-Host '    }' -ForegroundColor Gray
Write-Host '}' -ForegroundColor Gray

Write-Host "`nШаг 5: Попытка обновления истекшего токена" -ForegroundColor Green
Write-Host 'try {' -ForegroundColor Gray
Write-Host '    Invoke-RestMethod -Uri "http://localhost:3000/api/auth/refresh" -Method Post -Headers @{Authorization="Bearer $token"} -ContentType "application/json" -ErrorAction Stop' -ForegroundColor Gray
Write-Host '    Write-Host "[FAIL] Можно обновить истекший токен" -ForegroundColor Red' -ForegroundColor Gray
Write-Host '} catch {' -ForegroundColor Gray
Write-Host '    Write-Host "[PASS] Нельзя обновить истекший токен" -ForegroundColor Green' -ForegroundColor Gray
Write-Host '}' -ForegroundColor Gray

Write-Host "`n=== ВАЖНО: ПОСЛЕ ТЕСТА ВЕРНИТЕ 15m! ===" -ForegroundColor Red
Write-Host "Откройте src/routes/authRoutes.ts и замените обратно:" -ForegroundColor Yellow
Write-Host '{ expiresIn: "10s" } -> { expiresIn: "15m" }' -ForegroundColor Gray
