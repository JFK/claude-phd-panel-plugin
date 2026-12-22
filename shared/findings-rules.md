Apply these rules to every finding:
- **Evidence**: cite `file:line` for each finding and mark it **confirmed** (you read the code and traced the behavior) or **suspected** (inferred from naming, structure, or a partial read). Never present a suspicion as a fact.
- **Scale relevance**: say whether the finding matters at the project's current or expected scale, not only in theory.
- **Not applicable**: if the project has nothing in a section's domain, write `Not applicable — <one-line reason>` under that heading instead of inventing findings.
- **Coverage**: on a large codebase, prioritize entry points, hot paths, and recently changed files, and end the summary with one line stating what was and was not examined.
