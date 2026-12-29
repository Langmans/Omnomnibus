# The game in a window of its own, without World of Warcraft: .\play.ps1, or with hard (easy,
# normal). With -Demo it plays by itself. Needs LOVE (https://love2d.org): installed, or its zip unpacked
# in .love, here or in the folder above.
#
# With WoW: Forever on this computer it first takes the icons, stones and sounds of files.txt out of it, into
# .art; that is once, in a second or two. They are Blizzard's: for your own use, never in the repository or a
# release. -WoW is the game's folder, when it is not found by itself. Without it there are the other themes.

param(
    [ValidateSet("easy", "normal", "hard")][string]$Difficulty = "normal",
    [switch]$Demo,
    [string]$WoW
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$places = "$root\.love\love.exe", "$root\..\.love\love.exe", "$env:ProgramFiles\LOVE\love.exe"
$love = $places | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $love) { $love = (Get-Command love -ErrorAction SilentlyContinue).Source }
if (-not $love) { throw "LOVE is not here: get it from https://love2d.org" }

# The list as it was when the files were taken, so a longer one takes them again.
$list, $taken = "$root\files.txt", "$root\.art\files.txt"
if ($WoW -or -not (Test-Path $taken) -or (Get-FileHash $list).Hash -ne (Get-FileHash $taken).Hash) {
    if (-not $WoW) {
        # Its InstallPath is that of a client, in the folder with all of them.
        $key = "HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft"
        $path = (Get-ItemProperty $key -ErrorAction SilentlyContinue).InstallPath
        if ($path) { $WoW = $path.TrimEnd("\") -replace "\\_[^\\]+_$", "" }
    }
    if ($WoW -and (Test-Path "$WoW\.build.info")) {
        New-Item -ItemType Directory -Force "$root\.art" | Out-Null
        Push-Location $root
        try { & (Join-Path (Split-Path $love) "lovec.exe") fetch $WoW | Tee-Object -Variable said } finally { Pop-Location }
        if ("$said" -match "^\d+ of") { Copy-Item $list $taken }
    } else {
        "World of Warcraft was not found, so only the themes without it. Its folder: -WoW <folder>"
    }
}

if (-not (Test-Path "$root\murgulp\Game")) { git -C $root submodule update --init }

$words = @(".", $Difficulty)
if ($Demo) { $words += "demo" }
Start-Process $love -ArgumentList $words -WorkingDirectory $root
