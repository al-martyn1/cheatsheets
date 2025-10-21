# Вопрос

> Как настроить доступ к github использованием ключей (windows, putty)?

Вот пошаговая инструкция по настройке доступа к GitHub с использованием ключей через PuTTY на Windows:

## 1. Генерация SSH-ключа

### Через PuTTYgen:
1. Запустите `PuTTYgen` (идет в комплекте с PuTTY)
2. Выберите тип ключа: **RSA** (или ED25519 для большей безопасности)
3. Нажмите **Generate** и двигайте мышкой для генерации случайности
4. Сохраните:
   - **Приватный ключ**: `Save private key` → `id_rsa.ppk`
   - **Публичный ключ**: Скопируйте текст из поля "Public key for pasting into OpenSSH authorized_keys file"

### Через командную строку (альтернатива):
```bash
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

## 2. Добавление публичного ключа в GitHub

1. Зайдите в GitHub → Settings → **SSH and GPG keys**
2. Нажмите **New SSH key**
3. Вставьте скопированный публичный ключ
4. Дайте понятное название (например, "My Windows PC")
5. Нажмите **Add SSH key**

## 3. Настройка Pageant (SSH-агент)

1. Запустите `Pageant` (из комплекта PuTTY)
2. В трее Windows найдите значок Pageant → правой кнопкой → **Add Key**
3. Выберите ваш `.ppk` файл
4. Введите пароль (если задавали при генерации)

**Для автоматической загрузки ключа при старте:**
- Создайте ярлык для Pageant со свойством:  
  `"C:\Path\To\pageant.exe" "C:\Path\To\id_rsa.ppk"`

## 4. Настройка PuTTY для GitHub

1. Запустите `PuTTY`
2. В разделе **Session**:
   - Host Name: `github.com`
   - Port: `22`
   - Connection type: `SSH`

3. В разделе **Connection → SSH → Auth**:
   - Укажите путь к приватному ключу: `C:\Path\To\id_rsa.ppk`

4. В разделе **Session**:
   - Saved Sessions: `GitHub`
   - Нажмите **Save**

## 5. Настройка Git для использования PuTTY

Откройте командную строку и выполните:

```bash
# Указываем Git использовать Plink вместо OpenSSH
git config --global core.sshCommand "C:/Path/To/plink.exe -ssh"

# Или если используете Git Bash:
git config --global core.sshCommand "/c/Path/To/plink.exe -ssh"
```

## 6. Альтернатива: настройка переменной среды

Добавьте в переменные среды:
```bash
set GIT_SSH=C:\Path\To\plink.exe
```

Или через PowerShell:
```powershell
[Environment]::SetEnvironmentVariable("GIT_SSH", "C:\Path\To\plink.exe", "User")
```

## 7. Проверка подключения

### Через PuTTY:
- Запустите PuTTY
- Выберите сохраненную сессию "GitHub"
- Нажмите "Open"
- Должно появиться: `Hi username! You've successfully authenticated...`

### Через командную строку:
```bash
ssh -T git@github.com
```

Или с указанием полного пути к plink:
```bash
"C:\Path\To\plink.exe" -T git@github.com
```

## 8. Использование с репозиториями

Клонируйте репозитории используя SSH-URL:
```bash
git clone git@github.com:username/repository.git
```

Вместо HTTPS-URL:
```bash
git clone https://github.com/username/repository.git
```

## Дополнительные настройки

### Создание конфигурационного файла SSH:
Создайте файл `C:\Users\Username\.ssh\config`:
```
Host github.com
    HostName github.com
    User git
    IdentityFile C:\Path\To\id_rsa.ppk
    ProxyCommand none
```

### Для автоматического запуска Pageant:
Добавьте в автозагрузку Windows ярлык с командой:
```
"C:\Path\To\pageant.exe" "C:\Path\To\id_rsa.ppk"
```

После этих настроек Git будет автоматически использовать SSH-ключи из Pageant для аутентификации на GitHub.


# Вопрос

> А как мне настроить локально Git, Чтобы он по HTTPS общался с github, используя ключ?

