# agent-skills

[![validate](https://github.com/henriquediasjr/agent-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/henriquediasjr/agent-skills/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**English** · [Português](README.pt-BR.md)

Agent Skills and a custom agent for **engineering LLM agents in production**: prompt changes, tool design, RAG/knowledge bases and evaluation with datasets and experiments.

They came out of day-to-day work maintaining tool-using chatbots (LangChain/LangGraph + Langfuse + vector search). Project-specific knowledge stays out of the skills: each project gets its own **profile**, created by a setup skill, so the same skills work in any repository.

## What's inside

| Skill | Use it when |
|---|---|
| [`llm-agent-setup`](skills/llm-agent-setup/SKILL.md) | Onboarding a repo. It discovers prompts, tools, knowledge base, eval commands and conventions, and writes `docs/agents/llm-agent-profile.md`. |
| [`llm-prompt-change`](skills/llm-prompt-change/SKILL.md) | Fixing or changing a system prompt. Covers root-cause checklist, minimal edit, commit message and a staging test script generated from the change. |
| [`llm-tools-design`](skills/llm-tools-design/SKILL.md) | The agent doesn't call a tool, calls the wrong one, or you need a new tool: descriptions, schemas, `return_direct`, mocks. |
| [`llm-rag-knowledge`](skills/llm-rag-knowledge/SKILL.md) | Vector search doesn't find the right entry, indexing/sync issues, hallucinated external facts. |
| [`llm-eval-experiments`](skills/llm-eval-experiments/SKILL.md) | Writing scenarios, uploading datasets, running experiments and telling regressions from flakiness. |

| Agent | Role |
|---|---|
| [`llm-agent-engineer`](agents/llm-agent-engineer.agent.md) | Orchestrates the skills above. It diagnoses (behaviour × cause × evidence), proposes the minimal change, plans validation and never publishes or deploys on its own. |

## How it works

```mermaid
flowchart LR
    U[Request: 'the bot doesn't call the tool'] --> A[llm-agent-engineer]
    A --> P{docs/agents/llm-agent-profile.md?}
    P -- missing --> S[llm-agent-setup] --> P
    P -- found --> D[Diagnosis: prompt / tool / data / history / integration]
    D --> PC[llm-prompt-change]
    D --> TD[llm-tools-design]
    D --> RK[llm-rag-knowledge]
    PC & TD & RK --> EV[llm-eval-experiments]
    EV --> OUT[Prompt ready to paste + scenarios + experiment + staging script + commit message]
```

Design principles:

- **Generic skills, specific profile.** Skills hold the technique. Paths, commands, tool names and gotchas of each repository live in that repository's profile ([template](skills/llm-agent-setup/profile-template.md)).
- **Evidence before edits.** Every diagnosis points to a prompt line, tool description or trace.
- **Minimal change, validated.** No prompt change ships without a scenario, an experiment and a staging script.
- **Human in the loop.** The agent never publishes prompts, deploys, or changes tool/indexing code without asking.

## Installation

Requires an agent that supports [Agent Skills](https://agentskills.io) (`SKILL.md`), such as GitHub Copilot CLI or Claude Code.

```bash
git clone https://github.com/henriquediasjr/agent-skills.git
cd agent-skills
./scripts/install.sh --target copilot        # or: claude | agents | all
```

Options: `--link` symlinks instead of copying (updates with `git pull`), `--force` replaces existing items and keeps a backup, `--no-agent` installs only the skills.

You can also use the [`skills` CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add henriquediasjr/agent-skills
```

## Per-project setup

In the repository of your LLM agent, ask:

> set up the llm skills for this project

`llm-agent-setup` reads the code, asks only what it can't find, and writes `docs/agents/llm-agent-profile.md`. Commit the file so your team and agents share it. Then ask things like:

> The SMS bot answers about agreements without calling `get_agreements`. Here is the trace: …

## Development

```bash
pip install pyyaml
python scripts/validate.py      # frontmatter, naming and relative links
shellcheck scripts/install.sh
```

CI runs the same checks plus an install smoke test on every push.

## License

[MIT](LICENSE)
