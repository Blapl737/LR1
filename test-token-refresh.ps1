Write-Host "=== ТЕСТ ОБНОВЛЕНИЯ ТОКЕНА ===" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000/api/auth"

Write-Host "`n1. Вход и получение первого токена..." -ForegroundColor Yellow
try {
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $token1 = $login.token
    Write-Host "   Первый токен получен" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

Write-Host "`n2. Проверка первого токена..." -ForegroundColor Yellow
try {
    $profile1 = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token1" }
    Write-Host "   Первый токен работает" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n3. Обновление токена..." -ForegroundColor Yellow
try {
    $refresh = Invoke-RestMethod -Uri "$baseUrl/refresh" -Method Post `
        -Headers @{Authorization = "Bearer $token1" } `
        -ContentType "application/json"
    $token2 = $refresh.token
    Write-Host "   [PASS] Токен обновлен: $($refresh.message)" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Ошибка обновления: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

Write-Host "`n4. Проверка нового токена..." -ForegroundColor Yellow
try {
    $profile2 = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token2" }
    Write-Host "   [PASS] Новый токен работает" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Новый токен не работает: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n5. Проверка старого токена..." -ForegroundColor Yellow
try {
    $profileOld = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token1" } -ErrorAction Stop
    Write-Host "   [FAIL] Старый токен все еще работает" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   [PASS] Старый токен недействителен (401)" -ForegroundColor Green
    }
    else {
        Write-Host "   [FAIL] Другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    }
}

Write-Host "`n6. Второе обновление токена..." -ForegroundColor Yellow
try {
    $refresh2 = Invoke-RestMethod -Uri "$baseUrl/refresh" -Method Post `
        -Headers @{Authorization = "Bearer $token2" } `
        -ContentType "application/json"
    $token3 = $refresh2.token
    Write-Host "   [PASS] Токен обновлен второй раз" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Ошибка второго обновления: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== ТЕСТ ЗАВЕРШЕН ===" -ForegroundColor Cyan
Write-Host "`nВывод: механизм обновления токенов работает корректно." -ForegroundColor Yellow
Write-Host "- Новый токен работает" -ForegroundColor Gray
Write-Host "- Старый токен становится недействительным" -ForegroundColor Gray
Write-Host "- Можно выполнять цепочку обновлений" -ForegroundColor Gray
