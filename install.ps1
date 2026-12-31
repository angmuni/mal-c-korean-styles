# MAL-C(말씨) 전역 설치 스크립트 (Windows PowerShell 5.1 이상)
# 사용법: powershell -ExecutionPolicy Bypass -File install.ps1 [-Style 스타일이름] [-Uninstall]
param(
  [ValidatePattern('^[a-z0-9-]+$')][string]$Style = 'mal-c-embedded-sw',
  [switch]$Uninstall
)
$ErrorActionPreference = 'Stop'

$rootDir = $PSScriptRoot
$claudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$codexDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
$geminiDir = Join-Path $env:USERPROFILE '.gemini'
$startMark = '<!-- mal-c:start -->'
$endMark = '<!-- mal-c:end -->'

function Read-Utf8([string]$path) { [IO.File]::ReadAllText($path) }
function Write-Utf8([string]$path, [string]$text) {
  [IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding $false))
}

# 처음 한 번만 원본을 백업합니다.
function Backup-Once([string]$path) {
  if ((Test-Path -LiteralPath $path) -and -not (Test-Path -LiteralPath "$path.mal-c.bak")) {
    Copy-Item -LiteralPath $path -Destination "$path.mal-c.bak"
  }
}

# settings.json의 outputStyle만 바꿉니다. 빈 값을 받으면 mal-c 스타일일 때만 지웁니다.
function Update-Settings([string]$value) {
  $file = Join-Path $claudeDir 'settings.json'
  $text = if (Test-Path -LiteralPath $file) { Read-Utf8 $file } else { '' }
  if (-not $text.Trim()) {
    if ($value) { Write-Utf8 $file "{`n  `"outputStyle`": `"$value`"`n}`n" }
    return
  }
  try { $settings = $text | ConvertFrom-Json } catch { $settings = $null }
  if ($settings -isnot [Management.Automation.PSCustomObject]) {
    throw "$file 파일을 읽지 못했습니다. JSON 문법을 확인한 뒤 다시 실행하세요. 파일은 바꾸지 않았습니다."
  }
  if ($value) {
    $settings | Add-Member -NotePropertyName outputStyle -NotePropertyValue $value -Force
  } elseif ("$($settings.outputStyle)".StartsWith('mal-c-')) {
    $settings.PSObject.Properties.Remove('outputStyle')
  } else { return }
  Backup-Once $file
  Write-Utf8 $file (($settings | ConvertTo-Json -Depth 100) + "`n")
}

# 지침 파일에서 mal-c 구역만 바꿉니다. 원본 경로가 없으면 구역을 지웁니다.
function Update-Block([string]$file, [string]$source) {
  $text = if (Test-Path -LiteralPath $file) { Read-Utf8 $file } else { '' }
  $startCount = [regex]::Matches($text, [regex]::Escape($startMark)).Count
  $endCount = [regex]::Matches($text, [regex]::Escape($endMark)).Count
  $pattern = '(?s)' + [regex]::Escape($startMark) + '.*?' + [regex]::Escape($endMark)
  if ($startCount -ne $endCount -or [regex]::Matches($text, $pattern).Count -ne $startCount) {
    throw "$file 파일의 mal-c 시작과 끝 표시가 맞지 않습니다. 표시를 직접 정리한 뒤 다시 실행하세요."
  }
  $text = [regex]::Replace($text, $pattern, '').TrimEnd()
  if ($text) { $text += "`n" }
  if ($source) {
    if ($text) { $text += "`n" }
    $text += "$startMark`n$(Read-Utf8 $source)`n$endMark`n"
  }
  Backup-Once $file
  Write-Utf8 $file $text
}

$styleFile = Join-Path $rootDir "output-styles\$Style.md"
if (-not (Test-Path -LiteralPath $styleFile)) { throw "output-styles 폴더에 $Style.md가 없습니다." }
$styleFiles = Get-ChildItem -LiteralPath (Join-Path $rootDir 'output-styles') -Filter *.md
$geminiFile = Join-Path $geminiDir 'GEMINI.md'

# Codex는 AGENTS.override.md에 내용이 있으면 AGENTS.md를 읽지 않습니다.
$agentsFile = Join-Path $codexDir 'AGENTS.md'
$overrideFile = Join-Path $codexDir 'AGENTS.override.md'
$codexFile = if ((Test-Path -LiteralPath $overrideFile) -and (Get-Item -LiteralPath $overrideFile).Length) { $overrideFile } else { $agentsFile }

if ($Uninstall) {
  Update-Settings ''
  $targets = @($styleFiles | ForEach-Object { Join-Path $claudeDir "output-styles\$($_.Name)" }) + (Join-Path $claudeDir 'rules\mal-c.md')
  foreach ($target in $targets) { if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force } }
  foreach ($file in $agentsFile, $overrideFile, $geminiFile) {
    if ((Test-Path -LiteralPath $file) -and (Read-Utf8 $file).Contains($startMark)) { Update-Block $file '' }
  }
  Write-Host 'MAL-C를 제거했습니다. 백업 파일(*.mal-c.bak)은 남겨 두었습니다.'
  return
}

foreach ($name in 'output-styles', 'rules') { New-Item -ItemType Directory -Force -Path (Join-Path $claudeDir $name) | Out-Null }
Update-Settings $Style
$styleFiles | Copy-Item -Destination (Join-Path $claudeDir 'output-styles') -Force
Copy-Item -LiteralPath (Join-Path $rootDir 'short\mal-c-embedded-sw.md') -Destination (Join-Path $claudeDir 'rules\mal-c.md') -Force
Write-Host "Claude Code: $Style 스타일을 기본값으로 등록하고 rule을 설치했습니다."

$instructionFile = Join-Path $rootDir "instructions\$Style.md"
if (Test-Path -LiteralPath $codexDir) {
  Update-Block $codexFile $instructionFile
  Write-Host "Codex: $codexFile 파일에 지침을 넣었습니다."
} else { Write-Host "Codex: $codexDir 폴더가 없어서 건너뛰었습니다." }
if (Test-Path -LiteralPath $geminiDir) {
  Update-Block $geminiFile $instructionFile
  Write-Host "Antigravity, Gemini CLI: $geminiFile 파일에 지침을 넣었습니다."
} else { Write-Host "Antigravity, Gemini CLI: $geminiDir 폴더가 없어서 건너뛰었습니다." }
Write-Host '실행 중인 도구를 다시 시작하면 적용됩니다.'
