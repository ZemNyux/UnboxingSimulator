# Development instructions

## Scope

Read README.md and the relevant documents in docs/ before making changes. Treat docs/OPEN_QUESTIONS.md as a record of unresolved decisions. Ask the project owner before implementing an unresolved mechanic.

## Architecture

- Keep gameplay decisions on the server. Clients present state and submit player intentions.
- Put shared definitions and types in shared modules only when both sides need them.
- Give each module one clear responsibility. Prefer direct calls and small modules over frameworks or speculative abstractions.
- Keep gameplay rules separate from UI and persistence. Add modules when a responsibility needs a boundary.
- Follow docs/ARCHITECTURE.md and record significant changes to the design.

## Luau conventions

- Use descriptive names. Use PascalCase for module names and types, camelCase for functions and variables, and UPPER_SNAKE_CASE for constants.
- Prefer typed public interfaces and clear, small functions. Use strict typing where practical.
- Explain why a rule exists when it is not obvious. Avoid clever code and unexplained constants.
- Keep configuration separate from behavior and name values with their units when applicable.

## Modifying files

- Inspect existing files and preserve unrelated work. Make focused changes within the project.
- Do not overwrite user changes or remove files without approval.
- Do not add dependencies, change project structure, or decide unresolved mechanics without approval.
- Update the relevant documentation when behavior or responsibilities change.

## Verification

- Review changes for consistency with the design and module boundaries.
- When implementation exists, verify changed behavior in Studio and use automated tests where available. Cover normal behavior, invalid inputs, and relevant multiplayer cases.
- Report what was verified, what could not be verified, and any remaining issues. Do not claim tests passed without running them.
