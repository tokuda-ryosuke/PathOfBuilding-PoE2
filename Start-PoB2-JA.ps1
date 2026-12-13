param(
    [switch]$PrepareOnly,
    [switch]$RefreshNames
)

$ErrorActionPreference = 'Stop'
$runtime = Join-Path $PSScriptRoot 'runtime'
$japaneseRuntime = Join-Path $PSScriptRoot 'runtime-ja'
$cache = Join-Path $japaneseRuntime 'cache'
$fonts = Join-Path $japaneseRuntime 'SimpleGraphic/Fonts'
$gems = Join-Path $PSScriptRoot 'src/Data/Gems.lua'
$catalog = Join-Path $PSScriptRoot 'src/Data/GemNamesJa.json'
$utf8 = [System.Text.UTF8Encoding]::new($false)

function Get-CheckedDownload($Url, $Path, $Sha256) {
    if ((Test-Path -LiteralPath $Path) -and (Get-FileHash -LiteralPath $Path).Hash -eq $Sha256) {
        return
    }
    $pending = "$Path.download"
    Invoke-WebRequest -Uri $Url -UseBasicParsing -OutFile $pending -TimeoutSec 420
    if ((Get-FileHash -LiteralPath $pending).Hash -ne $Sha256) {
        throw "Unexpected SHA-256 for $Url"
    }
    Move-Item -LiteralPath $pending -Destination $Path -Force
}

function Get-NameKey([string]$Text) {
    return ($Text.Normalize([Text.NormalizationForm]::FormKC).ToLowerInvariant() -replace '[^a-z0-9]', '')
}

function Update-GemCatalog($GemHash) {
    $names = @{}
    $linkPattern = '<a\s+class="(?:gem_(?:red|green|blue|white)|gemitem)"[^>]*\bdata-hover="[^"]+"[^>]*\bhref="/jp/(?<slug>[^"?#]+)"[^>]*>(?<name>[^<]+)</a>'
    foreach ($page in 'Skill_Gems', 'Spirit_Gems', 'Support_Gems') {
        $html = (Invoke-WebRequest -Uri "https://poe2db.tw/jp/$page" -UseBasicParsing -TimeoutSec 90).Content
        $links = [regex]::Matches($html, $linkPattern)
        if ($links.Count -eq 0) {
            throw "No gem names found on PoE2DB's $page page."
        }
        foreach ($link in $links) {
            $slug = [Uri]::UnescapeDataString([Net.WebUtility]::HtmlDecode($link.Groups['slug'].Value))
            $name = [Net.WebUtility]::HtmlDecode($link.Groups['name'].Value).Trim()
            if ($name -notmatch '[\p{IsHiragana}\p{IsKatakana}\p{IsCJKUnifiedIdeographs}]' -or $name -match '[\p{Cc}\^]') {
                continue
            }
            $key = Get-NameKey $slug
            if ($names.ContainsKey($key) -and $names[$key] -cne $name) {
                $names[$key] = $null
            } else {
                $names[$key] = $name
            }
        }
    }

    $gemPattern = '(?m)^\t\["(?<id>[^"]+)"\] = \{\r?\n\t\tname = "(?<english>(?:\\.|[^"\\])*)",'
    $entries = [regex]::Matches([IO.File]::ReadAllText($gems), $gemPattern)
    $catalogNames = [System.Collections.Generic.SortedDictionary[string,string]]::new([StringComparer]::Ordinal)
    foreach ($gem in $entries) {
        $japanese = $names[(Get-NameKey $gem.Groups['english'].Value)]
        if ($japanese) {
            $catalogNames[$gem.Groups['id'].Value] = $japanese
        }
    }
    if ($catalogNames.Count -eq 0) {
        throw 'No Japanese names matched the gem IDs in this PoB2 checkout.'
    }
    $pending = "$catalog.pending"
    [IO.File]::WriteAllText($pending, (ConvertTo-Json -InputObject $catalogNames), $utf8)
    Move-Item -LiteralPath $pending -Destination $catalog -Force
    [IO.File]::WriteAllText((Join-Path $cache 'gems.sha256'), $GemHash, $utf8)
    Write-Host "Japanese gem names: $($catalogNames.Count) of $(@($entries | ForEach-Object { $_.Groups['id'].Value } | Sort-Object -Unique).Count)"
}

