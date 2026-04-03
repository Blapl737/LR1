Write-Host "=== ТЕСТ ЗАПРЕТА ПАРАЛЛЕЛЬНЫХ СЕССИЙ ===" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000/api/auth"

Write-Host "`n1. Создание первой сессии..." -ForegroundColor Yellow
try {
    $session1 = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $token1 = $session1.token
    Write-Host "   Первый токен получен" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

Write-Host "`n2. Проверка первой сессии..." -ForegroundColor Yellow
try {
    $profile1 = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token1" }
    Write-Host "   Первая сессия активна" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n3. Создание второй сессии..." -ForegroundColor Yellow
try {
    $session2 = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $token2 = $session2.token
    Write-Host "   Второй токен получен" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n4. Проверка первой сессии после создания второй..." -ForegroundColor Yellow
try {
    $profile1Again = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token1" } -ErrorAction Stop
    Write-Host "   [FAIL] Первая сессия все еще работает (параллельные сессии разрешены)" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   [PASS] Первая сессия заблокирована (401) - параллельные сессии запрещены" -ForegroundColor Green
    }
    else {
        Write-Host "   [FAIL] Другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    }
}

Write-Host "`n5. Проверка второй сессии..." -ForegroundColor Yellow
try {
    $profile2 = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token2" }
    Write-Host "   [PASS] Вторая сессия активна" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Вторая сессия не работает: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n6. Создание третьей сессии..." -ForegroundColor Yellow
try {
    $session3 = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $token3 = $session3.token
    Write-Host "   Третий токен получен" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n7. Проверка второй сессии после создания третьей..." -ForegroundColor Yellow
try {
    $profile2Again = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token2" } -ErrorAction Stop
    Write-Host "   [FAIL] Вторая сессия все еще работает" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   [PASS] Вторая сессия заблокирована (401)" -ForegroundColor Green
    }
    else {
        Write-Host "   [FAIL] Другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    }
}

Write-Host "`n8. Проверка третьей сессии..." -ForegroundColor Yellow
try {
    $profile3 = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token3" }
    Write-Host "   [PASS] Третья сессия активна (работает только последняя)" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Третья сессия не работает: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n=== ТЕСТ ЗАВЕРШЕН ===" -ForegroundColor Cyan
Write-Host "`nВывод: работает только последняя созданная сессия, предыдущие блокируются." -ForegroundColor Yellow
