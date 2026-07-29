# Lessons

- Formatting scripts must import their formatter dependency, stop on errors, and stage all output before replacing source files.
- After importing a dependency, resolve its required command explicitly before processing files.
- Do not constrain command resolution by module name; hosts can expose imported commands without stable module attribution.
