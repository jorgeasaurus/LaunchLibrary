# LaunchLibrary

`LaunchLibrary` is a PowerShell client for every read operation in Launch Library API 2.3.0.

```powershell
Install-Module LaunchLibrary -Scope CurrentUser
Connect-LaunchLibrary -ApiKey $env:LAUNCH_LIBRARY_API_KEY
Get-LaunchLibraryLaunch -Scope Upcoming -Query @{ limit = 5 }
Get-LaunchLibraryLaunchList -Query @{ limit = 5 }
Get-LaunchLibraryNextLaunch
```

Anonymous API calls are rate limited. Use an API key for production workloads, or `Connect-LaunchLibrary -UseDevelopment` for the development service.

## Commands

- `Get-LaunchLibraryEndpoint` lists all 116 API operations and their resource command.
- `Get-LaunchLibrary<Resource>` commands provide normal list and ID retrieval access.
- `Get-LaunchLibraryUpcomingLaunch`, `Get-LaunchLibraryNextLaunch`, and the matching `Event` commands simplify common schedule queries.
- `Invoke-LaunchLibraryRequest` calls any `/2.3.0/` GET path directly.
- `-Query` accepts all API-specific filters; `-All` follows pagination; `-Raw` returns the response envelope.

```powershell
Get-LaunchLibraryAstronaut -Query @{ search = 'Mae Jemison'; limit = 10 }
Get-LaunchLibraryPreviousEvent -All
Invoke-LaunchLibraryRequest -Path '/2.3.0/dashboard/starship/'
```

See [API coverage](api-reference.md) for the endpoint model and [The Space Devs' Launch Library documentation](https://thespacedevs.com/llapi) for resource schemas and filter details.