HTTPS и SSH используют разные методы аутентификации. Для HTTPS с ключами нужно настроить **credential helper** или использовать **Personal Access Token**. Вот основные способы:

## Способ 1: Personal Access Token (Рекомендуется)

### 1. Создайте токен в GitHub:
1. GitHub → Settings → **Developer settings** → **Personal access tokens** → **Tokens (classic)**
2. Нажмите **Generate new token** → **Generate new token (classic)**
3. Задайте срок действия и права (репозиторий нужен `repo`)
4. Скопируйте токен (он покажется только один раз!)

### 2. Настройте Git для использования токена:
```bash
git config --global credential.helper store
```

При следующем `git push` введите:
- Username: ваш GitHub username
- Password: **токен** (не пароль от GitHub)

### 3. Или укажите токен в URL:
```bash
git remote set-url origin https://token@github.com/username/repo.git
```

Или при клонировании:
```bash
git clone https://token@github.com/username/repo.git
```

## Способ 2: SSH для HTTPS (через Proxy)

Можно заставить HTTPS использовать SSH-туннель:

### 1. Создайте SSH-туннель:
```bash
git config --global url."ssh://git@github.com/".insteadOf "https://github.com/"
```

Теперь команды:
```bash
git clone https://github.com/username/repo.git
```
будут автоматически преобразованы в:
```bash
git clone ssh://git@github.com/username/repo.git
```

### 2. Или для конкретного репозитория:
```bash
git config url."ssh://git@github.com/".insteadOf "https://github.com/"
```

## Способ 3: Credential Helper с кэшированием

```bash
# Кэшировать учетные данные на 1 час
git config --global credential.helper "cache --timeout=3600"

# Или использовать менеджер учетных данных Windows
git config --global credential.helper manager
```

## Способ 4: Использование .netrc файла (Windows)

