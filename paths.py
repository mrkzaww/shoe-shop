"""Утилиты определения путей к ресурсам и внешней конфигурации."""
import sys
from pathlib import Path


def bundle_dir() -> Path:
    """Папка ресурсов: временная папка PyInstaller либо корень исходного проекта."""
    if getattr(sys, "frozen", False):
        return Path(getattr(sys, "_MEIPASS", Path(sys.executable).resolve().parent))
    return Path(__file__).resolve().parent


def resource_path(relative_path: str) -> Path:
    """Возвращает путь к ресурсу; абсолютные пользовательские пути сохраняются."""
    candidate = Path(relative_path)
    return candidate if candidate.is_absolute() else bundle_dir() / candidate


def external_config_path() -> Path:
    """config.ini хранится рядом с EXE; при запуске из исходников — в корне проекта."""
    if getattr(sys, "frozen", False):
        return Path(sys.executable).resolve().parent / "config.ini"
    return Path(__file__).resolve().parent / "config.ini"
