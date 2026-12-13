<p align="center">
  <img src="docs/code-banner.png" alt="CODE v0.1.2" width="900">
</p>

# CODE para Windows (coded-V1)

[![License](https://img.shields.io/github/license/gabriel04112013gg-tech/coded-V1-windows)](https://github.com/gabriel04112013gg-tech/coded-V1-windows/blob/main/LICENSE)
[![Branch: main](https://img.shields.io/badge/branch-main-blue)](https://github.com/gabriel04112013gg-tech/coded-V1-windows/tree/main)
[![Commits](https://img.shields.io/github/commit-activity/t/gabriel04112013gg-tech/coded-V1-windows)](https://github.com/gabriel04112013gg-tech/coded-V1-windows/commits/main)
[![Pull Requests](https://img.shields.io/github/issues-pr/gabriel04112013gg-tech/coded-V1-windows)](https://github.com/gabriel04112013gg-tech/coded-V1-windows/pulls)

**CODE** é um MOD do [OpenCode](https://opencode.ai): o mesmo agente de código, com identidade própria, agentes, comandos, plugins, tema, trava de propriedade e preservação automática. Esta é a **edição Windows**: o binário é o `coded.exe` (OpenCode 2.4.2 rebrandado) e o comando se chama `coded` — nenhum `opencode` é instalado.

- **Desenvolvedor:** Gabriel
- **Template/base:** OpenCode
- **Versão:** ver `VERSION` (atual: `0.1.2`)

> ⚠️ **O binário `coded.exe` NÃO está neste repositório.** Ele é grande (~278 MB) e é baixado/gerado por `fetch-windows-coded.sh` e `build.sh`, ou obtido no pacote `coded-windows-package.zip` de uma Release. O instalador `install-coded.ps1` instala o pacote já gerado.

## Interface do CODE

Captura real do TUI executando `~/.local/bin/coded` — logo rebrandado, sessão ativa, prompt e agente padrão:

![Interface do CODE](docs/coded-interface-tui.png)

## Modos e arquitetura

O **OpenCode** é o motor; o **CODE** é a camada de identidade, modos, trava e preservação adicionada sobre ele. Detalhes em [MODOS.md](MODOS.md).

### O que vem no OpenCode (nativo)

| Recurso | Função |
|---|---|
| **build** | Agente padrão, acesso total para desenvolver |
| **plan** | Somente leitura — analisa sem editar |
| **general** | Subagente para buscas e tarefas múltiplas |
| **CLI/TUI/Desktop/Web** | Interfaces; `Tab` troca de agente |
| **Providers / MCP / skills / themes** | Modelos, ferramentas e personalização |
| **Permissões e sessões** | `ask`/`allow`, worktrees, Code Mode, subagents |

### O que adicionamos no CODE

| Camada | O que é |
|---|---|
| **Rebrand** | `OpenCode → Coded-V1` no bytecode e logo base64 |
| **Wrapper `coded`** | Saudação, preservação e execução do binário |
| **`coded-preserve`** | Reaplica o CODE após cada atualização do OpenCode |
| **`coded-update`** | Rebrand/versão com backup e verificação |
| **`coded-unlock`** | Trava de propriedade com token local |
| **`coded-id` / `coded-data`** | Sala multiplayer e export/import com filtro anti-segredos |
| **`coded-guard`** | Protege arquivos do CODE; `/update` é isento |
| **Agents, commands, plugins, tema e pets** | Camada de modos e identidade do CODE |
| **Removido** | CODED Pay, webhook, banco, licença paga e checkout |

### Modos nesta edição

- **Agents (26):** `automacao`, `autopilot`, `code`, `code-auditor`, `conselho`, `conselho-beam`, `conselho-big-pickle`, `conselho-deepseek`, `conselho-flint`, `conselho-hy4`, `conselho-iceman`, `conselho-mimo`, `conselho-nemotron-lightning`, `conselho-nemotron-vl`, `conselho-seaglass`, `conselho-tidepool`, `infra-pentester`, `llm-redteam`, `pensativo`, `pentester`, `pet-coded`, `recon`, `report-writer`, `update`, `voz`, `web-hunter`
- **Commands (15):** `/audit`, `/automacao`, `/code`, `/conselho`, `/hunt`, `/pensativo`, `/pet-off`, `/pet-on`, `/recon`, `/report`, `/room`, `/scope`, `/update`, `/validate`, `/voz`
- **Plugins:** `coded-guard`, `pet-lifecycle`, `settings-hub`, `shared-memory`, `title-brand`
- **Padrão:** `pentester`

### `coded-unlock` — trava de autoria

- O `install.sh` gera o token (modo `600`) e o guarda **só na máquina** — nunca entra no repositório.
- `coded-unlock <token>` libera alterações; `coded-unlock lock` revoga.
- `/update` é **isento**; o agente `update` ativo exige token.
- É trava de **dono/desenvolvedor local**, não verificação online: quem tem o token local desbloqueia.
- Apoio é apenas por PIX (Gmail).


## O que este repositório inclui

| Caminho | Conteúdo |
|---|---|
| `install-coded.ps1` | Instalador Windows (offline): copia `coded.exe`, configuração e scripts para o perfil do usuário, ajusta caminhos e cria `coded.cmd`. |
| `build.sh` | Gera `coded-windows-package.zip` a partir da instalação local no Linux (com manifesto SHA-256). |
| `fetch-windows-coded.sh` | Baixa o CLI Windows do OpenCode no npm e aplica o rebrand CODE, produzindo `coded.exe`. |
| `LEIA-ME.md` | Instruções originais do pacote Windows. |
| `config/opencode/` | `agents/`, `commands/`, `plugins/` (`coded-guard`, `settings-hub`, `title-brand`, `shared-memory`, `modes-menu`), `skills/`, `themes/` e `opencode.jsonc`. |
| `bin/` | wrappers e utilitários `coded-*` (referência; em Windows o comando é `coded.cmd`, alguns exigem Git Bash/WSL). |
| `share/` | `coded/rebrand.py`, ícones, atalhos `.desktop` e units systemd (referência Linux). |
| `scripts/`, `docs/` | script de empacotamento e documentação de referência. |
| `VERSION`, `.gitignore` | versão do CODE e regras de exclusão de segredos/artefatos. |

## Instalação no Windows

1. Obtenha o pacote: gere o ZIP no Linux (`fetch-windows-coded.sh` + `build.sh`) ou baixe `coded-windows-package.zip` de uma Release, e extraia para uma pasta (ex.: `C:\Users\SeuUsuario\Downloads\coded-windows`). O pacote traz `coded.exe`, `config\`, `share-coded\`, `local-bin\`, `install-coded.ps1` e `LEIA-ME.md`.
2. Abra o **PowerShell** dentro dessa pasta e libere a execução de scripts para o usuário atual:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

3. Rode o instalador:

```powershell
.\install-coded.ps1
```

Ou, em uma linha, sem alterar a política permanentemente:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-coded.ps1
```

Não precisa de administrador: tudo vai para `%USERPROFILE%`. O instalador faz backup da configuração e do binário anterior, reescreve os caminhos do Linux para o home do Windows, desativa o pet (Linux-only) e adiciona a pasta ao PATH do usuário. Abra um **terminal novo** depois.

Opções:

```powershell
.\install-coded.ps1 -InstallDir D:\ferramentas\coded
.\install-coded.ps1 -ConfigDir D:\config\opencode
```

Depois de instalar:

```powershell
coded --version       # CODE v0.1.2
coded.exe --version   # versão do motor (2.4.2)
coded auth login      # configurar provedor — credenciais não vêm no pacote
```

> O rebrand altera bytes do executável e invalida a assinatura digital. O SmartScreen pode avisar na primeira execução — é o seu próprio CODE.

## Atualização automática (`coded-preserve`)

O mecanismo de preservação é o `bin/coded-preserve`: a cada execução do `coded` ele compara a versão do binário com a registrada e, se houve troca (ou se o rebrand está ausente), faz backup do binário novo, reaplica o rebrand e restaura os arquivos do CODE a partir do pacote local. Idempotente: sem mudança, não faz nada.

```bash
 coded-preserve --check    # 0 = OK; 10 = atualização pendente; 11 = rebrand ausente
 coded-preserve --force    # reaplica mesmo sem troca de versão
```

No Windows esse fluxo é feito pelo instalador: para atualizar, gere um pacote novo no Linux e rode `.\install-coded.ps1` novamente — ele guarda o anterior com timestamp e reaplica a configuração já adaptada ao Windows. O `coded-preserve` e os demais scripts `coded-*` em `bin/` funcionam via **Git Bash/WSL** para um layout Linux; no `cmd`/PowerShell use `coded.cmd`.

## Segurança

- `coded-guard` exige `coded-unlock <token>` para alterar arquivos do CODE fora do comando `/update` (permissões `shell`/`edit` em `ask`).
- Nenhum segredo é versionado: `.coded-token`, `.coded-auth`, `.coded-dev-license.json`, `CODE-TOKEN.txt`, `service.json`, `.env`, `*.db`, `memory/`, `pentest/`, `hydra.restore` ficam de fora.
- Não há servidor de pagamentos, webhook, banco de dados, licença paga ou checkout: **CODED Pay foi removido**. Apoio apenas por PIX (Gmail):

```text
gabriel04112013gg@gmail.com
```

Créditos: Gabriel (desenvolvedor) · OpenCode (template e motor original).
