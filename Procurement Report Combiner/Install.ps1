# Installs Procurement Report Combiner for the current user. No administrator rights needed.
param([string]$Destination = "$env:LOCALAPPDATA\Programs\Procurement Report Combiner", [switch]$NoShortcuts)
$ErrorActionPreference = 'Stop'
$from = $PSScriptRoot
$name = 'Procurement Report Combiner'
if (Get-Process report-combiner -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Destination*" }) {
    throw "Close $name first, then run the installer again."
}
New-Item -ItemType Directory -Force $Destination | Out-Null
Copy-Item "$from\app\*" $Destination -Recurse -Force
# The build buttons in the template folders start the installed copy.
Get-ChildItem "$Destination\templates" -Recurse -Filter 'Build *.cmd' | ForEach-Object {
    $text = (Get-Content $_.FullName -Raw) -replace '"[^"]*combine\.exe"', "`"$Destination\combine.exe`""
    [IO.File]::WriteAllText($_.FullName, $text)
}
$uninstall = @"
`$ErrorActionPreference = 'SilentlyContinue'
Remove-Item "`$env:APPDATA\Microsoft\Windows\Start Menu\Programs\$name.lnk", "`$([Environment]::GetFolderPath('Desktop'))\$name.lnk"
Remove-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$name' -Recurse
Start-Process cmd -ArgumentList '/c timeout 2 >nul & rmdir /s /q "$Destination"' -WindowStyle Hidden
Write-Host '$name was removed. Your reports and files are not touched.'
"@
[IO.File]::WriteAllText("$Destination\Uninstall.ps1", $uninstall)
if (-not $NoShortcuts) {
    $shell = New-Object -ComObject WScript.Shell
    foreach ($folder in "$env:APPDATA\Microsoft\Windows\Start Menu\Programs", [Environment]::GetFolderPath('Desktop')) {
        $link = $shell.CreateShortcut("$folder\$name.lnk")
        $link.TargetPath = "$Destination\report-combiner.exe"
        $link.WorkingDirectory = $Destination
        $link.Description = 'Combines Word, Excel and PDF files into one procurement report. Developed by Aminul Solihin.'
        $link.Save()
    }
    $key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$name"
    New-Item $key -Force | Out-Null
    Set-ItemProperty $key DisplayName $name
    Set-ItemProperty $key Publisher 'Aminul Solihin'
    Set-ItemProperty $key DisplayIcon "$Destination\report-combiner.exe"
    Set-ItemProperty $key UninstallString "powershell -NoProfile -ExecutionPolicy Bypass -File `"$Destination\Uninstall.ps1`""
    Set-ItemProperty $key NoModify 1
    Set-ItemProperty $key NoRepair 1
}
Write-Host "$name is installed in $Destination"
