# MAL-C one-line installer for Windows. Keep this file ASCII-only: "irm | iex" may misread other encodings.
param([string]$Style, [switch]$Uninstall)

& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  $baseUrl = if ($env:MAL_C_BASE_URL) { $env:MAL_C_BASE_URL } else { 'https://github.com/__REPO__/releases/latest/download' }
  $system32 = Join-Path $env:SystemRoot 'System32'
  $workDir = Join-Path ([IO.Path]::GetTempPath()) ('mal-c-' + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $workDir | Out-Null
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $archive = Join-Path $workDir 'mal-c.tar.gz'
    Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/mal-c-korean-styles.tar.gz" -OutFile $archive
    & (Join-Path $system32 'tar.exe') -xzf $archive -C $workDir
    if ($LASTEXITCODE -ne 0) { throw 'MAL-C: failed to extract the archive.' }
    $installArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $workDir 'mal-c-korean-styles\install.ps1'))
    if ($Style) { $installArgs += @('-Style', $Style) }
    if ($Uninstall) { $installArgs += '-Uninstall' }
    & (Join-Path $system32 'WindowsPowerShell\v1.0\powershell.exe') @installArgs
    if ($LASTEXITCODE -ne 0) { throw 'MAL-C: installation failed. See the message above.' }
  } finally {
    Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}
