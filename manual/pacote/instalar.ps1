# Attack on Titan 3 - Tradução PT-BR - instalação manual
# RNR traduções e desenvolvimento
# Tradução de fãs, não oficial e gratuita, sem ligação com a KOEI TECMO GAMES.
# Só para a versão de PC (Steam). Leia "AVISOS LEGAIS.txt".
#
# Uso normal: dê dois cliques em INSTALAR.bat.
# Parâmetros (opcionais):
#   -Jogo "C:\pasta\do\jogo"   usa esta pasta em vez de procurar
#   -Steam "C:\pasta\da\Steam" procura a partir desta pasta da Steam
#   -Sim                       não pede confirmação da pasta encontrada
#   -Reparar                   refaz, sem perguntar, um arquivo estragado que tenha cópia de segurança válida
param(
    [string]$Jogo = '',
    [string]$Steam = '',
    [switch]$Sim,
    [switch]$Reparar
)

$ErrorActionPreference = 'Stop'
$AQUI = Split-Path -Parent $MyInvocation.MyCommand.Path
$PASTA_RNR = 'RNR_Traducao_PTBR'
$APPID = '2916700'
$ILEGIVEL = 'ilegivel'

$ARQUIVOS = @(
    @{ Rel = 'asset\archive\data1.arc'; Patch = 'data1.arc.hdiff'
       HOrig = 'ffef55972b9e5fbbf9c40b46384318b0ecc9565443aad32971ba8890dfd6d8f8'
       HNovo = '96da20dc6ecbd286a5861114b6c85a302104c336a35dafde15db351b0a76f723' },
    @{ Rel = 'asset\archive\data4.arc'; Patch = 'data4.arc.hdiff'
       HOrig = 'edfe8d62ae93026703e3524aae033918ee8de7d535b96aad02de0847247058db'
       HNovo = '9e9a6a781b1de9564bbbfd372e3e3ae36bb54a3ef73dbe78fd1f2152953462ab' },
    @{ Rel = 'asset\fdata\release\esES\0xd4e2f726.fdata'; Patch = '0xd4e2f726.fdata.hdiff'
       HOrig = '17d498ba3915e788e255af6c28116aa4b7b967ad8029c2e22d46c1913ecd9bf6'
       HNovo = '52ce55bbf249afacc923ec8efc20288327b87ad9c37da04ee17e71771deefffc' },
    @{ Rel = 'asset\fdata\release\root.SLE_Texture.esES.lang'; Patch = 'root.SLE_Texture.esES.lang.hdiff'
       HOrig = '115f6a7876d338fb9883967033dc053164a7a3840284131d4444a667414737ac'
       HNovo = 'ec3a0c5023d19459977abf1c9d11c7671482e317aabea47112ba8a073b90f627' },
    @{ Rel = 'asset\mr\TutorialMovie_Combat_92_1.webm'; Patch = 'TutorialMovie_Combat_92_1.webm.hdiff'
       HOrig = '3df58f36cb34921c543035ecf75cf0f32e57230c89fcd22ae37b3ab86a1af5f1'
       HNovo = 'b443e5b958bd3f0da012ac7491ee2ad44e821e52b8cf7257b4d56adba16e6c38' }
)

function Write-Titulo([string]$t) { Write-Host ''; Write-Host $t -ForegroundColor Cyan }
function Write-Erro([string]$t) { Write-Host $t -ForegroundColor Red }
function Write-Ok([string]$t) { Write-Host $t -ForegroundColor Green }
function Write-Aviso([string]$t) { Write-Host $t -ForegroundColor Yellow }

# SHA-256 em minúsculas; '' se o arquivo não existe; 'ilegivel' se existe mas não deu para ler.
function Get-Sha([string]$p) {
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return '' }
    try { return (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() } catch { return $ILEGIVEL }
}

