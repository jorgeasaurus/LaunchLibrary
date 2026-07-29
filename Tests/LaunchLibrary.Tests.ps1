#Requires -Modules Pester

$modulePath = Join-Path $PSScriptRoot '..' 'LaunchLibrary.psd1'
Import-Module $modulePath -Force

Describe 'LaunchLibrary module' {
    It 'imports with all expected commands' {
        $module = Get-Module LaunchLibrary
        $module | Should -Not -BeNullOrEmpty
        $module.ExportedCommands.Count | Should -Be 68
        Get-Command Get-LaunchLibraryLaunch -Module LaunchLibrary | Should -Not -BeNullOrEmpty
        Get-Command Get-LaunchLibraryLaunchList -Module LaunchLibrary | Should -Not -BeNullOrEmpty
        Get-Command Get-LaunchLibraryNextLaunch -Module LaunchLibrary | Should -Not -BeNullOrEmpty
    }

    It 'catalogs all 116 OpenAPI GET operations' {
        @(Get-LaunchLibraryEndpoint).Count | Should -Be 116
        @(Get-LaunchLibraryEndpoint -Name '/launches/upcoming/').Count | Should -Be 2
    }

    It 'uses production without an API key by default' {
        Disconnect-LaunchLibrary
        $connection = Get-LaunchLibraryConnection
        $connection.BaseUri | Should -Be 'https://ll.thespacedevs.com'
        $connection.Authenticated | Should -BeFalse
    }

    It 'configures a development connection without exposing its key' {
        $connection = Connect-LaunchLibrary -ApiKey 'test-key' -UseDevelopment
        $connection.BaseUri | Should -Be 'https://lldev.thespacedevs.com'
        $connection.Authenticated | Should -BeTrue
        $connection.PSObject.Properties.Name | Should -Not -Contain 'ApiKey'
        Disconnect-LaunchLibrary
        Connect-LaunchLibrary | Out-Null
    }

    InModuleScope LaunchLibrary {
        It 'formats query values and invokes the requested endpoint' {
            Mock Invoke-RestMethod {
                $script:lastRequestUri = $Uri
                [pscustomobject]@{ count = 1; next = $null; results = @([pscustomobject]@{ id = 'launch-1' }) }
            }

            $result = Get-LaunchLibraryLaunch -Scope Upcoming -Query @{ limit = 1; search = 'Artemis I' }

            $result.id | Should -Be 'launch-1'
            $script:lastRequestUri | Should -Match '/2\.3\.0/launches/upcoming/'
            $script:lastRequestUri | Should -Match 'limit=1'
            ConvertTo-LaunchLibraryQueryString -Query @{ search = 'Artemis I' } | Should -Be 'search=Artemis%20I'
        }

        It 'follows result pages when -All is specified' {
            Mock Invoke-RestMethod {
                if ($Uri -match 'offset=1') {
                    [pscustomobject]@{ count = 2; next = $null; results = @([pscustomobject]@{ id = 2 }) }
                } else {
                    [pscustomobject]@{ count = 2; next = 'https://ll.thespacedevs.com/2.3.0/agencies/?offset=1'; results = @([pscustomobject]@{ id = 1 }) }
                }
            }

            @(Get-LaunchLibraryAgency -All).id | Should -Be @(1, 2)
            Assert-MockCalled Invoke-RestMethod -Times 2
        }

        It 'uses the upcoming launch endpoint for next launch requests' {
            Mock Invoke-RestMethod {
                $script:lastRequestUri = $Uri
                [pscustomobject]@{ count = 1; next = $null; results = @([pscustomobject]@{ id = 'next-launch' }) }
            }

            $result = Get-LaunchLibraryNextLaunch -Query @{ search = 'Artemis' }

            $result.id | Should -Be 'next-launch'
            $script:lastRequestUri | Should -Match '/2\.3\.0/launches/upcoming/'
            $script:lastRequestUri | Should -Match 'limit=1'
        }

        It 'uses the base launch endpoint for launch list requests' {
            Mock Invoke-RestMethod {
                $script:lastRequestUri = $Uri
                [pscustomobject]@{ count = 1; next = $null; results = @([pscustomobject]@{ id = 'launch-list-item' }) }
            }

            $result = Get-LaunchLibraryLaunchList -Query @{ limit = 1 }

            $result.id | Should -Be 'launch-list-item'
            $script:lastRequestUri | Should -Match '/2\.3\.0/launches/\?limit=1'
        }

        It 'returns the API throttle detail for HTTP 429 responses' {
            $response = [Net.Http.HttpResponseMessage]::new([Net.HttpStatusCode]::TooManyRequests)
            $exception = [Exception]::new('Response status code does not indicate success: 429.')
            $exception | Add-Member -NotePropertyName Response -NotePropertyValue $response
            $errorRecord = [Management.Automation.ErrorRecord]::new($exception, 'Http429', [Management.Automation.ErrorCategory]::InvalidOperation, $null)
            $errorRecord.ErrorDetails = [Management.Automation.ErrorDetails]::new('{"detail":"Request was throttled. Expected available in 1546 seconds."}')
            Mock Invoke-RestMethod { throw $errorRecord }

            {
                Invoke-LaunchLibraryRequest -Path '/2.3.0/launches/'
            } | Should -Throw '*HTTP 429*Request was throttled. Expected available in 1546 seconds.*'
        }

        It 'rejects invalid documented API paths' {
            { Invoke-LaunchLibraryRequest -Path '/v1/launches/' } | Should -Throw
        }

        It 'rejects IDs for single endpoints' {
            { Get-LaunchLibraryApiThrottle -Id '1' } | Should -Throw '*does not support an ID endpoint*'
        }
    }
}

Describe 'Format-AllFiles.ps1' {
    It 'formats an isolated source file without emptying it' {
        $scriptPath = Join-Path $PSScriptRoot '..' 'scripts' 'Format-AllFiles.ps1'
        $fixturePath = Join-Path $TestDrive 'Sample.ps1'
        Copy-Item -Path (Join-Path $PSScriptRoot '..' 'Public' 'Invoke-LaunchLibraryRequest.ps1') -Destination $fixturePath

        & $scriptPath -Path $TestDrive

        $content = [IO.File]::ReadAllText($fixturePath)
        $content | Should -Not -BeNullOrEmpty
        { [scriptblock]::Create($content) } | Should -Not -Throw
    }
}
