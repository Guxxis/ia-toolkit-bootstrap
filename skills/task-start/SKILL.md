---
name: task-start
description: Início de uma task do DOPS atribuída ao usuário — lista as tasks da sprint "Gonçalves - *" quando não há chave, lê o card com links e espelho, levanta o estado atual em leitura (atual × desejado) e propõe o plano de execução. Fase inicial do agente executor-de-tasks. Use quando o usuário disser "vamos pegar a DOPS-XXX", "começa a DOPS-XXX", "o que tenho pra fazer", "qual a próxima task". Não use para card de alerta Zabbix (isso é incident-triage) nem para criar card novo (isso é jira-ticket-creator).
---

# Task Start

Fase de início do agente `executor-de-tasks`. Só leitura — a única escrita
é a transição para Em Progresso e o comentário de início (`task-comment`).

## Passo 1: Escolher a task

Com chave informada, pule para o Passo 2. Sem chave:

```
assignee = currentUser() AND project = DOPS AND sprint in openSprints()
AND statusCategory != Done ORDER BY priority ASC, duedate ASC
```

Confirme que a sprint lida em `customfield_10010` começa com
`Gonçalves - ` (o board 827 tem sprints paralelas por pessoa). Liste chave,
título, status, prioridade e Data limite; destaque Pendente com Data limite
vencida ou hoje. O usuário escolhe.

## Passo 2: Ler o contexto

- Card com descrição, comentários, subtasks, `issuelinks` e Data limite
  (`view: "full"` para links).
- Espelho: título `[<CHAVE>] ...` → ler a issue original no Jira (link
  `Relates`); título `[GLPI #<id>]`/`[GLPI-<id>]` → chamado GLPI, o
  contexto está na descrição do card.
- Vault Obsidian (leitura) e memória: diagnósticos e achados anteriores do
  mesmo host/sistema.

## Passo 3: Estado atual em leitura

Investigue o que a task toca (servidor via jumphost, repo, Jira, Zabbix) só
em leitura. Antes de concluir de um teste contra domínio/host, confirme o IP
com `getent hosts`. Reporte em texto: o que está hoje × o que deveria estar.
Ao começar esta investigação, aplique a transição de início descrita em
`task-comment`.

## Passo 4: Propor o plano

Tabela, uma linha por etapa, na ordem:

| # | Etapa | Tipo (leitura/mudança/repo/comunicação) | Quem executa | Critério de validação |

Cada etapa é de nível único — sem subitens. Mudança em servidor tem sempre o
usuário como executor. Etapa de repo é "editar e mostrar a diff": commit e
push são um passo à parte, só depois que o usuário aprovar aquela diff —
aprovar o plano não aprova commit, e cada commit pede a sua aprovação.
Aponte riscos e dependências externas (candidatas a `task-hold`). Se o
achado for um incidente não mapeado, proponha a saída para
`jira-ticket-creator` (DOPS-207) em vez de planejar aqui.

Refine até o usuário aprovar. O plano aprovado vai no comentário
`[Task] Fase: Início` via `task-comment`.
