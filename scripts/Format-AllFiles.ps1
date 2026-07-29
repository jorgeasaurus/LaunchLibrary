<#
.SYNOPSIS
Formats PowerShell source files using PSScriptAnalyzer OTBS rules.
#>
[CmdletBinding()]
param(
    [ValidateScript({ Test-Path -Path $_ -PathType Container })]
    [string]$Path = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$module = Get-Module -ListAvailable -Name PSScriptAnalyzer |
    Sort-Object Version -Descending |
    Select-Object -First 1
if (-not $module) {
    throw 'PSScriptAnalyzer is required. Run ./build.ps1 to install build dependencies.'
}

Import-Module -Name $module.Path -ErrorAction Stop
$formatter = Get-Command -Name Invoke-Formatter -Module PSScriptAnalyzer -ErrorAction SilentlyContinue
if (-not $formatter) {
    throw "PSScriptAnalyzer $($module.Version) did not expose Invoke-Formatter. Reinstall PSScriptAnalyzer and try again."
}

$files = Get-ChildItem -Path $Path -Recurse -File |
    Where-Object {
        $_.Extension -in '.ps1', '.psm1', '.psd1' -and
        $_.FullName -notmatch '[\\/](build|\.git)[\\/]'
    }

# Format every file before modifying any of them. A formatter failure therefore
# leaves the source tree unchanged instead of writing an empty replacement.
$formattedFiles = foreach ($file in $files) {
    [pscustomobject]@{
        Path = $file.FullName
        Content = & $formatter -ScriptDefinition ([IO.File]::ReadAllText($file.FullName)) -Settings CodeFormattingOTBS
    }
}

foreach ($file in $formattedFiles) {
    [IO.File]::WriteAllText($file.Path, $file.Content, [Text.UTF8Encoding]::new($false))
    Write-Verbose "Formatted $($file.Path)"
}
