Write-Host "=== ТЕСТИРОВАНИЕ МИКРОСЕРВИСА АУТЕНТИФИКАЦИИ ===" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000/api/auth"

Write-Host "`n1. Проверка сервера..." -ForegroundColor Yellow
try {
    $status = Invoke-RestMethod -Uri "http://localhost:3000/" -Method Get
    Write-Host "   Сервер работает: $($status.message)" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: Сервер не запущен!" -ForegroundColor Red
    exit
}

Write-Host "`n2. Регистрация пользователя..." -ForegroundColor Yellow
try {
    $register = Invoke-RestMethod -Uri "$baseUrl/register" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!"; role = "user" } | ConvertTo-Json) `
        -ContentType "application/json"
    Write-Host "   [PASS] Пользователь создан: $($register.message)" -ForegroundColor Green
}
catch {
    if ($_.Exception.Response.StatusCode -eq 400) {
        Write-Host "   [INFO] Пользователь уже существует" -ForegroundColor Yellow
    }
    else {
        Write-Host "   [FAIL] Ошибка регистрации: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n3. Тест неверного пароля..." -ForegroundColor Yellow
try {
    $badLogin = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "wrongpassword" } | ConvertTo-Json) `
        -ContentType "application/json" -ErrorAction Stop
    Write-Host "   [FAIL] Ожидалась ошибка 401" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host "   [PASS] Получена ошибка 401 (неверный пароль)" -ForegroundColor Green
    }
    else {
        Write-Host "   [FAIL] Получен код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    }
}

Write-Host "`n4. Успешный вход..." -ForegroundColor Yellow
try {
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $token = $login.token
    Write-Host "   [PASS] Токен получен успешно" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Ошибка входа: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

Write-Host "`n5. Доступ к защищенному маршруту..." -ForegroundColor Yellow
try {
    $profile = Invoke-RestMethod -Uri "$baseUrl/profile" `
        -Headers @{Authorization = "Bearer $token" }
    Write-Host "   [PASS] Профиль доступен: $($profile.message)" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Ошибка доступа к профилю: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n6. Регистрация администратора..." -ForegroundColor Yellow
try {
    $adminReg = Invoke-RestMethod -Uri "$baseUrl/register" -Method Post `
        -Body (@{username = "adminuser"; password = "Admin123!"; role = "admin" } | ConvertTo-Json) `
        -ContentType "application/json"
    Write-Host "   [PASS] Администратор создан" -ForegroundColor Green
}
catch {
    if ($_.Exception.Response.StatusCode -eq 400) {
        Write-Host "   [INFO] Администратор уже существует" -ForegroundColor Yellow
    }
    else {
        Write-Host "   [FAIL] Ошибка создания администратора: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n7. Вход администратора..." -ForegroundColor Yellow
try {
    $adminLogin = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "adminuser"; password = "Admin123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    $adminToken = $adminLogin.token
    Write-Host "   [PASS] Токен администратора получен" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Ошибка входа администратора: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

Write-Host "`n8. Тест ролевого доступа к /admin..." -ForegroundColor Yellow

Write-Host "   - Тест обычного пользователя:" -ForegroundColor Gray
try {
    $adminAsUser = Invoke-RestMethod -Uri "$baseUrl/admin" `
        -Headers @{Authorization = "Bearer $token" } -ErrorAction Stop
    Write-Host "   [FAIL] Обычный пользователь получил доступ к админ панели" -ForegroundColor Red
}
catch {
    if ($_.Exception.Response.StatusCode -eq 403) {
        Write-Host "   [PASS] Обычному пользователю отказано в доступе (403 Forbidden)" -ForegroundColor Green
    }
    else {
        Write-Host "   [FAIL] Получен другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    }
}

Write-Host "   - Тест администратора:" -ForegroundColor Gray
try {
    $adminAsAdmin = Invoke-RestMethod -Uri "$baseUrl/admin" `
        -Headers @{Authorization = "Bearer $adminToken" }
    Write-Host "   [PASS] Администратор получил доступ к админ панели" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Администратор не получил доступ: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n=== ТЕСТИРОВАНИЕ ЗАВЕРШЕНО ===" -ForegroundColor Cyan
