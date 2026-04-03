Write-Host "=== ТЕСТ ВЫХОДА ИЗ СИСТЕМЫ ===" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000/api/auth"

Write-Host "`n1. Вход в систему..." -ForegroundColor Yellow
try {
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $token = $login.token
    Write-Host "   Токен получен" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

Write-Host "`n2. Проверка доступа до выхода..." -ForegroundColor Yellow
try {
    $profile = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token" }
    Write-Host "   Доступ есть: $($profile.message)" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n3. Выход из системы..." -ForegroundColor Yellow
try {
    $logout = Invoke-RestMethod -Uri "$baseUrl/logout" -Method Post `
        -Headers @{Authorization = "Bearer $token" } `
        -ContentType "application/json"
    Write-Host "   [PASS] Выход выполнен: $($logout.message)" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Ошибка выхода: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n4. Проверка доступа после выхода..." -ForegroundColor Yellow
try {
    $profileAfter = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token" } -ErrorAction Stop
    Write-Host "   [FAIL] Токен все еще работает (выход не сработал)" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   [PASS] Доступ запрещен (401) - токен удален при выходе" -ForegroundColor Green
    }
    else {
        Write-Host "   [FAIL] Другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    }
}

Write-Host "`n5. Повторная попытка с тем же токеном..." -ForegroundColor Yellow
try {
    $profileAgain = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token" } -ErrorAction Stop
    Write-Host "   [FAIL] Токен работает повторно" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   [PASS] Токен окончательно недействителен" -ForegroundColor Green
    }
}

Write-Host "`n=== ТЕСТ ЗАВЕРШЕН ===" -ForegroundColor Cyan
Write-Host "`nПроверьте логи сервера!" -ForegroundColor Yellow
Write-Host "Должны быть записи:" -ForegroundColor Gray
Write-Host "- Login attempt - User: testuser, Status: SUCCESS" -ForegroundColor Gray
Write-Host "- При выходе токен должен быть удален из activeTokens" -ForegroundColor Gray
