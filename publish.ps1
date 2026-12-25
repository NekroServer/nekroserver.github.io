param(
  [string]$Message = ''
)
# Публикует гардероб на GitHub Pages:
#   https://nekroserver.github.io/wardrobe/  — приложение (wardrobe/index.html)
#   https://nekroserver.github.io/          — каталог проектов (index.html в корне)
# Источник приложения — wardrobe.html; wardrobe/index.html — его копия для сайта.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$src = Join-Path $root 'wardrobe.html'
$siteDir = Join-Path $root 'wardrobe'
$dst = Join-Path $siteDir 'index.html'

if (-not (Test-Path $src)) { throw "Не найден исходник: $src" }
New-Item -ItemType Directory -Path $siteDir -Force | Out-Null
Copy-Item $src $dst -Force
Write-Host 'wardrobe/index.html обновлён из wardrobe.html'

git -C $root add -A
$diff = git -C $root status --porcelain
if ($diff) {
  if (-not $Message) { $Message = 'Обновление гардероба: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm') }
  git -C $root commit -m $Message
} else {
  Write-Host 'Изменений нет — коммит не нужен'
}

git -C $root push origin main
if ($LASTEXITCODE -ne 0) { throw 'Не удалось отправить изменения на GitHub (проверьте доступ)' }
Write-Host 'Опубликовано: https://nekroserver.github.io/wardrobe/ (Pages обновляется 1–2 минуты)'
