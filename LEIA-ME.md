# CODE (coded-V1) — pacote para Windows

Este pacote contém **o CODE completo e já rebrandado**, não o OpenCode comum:

- `coded.exe` — binário Windows (OpenCode 2.4.2) com o rebrand CODE aplicado nos bytes:
  `OpenCode` → `Coded-V1`, frases de upgrade/login e o logo em bytecode.
- `config/` — `agents/`, `commands/`, `skills/`, `plugins/`, `opencode.jsonc`, `cli.json`,
  instruções de pentest, memória compartilhada (sem transcrições).
- `share-coded/` — `VERSION`, `rebrand.py` e testes.
- `local-bin/` — scripts `coded-*` do Linux (referência).
- `install-coded.ps1` — instalador **offline** (não baixa nada da internet).

**Não contém** (de propósito): `.coded-token`, `.coded-auth`, `.coded-dev-license.json`,
`coded-pay.env`, `coded-pay-user.json`, `payments.db`, transcrições de sessão, chaves
`.pem`/`.key` e arquivos `.env`.

> O binário Linux `~/.opencode/bin/opencode` não serve no Windows. Por isso o pacote traz
> um `coded.exe` já convertido/rebrandado para Windows. **Nenhum comando `opencode` é
> instalado** — só `coded`.

## Como instalar no Windows

1. Copie `coded-windows-package.zip` para o Windows (USB, rede, nuvem — você escolhe).
2. Extraia o ZIP, por exemplo para `C:\Users\SeuUsuario\Downloads\coded-windows`.
3. Abra o PowerShell dentro dessa pasta e rode:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-coded.ps1
```

Não precisa de administrador: tudo vai para o perfil do usuário. Não precisa de internet.

### Opções

| Comando | Efeito |
| --- | --- |
| `.\install-coded.ps1` | Instala no perfil do usuário. |
| `.\install-coded.ps1 -InstallDir D:\ferramentas\coded` | Muda o diretório do binário. |
| `.\install-coded.ps1 -ConfigDir D:\config\opencode` | Muda o diretório de configuração. |

## O que o instalador faz

1. Copia `coded.exe` para `%USERPROFILE%\.opencode\bin\` (backup do anterior com timestamp).
2. Faz backup da configuração anterior como `.config\opencode.bak-<timestamp>` e copia a nova.
3. Troca os caminhos `/home/gabriel-137` por `%USERPROFILE%` em `opencode.jsonc`, `cli.json`,
   plugins e comandos — para os plugins `shared-memory`, `coded-guard`, `settings-hub` e
   `title-brand` funcionarem no Windows.
4. Desativa o plugin `pet-lifecycle` e o pet em `opencode.jsonc` (o pet usa X11/`python3`, é Linux-only).
5. Cria `%USERPROFILE%\.opencode\bin\coded.cmd`, apontando para `coded.exe`, e grava a versão
   do CODE em `%USERPROFILE%\.local\share\coded\VERSION`.
6. Adiciona o diretório ao PATH do usuário (sem ADMIN).

Se existir um `opencode.exe` de uma instalação anterior, o instalador **avisa e não apaga**
(remoção exigiria confirmação explícita).

## Depois de instalar

```powershell
coded --version     # CODE v0.1.2
coded.exe --version # versão do motor por baixo (2.4.2)
coded auth login    # configurar provedor — segredos NÃO vieram no pacote
```

Abra um **terminal novo** para o PATH atualizar.

## Observações

- Reaplicar o rebrand altera bytes do executável e invalida a assinatura digital. O Windows
  SmartScreen pode avisar na primeira execução — o arquivo é o seu próprio CODE.
- Os scripts em `.local\bin\coded-*` são Bash e precisam de Git Bash/WSL. O comando principal
  `coded` funciona normalmente no `cmd` e no PowerShell via `coded.cmd`.
- O `coded.exe` incluído é **windows-x64**. Para outra arquitetura, gere outro no Linux:

```bash
bash ~/coded-windows/fetch-windows-coded.sh windows-arm64 2.4.2
bash ~/coded-windows/fetch-windows-coded.sh windows-x64-baseline 2.4.2
bash ~/coded-windows/build.sh
```

## Gerar/atualizar o pacote no Linux

```bash
# 1) (re)baixa e rebrand o binário Windows -> ~/coded-windows/coded.exe
bash ~/coded-windows/fetch-windows-coded.sh

# 2) gera o ZIP com a configuração atual da máquina
bash ~/coded-windows/build.sh
# saída: ~/coded-windows/coded-windows-package.zip (+ .sha256 e MANIFEST.sha256 interno)
```
