# Changelog

All notable changes to this plugin are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

## [1.0.1] — 2026-04-06

### Added
- **Trust boundary** section in all 6 PhD command files. External content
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

[Unreleased]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.0.1...HEAD
[1.0.1]: https://github.com/JFK/claude-phd-panel-plugin/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/JFK/claude-phd-panel-plugin/releases/tag/v1.0.0
