# Установка и запуск ShoeStore (Windows)

## Состав поставки
- `application/ShoeStore/` — полный каталог PyInstaller onedir: `ShoeStore.exe` и `_internal/`.
- `deployment/` — Compose, Dockerfile и проверка БД, SQL-скрипт учебной базы.
- `config.ini.example` — шаблон внешней конфигурации.
- PostgreSQL в EXE не включён: база работает отдельным сервисом Docker.

## Требования
- Windows 10/11 x64;
- Docker Desktop с Linux containers и Docker Compose v2;
- файл локальной конфигурации `config.ini`.

## Подготовка базы
1. Перейдите в папку `deployment`.
2. Скопируйте `.env.example` в `.env` и задайте локальный пароль в `POSTGRES_PASSWORD`. Не передавайте и не публикуйте `.env`.
3. Выполните `docker compose config --quiet`, затем `docker compose up -d`.
4. Выполните `docker compose ps` и `docker compose run --rm -T db-check`. Успешная проверка должна вывести строку `OK`.
5. Импортируйте `database/database.sql` только в новую пустую базу. Не повторяйте импорт в уже заполненную БД без проверки.

## Настройка приложения
1. Скопируйте `config.ini.example` в `config.ini` рядом с `ShoeStore.exe`.
2. В секции `[database]` задайте host `127.0.0.1`, порт опубликованного Docker Compose (по умолчанию `5433`), имя БД и пользователя из локального `.env`, а также локальный пароль.
3. Реальный `config.ini` не включается в архив и не хранится в Git.

## Запуск и проверка
Запустите `ShoeStore.exe` из полного каталога `application/ShoeStore`. Не переносите EXE отдельно от `_internal`. Проверьте, что открывается окно входа, затем каталог, изображения и данные из PostgreSQL.

Для независимого теста скопируйте весь каталог `ShoeStore` в отдельную папку, создайте рядом тестовый `config.ini` и запустите EXE по абсолютному пути из PowerShell, находясь в другой текущей директории.

## Остановка
Для остановки базы используйте `docker compose stop`; для повторного запуска — `docker compose start`. Не используйте `docker compose down -v`, `docker volume rm` или `docker volume prune`: они могут удалить том с данными.

## Типичные проблемы
- Нет подключения к БД: проверьте `docker compose ps`, опубликованный порт и локальный `config.ini`.
- Не найден `config.ini`: он должен лежать рядом с EXE.
- Не отображаются изображения или формы: передавайте весь каталог onedir; ресурсы и `ui` должны присутствовать в `_internal`.
- EXE не запускается: соберите диагностическую версию с консолью и изучите сообщение PyInstaller/Qt.
