# Makes a Capri companion pack (.capri-companion, see "Companion packs" in mods/MODDING.md) from a character's folder:
#   ./characters/Make-CompanionPack.ps1 -Character talia -Out "$env:TEMP\talia.capri-companion"
# It takes characters/<name>/pack/companion.json and characters/<name>/personality.md, without its <!-- --> notes.
# Art and hellos aren't added yet: a pack's sprite strips must be Capri's exact sizes, and Talia's shorter and
# double-size sheets aren't. Import the file in Capri: Mainframe > CAPRI > Mods.
param([Parameter(Mandatory = $true)][string]$Character, [Parameter(Mandatory = $true)][string]$Out)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$folder = Join-Path $PSScriptRoot $Character
$details = Join-Path $folder 'pack\companion.json'
$personality = Join-Path $folder 'personality.md'
foreach ($file in @($details, $personality)) { if (-not (Test-Path -LiteralPath $file)) { throw "$file is missing." } }
$utf8 = New-Object System.Text.UTF8Encoding($false)
$words = [regex]::Replace([IO.File]::ReadAllText($personality, $utf8), '(?s)<!--.*?-->', '').Trim() + "`n"
if (Test-Path -LiteralPath $Out) { Remove-Item -LiteralPath $Out }
$zip = [IO.Compression.ZipFile]::Open($Out, 'Create')
try {
    [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $details, 'companion.json')
    $writer = New-Object IO.StreamWriter(($zip.CreateEntry('personality.md')).Open(), $utf8)
    try { $writer.Write($words) } finally { $writer.Dispose() }
} finally { $zip.Dispose() }
Write-Output "Made $Out"
