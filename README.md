# LaunchLibrary

[![PowerShell Gallery](https://img.shields.io/powershellgallery/v/LaunchLibrary?label=PowerShell%20Gallery)](https://www.powershellgallery.com/packages/LaunchLibrary)
[![CI](https://github.com/jorgeasaurus/LaunchLibrary/actions/workflows/ci.yml/badge.svg)](https://github.com/jorgeasaurus/LaunchLibrary/actions/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/docs-GitHub%20Pages-0969DA)](https://jorgeasaurus.github.io/LaunchLibrary/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

![LaunchLibrary social card](docs/assets/launchlibrary-social-card.png)

Cross-platform PowerShell client for all 116 read operations in the Launch Library 2.3.0 API.

## Install

```powershell
Install-Module LaunchLibrary -Scope CurrentUser
```

## Quick start

Anonymous API access is limited to **15 calls per hour**. Configure an API key for higher limits.

```powershell
Connect-LaunchLibrary -ApiKey $env:LAUNCH_LIBRARY_API_KEY

Get-LaunchLibraryLaunch -Scope Upcoming -Query @{ limit = 5 }
Get-LaunchLibraryLaunchList -Query @{ limit = 5 }
Get-LaunchLibraryNextLaunch
Get-LaunchLibraryUpcomingEvent -Query @{ limit = 5 }
Get-LaunchLibraryAstronaut -Query @{ search = 'Sally Ride' }
Get-LaunchLibraryLaunch -Id '0a5f45e5-6f79-4f0e-b4ef-a6f66238a1fc'
```

Every documented query parameter is available through `-Query`, and collection values are sent as comma-separated parameters.

```powershell
# Discover the API surface and use any 2.3.0 path directly.
Get-LaunchLibraryEndpoint
Invoke-LaunchLibraryRequest -Path '/2.3.0/events/upcoming/' -Query @{ limit = 10 }
```

Use `-All` to follow paged results and `-Raw` to return the original response envelope. `Connect-LaunchLibrary -UseDevelopment` selects The Space Devs' development endpoint.

For common schedule queries, use `Get-LaunchLibraryUpcomingLaunch`, `Get-LaunchLibraryPreviousLaunch`, `Get-LaunchLibraryNextLaunch`, and their `Event` equivalents.

## Release

Merge a version change through a PR, then tag that merged commit with the manifest version:

```bash
git tag -a v0.1.0 -m "LaunchLibrary v0.1.0"
git push origin v0.1.0
```

The tag pipeline runs the cross-platform build, validates the tag against `LaunchLibrary.psd1`, publishes with `PSGALLERY_API_KEY`, and creates the GitHub release.

## Attribution

Launch Library is provided by [The Space Devs](https://thespacedevs.com/llapi). This module is an independent API client and is not affiliated with The Space Devs.
