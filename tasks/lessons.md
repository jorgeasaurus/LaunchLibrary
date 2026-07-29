# Lessons

- Formatting scripts must import their formatter dependency, stop on errors, and stage all output before replacing source files.
- After importing a dependency, resolve its required command explicitly before processing files.
- Do not constrain command resolution by module name; hosts can expose imported commands without stable module attribution.
- Run binary PowerShell tooling in a clean child process when the interactive host has incompatible assemblies loaded.
- Preserve both exception response bodies and PowerShell `ErrorDetails` when translating HTTP failures.
- Confirm whether “featured projects” refers to GitHub profile pins or the profile README before changing either surface.
