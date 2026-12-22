---
name: llm-eval-experiments
description: "Use to evaluate LLM agents with datasets and experiments (Langfuse, LangSmith or similar): create/adjust test scenarios, upload datasets, run experiments, compare prompt versions or models, read scores and tell regression from flakiness. Also trigger on 'run the experiment', 'dataset', 'agent test scenario', 'compare prompt versions'."
---

# Scenarios, datasets and experiments

## Mental model

Scenarios in code (versioned source) -> `upload` -> dataset in the eval platform -> the experiment runs the real agent (real LLM, mocked tools) -> per-item and per-run scores, comparable in the UI.

The experiment reads the **dataset**, not the code: a new or edited scenario only counts after it's uploaded.

## Project context

Read `docs/agents/llm-agent-profile.md` first (section 6: scenario files and schema, mocks, upload and experiment commands, uncovered channels, score names, env loading, pinned SDK versions). If it doesn't exist, run the `llm-agent-setup` skill, or ask the user whether to continue with on-the-fly discovery.

## Typical scores

Per item: `expected_tools`, `not_expected_tools`, `must_contain`, `must_not_contain`, `max_length`, channel-specific checks (e.g. `no_emoji` for SMS), and `overall` (item mean). Per run: `run_pass_rate`, `run_perfect_items`. Use the names from the profile.

## Writing good scenarios

- Every production/staging bug becomes a scenario. Use sequential IDs (`W05f`) and a short `description`.
- Vary the language of the same case (formal, slang, typos) as items `a`, `b`, `c`.
- Use `not_expected_tools` for the specific mistake you want to prevent (e.g. sending offers when the user only asked about an existing agreement).
- An empty `expected_tools` usually doesn't mean "no tool": it only applies text and length checks. To forbid tools, list them in `not_expected_tools`.
- Content checks are usually case-insensitive. Avoid fragile terms that depend on exact wording.

## Reading a run

1. Compare `run_pass_rate` / `run_perfect_items` with the previous version's run.
2. Filter items with `overall` < 1 in the UI and read the `comment` (expected vs called tools, missing terms).
3. Classify each failure as a **regression** (passed before, fails now: fix it), an **old failure** (bad prompt or overly rigid expectation), or **flakiness** (run it 2–3 times).
4. Move to staging only with no regressions.

Before running, tell the user what will run (agent/channel, prompt version, number of items). Experiments spend tokens.

## Common setup gotchas

- Env files that can't be `source`d (quotes, multiline values): load them with `python-dotenv` instead.
- A self-hosted eval server older than the SDK can reject score payloads (e.g. `Bad request ... expected object, received array`). Pin the SDK version that matches the server and record it in the profile.

Limits: tools are mocked (this validates the decision, not the effect), results aren't deterministic, and only registered cases are covered.
