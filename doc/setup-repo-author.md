# Вопрос

> как настроить Git (for Windows), чтобы он для отдельных репозиториев использовал при коммитах  отдельное имя и email, не такое, как в системе для остальных репозиториев?


Для настройки отдельных имени и email для конкретного репозитория в Git на Windows, нужно использовать локальную конфигурацию. Вот как это сделать:

## 1. Перейдите в нужный репозиторий

```bash
cd /path/to/your/repository
```

## 2. Установите локальные настройки для этого репозитория

```bash
git config user.name "Ваше Имя Для Этого Репозитория"
git config user.email "your.email@for-this-repo.com"
```

## 3. Проверьте настройки

```bash
git config --list --local
```

Или посмотрите конкретные значения:

```bash
git config user.name
git config user.email
```

## Альтернативный способ - редактирование файла конфигурации

Можно напрямую отредактировать файл `.git/config` в репозитории:

```bash
notepad .git/config
```

И добавить (или изменить) секцию:
```ini
[user]
    name = Ваше Имя Для Этого Репозитория
    email = your.email@for-this-repo.com
```

## Важные моменты:

- **Глобальные настройки** (для всех репозиториев по умолчанию):
  ```bash
  git config --global user.name "Ваше Основное Имя"
  git config --global user.email "main.email@example.com"
  ```

- **Локальные настройки** (как в примере выше) имеют приоритет над глобальными для конкретного репозитория

- Чтобы увидеть, какие настройки будут применены с учетом приоритетов:
  ```bash
  git config --list
  ```

- Для проверки, какие настройки используются в текущем репозитории:
  ```bash
  git config user.name
  git config user.email
  ```

Таким образом, вы можете иметь разные имена и email для рабочих и личных проектов, просто настраивая локальную конфигурацию в каждом репозитории.


# Вопрос

> как в bat-файле рекурсивно обойти каталоги, проверить, есть ли там подкаталог ".git", если есть, то выполнить команду?

Вот несколько вариантов bat-файла для рекурсивного обхода каталогов и выполнения команд в git-репозиториях:

## Вариант 1: Простой с помощью `for /r`

```bat
@echo off
setlocal enabledelayedexpansion

for /r %%i in (.) do (
    if exist "%%i\.git" (
        echo Найден git-репозиторий: %%i
        pushd "%%i"
        rem Здесь ваша команда, например:
        git status
        popd
        echo.
    )
)

pause
```

## Вариант 2: С обработкой путей с пробелами

```bat
@echo off
setlocal enabledelayedexpansion

for /r %%i in (.) do (
    if exist "%%i\.git" (
        set "repo_path=%%i"
        echo Найден git-репозиторий: !repo_path!
        pushd "!repo_path!"
        
        rem Ваши команды здесь
        git remote -v
        git status --short
        
        popd
        echo -------------------------------
    )
)

pause
```

## Вариант 3: С дополнительными проверками

```bat
@echo off
setlocal enabledelayedexpansion

set "root_dir=."  rem Можно изменить на нужный путь, например: "C:\Projects"

echo Поиск git-репозиториев в: %root_dir%
echo.

for /r "%root_dir%" %%i in (.) do (
    if exist "%%i\.git" (
        set "repo_path=%%i"
        echo [Git Repo] !repo_path!
        pushd "!repo_path!" >nul
        
        rem Примеры команд:
        echo - Текущая ветка: 
        git branch --show-current 2>nul
        
        rem Или ваша кастомная команда:
        rem git fetch --all
        
        popd >nul
        echo.
    )
)

echo Поиск завершен.
pause
```

## Вариант 4: С выводом только измененных репозиториев

```bat
@echo off
setlocal enabledelayedexpansion

for /r %%i in (.) do (
    if exist "%%i\.git" (
        pushd "%%i" >nul
        
        rem Проверяем, есть ли изменения
        git status --porcelain | findstr /r "." >nul
        if !errorlevel! equ 0 (
            echo Репозиторий с изменениями: %%i
            git status --short
        )
        
        popd >nul
    )
)

pause
```

## Примеры использования:

### Для обновления всех репозиториев:
```bat
@echo off
setlocal enabledelayedexpansion

for /r %%i in (.) do (
    if exist "%%i\.git" (
        echo Обновление: %%i
        pushd "%%i" >nul
        git pull
        popd >nul
        echo.
    )
)

pause
```

### Для проверки статуса всех репозиториев:
```bat
@echo off
setlocal enabledelayedexpansion

for /r %%i in (.) do (
    if exist "%%i\.git" (
        echo ===== %%i =====
        pushd "%%i" >nul
        git status --short
        popd >nul
        echo.
    )
)

pause
```

## Примечания:

- `pushd` и `popd` используются для временной смены рабочего каталога
- `>nul` подавляет вывод служебных команд
- `enabledelayedexpansion` нужен для корректной работы с переменными внутри цикла
- Цикл `for /r` рекурсивно обходит все подкаталоги, начиная с текущего

Просто замените команды `git status` или `git pull` на нужные вам команды.