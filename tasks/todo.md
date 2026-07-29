# LaunchLibrary module

- [x] Implement module transport, auth, pagination, and endpoint catalog.
- [x] Add resource commands, docs, tests, build, and editor tooling.
- [x] Add CI, gallery release, GitHub Pages, and community files.
- [x] Verify build, tests, analyzer, manifest, and endpoint coverage.

## Review

- `./build.ps1 -Task CI`: passed (8 Pester tests, PSScriptAnalyzer, staged manifest).
- MkDocs strict build: passed.
- Development API smoke test: passed (`Get-LaunchLibraryAgency -Query @{ limit = 1 }`).
- Formatter recovery: restored zeroed source files and added dependency, fail-fast, and transactional safeguards.
- Added common schedule cmdlets for upcoming, previous, and next launches and events.
- Added `Get-LaunchLibraryLaunchList` for the base `/launches/` endpoint.
- Preserved API response details in request errors, including 429 throttle retry timing.
- GitHub publish plan: create the public `jorgeasaurus/LaunchLibrary` repository, push a feature branch, and open a draft PR against `main`.
- Analyzer input excludes generated build output before analysis, keeping repeated CI runs stable.
