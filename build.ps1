<#
.SYNOPSIS
Builds, tests, analyzes, and stages the LaunchLibrary module.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet('Analyze', 'Test', 'Build', 'CI', 'Clean')]
    [string]$Task
)

$ErrorActionPreference = 'Stop'
$moduleName = 'LaunchLibrary'
$buildRoot = Join-Path $PSScriptRoot 'build'
$buildDir = Join-Path $buildRoot $moduleName

function Install-BuildDependency {
    foreach ($dependency in @(
            @{ Name = 'Pester'; MinimumVersion = '5.0.0' }
            @{ Name = 'PSScriptAnalyzer'; MinimumVersion = '1.21.0' }
        )) {
        $available = Get-Module -ListAvailable -Name $dependency.Name |
            Where-Object Version -ge ([version]$dependency.MinimumVersion) |
            Sort-Object Version -Descending |
            Select-Object -First 1
        if (-not $available) {
            Install-Module -Name $dependency.Name -MinimumVersion $dependency.MinimumVersion -Scope CurrentUser -Force -SkipPublisherCheck
        }
    }
}

function Invoke-Analyze {
    $settings = Join-Path $PSScriptRoot 'PSScriptAnalyzerSettings.psd1'
    $sourceFiles = Get-ChildItem -Path $PSScriptRoot -Recurse -File |
        Where-Object {
            $_.Extension -in '.ps1', '.psm1', '.psd1' -and
            $_.FullName -notlike "*$([IO.Path]::DirectorySeparatorChar)build$([IO.Path]::DirectorySeparatorChar)*"
        }
    $results = foreach ($sourceFile in $sourceFiles) {
        Invoke-ScriptAnalyzer -Path $sourceFile.FullName -Settings $settings
    }
    if ($results) {
        Write-Output ($results | Format-Table -AutoSize | Out-String)
        throw "PSScriptAnalyzer found $($results.Count) issue(s)."
    }
}

function Invoke-Test {
    $resultDir = Join-Path $buildRoot 'TestResults'
    New-Item -Path $resultDir -ItemType Directory -Force | Out-Null
    $configuration = New-PesterConfiguration
    $configuration.Run.Path = Join-Path $PSScriptRoot 'Tests'
    $configuration.TestResult.Enabled = $true
    $configuration.TestResult.OutputPath = Join-Path $resultDir 'TestResults.xml'
    $configuration.TestResult.OutputFormat = 'JUnitXml'
    $configuration.Output.Verbosity = 'Detailed'
    $result = Invoke-Pester -Configuration $configuration
    if ($result.FailedCount -gt 0 -or $result.NotRunCount -gt 0) {
        throw "Pester failed: $($result.FailedCount) failed, $($result.NotRunCount) not run."
    }
}

function Invoke-Build {
    if (Test-Path $buildDir) { Remove-Item -Path $buildDir -Recurse -Force }
    New-Item -Path $buildDir -ItemType Directory -Force | Out-Null
    foreach ($item in @('LaunchLibrary.psd1', 'LaunchLibrary.psm1', 'Private', 'Public', 'README.md', 'LICENSE')) {
        Copy-Item -Path (Join-Path $PSScriptRoot $item) -Destination (Join-Path $buildDir $item) -Recurse -Force
    }
    Test-ModuleManifest -Path (Join-Path $buildDir 'LaunchLibrary.psd1') | Out-Null
}

function Invoke-Clean {
    if (Test-Path $buildRoot) { Remove-Item -Path $buildRoot -Recurse -Force }
}

Install-BuildDependency
if (-not $Task) { return }

switch ($Task) {
    'Analyze' { Invoke-Analyze }
    'Test' { Invoke-Test }
    'Build' { Invoke-Build }
    'Clean' { Invoke-Clean }
    'CI' { Invoke-Analyze; Invoke-Test; Invoke-Build }
}
