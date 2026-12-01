# ia-toolkit-bootstrap

Infraestrutura como código para o agente de IA. Versiona comportamentos (CLAUDE.md, RTK, skills, configs MCP, settings) para padronizar o uso do Claude Code em qualquer WSL — sem depender de reconstruir tudo na mão depois de um reset.

> Veja [`docs/CURRENT-SETUP.md`](docs/CURRENT-SETUP.md) para o mapeamento completo entre "o que está configurado hoje" e "o que este repo versiona", incluindo o que fica de fora de propósito (segredos, permissões acumuladas, memória) e o checklist de reconfiguração pós-reset.

## Instalação em novo WSL

```bash
git clone <repo-url> ~/workspace/repos/ia-toolkit-bootstrap
OBSIDIAN_API_KEY=xxx JIRA_URL=... JIRA_USERNAME=... JIRA_API_TOKEN=... \
  ansible-playbook ~/workspace/repos/ia-toolkit-bootstrap/playbook.yml
source ~/.bashrc   # ou ~/.zshrc
```

O `playbook.yml` aplica as regras e o `settings.json` do trabalho em `~/.claude/` (mesclando, sem apagar o resto), symlinka as skills para `~/.claude/skills/`, copia os agents e registra os MCPs do trabalho (Obsidian, Jira) lendo as credenciais de variáveis de ambiente — nenhum segredo fica hardcoded no repo. As variáveis de MCP são opcionais; omita as que não usar (a tarefa correspondente é pulada).

## Estrutura

```
ia-toolkit-bootstrap/
├── playbook.yml                  # bootstrap (Ansible) — aplica configs do trabalho, registra MCPs
├── aliases.sh                   # aliases de terminal (sourced pelo .bashrc/.zshrc)
├── claude-md/
│   └── workspace-CLAUDE.md       # CLAUDE.md do diretório de trabalho principal (Obsidian + Jira)
├── prompts/                      # personas para colar manualmente no início de uma sessão
│   ├── devops_senior.md
│   └── sdd_expert.md
├── skills/                       # skills autorais (SKILL.md), symlinked para ~/.claude/skills/
│   ├── daily-brief/
│   ├── diagnostic-creator/
│   ├── email-rules-suggest/
│   ├── email-triage/
│   ├── glpi-radar/
│   ├── infra-planner/
│   ├── jira-radar/               # só órfãos → espelho (automático)
│   ├── jira-saude/               # estagnados + espelhos a fechar (leitura)
│   ├── jira-sprint/              # montagem da sprint (com aprovação)
│   └── jira-ticket-creator/
├── agents/                       # subagentes (.md único) → ~/.claude/agents/*.md via playbook (copy, exceto README.md) — ver agents/README.md
├── cron/
│   └── run-agent.sh              # roda um agente headless (crontab instalado pelo playbook, logs em ~/workspace/temp/cron/)
├── rules/                        # → ~/.claude/rules/*.md (regras globais adicionais)
│   ├── execution-caution.md
│   ├── code-and-config-style.md
│   ├── obsidian-vault.md
│   └── collaboration-preferences.md
├── mcp/
│   └── config.template.json     # template dos MCPs (obsidian, jira, context7), com placeholders — context7 é registrado pelo wsl-ansible-bootstrap
├── settings/
│   ├── claude-settings.json     # chaves do trabalho mescladas em ~/.claude/settings.json (hooks Stop/Notification, skillOverrides)
│   └── session-notify.sh        # → ~/.claude/session-notify.sh
├── docs/
│   └── CURRENT-SETUP.md         # snapshot da config real + checklist de reconfiguração
└── .logs/
    └── sessions.log             # (se o hook Stop de log estiver ativo no seu settings.json)
```

## Aliases

| Alias       | Ação                                          |
|-------------|------------------------------------------------|
| `toolkit`   | navega para `~/workspace/repos/ia-toolkit-bootstrap` |
| `tk-devops` | exibe persona DevOps Senior                    |
| `tk-sdd`    | exibe persona SDD Expert                       |
| `tk-list`   | lista prompts disponíveis                      |
| `tk-update` | `git pull` no toolkit                          |
| `tk-log`    | monitora log de sessões em tempo real          |
| `tk-setup`  | re-executa o script de configuração            |

Aliases globais (`c`, `gmount`, `ll`...) e o PATH ficam no `~/.config/wsl-bootstrap/env.sh`, gerenciado pelo wsl-ansible-bootstrap.

## RTK (Rust Token Killer)

Proxy de CLI que compacta a saída de comandos antes de chegar no contexto do modelo (git, grep, find, ls, etc.), acionado via hook `PreToolUse` em `settings.json`. Instalado e configurado (binário, `RTK.md`, hook) pela role `ai-setup` do [wsl-ansible-bootstrap](https://github.com/Guxxis/wsl-ansible-bootstrap), junto com statusline, ponytail, Context7 e Playwright — configs globais que valem também fora do trabalho.

## Adicionar nova skill

1. Crie a pasta em `skills/nome-da-skill/SKILL.md` seguindo o formato de skill do Claude Code (com `references/` se precisar de arquivos auxiliares)
2. Rode `tk-setup` para criar o symlink automaticamente em `~/.claude/skills/`
3. Faça commit e push para manter versionado

Skills de terceiros/oficiais (`skill-creator`, `openspec-*`, `context7-mcp`) e plugins de marketplace (`ponytail`) **não** entram aqui — são reinstaláveis, não autorais. Ver `docs/CURRENT-SETUP.md` §3.

## Adicionar novo agent

Ver `agents/README.md` para a convenção de arquivo e os agents ativos (`agente-backoffice`, `agente-consultor`, `analista-de-incidentes`). A task de cópia para `~/.claude/agents/` já existe no playbook e cobre qualquer `agents/*.md` novo automaticamente (exceto `agents/README.md`) — basta soltar o arquivo e rodar `tk-setup`.

## Ativar uma persona

Copie o conteúdo de `prompts/` e use como contexto inicial da sessão, ou referencie diretamente no `CLAUDE.md` do seu projeto.
