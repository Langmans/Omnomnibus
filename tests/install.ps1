# Installs the game, puts it there once more as an update does, and removes it: .\tests\install.ps1 <setup.exe> <version>
# For a computer that does not have it, such as GitHub's: an installed one would be removed.

param([Parameter(Mandatory)][string]$Setup, [Parameter(Mandatory)][string]$Version)

$ErrorActionPreference = "Stop"
$folder = "$env:LOCALAPPDATA\Programs\Omnomnibus"
$program, $link = "$folder\Omnomnibus.exe", "$([Environment]::GetFolderPath("Programs"))\Omnomnibus.lnk"
$entry = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Omnomnibus"
$scores = "$env:APPDATA\Omnomnibus\scores.txt"

function Assert-That([bool]$isSo, [string]$what) {
    if (-not $isSo) { throw "Not so: $what" }
    "ok - $what"
}

if ((Test-Path $folder) -or (Test-Path $entry)) { throw "Omnomnibus is installed here already" }
$hadScores = Test-Path $scores
if (-not $hadScores) { New-Item -Force $scores -Value "kept" | Out-Null }

Start-Process $Setup "/S" -Wait
Assert-That (Test-Path $program) "the program is there"
Assert-That ((Get-Item $program).VersionInfo.ProductVersion -eq $Version) "it says its version"
Assert-That ((Get-Item $program).VersionInfo.ProductName -eq "Omnomnibus") "it says its name"
Assert-That ((Get-Item $Setup).VersionInfo.ProductVersion -eq $Version) "the installer says its version too"
Assert-That (Test-Path $link) "it is in the Start menu"
Assert-That ((Get-ItemProperty $entry).DisplayVersion -eq $Version) "Windows has it in its list of apps"

# As long as something has it open, it waits.
$open = [IO.File]::Open($program, "Open", "Read", "Read")
$update = Start-Process $Setup "/S" -PassThru
Start-Sleep 5
Assert-That (-not $update.HasExited) "an update waits until the game is closed"
$open.Close()
Assert-That ($update.WaitForExit(60000)) "and goes on then"
Assert-That (Test-Path $program) "the program is still there"

Start-Process "$folder\uninstall.exe" "/S" -Wait
# It goes on from a copy of itself, as it cannot remove what runs.
for ($i = 0; (Test-Path $folder) -and $i -lt 60; $i++) { Start-Sleep -Milliseconds 500 }
Assert-That (-not (Test-Path $folder)) "its folder is gone"
Assert-That (-not (Test-Path $link)) "it is gone from the Start menu"
Assert-That (-not (Test-Path $entry)) "and from the list of apps"
Assert-That (Test-Path $scores) "the scores are still there"
if (-not $hadScores) { Remove-Item $scores }

# In a folder of one's own, with something else in it.
$own = "$env:TEMP\Omnomnibus own"
New-Item -Force "$own\mine.txt" -Value "mine" | Out-Null
Start-Process $Setup "/S /D=$own" -Wait
Remove-Item "$own\love.dll"
Start-Process $Setup "/S" -Wait
Assert-That (Test-Path "$own\love.dll") "an update goes where the game is"
Assert-That (-not (Test-Path $folder)) "and not elsewhere"
Start-Process "$own\uninstall.exe" "/S" -Wait
for ($i = 0; (Test-Path "$own\uninstall.exe") -and $i -lt 60; $i++) { Start-Sleep -Milliseconds 500 }
Assert-That ("$(Get-ChildItem $own)" -match "^(.*\\)?mine\.txt$") "only what was not ours is left"
Remove-Item -Recurse $own
