---
name: llm-prompt-change
description: "Use when creating, adjusting or fixing system prompts of production LLM agents (versioned in a prompt registry such as Langfuse or LangSmith, or in files): root-cause diagnosis, minimal edit, commit message and a staging test script generated from the change. Also trigger on 'build the staging script', 'the bot doesn't call the tool', 'called the wrong tool', 'it hallucinated'."
---

# Prompt change: diagnosis, minimal edit and staging script

## Project context

Read `docs/agents/llm-agent-profile.md` first (sections 2, 3, 4, 7, 8). If it doesn't exist, run the `llm-agent-setup` skill, or ask the user whether to continue with on-the-fly discovery. Treat every path, command and name below as something to confirm against the profile and the code.

## Flow

1. **Input**: current prompt (registry name/version or text), observed problem and evidence (trace, transcript, knowledge-base entry). Ask only for what is missing, at most 1–2 questions.
2. **Context in code**: where the prompt is loaded and compiled, the tools and their descriptions, the knowledge base and conversation memory. Confirm in code before stating anything.
3. **Diagnose before editing**: for each wrong behaviour, give the probable cause and evidence (prompt line, tool description, trace message). Use the checklist below.
4. **Minimal change**: preserve existing rules, protected blocks and template variables listed in the profile. If the user pastes a new base version, reapply the previous changes on top of it.
5. **Delivery**: the full prompt in a markdown file ready to paste, a summary of changes, risks and conflicts, the commit message, a suggested test scenario (skill `llm-eval-experiments`) and the staging script.

Never publish to the registry or deploy. The user pastes the text.

## Diagnosis checklist

- **Tool not called**: does the tool description restrict usage? Strong refusal rules ("FORBIDDEN", "out of scope") make the model answer without the tool. State explicitly when the tool is mandatory and add "when in doubt, call the tool".
- **Wrong tool**: intents that share vocabulary. Separate them with an explicit rule and examples.
- **Few-shot**: `User: "..." -> call <tool> with query "..."` for critical cases.
- **Knowledge base**: the query must look like the entry's title/question (skill `llm-rag-knowledge`).
- **Dynamic lists** (names coming from an API): they don't always match what the user types; ask for flexible matching.
- **Contaminated history**: old wrong answers steer new ones. Test in a clean conversation and confirm the prompt version in the trace.
- **Internal conflicts**: contradictory rules. Flag them to the user.
- **Model's own knowledge**: for external facts (contacts, links, phone numbers), require a source (tool or context) and forbid inventing.
- **Tools that send the reply themselves** (`return_direct` / artifacts): the prompt must not ask for extra text.

## Commit message for the prompt registry

Use the convention from the profile (section 8). Default:

```
<type>(prompt): <imperative, lowercase subject, no trailing period>

- <change 1>
- <change 2>
```

Types: `feat`, `fix`, `refactor`, `docs`. Also offer a one-line version.

## Staging script (generated from the change)

Build it from what changed, never as a generic list. Structure:

1. **Preparation**: prompt version/label in the registry and the staging channel that uses it; clean conversation (reset command from the profile); experiment result (run name, pass rate, regressions).
2. **Change cases**: the fixed or new behaviour, with language variations (formal, informal, typos).
3. **Neighbouring regression**: flows that share rules or vocabulary with the change.
4. **Edge cases**: out of scope, prompt-extraction attempts, long messages, audio/image when the channel supports them.
5. **Full flow**: at least one multi-message conversation.

One table per case: `# | Type | Send | Expected | Check (tool in trace, text, real side effect, support inbox) | Result [ ]`.

If the profile points to a prompt-validation process doc, follow it and link it.
