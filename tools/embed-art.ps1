# Inline every artwork PNG from assets/ into client.js as a data URL.
#   pwsh -File tools/embed-art.ps1              (all files in assets/)
#   pwsh -File tools/embed-art.ps1 -Name happy  (one file)
# Each asset keeps its alpha channel; chrome colors stay in the stylesheet.
param(
    [string]$Name = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$assets = Join-Path $root 'assets'
$js = Join-Path $root 'client.js'

$files = if ($Name -ne '') {
    @(Get-Item (Join-Path $assets "$Name.png"))
} else {
    Get-ChildItem $assets -Filter *.png | Sort-Object Name
}
if ($files.Count -eq 0) { throw "no artwork found in $assets" }

$text = [System.IO.File]::ReadAllText($js)

foreach ($file in $files) {
    $state = [System.IO.Path]::GetFileNameWithoutExtension($file.Name).ToUpperInvariant()
    $pattern = "const ART_$State = '[^']*'"
    if (-not [regex]::IsMatch($text, $pattern)) { throw "client.js has no ART_$State declaration" }
    $b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($file.FullName))
    $url = 'data:image/png;base64,' + $b64
    $text = [regex]::Replace($text, $pattern, [System.Text.RegularExpressions.MatchEvaluator] {
        param($match)
        "const ART_$State = '$url'"
    })
    Write-Output ("embedded {0} -> ART_{1} ({2} base64 chars)" -f $file.Name, $state, $b64.Length)
}

[System.IO.File]::WriteAllText($js, $text, (New-Object System.Text.UTF8Encoding($false)))