function Get-PastaLimpa([string]$d) {
    $d = $d.Trim().Trim('"').Trim()
    if ($d -eq '') { return '' }
    try { $d = [IO.Path]::GetFullPath($d) } catch { return '' }
    if ($d.Length -gt 3) { $d = $d.TrimEnd('\') }
    return $d
}

function Test-TemJogo([string]$d) {
    if ($d -eq '') { return $false }
    return (Test-Path -LiteralPath (Join-Path $d 'AOT3.exe') -PathType Leaf) -and
           (Test-Path -LiteralPath (Join-Path $d 'asset\archive\data1.arc') -PathType Leaf)
}

# Pergunta de sim ou não. Só Enter (ou outra coisa) repete a pergunta; sem resposta válida, vale como não.
function Read-SimNao([string]$pergunta) {
    for ($n = 0; $n -lt 5; $n++) {
        $r = Read-Host $pergunta
        if ($null -eq $r) { return $false }
        if ($r -match '^\s*[sSyY]') { return $true }
        if ($r -match '^\s*[nN]') { return $false }
        Write-Aviso 'Digite a letra S (sim) ou a letra N (não) e aperte Enter.'
    }
    return $false
}

# O arquivo está aberto por outro programa? (só responde sim quando o Windows diz que está em uso)
function Test-EmUso([string]$p, [string]$acesso) {
    try {
        $fs = [IO.File]::Open($p, 'Open', $acesso, 'ReadWrite')
        $fs.Close()
    } catch {
        $e = $_.Exception
        while ($null -ne $e.InnerException) { $e = $e.InnerException }
        if ($e -is [IO.IOException] -and $e -isnot [IO.FileNotFoundException] -and $e -isnot [IO.DirectoryNotFoundException]) { return $true }
    }
    return $false
}

# O jogo está aberto a partir desta pasta?
# 1) um .exe em execução não pode ser aberto para escrita: vale para qualquer caminho (junção, subst, nome curto);
# 2) lista de processos: se houver um AOT3.exe sem caminho legível, considera aberto.
function Test-JogoAberto([string]$d) {
    $alvo = Join-Path $d 'AOT3.exe'
    if (Test-EmUso $alvo 'Write') { return $true }
    $caminhos = $null
    try {
        $caminhos = @(Get-CimInstance -ClassName Win32_Process -Filter "Name = 'AOT3.exe'" | ForEach-Object { [string]$_.ExecutablePath })
    } catch {
        try { $caminhos = @(Get-Process -Name 'AOT3' -ErrorAction SilentlyContinue | ForEach-Object { [string]$_.Path }) } catch { $caminhos = @() }
    }
    foreach ($c in $caminhos) {
        if ($c -eq '') { return $true }
        $c2 = $c
        try { $c2 = [IO.Path]::GetFullPath($c) } catch { }
        if ($c2 -ieq $alvo) { return $true }
    }
    return $false
}

# Troca $alvo pelo conteúdo de $origem sem deixar arquivo pela metade: grava em um arquivo provisório
# na mesma pasta, confere o SHA-256 e só então troca de uma vez. Devolve $true se $alvo ficou com $hash.
function Set-ArquivoSeguro([string]$origem, [string]$alvo, [string]$hash) {
    $prov = $alvo + '.rnr_tmp'
    try {
        New-Item -ItemType Directory -Path (Split-Path -Parent $alvo) -Force | Out-Null
        Copy-Item -LiteralPath $origem -Destination $prov -Force
        if ((Get-Sha $prov) -eq $hash) {
            if (Test-Path -LiteralPath $alvo -PathType Leaf) {
                try { [IO.File]::Replace($prov, $alvo, $null, $true) }
                catch { Copy-Item -LiteralPath $prov -Destination $alvo -Force }
            } else {
                [IO.File]::Move($prov, $alvo)
            }
        }
    } catch { }
    try { if (Test-Path -LiteralPath $prov) { Remove-Item -LiteralPath $prov -Force -Confirm:$false } } catch { }
    return ((Get-Sha $alvo) -eq $hash)
}

function Get-RegValor([string]$chave, [string]$nome) {
    try { return [string](Get-ItemProperty -LiteralPath $chave -Name $nome -ErrorAction Stop).$nome } catch { return '' }
}

function Find-Jogo([string]$steamForcada) {
    $raizes = @()
    if ($steamForcada -ne '') {
        $raizes += $steamForcada
    } else {
        # entrada de desinstalação que a Steam cria para o jogo
        foreach ($k in @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App $APPID",
                         "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App $APPID")) {
            $loc = Get-PastaLimpa (Get-RegValor $k 'InstallLocation')
            if (Test-TemJogo $loc) { return $loc }
        }
        $raizes += (Get-RegValor 'HKCU:\Software\Valve\Steam' 'SteamPath')
        $raizes += (Get-RegValor 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' 'InstallPath')
        $raizes += (Get-RegValor 'HKLM:\SOFTWARE\Valve\Steam' 'InstallPath')
        if (${env:ProgramFiles(x86)}) { $raizes += (Join-Path ${env:ProgramFiles(x86)} 'Steam') }
    }
    $libs = @()
    foreach ($r in $raizes) {
        if (-not $r) { continue }
        $r = Get-PastaLimpa ($r -replace '/', '\')
        if ($r -eq '' -or -not (Test-Path -LiteralPath $r -PathType Container)) { continue }
        if ($libs -notcontains $r) { $libs += $r }
        $vdf = Join-Path $r 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf -PathType Leaf) {
            try {
                foreach ($ln in (Get-Content -LiteralPath $vdf -Encoding UTF8)) {
                    if ($ln -match '^\s*"path"\s+"(.+)"\s*$') {
                        $l = Get-PastaLimpa ($Matches[1] -replace '\\\\', '\')
                        if ($l -ne '' -and $libs -notcontains $l) { $libs += $l }
                    }
                }
            } catch { }
        }
    }
    foreach ($l in $libs) {
        $nomes = @()
        $acf = Join-Path $l "steamapps\appmanifest_$APPID.acf"
        if (Test-Path -LiteralPath $acf -PathType Leaf) {
            try {
                foreach ($ln in (Get-Content -LiteralPath $acf -Encoding UTF8)) {
                    if ($ln -match '^\s*"installdir"\s+"(.+)"\s*$') { $nomes += $Matches[1] }
                }
            } catch { }
        }
        $nomes += 'AOT3'
        foreach ($n in $nomes) {
            $c = Join-Path $l (Join-Path 'steamapps\common' $n)
            if (Test-TemJogo $c) { return $c }
        }
    }
    return ''
}

function Read-PastaDoJogo {
    while ($true) {
        Write-Host ''
        Write-Host 'Digite ou cole o caminho da pasta do jogo (a que tem o arquivo AOT3.exe) e aperte Enter.'
        Write-Host 'Na Steam: clique com o botão direito no jogo > Gerenciar > Explorar arquivos locais.'
        $r = Read-Host 'Pasta do jogo (deixe vazio e aperte Enter para cancelar)'
        if ($null -eq $r -or $r.Trim() -eq '') { return '' }
        $d = Get-PastaLimpa $r
        if (Test-TemJogo $d) { return $d }
        Write-Erro 'Não encontrei o Attack on Titan 3 nessa pasta (falta o AOT3.exe ou a pasta asset).'
    }
}

function Invoke-Patch([string]$hpatchz, [string]$orig, [string]$patch, [string]$saida) {
    $argumentos = '-f "{0}" "{1}" "{2}"' -f $orig, $patch, $saida
    try {
        $p = Start-Process -FilePath $hpatchz -ArgumentList $argumentos -Wait -PassThru -WindowStyle Hidden
        return $p.ExitCode
    } catch { return -1 }
}

function Write-ComoJogar {
    Write-Host 'Para jogar em português: no jogo, na tela de título, entre em Language e escolha'
    Write-Host '"Español (España)". Com a tradução instalada, essa opção aparece como "Português (Brasil)".'
}

# ---------------------------------------------------------------------------

Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' Attack on Titan 3 - Tradução PT-BR (instalação manual)' -ForegroundColor Cyan
Write-Host ' RNR traduções e desenvolvimento' -ForegroundColor Cyan
Write-Host ' Tradução de fãs, não oficial. Só para a versão de PC (Steam).' -ForegroundColor Cyan
Write-Host ' Gratuita. Se você pagou por ela, foi enganado.' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan

# 0. arquivos do pacote
$hpatchz = Join-Path $AQUI 'hpatchz.exe'
$doPacote = @($hpatchz)
$faltam = @()
if (-not (Test-Path -LiteralPath $hpatchz -PathType Leaf)) { $faltam += 'hpatchz.exe' }
foreach ($a in $ARQUIVOS) {
    $pp = Join-Path $AQUI ('patch\' + $a.Patch)
    $doPacote += $pp
    if (-not (Test-Path -LiteralPath $pp -PathType Leaf)) { $faltam += ('patch\' + $a.Patch) }
}
if ($faltam.Count -gt 0) {
    Write-Erro 'Faltam arquivos do pacote da tradução:'
    foreach ($f in $faltam) { Write-Erro "  $f" }
    Write-Erro 'Extraia TODOS os arquivos do zip para uma pasta e rode o INSTALAR.bat a partir dessa pasta.'
    exit 1
}
# tira a marca de "baixado da internet" só dos arquivos deste pacote que o script usa (nenhum outro)
foreach ($pp in $doPacote) { try { Unblock-File -LiteralPath $pp -ErrorAction SilentlyContinue } catch { } }

# 1. pasta do jogo
$pasta = ''
if ($Jogo -ne '') {
    $pasta = Get-PastaLimpa $Jogo
    if (-not (Test-TemJogo $pasta)) {
        Write-Erro "Não encontrei o Attack on Titan 3 em: $Jogo"
        Write-Erro 'A pasta certa é a que tem o arquivo AOT3.exe.'
        exit 1
    }
} else {
    Write-Titulo 'Procurando o jogo...'
    $pasta = Find-Jogo $Steam
    if ($pasta -ne '') {
        Write-Host "Jogo encontrado em: $pasta"
        if (-not $Sim) {
            if (-not (Read-SimNao 'Instalar a tradução nessa pasta? Digite S e aperte Enter (ou N para escolher outra pasta)')) {
                $pasta = Read-PastaDoJogo
            }
        }
    } else {
        Write-Aviso 'Não achei o jogo sozinho.'
        $pasta = Read-PastaDoJogo
    }
    if ($pasta -eq '') { Write-Host 'Instalação cancelada. Nada foi alterado.'; exit 1 }
}
Write-Host "Pasta do jogo: $pasta"

# 2. jogo aberto?
if (Test-JogoAberto $pasta) {
    Write-Erro 'O Attack on Titan 3 está aberto. Feche o jogo e rode o INSTALAR.bat de novo.'
    Write-Erro 'Nenhum arquivo do jogo foi alterado.'
    exit 1
}

# 3. confere os arquivos do jogo (não muda nada)
Write-Titulo 'Conferindo os arquivos do jogo...'
$fazer = @()
$semCopia = @()
foreach ($a in $ARQUIVOS) {
    $alvo = Join-Path $pasta $a.Rel
    $copia = Join-Path $pasta (Join-Path "$PASTA_RNR\backup" $a.Rel)
    $h = Get-Sha $alvo
    if ($h -eq $ILEGIVEL) {
        Write-Host ''
        Write-Erro "Não consegui ler este arquivo do jogo: $($a.Rel)"
        Write-Erro 'Ele pode estar em uso (feche o jogo) ou bloqueado pelo antivírus. Tente de novo.'
        Write-Erro 'Nenhum arquivo do jogo foi alterado.'
        exit 1
    }
    if ($h -eq $a.HNovo) {
        Write-Aviso "  já traduzido, pulando: $($a.Rel)"
        if ((Get-Sha $copia) -ne $a.HOrig) { $semCopia += $a.Rel }
        continue
    }
    if ($h -eq $a.HOrig) {
        if (Test-EmUso $alvo 'ReadWrite') {
            Write-Host ''
            Write-Erro "Este arquivo do jogo está em uso por outro programa: $($a.Rel)"
            Write-Erro 'Feche o jogo (e qualquer programa que esteja com esse arquivo aberto) e tente de novo.'
            Write-Erro 'Nenhum arquivo do jogo foi alterado.'
            exit 1
        }
        Write-Host "  original, ok:          $($a.Rel)"
        $a.Fonte = $alvo
        $fazer += $a
        continue
    }
    # nem original nem traduzido (ou faltando)
    $copiaBoa = ((Get-Sha $copia) -eq $a.HOrig)
    if ($h -eq '' -and $copiaBoa) {
        Write-Aviso "  faltando; será refeito a partir da cópia de segurança: $($a.Rel)"
        $a.Fonte = $copia
        $fazer += $a
        continue
    }
    if ($h -eq '') {
        Write-Host ''
        Write-Erro "Arquivo do jogo não encontrado: $($a.Rel)"
        Write-Erro 'Confira se a pasta é a do Attack on Titan 3 e se o jogo está completo'
        Write-Erro '(na Steam: Propriedades > Arquivos instalados > Verificar integridade dos arquivos).'
        Write-Erro 'Nenhum arquivo do jogo foi alterado.'
        exit 1
    }
    if ($copiaBoa) {
        Write-Host ''
        Write-Aviso "Este arquivo do jogo não é nem o original nem o traduzido: $($a.Rel)"
        Write-Aviso 'Existe uma cópia de segurança válida do original dele, guardada por esta tradução.'
        Write-Aviso 'Isso acontece quando uma instalação anterior foi interrompida no meio.'
        Write-Aviso 'Mas, se o jogo foi ATUALIZADO pela Steam depois da tradução, responda N.'
        $refazer = $Reparar
        if (-not $refazer) { $refazer = Read-SimNao 'Refazer esse arquivo a partir da cópia de segurança? Digite S ou N e aperte Enter' }
        if ($refazer) {
            $a.Fonte = $copia
            $fazer += $a
            continue
        }
    }
    Write-Host ''
    Write-Erro "Este arquivo do jogo não é a versão esperada pela tradução: $($a.Rel)"
    Write-Erro 'O jogo pode ter sido atualizado, ou outro mod ou tradução já mudou esse arquivo.'
    Write-Erro 'Restaure os arquivos originais (na Steam: Propriedades > Arquivos instalados >'
    Write-Erro 'Verificar integridade dos arquivos) e rode o INSTALAR.bat de novo.'
    Write-Erro 'Se o jogo foi atualizado, procure uma versão nova da tradução.'
    Write-Erro 'Nenhum arquivo do jogo foi alterado.'
    exit 1
}
if ($semCopia.Count -gt 0) {
    Write-Aviso 'Estes arquivos já estavam traduzidos e não têm cópia de segurança do original:'
    foreach ($s in $semCopia) { Write-Aviso "  $s" }
    Write-Aviso 'O DESINSTALAR.bat não vai conseguir devolver os originais deles. Para voltar ao original,'
    Write-Aviso 'use a verificação de integridade dos arquivos na Steam.'
}
if ($fazer.Count -eq 0) {
    Write-Host ''
    Write-Ok 'A tradução já está instalada. Não há nada a fazer.'
    Write-Host ''
    Write-ComoJogar
    exit 0
}

# 4. gera os arquivos traduzidos em pasta temporária e confere
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('RNR_AOT3_' + [guid]::NewGuid().ToString('N'))
$codigo = 1
try {
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    Write-Titulo 'Gerando os arquivos traduzidos (os arquivos do jogo ainda não foram alterados)...'
    $i = 0
    foreach ($a in $fazer) {
        $novo = Join-Path $tmp ("novo_$i")
        $i++
        Write-Host "  $($a.Rel)"
        $rc = Invoke-Patch $hpatchz $a.Fonte (Join-Path $AQUI ('patch\' + $a.Patch)) $novo
        if ($rc -ne 0 -or (Get-Sha $novo) -ne $a.HNovo) {
            Write-Erro "Não foi possível gerar o arquivo traduzido: $($a.Rel)"
            Write-Erro 'Confira se há espaço livre no disco e se o antivírus não bloqueou o hpatchz.exe'
            Write-Erro '(é o programa de código aberto, incluído neste pacote, que aplica os patches).'
            Write-Erro 'Nenhum arquivo do jogo foi alterado.'
            exit 1
        }
        $a.Novo = $novo
    }

    # 5. cópia de segurança dos originais (mesma estrutura do instalador .exe)
    Write-Titulo 'Guardando a cópia de segurança dos arquivos originais...'
    foreach ($a in $fazer) {
        $alvo = Join-Path $pasta $a.Rel
        $copia = Join-Path $pasta (Join-Path "$PASTA_RNR\backup" $a.Rel)
        if ((Get-Sha $copia) -eq $a.HOrig) { Write-Host "  já guardado: $($a.Rel)"; continue }
        if (-not (Set-ArquivoSeguro $alvo $copia $a.HOrig)) {
            Write-Erro "Não foi possível guardar a cópia de segurança de: $($a.Rel)"
            Write-Erro 'Confira o espaço livre no disco. Se o jogo está em uma pasta protegida,'
            Write-Erro 'clique com o botão direito no INSTALAR.bat e escolha "Executar como administrador".'
            Write-Erro 'Nenhum arquivo do jogo foi alterado.'
            exit 1
        }
        Write-Host "  guardado:    $($a.Rel)"
    }

    # 6. só agora substitui (cada troca é feita de uma vez, sem deixar arquivo pela metade)
    Write-Titulo 'Aplicando a tradução...'
    $feitos = @()
    $falhou = $null
    foreach ($a in $fazer) {
        $alvo = Join-Path $pasta $a.Rel
        $feitos += $a
        if (-not (Set-ArquivoSeguro $a.Novo $alvo $a.HNovo)) { $falhou = $a; break }
        Write-Host "  traduzido: $($a.Rel)"
    }
    if ($null -ne $falhou) {
        Write-Erro "Não foi possível gravar: $($falhou.Rel)"
        Write-Erro 'O arquivo pode estar em uso ou protegido. Devolvendo os originais...'
        $voltou = $true
        foreach ($a in $feitos) {
            $alvo = Join-Path $pasta $a.Rel
            $copia = Join-Path $pasta (Join-Path "$PASTA_RNR\backup" $a.Rel)
            $h = Get-Sha $alvo
            if ($h -eq $a.HOrig) { continue }
            if ($h -ne $a.HNovo -and $a.Fonte -ne $alvo) { continue }   # não chegou a ser trocado e já não era o original
            if (-not (Set-ArquivoSeguro $copia $alvo $a.HOrig)) { $voltou = $false; Write-Erro "  NÃO voltou: $($a.Rel)" }
        }
        if ($voltou) {
            Write-Erro 'A instalação foi cancelada e os arquivos originais foram devolvidos.'
        } else {
            Write-Erro "Os originais estão guardados em: $(Join-Path $pasta "$PASTA_RNR\backup")"
            Write-Erro 'Rode o DESINSTALAR.bat para devolvê-los, ou use a verificação de integridade na Steam.'
        }
        Write-Erro 'Se o jogo está em uma pasta protegida, clique com o botão direito no INSTALAR.bat'
        Write-Erro 'e escolha "Executar como administrador".'
        exit 1
    }
    $codigo = 0
} finally {
    try { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -Confirm:$false } } catch { }
}

Write-Host ''
Write-Ok 'Tradução instalada!'
Write-Host ''
Write-ComoJogar
Write-Host 'Enquanto a tradução estiver instalada, o idioma espanhol fica substituído pelo português.'
Write-Host ''
Write-Host "Os arquivos originais ficaram guardados em: $(Join-Path $pasta "$PASTA_RNR\backup")"
Write-Host 'Para remover a tradução, use o DESINSTALAR.bat.'
exit $codigo
