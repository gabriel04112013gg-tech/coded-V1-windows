<#
.SYNOPSIS
    Instala o CODE (coded-V1) em um Windows nativo — modo offline.

.DESCRIPTION
    O pacote ja contem 'coded.exe': binario Windows do OpenCode 2.4.2 com o
    rebrand CODE aplicado (strings e logo). Este instalador NAO baixa nada da
    internet, NAO instala o comando 'opencode' e NAO cria atalhos OpenCode.

    Etapas:
      1. Copia coded.exe para %USERPROFILE%\.opencode\bin (com backup).
      2. Copia a configuracao (agents, commands, skills, plugins, ...).
      3. Ajusta os caminhos absolutos do Linux para o home do Windows.
      4. Cria o comando 'coded' (coded.cmd) e grava a versao do CODE.
      5. Adiciona o diretorio ao PATH do usuario.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\install-coded.ps1

.NOTES
    Segredos (.coded-token, .coded-auth, coded-pay.env, payments.db, ...) NAO
    estao neste pacote. Depois de instalar, rode 'coded auth login'.
#>
param(
    [string]$InstallDir = "",
    [string]$ConfigDir = ""
)

$ErrorActionPreference = "Stop"

function Write-Step($msg) { Write-Host ""; Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    [OK] $msg" -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host "    [AVISO] $msg" -ForegroundColor Yellow }

# Substitui o placeholder {{CODE_HOME}} deixado pelo build.sh pelo home do Windows.
function Rewrite-CodeHome {
    param([string]$Dir, [string]$HomeWin)
    if (-not (Test-Path -LiteralPath $Dir)) { return }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $changed = 0
    Get-ChildItem -LiteralPath $Dir -Recurse -File |
        Where-Object { $_.Extension -in @(".ts", ".js", ".json", ".jsonc", ".md", ".txt", ".py", ".sh", ".cmd") } |
        ForEach-Object {
            $text = [IO.File]::ReadAllText($_.FullName)
            if ($text.Contains("{{CODE_HOME}}")) {
                [IO.File]::WriteAllText($_.FullName, $text.Replace("{{CODE_HOME}}", $HomeWin), $utf8)
                $changed++
            }
        }
    return $changed
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

try {
    Write-Step "Verificando ambiente e pacote"
    if ([Environment]::OSVersion.Platform -ne "Win32NT") {
        throw "Este instalador e somente para Windows nativo."
    }
    $src = $PSScriptRoot
    if ([string]::IsNullOrWhiteSpace($src)) {
        throw "Execute o instalador a partir do arquivo .ps1 extraido do pacote."
    }
    $codedSrc = Join-Path $src "coded.exe"
    foreach ($needed in @("coded.exe", "config\opencode.jsonc", "share-coded\VERSION", "install-coded.ps1")) {
        if (-not (Test-Path -LiteralPath (Join-Path $src $needed))) {
            throw "Pacote incompleto: falta '$needed'. Extraia o ZIP inteiro antes de instalar."
        }
    }
    if ((Get-Item -LiteralPath $codedSrc).Length -lt 100MB) {
        throw "coded.exe esta suspeitosamente pequeno; refaca o pacote no Linux."
    }
    if (Get-Process -Name "coded" -ErrorAction SilentlyContinue) {
        throw "O CODE esta em execucao. Feche-o antes de instalar/atualizar."
    }
    Write-Ok " Windows nativo, pacote completo e valido, nenhum processo coded ativo"
    Write-Ok " Instalando APENAS o CODE (coded.exe). Nenhum 'opencode' sera criado."

    if ([string]::IsNullOrWhiteSpace($InstallDir)) { $InstallDir = Join-Path $env:USERPROFILE ".opencode\bin" }
    if ([string]::IsNullOrWhiteSpace($ConfigDir)) {
        if ($env:OPENCODE_CONFIG_DIR) { $ConfigDir = $env:OPENCODE_CONFIG_DIR }
        else { $ConfigDir = Join-Path $env:USERPROFILE ".config\opencode" }
    }
    $shareDir = Join-Path $env:USERPROFILE ".local\share\coded"
    $linuxBin = Join-Path $env:USERPROFILE ".local\bin"
    $homeWin  = ($env:USERPROFILE -replace '\\', '/')
    Write-Ok " InstallDir = $InstallDir"
    Write-Ok " ConfigDir  = $ConfigDir"

    # --- 1. Binario CODE ----------------------------------------------------
    Write-Step "Instalando o binario CODE (sem download)"
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    $exe = Join-Path $InstallDir "coded.exe"
    if (Test-Path -LiteralPath $exe) {
        $oldExe = "$exe.bak-$stamp"
        Move-Item -LiteralPath $exe -Destination $oldExe
        Write-Ok " Backup do coded.exe anterior: $oldExe"
    }
    Copy-Item -LiteralPath $codedSrc -Destination $exe -Force
    Write-Ok " $exe"
    $oldOpen = Join-Path $InstallDir "opencode.exe"
    if (Test-Path -LiteralPath $oldOpen) {
        Write-Warn2 "Existe um opencode.exe anterior em $oldOpen; nao foi removido (sem confirmacao)."
    }

    # --- 2. Configuracao ----------------------------------------------------
    Write-Step "Instalando configuracao CODE"
    if (Test-Path -LiteralPath $ConfigDir) {
        $oldCfg = "$ConfigDir.bak-$stamp"
        Move-Item -LiteralPath $ConfigDir -Destination $oldCfg
        Write-Ok " Backup da configuracao anterior: $oldCfg"
    }
    New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
    Copy-Item -Path (Join-Path $src "config\*") -Destination $ConfigDir -Recurse -Force
    Write-Ok " $ConfigDir (agents, commands, skills, plugins, opencode.jsonc, ...)"

    Write-Step "Ajustando caminhos para o Windows"
    $n = Rewrite-CodeHome $ConfigDir $homeWin
    Write-Ok " $n arquivo(s) de configuracao com caminhos reescritos para $homeWin"

    # O pet de desktop e Linux-only (X11/python3). Desativa no Windows.
    $petPlugin = Join-Path $ConfigDir "plugins\pet-lifecycle\index.ts"
    if (Test-Path -LiteralPath $petPlugin) {
        Move-Item -LiteralPath $petPlugin -Destination "$petPlugin.disabled"
        Write-Ok " plugin pet-lifecycle desativado (Linux-only)"
    }
    $cfgFile = Join-Path $ConfigDir "opencode.jsonc"
    if (Test-Path -LiteralPath $cfgFile) {
        $cfgText = [IO.File]::ReadAllText($cfgFile)
        $cfgText = ($cfgText -split "`r?`n" | Where-Object { $_ -notmatch 'pet-lifecycle' }) -join "`n"
        $cfgText = [regex]::Replace($cfgText, '"enabled"\s*:\s*true', '"enabled": false', 1)
        [IO.File]::WriteAllText($cfgFile, $cfgText, (New-Object System.Text.UTF8Encoding($false)))
        Write-Ok " pet desativado em opencode.jsonc"
    }

    # --- 3. Scripts, VERSION e wrapper 'coded' ------------------------------
    Write-Step "Instalando codigo de apoio e o comando 'coded'"
    New-Item -ItemType Directory -Force -Path $shareDir | Out-Null
    Copy-Item -Path (Join-Path $src "share-coded\*") -Destination $shareDir -Recurse -Force
    New-Item -ItemType Directory -Force -Path $linuxBin | Out-Null
    if (Test-Path -LiteralPath (Join-Path $src "local-bin")) {
        Copy-Item -Path (Join-Path $src "local-bin\*") -Destination $linuxBin -Recurse -Force
    }
    $n += Rewrite-CodeHome $shareDir $homeWin
    $n += Rewrite-CodeHome $linuxBin $homeWin
    Write-Ok " $shareDir e $linuxBin ($n arquivo(s) no total com caminhos reescritos)"

    $cmdContent = @'
@echo off
setlocal
if /I "%~1"=="--version" goto vers
if /I "%~1"=="-v" goto vers
"%~dp0coded.exe" %*
exit /b %ERRORLEVEL__
:vers
set "VF=%USERPROFILE%\.local\share\coded\VERSION"
set "V="
if exist "%VF%" set /p V=<"%VF%"
if not defined V set "V=0.1.0"
echo CODE v%V%
exit /b 0
'@
    $cmdContent = $cmdContent.Replace("exit /b %ERRORLEVEL__", "exit /b %ERRORLEVEL%")
    [IO.File]::WriteAllText((Join-Path $InstallDir "coded.cmd"), $cmdContent, [Text.Encoding]::ASCII)
    Write-Ok " $InstallDir\coded.cmd (ponto para coded.exe)"

    # --- 4. PATH do usuario -------------------------------------------------
    Write-Step "Ajustando PATH do usuario"
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (-not $userPath) { $userPath = "" }
    if (($userPath -split ';') -notcontains $InstallDir) {
        $newPath = if ($userPath.TrimEnd(';')) { "$userPath;$InstallDir" } else { $InstallDir }
        [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
        Write-Ok " $InstallDir adicionado ao PATH (usuario)"
    } else {
        Write-Ok " $InstallDir ja estava no PATH"
    }
    $env:Path = "$InstallDir;$env:Path"

    # --- 5. Verificacao -----------------------------------------------------
    Write-Step "Verificacao"
    $codedCmd = Join-Path $InstallDir "coded.cmd"
    Write-Host "    > coded --version"
    & $codedCmd --version
    Write-Host "    > coded.exe --version"
    & $exe --version
    Write-Host ""
    Write-Host "Instalacao concluida." -ForegroundColor Green
    Write-Host "  - Abra um terminal NOVO para usar 'coded' pelo PATH."
    Write-Host "  - Nao foi instalado nenhum comando 'opencode'."
    Write-Host "  - Autentique seu provedor: coded auth login"
    Write-Host "  - Segredos nao vieram no pacote (token, .env, payments.db)."
    Write-Host "  - Para atualizar: gere um pacote novo no Linux e rode este instalador."
} catch {
    Write-Host ""
    Write-Host "FALHA: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
