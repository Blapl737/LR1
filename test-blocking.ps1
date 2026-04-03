Write-Host "=== ТЕСТ БЛОКИРОВКИ ПОСЛЕ 3 НЕУДАЧНЫХ ПОПЫТОК ===" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000/api/auth"

Write-Host "`n1. Сброс счетчика (успешный вход)..." -ForegroundColor Yellow
try {
    $reset = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    Write-Host "   Счетчик сброшен" -ForegroundColor Green
}
catch {
    Write-Host "   Ошибка: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n2. 4 неудачные попытки входа:" -ForegroundColor Yellow

$blocked = $false
for ($i = 1; $i -le 4; $i++) {
    Write-Host "   Попытка $i..." -NoNewline -ForegroundColor Gray
    
    try {
        $attempt = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
            -Body (@{username = "testuser"; password = "wrong$i" } | ConvertTo-Json) `
            -ContentType "application/json" -ErrorAction Stop
        Write-Host " ОТКАЗАНО (но не заблокировано)" -ForegroundColor Yellow
    }
    catch {
        if ($_.Exception.Response.StatusCode -eq 429) {
            Write-Host " ЗАБЛОКИРОВАНО (429)" -ForegroundColor Red
            $blocked = $true
            break
        }
        elseif ($_.Exception.Response.StatusCode -eq 401) {
            Write-Host " ОТКАЗАНО (401)" -ForegroundColor Yellow
        }
    }
    
    if ($i -lt 4) {
        Start-Sleep -Milliseconds 300
    }
}

if ($blocked) {
    Write-Host "`n   [PASS] Аккаунт заблокирован после 3 неудачных попыток" -ForegroundColor Green
}
else {
    Write-Host "`n   [FAIL] Аккаунт не заблокирован после 4 попыток" -ForegroundColor Red
}

Write-Host "`n3. Проверка блокировки (правильный пароль)..." -ForegroundColor Yellow
if ($blocked) {
    try {
        $attempt = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
            -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
            -ContentType "application/json" -ErrorAction Stop
        Write-Host "   [FAIL] Вход возможен (блокировка не работает)" -ForegroundColor Red
    }
    catch {
        if ($_.Exception.Response.StatusCode -eq 429) {
            Write-Host "   [PASS] Аккаунт заблокирован (429) даже с правильным паролем" -ForegroundColor Green
        }
        else {
            Write-Host "   [FAIL] Другой код: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
        }
    }
}

Write-Host "`n4. Ожидание разблокировки (1 минута)..." -ForegroundColor Yellow
Write-Host "   Ждем 10 секунд для теста (в реальности 60 сек)..." -ForegroundColor Gray
Start-Sleep -Seconds 10

Write-Host "`n5. Проверка после ожидания..." -ForegroundColor Yellow
try {
    $final = Invoke-RestMethod -Uri "$baseUrl/login" -Method Post `
        -Body (@{username = "testuser"; password = "Password123!" } | ConvertTo-Json) `
        -ContentType "application/json"
    Write-Host "   [PASS] Аккаунт разблокирован, вход успешен" -ForegroundColor Green
}
catch {
    Write-Host "   [FAIL] Все еще заблокирован: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
}

Write-Host "`n=== ТЕСТ ЗАВЕРШЕН ===" -ForegroundColor Cyan
Write-Host "`nПроверьте логи сервера - должны быть записи о 4 неудачных попытках!" -ForegroundColor Yellow
