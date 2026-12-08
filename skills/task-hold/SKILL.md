---
name: task-hold
description: Coloca uma task do DOPS em espera quando ela depende de fator externo — tempo de validação ou acompanhamento (ex. monitorar 7 dias), resposta de alguém, janela de terceiro — movendo para Pendente, gravando a Data limite de acompanhamento e comentando o que está sendo aguardado. Usada pelo agente executor-de-tasks. Use quando o usuário disser "deixa em espera até X", "aguardando retorno do fulano", "acompanhar até dia X", "põe pendente".
---

# Task Hold

## Passo 1: Definir a espera

Confirme com o usuário, em uma mensagem só, o que falta: o que está sendo
aguardado, de quem (só nomes que ele disser — não invente) e a data de
acompanhamento. Sem data informada, proponha uma (ex. D+7 para
monitoramento) e peça confirmação.

## Passo 2: Comentário de espera

Via `task-comment`, fase `Pendente`: o que foi feito até aqui, o que é
aguardado e de quem em Pendências, e o que fazer na retomada em Próximos
passos. Poste só com o "ok".

## Passo 3: Data limite e status (depois do ok do Passo 2)

1. Data de acompanhamento no campo Data limite: `editJiraIssue` com
   `{"duedate": "AAAA-MM-DD"}`.
2. Status, pelo id:
   - Em Progresso → Pendente: transição `8` (Aguardando Retorno).
   - Validação → primeiro `6` (Refactor, vai para Em Progresso), depois `8`.
   - A fazer → primeiro `3`, depois `8`.
   - Já Pendente: só atualize a Data limite.

Termine com: card, status final e Data limite gravada. A retomada (Pendente
→ Em Progresso, transição `9`) é feita pela `task-comment` quando a task
voltar a ser trabalhada.
