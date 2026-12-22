# Claude PhD Panel Plugin

Academic expert perspectives for any codebase. Fourteen specialized review commands that analyze your project from different research domain viewpoints.

## Commands

| Command | Role | What it reviews |
|---------|------|-----------------|
| `/cs` | Computer Science PhD | Algorithm complexity, data structures, concurrency correctness |
| `/db` | Database Theory PhD | Schema normalization, query optimization, consistency models |
| `/stats` | Statistics PhD | A/B test design, metric validity, statistical significance |
| `/ds` | Data Science PhD | ML pipelines, feature engineering, model evaluation |
| `/dist-sys` | Distributed Systems PhD | Consensus, fault tolerance, partition handling |
| `/pl` | PL Theory PhD | Type safety, abstraction design, error handling patterns |
| `/sec` | Security & Cryptography PhD | Primitive selection, protocol safety, key management, side channels |
| `/perf` | Systems & Performance PhD | Measurement methodology, tail latency and queueing, memory and I/O behavior, capacity |
| `/formal` | Formal Methods PhD | Invariants, state machine correctness, safety and liveness, model-checking candidates |
| `/se` | Software Engineering Research PhD | Modularity and coupling, change hotspots from history, test adequacy |
| `/llm` | NLP & LLM Systems PhD | Eval design, prompts and context, retrieval, agents and tools, judge validity |
| `/hci` | HCI & Accessibility PhD | Usability heuristics, error recovery, cognitive load, WCAG, CLI and API ergonomics |
| `/numerics` | Numerical Analysis PhD | Floating-point error, money arithmetic, rounding policy, stability, convergence |
| `/privacy` | Privacy Engineering PhD | Personal data flows, minimization, re-identification risk, retention and deletion |

### Panel commands

| Command | Purpose |
|---------|---------|
| `/panel` | Routes a question to the single most relevant PhD and answers through that lens |
| `/chair` | Synthesizes the findings of the PhDs run in this session — merges duplicates, surfaces disagreements, prioritizes |

### Utility commands

| Command | Purpose |
|---------|---------|
| `/config` | Manage `~/.claude/claude-phd-panel.json` — show, init, or read a setting |
| `/audit` | Verify all command files conform to plugin conventions |

## Installation

```bash
/plugin marketplace add JFK/claude-phd-panel-plugin
/plugin install claude-phd-panel
```

## Usage

### Review mode

Run any command to get a full academic review:

```
/claude-phd-panel:cs                   # Full CS review of current repo
/claude-phd-panel:cs owner/repo        # Analyze a specific repo (cs only)
/claude-phd-panel:cs concurrency       # Focus on one scope
/claude-phd-panel:db schema            # Focus on schema design
/claude-phd-panel:stats metrics        # Focus on metrics/experiments
/claude-phd-panel:perf latency         # Focus on latency and queueing
/claude-phd-panel:formal src/order/    # Focus on a path
```

Each PhD accepts `full`, a file path, or its own scope keywords:

| Command | Scope keywords |
|---------|----------------|
| `/cs` | `algorithms`, `data-structures`, `concurrency` |
| `/db` | `schema`, `queries`, `migrations` |
| `/stats` | `metrics`, `experiments`, `tests` |
| `/ds` | `pipeline`, `features`, `evaluation`, `model` |
| `/dist-sys` | `consistency`, `fault-tolerance`, `messaging` |
| `/pl` | `types`, `errors`, `abstractions` |
| `/sec` | `crypto`, `auth`, `secrets`, `protocols`, `keys` |
| `/perf` | `latency`, `memory`, `io`, `benchmarks` |
| `/formal` | `invariants`, `state-machines`, `protocols`, `tests` |
| `/se` | `architecture`, `hotspots`, `tests`, `dependencies` |
| `/llm` | `prompts`, `rag`, `evals`, `agents` |
| `/hci` | `accessibility`, `errors`, `cli`, `api` |
| `/numerics` | `floating-point`, `money`, `stability`, `convergence` |
| `/privacy` | `inventory`, `data-flows`, `anonymization`, `retention`, `inference` |

Every finding cites `file:line` and is marked **confirmed** or **suspected**; sections with nothing to review say `Not applicable` instead of padding.

### Question mode

Ask any PhD a direct question — they'll answer from their academic perspective, grounded in your actual codebase:

