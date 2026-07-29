# Workflow triggers

PRs and branch pushes run analysis, tests, and packaging on Linux, macOS, and Windows. After a PR is merged, create and push a `v<manifest-version>` tag to publish to PowerShell Gallery and create the GitHub release.

```bash
git checkout main
git pull origin main
git tag -a v0.1.0 -m "LaunchLibrary v0.1.0"
git push origin v0.1.0
```
