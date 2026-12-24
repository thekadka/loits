# Loits for Windows: installs the folder sync and a Loits app shortcut, then signs you in.
#   irm https://thekadka.github.io/loits/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$dl = 'https://github.com/thekadka/loits/releases/latest/download'
$site = 'https://thekadka.github.io/loits/'
$dir = Join-Path $env:LOCALAPPDATA 'Loits'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$exe = Join-Path $dir 'loits.exe'
$ico = Join-Path $dir 'loits.ico'

Write-Host '-> Downloading the folder sync...'
# Stop a running copy first so its file can be replaced.
if (Test-Path $exe) { & $exe uninstall | Out-Null }
Invoke-WebRequest -UseBasicParsing "$dl/loits-windows-x64.exe" -OutFile "$exe.new"
Move-Item -Force "$exe.new" $exe
Unblock-File $exe
Write-Host "   OK $exe"

Write-Host '-> Adding Loits to the Start menu and the desktop...'
Invoke-WebRequest -UseBasicParsing "${site}loits.ico" -OutFile $ico
$edge = @(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
$shell = New-Object -ComObject WScript.Shell
foreach ($folder in @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop'))) {
  $lnk = $shell.CreateShortcut((Join-Path $folder 'Loits.lnk'))
  if ($edge) { $lnk.TargetPath = $edge; $lnk.Arguments = "--app=$site" }
  else { $lnk.TargetPath = Join-Path $env:WINDIR 'explorer.exe'; $lnk.Arguments = $site }
  $lnk.IconLocation = $ico
  $lnk.Description = 'Loits'
  $lnk.Save()
}
Write-Host '   OK Start menu and desktop: Loits'

$status = & $exe status | Out-String
if ($status -match 'not logged in') {
  Write-Host ''
  & $exe login
  if ($LASTEXITCODE -ne 0) {
    Write-Host 'Sign-in did not work. Run the same command again to retry.'
    return
  }
}
& $exe install

$folder = Join-Path $env:USERPROFILE 'Loits'
Write-Host ''
Write-Host "Done. Loits is in your Start menu and on your desktop, and your pages are in $folder"
Write-Host 'To let Claude work with them, open that folder in Claude Code or Claude Cowork.'
