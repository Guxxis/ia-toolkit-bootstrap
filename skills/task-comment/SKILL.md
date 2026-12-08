---
name: task-comment
description: Formato padrão, gate de aprovação e transições de status para comentários em tasks do DOPS conduzidas pelo agente executor-de-tasks. Única via de comentário das skills task-start, task-hold e task-close. Move o card para Em Progresso quando a investigação começa ou é retomada. Use quando precisar registrar andamento de uma task no card, ou quando o usuário pedir "comenta na task", "registra isso no card", "atualiza a DOPS-XXX".
---

# Task Comment

Padroniza todo comentário em card de task, para que qualquer pessoa (ou uma
sessão nova do agente) leia o card e saiba em que pé a task está.

## Formato

```
[Task] Fase: <Início | Checkpoint | Pendente | Encerramento>
Data: YYYY-MM-DD HH:MM

Resumo
<2-4 linhas: o que foi feito/descoberto>

Evidências
- <saída de comando, métrica, log — curto, só o que sustenta o resumo>

Decisões
- <o que foi decidido e por quê; "nenhuma" se não houver>

Próximos passos
- <próxima ação concreta e quem executa>

Pendências
- <o que depende de alguém/algo; "nenhuma" se não houver>
```

- Nunca `**negrito**` — corrompe no round-trip markdown↔wiki do MCP. Títulos
  de seção em linha própria, listas com `-`, evidência em bloco de três
  crases.
- Evidência é trecho curto; saída longa, resuma e cite o comando.
- Seção vazia fica "nenhuma", não some — o formato fixo permite retomar.
- Nunca IP interno, senha, token ou conteúdo de `.env`.
- Fase Início leva o plano aprovado (tabela do `task-start`).

## Gate de aprovação

Mostre o rascunho completo e só poste depois de "ok"/"pode postar"
explícito. Silêncio ou mudança de assunto não é aprovação; pedido de ajuste
→ mostre o rascunho de novo. Comentário em issue fora do DOPS (original de
espelho) segue o mesmo gate.

## Transição de início (sem perguntar)

No momento em que a investigação da task começa ou é retomada:

- A fazer → Em Progresso: transição `3` (Start work).
- Pendente → Em Progresso: transição `9` (Retornando Progresso).
- Validação → Em Progresso: transição `6` (Refactor) — só quando o usuário
  pedir para retrabalhar uma task já entregue.

Já em Em Progresso, nada a fazer. Se o modo automático negar a transição,
avise e não insista. Na dúvida, `executeRead listJiraIssueTransitions`.

## Postagem

`mcp__claude_ai_Atlassian_MCP__addOrEditJiraIssueComment` (sem `commentId`,
`cloudId: "idealtrends.atlassian.net"`); transições com
`transitionJiraIssue` pelo id. Se os conectores Atlassian estiverem fora,
fallback REST v2 com o token em `~/.config/jira-token` (`curl -K -`) — liste
os comentários antes de repostar para não duplicar.