[void](New-Item -ItemType Directory -Path $fonts, $cache -Force)
$upstreamHash = (Get-FileHash -LiteralPath (Join-Path $runtime 'SimpleGraphic.dll')).Hash
if ($upstreamHash -ne 'BD6C8D3B351B146C2AFF8E091C1A7F8FE076D44E24C28E24557350390909B59A') {
    throw 'PoB2 has updated its graphics runtime. Verify the CJK runtime against this version before launching.'
}

$stamp = Join-Path $cache 'gems.sha256'
$gemHash = (Get-FileHash -LiteralPath $gems).Hash
if ($RefreshNames -or !(Test-Path -LiteralPath $catalog) -or !(Test-Path -LiteralPath $stamp) -or [IO.File]::ReadAllText($stamp) -ne $gemHash) {
    Update-GemCatalog $gemHash
}

$cjkEngine = Join-Path $japaneseRuntime 'SimpleGraphic.dll'
$cjkHash = '148908D0AD211769DA3A5805D4FDFF9E561EE3FB3BBCF87D04CC511323FB457A'
if (!(Test-Path -LiteralPath $cjkEngine) -or (Get-FileHash -LiteralPath $cjkEngine).Hash -ne $cjkHash) {
    $archive = Join-Path $cache 'pob2-i18n-0.23.1-i1.zip'
    Get-CheckedDownload 'https://github.com/woolkingx/PathOfBuilding-PoE2-i18n/releases/download/v0.23.1-i1/pob2-i18n-0.23.1-i1-win32-portable.zip' $archive 'B69C427B97B393292DDA2DA792CE3A69145B551BC801A8DA3499305EA4654D23'
    Copy-Item -Path (Join-Path $runtime '*') -Destination $japaneseRuntime -Recurse -Force
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($archive)
    try {
        foreach ($entry in $zip.Entries) {
            if ($entry.FullName -match '^[^/\\]+\.dll$' -and $entry.Name -ne 'SimpleGraphic.dll') {
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $japaneseRuntime $entry.Name), $true)
            }
        }
        $license = $zip.GetEntry('SimpleGraphic/Fonts/NotoSansCJK-LICENSE.txt')
        [IO.Compression.ZipFileExtensions]::ExtractToFile($license, (Join-Path $fonts $license.Name), $true)
        [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry('SimpleGraphic.dll'), $cjkEngine, $true)
    } finally {
        $zip.Dispose()
    }
}

Get-CheckedDownload 'https://raw.githubusercontent.com/notofonts/noto-cjk/Sans2.004/Sans/OTF/Japanese/NotoSansCJKjp-Regular.otf' (Join-Path $fonts 'NotoSansCJKjp-Regular.otf') '68A3FC98800B2A27B371F2FB79991DAF3633BD89309D4FFAA6946FD587F375B5'
[IO.File]::WriteAllText((Join-Path $fonts 'UnicodeFallback.tgf'), '{"fonts":[{"file":"NotoSansCJKjp-Regular.otf","scale":1.0}]}', $utf8)

if (!$PrepareOnly) {
    $launcher = Join-Path $japaneseRuntime 'Path{space}of{space}Building-PoE2.exe'
    $launchScript = Join-Path $PSScriptRoot 'src/Launch.lua'
    $previousRuntime = $env:POB2_JA_RUNTIME
    try {
        $env:POB2_JA_RUNTIME = '1'
        Start-Process -FilePath $launcher -WorkingDirectory $japaneseRuntime -ArgumentList ('"' + $launchScript + '"')
    } finally {
        $env:POB2_JA_RUNTIME = $previousRuntime
    }
}
