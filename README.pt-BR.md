# agent-skills

[![validate](https://github.com/henriquediasjr/agent-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/henriquediasjr/agent-skills/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[English](README.md) · **Português**

Agent Skills e um agente customizado para **engenharia de agentes LLM em produção**: mudanças de prompt, design de tools, RAG/base de conhecimento e avaliação com datasets e experiments.

Elas nasceram do dia a dia mantendo chatbots com tools (LangChain/LangGraph + Langfuse + busca vetorial). O conhecimento específico de cada projeto fica fora das skills: cada projeto ganha um **perfil** próprio, criado por uma skill de setup, e assim as mesmas skills funcionam em qualquer repositório.

## O que tem aqui

| Skill | Use quando |
|---|---|
| [`llm-agent-setup`](skills/llm-agent-setup/SKILL.md) | For integrar um repositório. Ela descobre prompts, tools, base de conhecimento, comandos de avaliação e convenções, e gera `docs/agents/llm-agent-profile.md`. |
| [`llm-prompt-change`](skills/llm-prompt-change/SKILL.md) | For corrigir ou alterar um system prompt. Cobre checklist de causa raiz, mudança mínima, mensagem de commit e roteiro de staging gerado a partir da mudança. |
| [`llm-tools-design`](skills/llm-tools-design/SKILL.md) | O agente não chama a tool, chama a errada, ou você precisa de uma tool nova: descrições, schemas, `return_direct`, mocks. |
| [`llm-rag-knowledge`](skills/llm-rag-knowledge/SKILL.md) | A busca vetorial não acha o item certo, há problemas de indexação/sincronização ou o modelo inventa dados externos. |
| [`llm-eval-experiments`](skills/llm-eval-experiments/SKILL.md) | For escrever cenários, subir datasets, rodar experiments e separar regressão de oscilação. |

| Agente | Papel |
|---|---|
| [`llm-agent-engineer`](agents/llm-agent-engineer.agent.md) | Orquestra as skills acima. Diagnostica (comportamento × causa × evidência), propõe a menor mudança, planeja a validação e nunca publica nem faz deploy sozinho. |

## Como funciona

```mermaid
flowchart LR
    U[Pedido: 'o bot não chama a tool'] --> A[llm-agent-engineer]
    A --> P{docs/agents/llm-agent-profile.md?}
    P -- não existe --> S[llm-agent-setup] --> P
    P -- existe --> D[Diagnóstico: prompt / tool / dados / histórico / integração]
    D --> PC[llm-prompt-change]
    D --> TD[llm-tools-design]
    D --> RK[llm-rag-knowledge]
    PC & TD & RK --> EV[llm-eval-experiments]
    EV --> OUT[Prompt pronto para colar + cenários + experiment + roteiro de staging + commit]
```

Princípios:

- **Skills genéricas, perfil específico.** As skills guardam a técnica. Caminhos, comandos, nomes de tools e armadilhas de cada repositório ficam no perfil daquele repositório ([template](skills/llm-agent-setup/profile-template.md)).
- **Evidência antes de editar.** Todo diagnóstico aponta uma linha do prompt, uma descrição de tool ou um trace.
- **Mudança mínima e validada.** Nenhuma mudança de prompt sai sem cenário, experiment e roteiro de staging.
- **Humano no controle.** O agente nunca publica prompts, faz deploy ou altera código de tools/indexação sem perguntar.

## Instalação

Requer um agente com suporte a [Agent Skills](https://agentskills.io) (`SKILL.md`), como GitHub Copilot CLI ou Claude Code.

```bash
git clone https://github.com/henriquediasjr/agent-skills.git
cd agent-skills
./scripts/install.sh --target copilot        # ou: claude | agents | all
```

Opções: `--link` cria symlinks em vez de copiar (atualiza com `git pull`), `--force` substitui o que já existe e guarda backup, `--no-agent` instala só as skills.

Também dá para usar a [CLI `skills`](https://github.com/vercel-labs/skills):

```bash
npx skills add henriquediasjr/agent-skills
```

## Setup por projeto

No repositório do seu agente LLM, peça:

> configure as llm skills para este projeto

A `llm-agent-setup` lê o código, pergunta só o que não encontrar e gera `docs/agents/llm-agent-profile.md`. Commite o arquivo para que o time e os agentes compartilhem o mesmo perfil. Depois é só pedir coisas como:

> O bot de SMS responde sobre acordos sem chamar `consultar_acordos`. Segue o trace: …

## Desenvolvimento

```bash
pip install pyyaml
python scripts/validate.py      # frontmatter, nomes e links relativos
shellcheck scripts/install.sh
```

O CI roda as mesmas verificações e um smoke test do instalador a cada push.

## Licença

[MIT](LICENSE)