```
/claude-phd-panel:cs Is this sorting approach optimal for our data size?
/claude-phd-panel:db Should we denormalize this table for read performance?
/claude-phd-panel:stats Is our A/B test sample size sufficient?
/claude-phd-panel:ds Is there data leakage in our feature pipeline?
/claude-phd-panel:dist-sys Can this service handle network partitions?
/claude-phd-panel:pl Should we use generics here or concrete types?
/claude-phd-panel:sec Is HS256 safe for our JWT use case?
/claude-phd-panel:perf Why does p99 latency degrade under load?
/claude-phd-panel:formal Which invariants must the order state machine preserve?
/claude-phd-panel:se Which modules are the riskiest to change, and why?
/claude-phd-panel:llm Does our eval set actually measure what we ship?
/claude-phd-panel:hci Where will a first-time user of this CLI get stuck?
/claude-phd-panel:numerics Is it safe to store prices as floats here?
/claude-phd-panel:privacy Is this analytics export really anonymous?
```

### Not sure whom to ask

```
/claude-phd-panel:panel Is our retry logic safe under duplicate delivery?
```

`/panel` picks one PhD, says which and why, answers through that lens, and names a second opinion when another discipline would change the answer.

### Synthesizing several reviews

```
/claude-phd-panel:db
/claude-phd-panel:perf
/claude-phd-panel:formal
/claude-phd-panel:chair                # One prioritized list, disagreements kept visible
```

### Language configuration

Configure the output language for all PhD commands:

```bash
/claude-phd-panel:config init    # Create ~/.claude/claude-phd-panel.json
```

Edit `language` to your preferred ISO 639-1 code (`ja`, `zh`, `ko`, etc.):

```json
{
  "language": "ja"
}
```

All review output and Q&A responses will be in your chosen language.
Code blocks, file paths, and structural headings stay in English for tool compatibility.

### Cross-referencing with C-Suite

Run PhD Panel commands alongside [Claude C-Suite](https://github.com/JFK/claude-c-suite-plugin) commands in the same session for executive + academic perspectives:

```
/claude-c-suite:cto                    # CTO flags DB performance concern
/claude-phd-panel:db                   # DB PhD validates with academic rigor
```

#### Worked example: validating a CTO concern with academic rigor

A typical session combining both plugins:

1. **CTO flags an issue** — `/claude-c-suite:cto` reports that the user
   profile endpoint is slow under load and recommends caching:
   > "Profile reads dominate p95 latency. Consider Redis caching with a
   > 5-minute TTL. Severity: High."

2. **DB PhD validates the diagnosis** — `/claude-phd-panel:db Is caching the
   right fix here, or is the underlying query the problem?` reads the actual
   schema and queries, then responds:
   > "The `users` table is missing an index on `(org_id, last_active_at)`,
   > which forces a sequential scan on every profile read. Caching would mask
   > the problem but not fix it — and would introduce staleness for a workload
   > that has strong read-your-writes expectations. Recommend adding the
   > composite index first; reassess caching only if p95 is still high."

3. **CS PhD checks the algorithmic side** — `/claude-phd-panel:cs` notices
   the handler also does an O(n²) merge of friend lists in application code
   and flags it as a separate, larger issue.

4. **CEO synthesizes** — `/claude-c-suite:ceo` combines all three findings:
   index first (cheap, correct), then refactor the merge (medium effort,
   bigger win), defer caching (don't mask root causes).

The pattern: **C-Suite identifies what to worry about; PhD Panel proves
whether the proposed fix is actually the right one.**

## Related plugins

- **[claude-c-suite-plugin](https://github.com/JFK/claude-c-suite-plugin)** — Executive perspectives (CEO/CTO/CSO/CFO/CMO/CLO/etc.) for code review. C-Suite commands automatically incorporate PhD Panel findings when run in the same session.
- **[expert-craft-plugin](https://github.com/JFK/expert-craft-plugin)** — Create your own custom domain experts via interactive dialogue. Pairs naturally with PhD Panel and C-Suite for project-specific reviews.

## Design Principles

- **Analysis only** — Commands recommend actions but never execute changes
- **Academic rigor** — Grounded in theory, not just best practices
- **Cross-referencing** — Run multiple commands in one session; they reference each other's findings
- **C-Suite compatible** — References C-Suite findings when both plugins are used together
- **Evidence-labeled** — Every finding cites `file:line` and says whether it is confirmed or suspected
- **Git-native** — Reads commit history with `git`; uses the `gh` CLI only to read a remote repo (`/cs owner/repo`)
- **Universal** — No project-specific assumptions; works with any codebase

## Development

Role commands share a fixed structure. Check it before opening a pull request:

```bash
bash scripts/audit.sh          # all role commands
bash scripts/audit.sh perf     # one command
```

The same script runs in CI. `/claude-phd-panel:audit` covers what a script cannot judge.

The Trust boundary, Language, and findings-rules blocks are identical in every command and have one source each in `shared/`. To change that wording, edit the file in `shared/` and stamp it into the commands:

```bash
python3 scripts/sync_shared.py           # rewrite commands/*.md from shared/
python3 scripts/sync_shared.py --check   # fail if any command has drifted (part of audit.sh)
```

## License

MIT
