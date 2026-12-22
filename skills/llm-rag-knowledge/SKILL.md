---
name: llm-rag-knowledge
description: "Use for knowledge bases and RAG in LLM agents (vector search, Qdrant/Chroma/PGVector, FAQs): why search doesn't find the right entry, how the agent should phrase queries, indexing/sync, chunking, k, content lost at indexing, hallucinated external facts. Trigger on 'FAQ not found', 'RAG', 'vector search', 'knowledge base tool'."
---

# RAG and knowledge base

## Project context

Read `docs/agents/llm-agent-profile.md` first (section 5: content source, vector store, sync job, indexed document format, indexing transformations, retrieval tool, `k`, special documents). If it doesn't exist, run the `llm-agent-setup` skill, or ask the user whether to continue with on-the-fly discovery. Always confirm the pipeline in code before stating how it works.

## Diagnosing poor retrieval

1. Is the entry **published** and **synced**? Check the sync job, its last run, and incremental keys such as `updated_at`.
2. Does the agent's query look like the entry's **title/question**? Adjust the prompt or tool description so the agent phrases queries that way, with examples. Special documents (e.g. a contacts list) often need a fixed query pattern. Record it in the profile.
3. A long entry with many items dilutes similarity. Prefer one entry per topic, or short items.
4. Information lost at indexing (stripped links, collapsed newlines, truncated chunks): rewrite the entry so it doesn't depend on it, or propose an indexing change.
5. Small `k` with similar entries: the right one can fall outside the top-k. Differentiate the titles.
6. The model answered without calling the retrieval tool: see skills `llm-tools-design` and `llm-prompt-change` (mandatory tool, "when in doubt, call it").
7. The model filled in data that didn't come from retrieval (phone, website): require a source, forbid inventing, and define an explicit "not found" answer.

## Changing the knowledge base

- Entry content is business data (CMS/backoffice), not code. Guide the user to edit it there and force a sync.
- Indexing changes (chunking, `k`, cleanup, embedding model) are code changes. Propose them and confirm before applying.
- Validation: scenarios with `expected_tools=[<retrieval tool>]` (see `llm-eval-experiments`). If experiments use a mocked vector store, they validate the decision to search, not retrieval quality. Test real retrieval in staging.

## Evaluating retrieval

- For each critical question, record the generated query, the expected entry and its rank. If the entry isn't in the top-k, the problem is the query or the indexing, not the answer prompt.
