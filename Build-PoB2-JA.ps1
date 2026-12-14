param([switch]$RefreshNames)

$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'Start-PoB2-JA.ps1') -PrepareOnly -RefreshNames:$RefreshNames

Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$utf8 = [System.Text.UTF8Encoding]::new($false)
[xml]$manifest = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'manifest.xml'))
$version = $manifest.PoBVersion.Version.number
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Unexpected PoB2 version in manifest.xml.' }

$dist = [IO.Directory]::CreateDirectory((Join-Path $PSScriptRoot 'dist')).FullName
$archive = Join-Path $dist "PoB2-JA-v$version-Portable.zip"
$buildId = [Guid]::NewGuid().ToString('N')
$stage = [IO.Directory]::CreateDirectory((Join-Path $dist ".stage-$buildId")).FullName
$pending = Join-Path $dist ".archive-$buildId.zip"
$runtime = Join-Path $PSScriptRoot 'runtime-ja'
$source = Join-Path $PSScriptRoot 'src'
$sourceFolders = @{ default = $PSScriptRoot; runtime = $runtime; program = $source; tree = $source }

function Copy-PackageFile([string]$SourceFile, [string]$RelativeName) {
    $target = [IO.Path]::GetFullPath((Join-Path $stage $RelativeName))
    if (!$target.StartsWith($stage + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Package file would escape the staging directory: $RelativeName"
    }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    [IO.File]::Copy($SourceFile, $target)
}

try {
    foreach ($file in $manifest.PoBVersion.File) {
        if ($file.platform -and $file.platform -ne 'win32') { continue }
        Copy-PackageFile (Join-Path $sourceFolders[$file.part] $file.name) ($file.name.Replace('{space}', ' '))
    }

    # The upstream manifest excludes these fork files and the older Lua runtime dependency.
    foreach ($file in 'msvcr100.dll', 'SimpleGraphic/Fonts/UnicodeFallback.tgf', 'SimpleGraphic/Fonts/NotoSansCJKjp-Regular.otf', 'SimpleGraphic/Fonts/NotoSansCJK-LICENSE.txt') {
        Copy-PackageFile (Join-Path $runtime $file) $file
    }
    foreach ($file in 'Data/GemNamesJa.json', 'Data/PassiveNodesJa.json', 'Modules/GemNames.lua', 'Modules/Japanese.lua', 'Modules/PassiveNodeNames.lua') {
        if (!(Test-Path -LiteralPath (Join-Path $stage $file))) {
            Copy-PackageFile (Join-Path $source $file) $file
        }
    }
    Copy-PackageFile (Join-Path $PSScriptRoot 'README.ja.md') 'README.ja.md'
    [IO.File]::WriteAllText((Join-Path $stage 'Data/JapanesePortable'), '', $utf8)
    # A version-only manifest keeps the fork's portable build off the upstream auto-updater.
    [IO.File]::WriteAllText((Join-Path $stage 'manifest.xml'), "<PoBVersion><Version number=`"$version`" /></PoBVersion>", $utf8)

    $zip = [IO.Compression.ZipFile]::Open($pending, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in Get-ChildItem -LiteralPath $stage -File -Recurse) {
            # The ZIP format uses forward slashes, including when compiled with Windows PowerShell 5.
            $name = $file.FullName.Substring($stage.Length + 1).Replace('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $name, [IO.Compression.CompressionLevel]::Optimal)
        }
    } finally {
        $zip.Dispose()
    }
    if ([IO.File]::Exists($archive)) {
        $backup = "$pending.previous"
        [IO.File]::Replace($pending, $archive, $backup)
        [IO.File]::Delete($backup)
    } else {
        [IO.File]::Move($pending, $archive)
    }
    Write-Host "Portable ZIP: $archive"
} finally {
    if ([IO.Directory]::Exists($stage) -and
        $stage.StartsWith($dist + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
    [IO.File]::Delete($pending)
}
