# Has winget install, update and remove the game with the files of tools/winget.py. For a computer of nobody: it changes a
# setting of winget, for which an administrator is needed.
param([Parameter(Mandatory)] [string] $Version, [Parameter(Mandatory)] [string] $Before)
$ErrorActionPreference = 'Stop'

$manifest = "build/winget/manifests/l/Langmans/Omnomnibus/$Version"
$program = "$env:LOCALAPPDATA/Programs/Omnomnibus/Omnomnibus.exe"
$entry = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Omnomnibus'

function Assert([bool] $isSo, [string] $what) {
    if (-not $isSo) { throw "not so: $what" }
    "ok: $what"
}

function Invoke-Winget {
    & winget @args --disable-interactivity | Out-Host
    # The other one is a manifest with only warnings: some versions of winget do not know the first line of it.
    if ($LASTEXITCODE -notin 0, -1978335192) { throw "winget $args gave $LASTEXITCODE" }
}

function Get-Shown { if (Test-Path $entry) { (Get-ItemProperty $entry).DisplayVersion } }

winget --version
Invoke-Winget settings --enable LocalManifestFiles
Invoke-Winget validate --manifest $manifest

Invoke-Winget install --manifest $manifest --accept-package-agreements --accept-source-agreements
Assert (Test-Path $program) 'winget installs it'
Assert ((Get-Shown) -eq $Version) "it is $Version in the list of apps"
Invoke-Winget uninstall --manifest $manifest --accept-source-agreements
# The uninstaller of NSIS goes on in a copy of itself.
for ($i = 0; $i -lt 40 -and (Test-Path $program); $i++) { Start-Sleep -Milliseconds 250 }
Assert (-not (Test-Path $program)) 'winget removes it'

gh release download "v$Before" --repo Langmans/Omnomnibus --pattern '*-setup.exe' --dir build/before
Start-Process (Get-Item build/before/*-setup.exe) /S -Wait
Assert ((Get-Shown) -eq $Before) "$Before is there, without winget"
Invoke-Winget upgrade --manifest $manifest --accept-package-agreements --accept-source-agreements
Assert ((Get-Shown) -eq $Version) "winget knows it, and makes it $Version"
