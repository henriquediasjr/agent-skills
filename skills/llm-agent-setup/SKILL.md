---
name: llm-agent-setup
description: "Use to create or refresh the LLM agent project profile (docs/agents/llm-agent-profile.md) that the llm-* skills read: where prompts, tools, knowledge base, eval scenarios and experiment commands live in this repository, plus channels, staging and commit conventions. Trigger when another llm-* skill finds no profile, or on 'set up llm skills', 'configure the agent profile', 'onboard this chatbot repo'."
---

# LLM agent project profile setup

The `llm-*` skills are project-agnostic. Everything specific to a repository (file paths, commands, tool names, vendors, gotchas) lives in one file inside that repository:

```
docs/agents/llm-agent-profile.md
```

This skill creates or updates that file. It is committed with the project so the whole team (and every agent) shares the same map.

## Flow

1. **Check for an existing profile.** If `docs/agents/llm-agent-profile.md` exists, read it and only update the sections the user asked about or that you can prove are stale. Never discard content you can't verify; mark it `(unverified)` instead.
2. **Discover before asking.** Read the repository and fill in as much as you can, citing the file each fact came from:
   - README, dependency manifests (`pyproject.toml`, `requirements*.txt`, `package.json`), task runners (`Makefile`, `tasks.py`, `invoke.yaml`, `justfile`), CI workflows.
   - Agent/graph definitions (search for `create_react_agent`, `StateGraph`, `AgentExecutor`, `bind_tools`, `@tool`, `BaseTool`, `ChatOpenAI`, `ChatAnthropic`).
   - Prompt loading (search for `get_prompt`, `langfuse`, `langsmith`, `hub.pull`, `.txt`/`.md` prompt files, template variables like `{{var}}` or `{var}`).
   - Vector stores and retrieval (search for `Qdrant`, `Chroma`, `PGVector`, `Pinecone`, `similarity_search`, `as_retriever`, `k=`).
   - Eval/tests (search for `scenarios`, `dataset`, `experiment`, `evaluate`, `pytest` fixtures with mocked tools).
   - Existing process docs (prompt validation, staging test guides) and local agent instructions (`AGENTS.md`, `.github/copilot-instructions.md`, `.github/agents/*.agent.md`, `CLAUDE.md`).
3. **Ask only for what the code can't tell you**, at most 2 questions per turn: staging access, who publishes prompts, business vocabulary, known production incidents, team conventions.
4. **Write the profile** using [profile-template.md](profile-template.md). Keep the section headings so the other skills can find them. Use `n/a` for sections that don't apply, and don't delete them.
5. **Show the result** as a short summary: what you found, the `TODO`s left open, and which skills are now fully configured.

## Rules

- Never copy secrets, tokens, internal hostnames with credentials or personal data into the profile. Reference env var **names**, not values.
- Facts must come from the code or from the user. Don't fill gaps with assumptions. Write `TODO: <question>` instead.
- The profile describes the project. Generic technique stays in the skills; don't paste skill content into the profile.
- If the repository already has a richer local agent or doc covering this, link to it from the profile instead of duplicating it.
