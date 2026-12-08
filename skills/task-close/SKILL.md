---
name: task-close
description: Encerra a execução de uma task do DOPS — comentário final com o resumo no card (e na issue original quando o card é espelho), commit e push de alteração pendente em repo com confirmação, e card movido para Validação (nunca para Concluído). Fase final do agente executor-de-tasks. Use quando o usuário disser "task entregue", "fecha a DOPS-XXX", "encerra essa task", "manda pra validação". Não gera documento — .md, artefato ou Drive só se o usuário pedir. Não é postmortem de incidente (isso é incident-postmortem).
---

# Task Close

## Passo 1: Pendências de repositório

Para cada repo tocado na task, `git status` e `git diff`. Havendo alteração
sem commit: mostre a diff, proponha a mensagem de commit e a branch
(`feature/`, `bugfix/`, `hotfix/`, `release/` + chave da task — nunca
`main`/`develop`) e só faça commit e push depois da confirmação do usuário.
Nunca merge nem force-push. Se o shell não tiver acesso SSH ao GitHub,
entregue o comando de push para o usuário rodar.

Fix ao vivo em infra mantida por IaC que ainda não foi portado: pergunte se
porta agora ou fica como pendência no comentário (não vale para legado sem
suporte nem registros da UI).

## Passo 2: Comentário final

Via `task-comment`, fase `Encerramento`, a partir dos comentários do card e
do contexto da sessão:

- Resumo de 2-4 linhas: o que foi feito e o resultado validado.
- Evidências da validação final.
- Commits/branches/PRs, quando houver.
- Pendências que ficaram (com responsável) ou "nenhuma".

Espelho:

- Título `[<CHAVE>] ...` (issue original em outro projeto do Jira):
  comentário também na original, versão curta voltada ao solicitante
  (resultado e o que muda para ele), sem detalhe interno. Mesmo gate.
- Título `[GLPI #<id>]`/`[GLPI-<id>]`: entregue o texto do comentário pronto
  para o usuário colar no chamado — não há escrita no GLPI.

Poste só com o "ok" de cada rascunho.

## Passo 3: Status

Depois dos comentários postados, pelo id:

- Em Progresso → Validação: transição `4`.
- Pendente → primeiro `9` (Em Progresso), depois `4`.
- A fazer → primeiro `3`, depois `4`.

Nunca para Concluído — aprovar é do usuário. Task que ainda depende de
acompanhamento (ex. monitorar 7 dias) não está entregue: use `task-hold`.

## Documento

Só gere `.md`, artefato ou arquivo no Drive se o usuário pedir.
