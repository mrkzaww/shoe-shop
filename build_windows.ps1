$ErrorActionPreference = "Stop"
if (-not (Test-Path ".\main.py")) { throw "Запустите скрипт из корня shoe-shop." }
python --version
python -m venv .venv
$venvPython = ".\.venv\Scripts\python.exe"
& $venvPython -m pip install --upgrade pip
& $venvPython -m pip install -r requirements.txt

# Диагностическая сборка с консолью.
& $venvPython -m PyInstaller --noconfirm --clean --onedir --name ShoeStore --add-data "resources;resources" --add-data "ui;ui" main.py
if ($LASTEXITCODE -ne 0) { throw "Диагностическая сборка завершилась ошибкой." }

# Финальная воспроизводимая сборка по spec-файлу.
& $venvPython -m PyInstaller --noconfirm --clean ShoeStore.spec
if ($LASTEXITCODE -ne 0) { throw "Финальная сборка завершилась ошибкой." }

Write-Host "Проверьте dist\ShoeStore: ShoeStore.exe и _internal."
Write-Host "Скопируйте config.ini.example как config.ini рядом с EXE и заполните локальные параметры БД."