Создайте файл `_netrc` в вашей домашней директории (`C:\Users\Username\`):

```
machine github.com
login your_username
password your_token_or_password
```

Или для конкретного репозитория в URL:
```bash
git remote set-url origin https://username:token@github.com/username/repo.git
```

## Проверка текущих настроек:

```bash
# Проверить remote URL
git remote -v

# Проверить конфигурацию
git config --list | findstr url
git config --list | findstr credential
```

## Рекомендуемый подход:

1. **Создайте Personal Access Token**
2. **Настройте credential helper**:
   ```bash
   git config --global credential.helper manager
   ```
3. **При первом запросе** введите токен вместо пароля

Или если хотите полностью избежать ввода пароля, используйте SSH подход с преобразованием URL:

```bash
git config --global url."ssh://git@github.com/".insteadOf "https://github.com/"
```

Это заставит все HTTPS-запросы к GitHub использовать ваш SSH-ключ, при этом вы можете продолжать использовать HTTPS URL в командах.

## Важно!
- **Не используйте обычный пароль GitHub** - он больше не работает для Git операций
- **Используйте токены** с ограниченными правами
- **Никогда не коммитьте токены** в репозиторий
- Для большей безопасности используйте **SSH**


# Вопрос

> не могу найти GitHub → Settings → Developer settings

Проблема может быть в интерфейсе GitHub. Вот актуальные пути:

## Способ 1: Через меню пользователя (новый интерфейс)

1. **Кликните на аватар** в правом верхнем углу GitHub
2. В выпадающем меню выберите: **Settings**
3. В левом боковом меню прокрутите **в самый низ**
4. Найдите раздел **"Code, planning, and automation"**
5. В этом разделе кликните на **"Developer settings"**

## Способ 2: Прямая ссылка

Просто перейдите по прямой ссылке:
```
https://github.com/settings/tokens
```

Или:
```
https://github.com/settings/apps
```

## Способ 3: Поиск в настройках

1. Зайдите в Settings (`https://github.com/settings/profile`)
2. В левом меню найдите и кликните: **"Access"** → **"SSH and GPG keys"**
3. Рядом обычно есть **"Developer settings"**

## Способ 4: Альтернативный путь для токенов

Если не можете найти Developer settings:

1. Зайдите в **Settings** 
2. В левом меню найдите раздел **"Personal settings"**
3. Ищите **"Applications"** или **"Access"**
4. Должны быть варианты:
   - **Personal access tokens**
   - **OAuth Apps** 
   - **SSH and GPG keys**

## Если все еще не можете найти:

### Вариант A: Используйте поиск в браузере
На странице Settings нажмите `Ctrl+F` и поищите:
- "developer"
- "token" 
- "ssh"

### Вариант B: Создайте токен через API (если срочно)
Можно создать токен через curl:
```bash
curl -u "username" -d '{"scopes":["repo"],"note":"My Token"}' https://api.github.com/authorizations
```

### Вариант C: Проверьте организацию
Если вы зашли под учетной записью организации, переключитесь на свою личную учетную запись.

## Точный путь для классических токенов:

1. **Settings** → прокрутить вниз → **Developer settings** → **Personal access tokens** → **Tokens (classic)** → **Generate new token** → **Generate new token (classic)**

## Если интерфейс сильно изменился:

GitHub часто обновляет интерфейс. Если опции выше не работают:

1. **Попробуйте новый интерфейс Fine-grained tokens**:
   - Settings → Developer settings → Personal access tokens → **Fine-grained tokens**
   - Но классические токены пока еще поддерживаются

2. **Используйте поиск по документации GitHub**:
   Посетите: `https://docs.github.com/en/authentication`

**Самый надежный способ** - использовать прямую ссылку:  
**`https://github.com/settings/tokens`**

Это должно сразу открыть страницу управления токенами.

Попробуйте эти альтернативные пути:

## Способ 1: Прямые ссылки

**Для токенов доступа:**
```
https://github.com/settings/tokens
```

**Для всех настроек разработчика:**
```
https://github.com/settings/apps
```

## Способ 2: Через меню пользователя

1. **Кликните на свой аватар** в правом верхнем углу
2. Выберите **Settings**
3. В левом боковом меню ищите:
   - **Access** → **Personal access tokens**
   - Или просто прокрутите всё левое меню до самого конца

## Способ 3: Поиск в настройках

1. В левом меню Settings попробуйте найти:
   - **Applications**
   - **Account** → **Personal access tokens**
   - **Security** → **Personal access tokens**

## Способ 4: Новый интерфейс Fine-grained tokens

GitHub переходит на новые токены:

1. Settings → **Applications** → **Personal access tokens**
2. Или сразу: `https://github.com/settings/personal-access-tokens`

## Способ 5: Если используете GitHub Free/Pro

Попробуйте этот путь:
1. Settings → **Account settings** → **Developer settings**
2. Или: Settings → **Integrations** → **Developer settings**

## Способ 6: Поиск по странице

На странице Settings нажмите `Ctrl+F` и поищите:
- **"token"**
- **"developer"** 
- **"application"**
- **"SSH"**

## Способ 7: Альтернативное создание токена

Если не можете найти через интерфейс:

1. **Перейдите в любой ваш репозиторий**
2. Попробуйте сделать `git push`
3. Если запросит пароль - отмените
4. Затем создайте токен через API:
   ```bash
   # Введите ваш пароль GitHub когда запросит
   curl -u YOUR_USERNAME -X POST https://api.github.com/authorizations -d '{"scopes":["repo"],"note":"Git CLI Token"}'
   ```

## Способ 8: Проверьте тип учетной записи

Если вы в организации:
- **Выйдите** и зайдите под своей личной учетной записью
- Или проверьте: Settings → **Organizations** → выберите организацию → Settings

## Самый простой способ:

**Просто введите в браузере:**  
`https://github.com/settings/tokens`

Или:

`https://github.com/settings/developers`

## Если ничего не помогает:

1. **Очистите кэш браузера** или попробуйте в приватном режиме
2. **Попробуйте другой браузер**
3. **Проверьте** что вы вошли под правильным пользователем

**Чаще всего работает прямая ссылка:**  
🔗 **`https://github.com/settings/tokens`**
