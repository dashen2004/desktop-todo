param([switch]$NoLaunch)
$ErrorActionPreference = 'Stop'
$folder = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'DesktopTodo'
$entry = Join-Path $folder 'DesktopTodo.ps1'
New-Item -ItemType Directory -Path $folder -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DesktopTodo.ps1') -Destination $entry -Force
Unblock-File -LiteralPath $entry

$shell = New-Object -ComObject WScript.Shell
foreach ($destination in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Startup'))) {
    $shortcut = $shell.CreateShortcut((Join-Path $destination 'Desktop Todo.lnk'))
    $shortcut.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $shortcut.Arguments = '-NoProfile -ExecutionPolicy RemoteSigned -STA -WindowStyle Hidden -File "' + $entry + '"'
    $shortcut.WorkingDirectory = $folder
    $shortcut.Description = 'Desktop Todo'
    $shortcut.Save()
}
if (-not $NoLaunch) {
    $shortcutPath = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Desktop Todo.lnk'
    Start-Process -FilePath $shortcutPath
}
