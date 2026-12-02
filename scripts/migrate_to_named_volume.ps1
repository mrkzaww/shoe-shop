# Безопасный перенос PostgreSQL в именованный том db_data.
# Запускать из каталога с compose.yaml после проверки локального .env.
$ErrorActionPreference = "Stop"
docker compose ps
if ($LASTEXITCODE -ne 0) { throw "Не удалось получить состояние Compose." }

New-Item -ItemType Directory -Force .\backups | Out-Null
$dumpInContainer = "/tmp/shoe_store_before_volume.sql"
$dumpOnHost = ".\backups\shoe_store_before_volume.sql"

docker compose exec -T db sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /tmp/shoe_store_before_volume.sql'
if ($LASTEXITCODE -ne 0) { throw "pg_dump завершился ошибкой. Миграция остановлена." }
docker compose cp "db:$dumpInContainer" $dumpOnHost
if ($LASTEXITCODE -ne 0) { throw "Не удалось скопировать резервную копию." }
if (-not (Test-Path $dumpOnHost) -or (Get-Item $dumpOnHost).Length -le 0) {
    throw "Резервная копия отсутствует или пуста. Миграция остановлена."
}

Write-Host "Резервная копия проверена:" (Get-Item $dumpOnHost).Length "байт"
$answer = Read-Host "Compose down удалит старый контейнер. Продолжить перенос? Введите YES"
if ($answer -cne "YES") { throw "Остановлено пользователем; исходная БД не изменялась." }

docker compose down
if ($LASTEXITCODE -ne 0) { throw "docker compose down завершился ошибкой." }
docker compose up -d
if ($LASTEXITCODE -ne 0) { throw "Не удалось запустить PostgreSQL с именованным томом." }
docker compose cp $dumpOnHost "db:/tmp/restore.sql"
if ($LASTEXITCODE -ne 0) { throw "Не удалось передать дамп в контейнер." }
docker compose exec -T db sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /tmp/restore.sql'
if ($LASTEXITCODE -ne 0) { throw "Восстановление не завершилось. Сохраните резервную копию." }
docker compose run --rm -T db-check
if ($LASTEXITCODE -ne 0) { throw "db-check не прошёл после восстановления." }

Write-Host "Миграция завершена. Резервная копия сохранена: $dumpOnHost"
