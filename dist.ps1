# Packs src/, LICENSE and THIRD_PARTY_NOTICES.md into dist/offer_military_aid_<version>.zip, with the version from src/descriptor.mod.
# The zip holds one top folder, "Offer Military Aid", so it extracts into a single mod folder.
$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$src = Join-Path $root 'src'
$dist = Join-Path $root 'dist'
$modFolder = 'Offer Military Aid'

$descriptor = Get-Content -Raw (Join-Path $src 'descriptor.mod')
if ($descriptor -notmatch '(?m)^\s*version\s*=\s*"([^"]+)"') {
    throw 'No version="..." line in src/descriptor.mod.'
}
$version = $Matches[1]

New-Item -ItemType Directory -Force -Path $dist | Out-Null
$zipPath = Join-Path $dist "offer_military_aid_$version.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath }

# ZipFile, not Compress-Archive: Windows PowerShell 5.1 Compress-Archive can write '\' in entry names, which other unzip tools read as part of the file name.
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$srcFull = (Resolve-Path $src).Path.TrimEnd('\', '/')
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    Get-ChildItem -Path $srcFull -Recurse -File | ForEach-Object {
        $relative = $_.FullName.Substring($srcFull.Length + 1).Replace('\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip, $_.FullName, "$modFolder/$relative",
            [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
    foreach ($name in 'LICENSE', 'THIRD_PARTY_NOTICES.md') {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip, (Join-Path $root $name), "$modFolder/$name",
            [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
}
finally {
    $zip.Dispose()
}

Write-Host "Wrote $zipPath"
