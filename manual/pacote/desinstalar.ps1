# Attack on Titan 3 - Tradução PT-BR - desinstalação manual
# RNR traduções e desenvolvimento
# Tradução de fãs, não oficial e gratuita, sem ligação com a KOEI TECMO GAMES.
#
# Uso normal: dê dois cliques em DESINSTALAR.bat.
# Parâmetros (opcionais):
#   -Jogo "C:\pasta\do\jogo"   usa esta pasta em vez de procurar
#   -Steam "C:\pasta\da\Steam" procura a partir desta pasta da Steam
#   -Sim                       não pede confirmação da pasta encontrada
#   -Reparar                   devolve, sem perguntar, o original de um arquivo estragado que tenha cópia válida
param(
    [string]$Jogo = '',
    [string]$Steam = '',
    [switch]$Sim,
    [switch]$Reparar
)

$ErrorActionPreference = 'Stop'
$PASTA_RNR = 'RNR_Traducao_PTBR'
$APPID = '2916700'
$ILEGIVEL = 'ilegivel'

$ARQUIVOS = @(
    @{ Rel = 'asset\archive\data1.arc'
       HOrig = 'ffef55972b9e5fbbf9c40b46384318b0ecc9565443aad32971ba8890dfd6d8f8'
       HNovo = '96da20dc6ecbd286a5861114b6c85a302104c336a35dafde15db351b0a76f723' },
    @{ Rel = 'asset\archive\data4.arc'
       HOrig = 'edfe8d62ae93026703e3524aae033918ee8de7d535b96aad02de0847247058db'
       HNovo = '9e9a6a781b1de9564bbbfd372e3e3ae36bb54a3ef73dbe78fd1f2152953462ab' },
    @{ Rel = 'asset\fdata\release\esES\0xd4e2f726.fdata'
       HOrig = '17d498ba3915e788e255af6c28116aa4b7b967ad8029c2e22d46c1913ecd9bf6'
       HNovo = '52ce55bbf249afacc923ec8efc20288327b87ad9c37da04ee17e71771deefffc' },
    @{ Rel = 'asset\fdata\release\root.SLE_Texture.esES.lang'
       HOrig = '115f6a7876d338fb9883967033dc053164a7a3840284131d4444a667414737ac'
       HNovo = 'ec3a0c5023d19459977abf1c9d11c7671482e317aabea47112ba8a073b90f627' },
    @{ Rel = 'asset\mr\TutorialMovie_Combat_92_1.webm'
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

# Apaga as pastas vazias de $raiz para baixo, e a própria $raiz se ficar vazia. Não apaga arquivo nenhum.
function Remove-PastasVazias([string]$raiz) {
    if (-not (Test-Path -LiteralPath $raiz -PathType Container)) { return }
    $subs = @(Get-ChildItem -LiteralPath $raiz -Directory -Recurse -Force | Sort-Object { $_.FullName.Length } -Descending)
    foreach ($s in $subs) {
        if (@(Get-ChildItem -LiteralPath $s.FullName -Force).Count -eq 0) {
            try { Remove-Item -LiteralPath $s.FullName -Force -Confirm:$false } catch { }
        }
    }
    if (@(Get-ChildItem -LiteralPath $raiz -Force).Count -eq 0) {
        try { Remove-Item -LiteralPath $raiz -Force -Confirm:$false } catch { }
    }
}

# ---------------------------------------------------------------------------

Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ' Attack on Titan 3 - Tradução PT-BR (desinstalação manual)' -ForegroundColor Cyan
Write-Host ' RNR traduções e desenvolvimento' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan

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
            if (-not (Read-SimNao 'Remover a tradução dessa pasta? Digite S e aperte Enter (ou N para escolher outra pasta)')) {
                $pasta = Read-PastaDoJogo
            }
        }
    } else {
        Write-Aviso 'Não achei o jogo sozinho.'
        $pasta = Read-PastaDoJogo
    }
    if ($pasta -eq '') { Write-Host 'Desinstalação cancelada. Nada foi alterado.'; exit 1 }
}
Write-Host "Pasta do jogo: $pasta"

# 2. jogo aberto?
if (Test-JogoAberto $pasta) {
    Write-Erro 'O Attack on Titan 3 está aberto. Feche o jogo e rode o DESINSTALAR.bat de novo.'
    Write-Erro 'Nenhum arquivo do jogo foi alterado.'
    exit 1
}

