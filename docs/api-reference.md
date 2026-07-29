# API coverage

The module exposes every GET operation in the supplied Launch Library 2.3.0 specification: 116 operations across 55 resource commands.

| API pattern | PowerShell pattern |
| --- | --- |
| `/2.3.0/agencies/` | `Get-LaunchLibraryAgency` |
| `/2.3.0/agencies/{id}/` | `Get-LaunchLibraryAgency -Id <id>` |
| `/2.3.0/launches/upcoming/` | `Get-LaunchLibraryLaunch -Scope Upcoming` |
| Any documented `/2.3.0/` path | `Invoke-LaunchLibraryRequest -Path <path>` |

`Get-LaunchLibraryEndpoint` returns the exact 116-path catalog, including operation type, path, scope, and corresponding command.

```powershell
Get-LaunchLibraryEndpoint | Format-Table Name, Scope, Operation, Path, Command
Get-LaunchLibraryResource -Resource ConfigOrbit -Query @{ search = 'LEO' }
```

The complete source OpenAPI document remains in the repository as `LaunchLibrary API v2.3.0 (v2.3.0)OpenAPI.json`.
