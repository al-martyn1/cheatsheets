@set GIT_USER=al-martyn1
@set GIT_USER_EMAIL=amart@mail.ru

@echo off
setlocal enabledelayedexpansion

for /r %%i in (.) do (
    if exist "%%i\.git" (
        echo Найден git-репозиторий: %%i
        pushd "%%i"
        rem Здесь ваша команда, например:
        git config user.name "%GIT_USER%"
        git config user.email "%GIT_USER_EMAIL%"
        popd
        @rem echo.
    )
)
