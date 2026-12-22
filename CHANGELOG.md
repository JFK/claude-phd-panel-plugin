# Changelog

All notable changes to this plugin are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.4.1] — 2026-12-22

### Fixed
Defects found by running the five roles added in 1.4.0 against real
repositories, in Question Mode and Review Mode:
- **Question Mode had no evidence rules.** The `file:line`, confirmed/suspected
  and role-specific rules, and each role's restrictions (do not call model
  APIs, do not reproduce personal data, do not run project code), applied only
  to Review Mode. A final Question Mode step now makes them binding. All 14
  roles.
- **Scoped reviews had no rule for the other sections.** New `Out of scope`
  rule: sections outside the requested scope say `Out of scope — not reviewed`
  and are left out of the summary counts.
- **A topic word matched neither mode.** An argument that is neither a question
  nor a listed scope now runs Review Mode with that topic as the scope.
- **Language fallback was undefined** for empty or scope-keyword input, and the
  rules did not say whether labels and status values are translated. They stay
  in English; the fallback is the language the user has been writing in.
- **Templates had no place for the labels or the coverage note.** Tables get an
  `Evidence` column, bulleted findings a fixed form, and the summary ends with
  a `- Coverage:` line.
- New `External behavior` rule for findings that depend on something the
  repository cannot show, and a fallback when the project's scale is unknown.
- `/se`: the change-frequency command is now complete; history rules cover
  young repositories, mechanical churn (version stamps, lockfiles), what counts
  as a fix commit, and how to compute co-change.
- `/numerics`: the two definitions of *confirmed* no longer conflict; a
  finding with no wrong value on reachable inputs is labeled **latent**. The
  summary and the monetary section match the sections reviewed.
- `/hci`, `/llm`: the second label is defined against confirmed/suspected, with
  the combined form (`confirmed, heuristic`). `/llm` applies its label only to
  performance findings.
- `/hci`, `/llm`, `/privacy`: the `git log` step is limited to the relevant
  paths. `/privacy` gains an `inventory` scope and refers credentials found in
  logs to `/sec`.

## [1.4.0] — 2026-12-22

### Added
- **`/claude-phd-panel:se`** — Software Engineering Research PhD. Reviews
  modularity and coupling, change hotspots computed from `git` history, test
  adequacy (assertion strength, fault detection), dependency structure, and
  process evidence. History-based claims come with the command that produced
  them; findings are per area, never per contributor.
- **`/claude-phd-panel:llm`** — NLP & LLM Systems PhD. Reviews evaluation
  design, prompt and context construction, retrieval quality, agent and
  tool-use reliability, and output handling and judge validity. Labels findings
  **evaluated** or **inferred**. Covers systems built on pretrained or hosted
  models; training pipelines stay with `/ds`.
- **`/claude-phd-panel:hci`** — HCI & Accessibility PhD. Heuristic evaluation
  of core flows, error prevention and recovery, cognitive load, WCAG
  conformance, and CLI/API ergonomics. Labels findings **observed** or
  **heuristic**.
- **`/claude-phd-panel:numerics`** — Numerical Analysis PhD. Reviews numeric
  types and conversions, monetary arithmetic and rounding policy,
  floating-point error, stability and conditioning, and convergence. A defect
  is confirmed only with a witness input or an error bound.
- **`/claude-phd-panel:privacy`** — Privacy Engineering PhD. Reviews the
  personal-data inventory, data flows, anonymization claims and
  re-identification risk, aggregate and model leakage, and retention and
  deletion. States the adversary for each finding and never reproduces
  personal data in its output. Cryptography and access control stay with `/sec`.

### Changed
- `/panel` roster and tie-breakers, and `/chair` collection and priority order,
  cover the five new roles.
- Existing PhDs cross-reference the new roles where their domains meet.
- The Trust boundary, Language, and findings-rules blocks now have a single
  source in `shared/`. `scripts/sync_shared.py` stamps them into every command,
  and `scripts/audit.sh` fails when a command drifts from the source or when a
  role is missing from the `/panel` roster or the `/chair` collection step.
- `/panel` and `/chair` use the same Language wording as the role commands.

## [1.3.0] — 2026-12-22

### Added
- **`/claude-phd-panel:perf`** — new Systems & Performance PhD review command.
  Audits measurement methodology (benchmark validity, coordinated omission),
  latency and queueing (percentiles, pool sizing, tail amplification,
  backpressure), memory hierarchy and allocation behavior, I/O and blocking,
  and the scalability and capacity model. Labels each finding **measured** or
  **predicted**. Never runs benchmarks itself.
- **`/claude-phd-panel:formal`** — new Formal Methods PhD review command.
  Audits stated and implied invariants, state machine correctness, safety and
  liveness of concurrent and distributed protocols, termination, and how well
  the verification strategy fits the cost of failure. A property violation is
  reported as confirmed only with a counterexample trace.
- **`/claude-phd-panel:panel`** — routes a question to the single most relevant
  PhD, states the routing, and answers through that lens.
