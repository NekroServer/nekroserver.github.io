param(
  [string]$Message = ''
)
# Публикует гардероб на GitHub Pages (https://nekroserver.github.io/).
# Источник — wardrobe.html; index.html — его копия, которую отдаёт сайт.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$src = Join-Path $root 'wardrobe.html'
$dst = Join-Path $root 'index.html'

if (-not (Test-Path $src)) { throw "Не найден исходник: $src" }
Copy-Item $src $dst -Force
Write-Host 'index.html обновлён из wardrobe.html'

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
Write-Host 'Опубликовано: https://nekroserver.github.io/ (Pages обновляется 1–2 минуты)'