# 3. devolve os originais, conferindo cada um
$dirRnr = Join-Path $pasta $PASTA_RNR
$dirCopia = Join-Path $dirRnr 'backup'
Write-Titulo 'Devolvendo os arquivos originais...'
$falhas = @()
$semCopia = @()
$estranhos = @()
$devolvidos = 0
foreach ($a in $ARQUIVOS) {
    $alvo = Join-Path $pasta $a.Rel
    $copia = Join-Path $dirCopia $a.Rel
    $h = Get-Sha $alvo
    if ($h -eq $ILEGIVEL) {
        Write-Erro "  não consegui ler (em uso ou bloqueado pelo antivírus), não mexi: $($a.Rel)"
        $falhas += $a.Rel
        continue
    }
    $temCopia = Test-Path -LiteralPath $copia -PathType Leaf
    if (-not $temCopia) {
        if ($h -eq $a.HOrig) {
            Write-Host "  já é o original:  $($a.Rel)"
        } elseif ($h -eq $a.HNovo) {
            Write-Aviso "  traduzido, mas SEM cópia de segurança: $($a.Rel)"
            $semCopia += $a.Rel
        } elseif ($h -eq '') {
            Write-Aviso "  arquivo faltando no jogo e sem cópia de segurança: $($a.Rel)"
            $estranhos += $a.Rel
        } else {
            Write-Aviso "  diferente do original e da tradução (jogo atualizado ou outro mod); não mexi: $($a.Rel)"
            $estranhos += $a.Rel
        }
        continue
    }
    if ((Get-Sha $copia) -ne $a.HOrig) {
        Write-Erro "  a cópia de segurança não confere com o original, não usei: $($a.Rel)"
        $falhas += $a.Rel
        continue
    }
    if ($h -eq $a.HOrig) {
        # o jogo já está com o original: a cópia não é mais necessária
        try { Remove-Item -LiteralPath $copia -Force -Confirm:$false } catch { }
        Write-Host "  já é o original:  $($a.Rel)"
        continue
    }
    if ($h -ne $a.HNovo -and $h -ne '') {
        # nem original nem traduzido: instalação interrompida, jogo atualizado ou outro mod. Só troca se a pessoa confirmar.
        Write-Host ''
        Write-Aviso "Este arquivo do jogo não é nem o original nem o traduzido: $($a.Rel)"
        Write-Aviso 'Existe uma cópia de segurança válida do original dele, guardada por esta tradução.'
        Write-Aviso 'Mas, se o jogo foi ATUALIZADO pela Steam depois da tradução, responda N.'
        $voltar = $Reparar
        if (-not $voltar) { $voltar = Read-SimNao 'Trocar esse arquivo pelo original da cópia de segurança? Digite S ou N e aperte Enter' }
        if (-not $voltar) {
            Write-Aviso "  o arquivo do jogo mudou depois da tradução, deixei como está: $($a.Rel)"
            $falhas += $a.Rel
            continue
        }
    }
    if (Set-ArquivoSeguro $copia $alvo $a.HOrig) {
        try { Remove-Item -LiteralPath $copia -Force -Confirm:$false } catch { }
        Write-Host "  original devolvido: $($a.Rel)"
        $devolvidos++
    } else {
        Write-Erro "  NÃO foi possível devolver: $($a.Rel)"
        $falhas += $a.Rel
    }
}

Write-Host ''
if ($falhas.Count -gt 0) {
    Write-Erro 'Não foi possível devolver estes arquivos:'
    foreach ($f in $falhas) { Write-Erro "  $f" }
    Write-Erro "A cópia de segurança continua em: $dirCopia"
    Write-Erro 'Se o jogo está aberto, feche e tente de novo. Se ele está em uma pasta protegida, clique com'
    Write-Erro 'o botão direito no DESINSTALAR.bat e escolha "Executar como administrador".'
    Write-Erro 'Se o jogo foi atualizado depois da tradução, use na Steam: Propriedades > Arquivos instalados >'
    Write-Erro "Verificar integridade dos arquivos. Depois disso, a pasta $PASTA_RNR pode ser apagada à mão."
    exit 1
}

# 4. tudo voltou: remove a pasta da cópia de segurança (só pastas vazias; nenhum outro arquivo é apagado)
Remove-PastasVazias $dirCopia
if (Test-Path -LiteralPath $dirRnr -PathType Container) {
    if (@(Get-ChildItem -LiteralPath $dirRnr -Force).Count -eq 0) {
        try { Remove-Item -LiteralPath $dirRnr -Force -Confirm:$false } catch { }
    }
}

$codigo = 0
if ($semCopia.Count -gt 0) {
    Write-Aviso 'Estes arquivos continuam traduzidos, porque não há cópia de segurança deles:'
    foreach ($s in $semCopia) { Write-Aviso "  $s" }
    $codigo = 1
}
if ($estranhos.Count -gt 0) {
    Write-Aviso 'Estes arquivos não são os originais nem os da tradução (ou estão faltando), e não há cópia'
    Write-Aviso 'de segurança deles. Não mexi neles:'
    foreach ($s in $estranhos) { Write-Aviso "  $s" }
    $codigo = 1
}
if ($codigo -ne 0) {
    Write-Aviso 'Para voltar aos arquivos originais, use na Steam: Propriedades > Arquivos instalados >'
    Write-Aviso 'Verificar integridade dos arquivos.'
    if ($devolvidos -gt 0) { Write-Host 'Os outros arquivos originais foram devolvidos.' }
    exit 1
}
if ($devolvidos -gt 0) {
    Write-Ok 'A tradução foi removida e os arquivos originais do jogo foram devolvidos.'
} else {
    Write-Ok 'O jogo já está com os arquivos originais. Não havia nada a remover.'
}
exit 0
