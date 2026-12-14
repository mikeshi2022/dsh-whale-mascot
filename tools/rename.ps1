# Rename the bundle consistently: the package name IS the Client module id and
# the patch row name, so all three files must move together.
#   pwsh -File tools/rename.ps1 -Name dsh-whale-mascot
#   pwsh -File tools/rename.ps1 -Name @your-scope/dsh-whale-mascot
param(
    [Parameter(Mandatory = $true)][string]$Name
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$pkg = Join-Path $root 'package.json'
$client = Join-Path $root 'client.js'
$patch = Join-Path $root 'cordis.patch.yml'

$manifest = [System.IO.File]::ReadAllText($pkg)
$old = [regex]::Match($manifest, '"name"\s*:\s*"([^"]+)"').Groups[1].Value
if ($old -eq '') { throw "package.json has no name" }
if ($old -eq $Name) { throw "already named $Name" }

$encode = New-Object System.Text.UTF8Encoding($false)
$manifest = $manifest.Replace('"name": "' + $old + '"', '"name": "' + $Name + '"')
[System.IO.File]::WriteAllText($pkg, $manifest, $encode)

$clientText = [System.IO.File]::ReadAllText($client)
$clientText = $clientText.Replace("id: '" + $old + "'", "id: '" + $Name + "'")
[System.IO.File]::WriteAllText($client, $clientText, $encode)

$patchText = [System.IO.File]::ReadAllText($patch)
$patchText = $patchText.Replace("name: '" + $old + "'", "name: '" + $Name + "'")
[System.IO.File]::WriteAllText($patch, $patchText, $encode)

Write-Output ("renamed {0} -> {1}" -f $old, $Name)
Write-Output "now remove the old bundle in Plugins, then install this directory again"