- **`/claude-phd-panel:chair`** — synthesizes the findings of the PhD commands
  run in the session: merges duplicates, keeps disagreements visible, and
  produces one prioritized list. Adds no analysis of its own.
- **Findings rules** in every role command: each finding cites `file:line` and
  is marked confirmed or suspected, states whether it matters at the project's
  scale, sections outside the project's domain say `Not applicable`, and large
  codebases get a stated coverage note.
- **`scripts/audit.sh`** and a GitHub Actions workflow — the structural checks
  of `/claude-phd-panel:audit` as a deterministic script that runs on every
  pull request.
- **`/cs` scopes** — `algorithms`, `data-structures`, `concurrency`, or a file
  path, matching the scope keywords the other PhDs already accepted.

### Changed
- `/audit` now requires 10 elements per role command (adds the findings rules
  block), requires sibling references in the full `/claude-phd-panel:<name>`
  form, and checks that `/panel` and `/chair` list every role.
- Existing PhDs cross-reference `/perf` and `/formal` where their domains meet.
- README documents the scope keywords of every command.

### Fixed
- Sibling cross-references in all seven role commands were written as bare
  `/cs`, `/db`, etc., which is not an invocable command name and did not
  satisfy the audit's own namespace rule.
- `/cs owner/repo` had no instructions for reading a remote repository. It now
  reads through `gh` or a shallow clone into a temporary directory, without
  touching the working tree or running the remote code.
- README claimed the commands gather issues and milestones through `gh`; they
  do not. The design principle now states what the commands actually read.

## [1.2.0] — 2026-04-12

### Added
- **`/claude-phd-panel:config`** — new config utility command (show/init/get) to manage
  `~/.claude/claude-phd-panel.json`. Supports three modes: `show` (display effective
  config), `init` (stamp annotated template), and `get <key>` (print a single setting).
- **`## Language` section** in all 7 PhD role commands — config-driven output language
  via `~/.claude/claude-phd-panel.json`. Set `language` to any ISO 639-1 code (e.g.,
  `ja`, `zh`, `ko`) to receive review output and Q&A responses in that language. Code
  blocks, file paths, and structural headings stay in English for tool compatibility.
- **`/audit` update** — now verifies `## Language` section conformance as the 3rd
  required section (between Trust boundary and Mode detection). Required sections
  increased from 8 to 9. `config.md` added to audit exclusion list alongside `audit.md`.

## [1.1.0] — 2026-04-09

### Added
- **`/claude-phd-panel:sec`** — new Security & Cryptography PhD review command.
  Analyzes cryptographic primitive selection (AEAD vs unauthenticated modes,
  deprecated primitives), randomness sources (CSPRNG vs PRNG, nonce/IV
  uniqueness), key and secret management (storage, rotation, leakage),
  authentication and protocol safety (password hashing parameters, JWT
  pitfalls, TLS configuration, constant-time comparison), side-channel
  exposure, and post-quantum readiness. Cross-references `/claude-c-suite:cso`
  by raising findings from the operational threat-model layer to the
  provable-security layer.
- **Trust boundary** section in all 7 PhD command files. External content
  (READMEs, issues, third-party code) is now explicitly treated as data, not
  instructions, mitigating prompt-injection risk during reviews.
- **`/claude-phd-panel:audit`** — new conformance check command that verifies
  every command file has the required structural sections (frontmatter, trust
  boundary, mode detection, safety clause, cross-reference sections). Run
  before tagging a release or after editing any command.
- **`.gitignore`** at repo root, ignoring `.mcp.json` and
  `.claude/settings.local.json` to prevent accidental credential commits.
- **`CHANGELOG.md`** (this file).

### Security
- Added `.gitignore` entry for `.mcp.json` to prevent MCP server bearer tokens
  from being committed to this public marketplace plugin repository.

## [1.0.0] — 2026-04-05

### Added
- Initial release with six PhD review commands:
  - `/claude-phd-panel:cs` — Computer Science PhD (algorithms, data structures, concurrency)
  - `/claude-phd-panel:db` — Database Theory PhD (schema, queries, consistency)
  - `/claude-phd-panel:stats` — Statistics PhD (A/B tests, metrics, significance)
  - `/claude-phd-panel:ds` — Data Science PhD (ML pipelines, feature engineering, evaluation)
  - `/claude-phd-panel:dist-sys` — Distributed Systems PhD (consensus, fault tolerance, partitions)
  - `/claude-phd-panel:pl` — Programming Languages PhD (type safety, abstractions, error handling)
- Each command supports two modes: **Question Mode** (direct Q&A grounded in
  the codebase) and **Review Mode** (full academic review).
- Cross-referencing with [Claude C-Suite](https://github.com/JFK/claude-c-suite-plugin)
  commands when both plugins are used in the same session.
- Marketplace metadata (`.claude-plugin/marketplace.json`) and plugin manifest
  (`.claude-plugin/plugin.json`).

[Unreleased]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.4.1...HEAD
[1.4.1]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.4.0...v1.4.1
[1.4.0]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/JFK/claude-phd-panel-plugin/releases/tag/v1.0.0
