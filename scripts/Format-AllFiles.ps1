<#
.SYNOPSIS
Formats PowerShell source files using PSScriptAnalyzer OTBS rules.
#>
[CmdletBinding()]
param()

$root = Split-Path -Parent $PSScriptRoot
$files = Get-ChildItem -Path $root -Include *.ps1, *.psm1, *.psd1 -Recurse -File |
    Where-Object FullName -notmatch '[\\/]build[\\/]'

foreach ($file in $files) {
    $formatted = Invoke-Formatter -ScriptDefinition (Get-Content -Path $file.FullName -Raw) -Settings CodeFormattingOTBS
    Set-Content -Path $file.FullName -Value $formatted -NoNewline
}
