function Log {
    <#
        Выводит сообщения в консоль с разным цветом в зависимости
        от уровня логирования. В строке ниже обязательно ставьте
        кавычки вокруг ключа массива, иначе PowerShell счита́ет,
        что это переменная.
    #>
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('INFO','WARN','ERROR','SUCCESS')]
        [string]$Level = 'INFO'
    )

    # Карта цветов для уровней
    $colorMap = @{
        'INFO'     = 'Yellow'
        'WARN'     = 'Magenta'
        'ERROR'    = 'Red'
        'SUCCESS'  = 'Green'
    }

    $color = $colorMap[$Level]    # ← динамический ключ

    # Сам вывод
    Write-Host "[$Level] $Message" -ForegroundColor $color
}

# bootstrap.ps1
Log "=== Запуск Bootstrap Windows ==="

# 1. Проверяем наличие Chocolatey
if (-not (Get-Command choco.exe -ErrorAction SilentlyContinue)) {
    Log "Chocolatey не найден. Устанавливаю Chocolatey..." Warning
    Set-ExecutionPolicy Bypass -Scope Process -Force
    iwr https://chocolatey.org/install.ps1 -UseBasicParsing | iex
    if ($LASTEXITCODE -ne 0) {
        Log "Не удалось установить Chocolatey." Error
        exit 1
    }
}

# 2. Устанавливаем пакеты, которые нужны в CI
$required = @('git','node','python')
foreach ($r in $required) {
    if (-not (Get-Command $r -ErrorAction SilentlyContinue)) {
        Log "$r не найден. Устанавливаю через Chocolatey..." Warning
        choco install $r -y | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Log "Не удалось установить $r. Выходим." Error
            exit 1
        }
    }
    else { Log "$r найден" Success }
}

# 3. Проверяем, что мы в папке с репозиторием
if (-not (Test-Path -Path ".git")) {
    Log "Репозиторий не найден. Создаю новый и клонирую…" Warning
    git init | Out-Null
    git remote add origin https://github.com/yyyy8764/repositories-v0.1..git
    git fetch origin
    git checkout -b windows-build
}
else {
    Log "Репозиторий найден. Получаю свежую ветку…" Info
    git fetch origin
    git checkout -B windows-build
    git merge origin/windows-build
}

# 4. Запускаем тесты/сборку (подкорректируйте под ваш проект)
Log "Запускаю mocha (пример). Настройте под свой тестовый runner."
if (Get-Command npx -ErrorAction SilentlyContinue) {
    npx mocha --reporter spec
}
else {
    Log "Node и npx не установлены. Пропуск тестов." Warning
}

# 5. Если появились изменения, делаем коммит
$diff = git diff-index --quiet HEAD
if ($diff) {
    Log "Локальные изменения отсутствуют." Info
}
else {
    Log "Проблема: есть изменения. Создаём коммит." Success
    git add .
    git commit -m "CI‑build: автообновление Windows"
}

# 6. Тегим последним коммитом
$tag = "CI-BUILD-$(Get-Date -UFormat %Y%m%d%H%M%S)"
git tag -a $tag -m $tag
Log "Установлен тег $tag."

# 7. Пушим ветку и теги
try {
    Log "Пушим ветку windows-build и теги в origin." 
    git push -u origin windows-build
    git push origin --tags
    Log "Пуш завершён успешно!" Success
}
catch {
    Log "Ошибка при пуше: $_" Error
}
