param(
    [string]$Root
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

if (-not $Root) {
    $Root = Split-Path -Parent $PSScriptRoot
}

$assetsDir = Join-Path $Root 'assets'
$playersDir = Join-Path $assetsDir 'players'
$flagsDir = Join-Path $assetsDir 'flags'
$fallbackDir = Join-Path $assetsDir 'fallbacks'

foreach ($dir in @($assetsDir, $playersDir, $flagsDir, $fallbackDir)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

@'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 500" role="img" aria-label="Player fallback">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#1f2937"/>
      <stop offset="100%" stop-color="#0f172a"/>
    </linearGradient>
  </defs>
  <rect width="400" height="500" rx="28" fill="url(#g)"/>
  <circle cx="200" cy="180" r="68" fill="#334155"/>
  <path d="M88 420c18-70 78-108 112-108s94 38 112 108" fill="#334155"/>
  <text x="200" y="330" text-anchor="middle" font-family="Arial, Helvetica, sans-serif" font-size="28" fill="#e5eefb">Image not found</text>
</svg>
'@ | Set-Content -Encoding utf8 (Join-Path $fallbackDir 'player.svg')

@'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 120" role="img" aria-label="Selection fallback">
  <rect width="160" height="120" rx="16" fill="#1f2937"/>
  <path d="M18 18h124v84H18z" fill="#0f172a" stroke="#e5eefb" stroke-width="2"/>
  <text x="80" y="72" text-anchor="middle" font-family="Arial, Helvetica, sans-serif" font-size="22" fill="#e5eefb">TEAM</text>
</svg>
'@ | Set-Content -Encoding utf8 (Join-Path $fallbackDir 'selection.svg')

function Slugify {
    param([string]$Text)

    return ($Text.ToLowerInvariant() -replace '[^a-z0-9]+', '-' -replace '^-+|-+$', '')
}

function TeamInitials {
    param([string]$Text)

    $parts = $Text -split '\s+'
    $letters = foreach ($part in $parts) {
        if ($part.Length -gt 0) { $part.Substring(0, 1).ToUpperInvariant() }
    }

    return ($letters -join '').Substring(0, [Math]::Min(3, ($letters -join '').Length))
}

function Write-SvgPlaceholder {
    param(
        [string]$Path,
        [string]$Label,
        [string]$Background,
        [string]$Foreground,
        [string]$ViewBox,
        [string]$ShapeMarkup,
        [int]$FontSize
    )

    $safeLabel = [System.Security.SecurityElement]::Escape($Label)
    $svg = @"
<svg xmlns="http://www.w3.org/2000/svg" viewBox="$ViewBox" role="img" aria-label="$safeLabel">
  <rect width="100%" height="100%" rx="24" fill="#${Background}"/>
  $ShapeMarkup
  <text x="50%" y="86%" text-anchor="middle" font-family="Arial, Helvetica, sans-serif" font-size="$FontSize" fill="#${Foreground}">$safeLabel</text>
</svg>
"@
    Set-Content -Encoding utf8 -Path $Path -Value $svg
}

function Get-FlagCode {
    param([string]$Team)

    $codes = @{
        'Argentina' = 'ar'
        'Brasil' = 'br'
        'Uruguay' = 'uy'
        'Colombia' = 'co'
        'Ecuador' = 'ec'
        'Paraguay' = 'py'
        'Venezuela' = 've'
        'Chile' = 'cl'
        'Peru' = 'pe'
        'Bolivia' = 'bo'
        'Francia' = 'fr'
        'Inglaterra' = 'gb'
        'Espana' = 'es'
        'Portugal' = 'pt'
        'Alemania' = 'de'
        'Paises Bajos' = 'nl'
        'Italia' = 'it'
        'Croacia' = 'hr'
        'Morocco' = 'ma'
        'Senegal' = 'sn'
        'Nigeria' = 'ng'
        'Egipto' = 'eg'
        'Japon' = 'jp'
        'Corea del Sur' = 'kr'
        'Iran' = 'ir'
        'Arabia Saudita' = 'sa'
        'Estados Unidos' = 'us'
        'Mexico' = 'mx'
        'Canada' = 'ca'
        'Panama' = 'pa'
        'Qatar' = 'qa'
        'Australia' = 'au'
        'Iraq' = 'iq'
        'Ghana' = 'gh'
        'Cabo Verde' = 'cv'
        'Tunez' = 'tn'
    }

    return $codes[$Team]
}

function Save-RemoteFile {
    param(
        [string]$Url,
        [string]$OutFile
    )

    try {
        Invoke-WebRequest -Uri $Url -OutFile $OutFile -Headers @{ 'User-Agent' = 'Mozilla/5.0' } | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

function Get-PlayerThumbnailUrl {
    param([string]$Name)

    $title = [uri]::EscapeDataString(($Name -replace ' ', '_'))

    try {
        $summary = Invoke-RestMethod -Uri "https://en.wikipedia.org/api/rest_v1/page/summary/$title" -Headers @{ 'User-Agent' = 'Mozilla/5.0' }
        if ($summary.thumbnail -and $summary.thumbnail.source) {
            return $summary.thumbnail.source
        }
    }
    catch {
    }

    try {
        $search = [uri]::EscapeDataString($Name)
        $result = Invoke-RestMethod -Uri "https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=$search&format=json&origin=*" -Headers @{ 'User-Agent' = 'Mozilla/5.0' }
        if ($result.query.search.Count -gt 0) {
            $bestTitle = [uri]::EscapeDataString(($result.query.search[0].title -replace ' ', '_'))
            $summary = Invoke-RestMethod -Uri "https://en.wikipedia.org/api/rest_v1/page/summary/$bestTitle" -Headers @{ 'User-Agent' = 'Mozilla/5.0' }
            if ($summary.thumbnail -and $summary.thumbnail.source) {
                return $summary.thumbnail.source
            }
        }
    }
    catch {
    }

    return $null
}

function Ensure-PlayerImage {
    param(
        [string]$TeamSlug,
        [string]$TeamName,
        [string]$PlayerName,
        [string]$PlayerColor
    )

    $playerSlug = Slugify $PlayerName
    $outFile = Join-Path $playersDir "$TeamSlug-$playerSlug.jpg"

    if (Test-Path $outFile) {
        return
    }

    $thumbnailUrl = Get-PlayerThumbnailUrl -Name $PlayerName
    if ($thumbnailUrl) {
        if (Save-RemoteFile -Url $thumbnailUrl -OutFile $outFile) {
            return
        }
    }

    $initials = TeamInitials $PlayerName
    $shape = @"
  <circle cx="200" cy="170" r="70" fill="#243247"/>
  <path d="M86 418c19-68 77-106 114-106s95 38 114 106" fill="#243247"/>
  <text x="200" y="186" text-anchor="middle" font-family="Arial, Helvetica, sans-serif" font-size="36" fill="#e5eefb">$initials</text>
"@
    Write-SvgPlaceholder -Path $outFile -Label $PlayerName -Background $PlayerColor -Foreground 'f8fafc' -ViewBox '0 0 400 500' -ShapeMarkup $shape -FontSize 22
}

function Ensure-FlagImage {
    param(
        [string]$TeamSlug,
        [string]$TeamName,
        [string]$CountryCode,
        [string]$AccentColor
    )

    $outFile = Join-Path $flagsDir "$TeamSlug.png"
    if (Test-Path $outFile) {
        return
    }

    if ($CountryCode) {
        $flagUrl = "https://flagcdn.com/w320/$CountryCode.png"
        if (Save-RemoteFile -Url $flagUrl -OutFile $outFile) {
            return
        }
    }

    $initials = TeamInitials $TeamName
    $shape = @"
  <rect x="18" y="18" width="124" height="84" rx="12" fill="#1f2937" stroke="#e5eefb" stroke-width="2"/>
  <text x="80" y="72" text-anchor="middle" font-family="Arial, Helvetica, sans-serif" font-size="24" fill="#e5eefb">$initials</text>
"@
    Write-SvgPlaceholder -Path $outFile -Label $TeamName -Background $AccentColor -Foreground 'f8fafc' -ViewBox '0 0 160 120' -ShapeMarkup $shape -FontSize 16
}

$raw = Get-Content (Join-Path $Root 'JS\app.js') -Raw
$teamPattern = [regex]'nombre:\s*"(?<team>[^"]+)"[\s\S]*?region:\s*"(?<region>[^"]+)"[\s\S]*?jugadores:\s*\[(?<players>[\s\S]*?)\]'
$teamMatches = $teamPattern.Matches($raw)

$accentMap = @{
    'Argentina' = '0f172a'
    'Brasil' = '14532d'
    'Uruguay' = '0f766e'
    'Colombia' = '7c2d12'
    'Ecuador' = '334155'
    'Paraguay' = '7c3aed'
    'Venezuela' = 'be123c'
    'Chile' = '1d4ed8'
    'Peru' = '9a3412'
    'Bolivia' = '166534'
    'Francia' = '1e3a8a'
    'Inglaterra' = '7f1d1d'
    'Espana' = 'b91c1c'
    'Portugal' = '0f172a'
    'Alemania' = '4b5563'
    'Paises Bajos' = 'ea580c'
    'Italia' = '1d4ed8'
    'Croacia' = 'be123c'
    'Morocco' = '7f1d1d'
    'Senegal' = '166534'
    'Nigeria' = '0f766e'
    'Egipto' = 'b45309'
    'Japon' = '1d4ed8'
    'Corea del Sur' = 'dc2626'
    'Iran' = '7c3aed'
    'Arabia Saudita' = '166534'
    'Estados Unidos' = '1e3a8a'
    'Mexico' = '14532d'
    'Canada' = 'dc2626'
    'Panama' = '7c2d12'
    'Qatar' = '7c3aed'
    'Australia' = '1e3a8a'
    'Iraq' = '14532d'
    'Ghana' = '0f766e'
    'Cabo Verde' = '334155'
    'Tunez' = 'b45309'
}

$downloadedPlayers = 0
$downloadedFlags = 0

foreach ($match in $teamMatches) {
    $teamName = $match.Groups['team'].Value
    $teamSlug = Slugify $teamName
    $accentColor = $accentMap[$teamName]
    $flagCode = Get-FlagCode $teamName
    Ensure-FlagImage -TeamSlug $teamSlug -TeamName $teamName -CountryCode $flagCode -AccentColor $accentColor
    $downloadedFlags++

    $playersBlock = $match.Groups['players'].Value
    $playerMatches = [regex]::Matches($playersBlock, '"([^"]+)"')
    foreach ($playerMatch in $playerMatches) {
        $playerName = $playerMatch.Groups[1].Value
        Ensure-PlayerImage -TeamSlug $teamSlug -TeamName $teamName -PlayerName $playerName -PlayerColor $accentColor
        $downloadedPlayers++
    }
}

Write-Host "Teams processed: $($teamMatches.Count)"
Write-Host "Flags processed: $downloadedFlags"
Write-Host "Players processed: $downloadedPlayers"
