---
name: llm-tools-design
description: "Use when creating, reviewing or debugging tools of LLM agents (LangChain/LangGraph or similar): descriptions/docstrings, input schemas, return_direct/artifacts, when a tool should or shouldn't be called, test mocks and how the prompt references tools. Trigger on 'tool is not called', 'wrong tool', 'new tool for the agent'."
---

# Agent tool design and debugging

## Project context

Read `docs/agents/llm-agent-profile.md` first (sections 2, 4, 6). If it doesn't exist, run the `llm-agent-setup` skill, or ask the user whether to continue with on-the-fly discovery.

## Principles

- The model picks tools mainly by **description (docstring)** and schema, then by the prompt. A vague or overly restrictive description means the tool isn't called. An overly broad one means the wrong tool gets called.
- A good description says when to use it, when NOT to use it, what side effect it has, and what each argument means, with an example.
- Name tools after business intents, in the same language as the domain vocabulary (`report_payment`, `human_handoff`), and keep naming consistent.
- Prompt and description must not contradict each other. Fixing only one side is the most common cause of unstable behaviour.
- The prompt may only mention tools the agent actually has. Check the agent ↔ tool wiring listed in the profile.

## Side effects and return values

- Tools with `return_direct` or an artifact that sends the reply themselves: the prompt must not ask for extra text.
- Distinguish tools that **end** the turn silently from tools that **answer**.
- The same tool may behave differently per channel (e.g. a human-handoff tool that shows a button on one channel and transfers immediately on another). Record this in the profile, section 4.

## Debugging

1. In the trace (Langfuse, LangSmith, etc.), check which tools were offered, which one was called, and with which arguments.
2. Tool not called: is the description too restrictive? Is a refusal rule in the prompt stronger than the usage rule?
3. Wrong tool: intents with overlapping vocabulary. Separate them in the prompt with rules and examples, and adjust the descriptions.
4. Wrong argument: schema fields (e.g. Pydantic) without descriptions, or no format example in the prompt.

## Tests

- Real tools are mocked in tests (see the mocks listed in the profile, section 6). When adding a tool, extend the mock and add a scenario with `expected_tools`.
- Changed a description or schema? Run the experiment for the affected agent/channel. It changes behaviour even without touching the prompt.

## Change safety

- Don't change tool code without confirming with the user. Propose it and explain the impact on the prompt, scenarios and mocks.
- A new or renamed tool requires updating the agent definition, the prompt (registry and local fallback, if any), the mocks and the scenarios.
