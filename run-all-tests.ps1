# run-all-tests.ps1 - Запуск всех тестов
Write-Host "==================================================" -ForegroundColor Magenta
Write-Host "ПОЛНОЕ ТЕСТИРОВАНИЕ ЛАБОРАТОРНОЙ РАБОТЫ" -ForegroundColor Magenta
Write-Host "Микросервис аутентификации с механизмами безопасности" -ForegroundColor Magenta
Write-Host "==================================================" -ForegroundColor Magenta

Write-Host "`nПеред запуском убедитесь, что:" -ForegroundColor White
Write-Host "1. Сервер запущен (npm run dev)" -ForegroundColor Gray
Write-Host "2. Порт 3000 свободен" -ForegroundColor Gray
Write-Host "3. Файл .env с JWT_SECRET существует" -ForegroundColor Gray

Write-Host "`nНажмите любую клавишу для начала тестирования..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

Write-Host "`n[ТЕСТ 1/6] Основные функции аутентификации" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Gray
.\test-auth.ps1

Write-Host "`n[ТЕСТ 2/6] Блокировка после 3 неудачных попыток" -ForegroundColor White
Write-Host "==================================================" -ForegroundColor Gray
.\test-blocking.ps1

Write-Host "`n[ТЕСТ 3/6] Запрет параллельных сессий" -ForegroundColor White
Write-Host "=======================================" -ForegroundColor Gray
.\test-sessions.ps1

Write-Host "`n[ТЕСТ 4/6] Выход из системы" -ForegroundColor White
Write-Host "=============================" -ForegroundColor Gray
.\test-logout.ps1

Write-Host "`n[ТЕСТ 5/6] Обновление токена" -ForegroundColor White
Write-Host "==============================" -ForegroundColor Gray
.\test-token-refresh.ps1

Write-Host "`n[ТЕСТ 6/6] Истечение токена (инструкция)" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Gray
.\test-token-expiry.ps1

Write-Host "`n==================================================" -ForegroundColor Magenta
Write-Host "ВСЕ ТЕСТЫ ЗАПУЩЕНЫ" -ForegroundColor Magenta
Write-Host "==================================================" -ForegroundColor Magenta

Write-Host "`nПроверьте результаты каждого теста выше." -ForegroundColor Yellow
Write-Host "Для теста истечения токена следуйте инструкциям в test-token-expiry.ps1" -ForegroundColor Yellow

Write-Host "`nДополнительная проверка:" -ForegroundColor White
Write-Host "1. Откройте окно сервера и проверьте логи:" -ForegroundColor Gray
Write-Host "   - Все попытки входа должны логироваться" -ForegroundColor Gray
Write-Host "   - Должны быть записи SUCCESS и FAILED" -ForegroundColor Gray
Write-Host "2. Убедитесь, что в коде используются:" -ForegroundColor Gray
Write-Host "   - bcrypt для хеширования паролей" -ForegroundColor Gray
Write-Host "   - express-rate-limit для ограничения попыток" -ForegroundColor Gray
Write-Host "   - JWT с expiresIn" -ForegroundColor Gray

Write-Host "`nЛабораторная работа считается выполненной, если:" -ForegroundColor Green
Write-Host "✓ Все тесты 1-5 прошли успешно" -ForegroundColor Green
Write-Host "✓ Проведен ручной тест истечения токена" -ForegroundColor Green
Write-Host "✓ Логирование работает" -ForegroundColor Green
Write-Host "✓ Реализованы все механизмы безопасности" -ForegroundColor Green
