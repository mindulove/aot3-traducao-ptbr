# Attack on Titan 3 — Tradução PT-BR (fã, não oficial)

> **Este repositório mostra o código da versão 1.0.** A versão atual, 1.2, está no Nexus: https://www.nexusmods.com/attackontitan3/mods/7

Tradução de fã para o português do Brasil de **Attack on Titan 3 / A.O.T. 3** (PC, Steam). Gratuita, sem ligação com a KOEI TECMO. Venda proibida.

Este repositório existe para dar transparência: aqui está **tudo o que o instalador faz**, em texto que qualquer pessoa pode ler, e o necessário para compilar o instalador você mesmo.

*English summary at the end.*

## Downloads

| Arquivo | Onde baixar | SHA-256 |
|---|---|---|
| `AOT3_Traducao_PTBR_RNR_v1.0_copia_e_cola.zip` (sem programa: é só copiar e colar) | [Nexus Mods](https://www.nexusmods.com/attackontitan3/mods/7?tab=files) | `e87959abd36f5233c62c3cbb3a7450914fbfd102a26f37c6866e95df49886ad1` |
| `AOT3_Traducao_PTBR_RNR_v1.0.exe` (instalador) | link na descrição da [página do Nexus](https://www.nexusmods.com/attackontitan3/mods/7) | `78df50f804df888acc7c2f6b5bae545841df5f7b8a49644a23265c786c8f4028` |

O link do instalador traz um .zip; o SHA-256 acima é o do .exe que vem dentro dele.

Para conferir no PowerShell: `Get-FileHash .\AOT3_Traducao_PTBR_RNR_v1.0.exe`

Vídeo de instalação (1 minuto): https://youtu.be/vYTBBqWC5Tk

Canal no YouTube (novas versões e próximas traduções): https://www.youtube.com/@irmaoscaramelogames

## Como a tradução foi feita

Com apoio de IA: traduzida e conferida com o texto japonês do jogo, não a partir do inglês. São cerca de 41 mil linhas, então erro pode ter passado. Achou um? Abra uma *issue* com a fala e onde ela aparece.

## O que o instalador faz (e o que não faz)

- Procura a pasta do jogo e confere o SHA-256 de 5 arquivos. Se algum não for o esperado, **não mexe em nada**.
- Guarda uma cópia dos 5 arquivos originais em `RNR_Traducao_PTBR`, dentro da pasta do jogo.
- Gera os arquivos traduzidos **no seu computador**, aplicando os patches de `instalador/patch` sobre os originais com o `hpatchz.exe`, e confere o SHA-256 do resultado.
- Registra um desinstalador, que devolve os originais.
- **Não** acessa a internet, **não** instala serviço nem tarefa agendada, **não** mexe em nada fora da pasta do jogo (além da entrada de desinstalação do Windows).

A tradução ocupa o lugar do espanhol: no jogo, escolha o idioma "Español (España)".

### Arquivos alterados

| Arquivo (dentro da pasta do jogo) | SHA-256 original | SHA-256 traduzido |
|---|---|---|
| `asset\archive\data1.arc` | `ffef5597…dfd6d8f8` | `96da20dc…0a76f723` |
| `asset\archive\data4.arc` | `edfe8d62…247058db` | `9e9a6a78…953462ab` |
| `asset\fdata\release\esES\0xd4e2f726.fdata` | `17d498ba…3ecd9bf6` | `52ce55bb…1deefffc` |
| `asset\fdata\release\root.SLE_Texture.esES.lang` | `115f6a78…414737ac` | `ec3a0c50…3b90f627` |
| `asset\mr\TutorialMovie_Combat_92_1.webm` | `3df58f36…6a1af5f1` | `b443e5b9…a16e6c38` |

Os valores completos estão em [`instalador/arquivos.iss`](instalador/arquivos.iss).

## Por que o antivírus ou o Nexus reclamam

- O instalador é um `.exe` sem assinatura digital (certificado custa caro para um projeto gratuito), feito com Inno Setup. Detectores por heurística costumam marcar isso. No VirusTotal, 1 de 69 antivírus acusou.
- O `hpatchz.exe` é um programa de linha de comando de terceiros, também sem assinatura.

Se você não quer rodar um `.exe` desconhecido, use a **versão manual**: são dois scripts PowerShell em texto puro ([`instalar.ps1`](manual/pacote/instalar.ps1) e [`desinstalar.ps1`](manual/pacote/desinstalar.ps1)) que fazem a mesma coisa, mais o `hpatchz.exe`. Ou compile o instalador você mesmo, como abaixo.

## O que tem aqui

```
instalador/
  instalador.iss      roteiro do Inno Setup (o instalador inteiro está aqui)
  arquivos.iss        lista dos 5 arquivos e seus SHA-256 (gerado pelo montar.py)
  gerado.iss          versão e caminhos (gerado pelo montar.py; aqui com caminho relativo)
  patch/*.hdiff       patches binários (HDiffPatch) aplicados sobre os arquivos originais
  textos/, gerado/    leia-me e avisos legais (fonte e versões geradas)
  arte/               ícone e imagens das telas do instalador
  montar.py           como os patches e os .iss foram gerados (precisa dos arquivos do jogo, que NÃO estão aqui)
manual/
  pacote/             scripts da versão sem instalador
  montar_manual.py    monta o zip da versão manual
terceiros/hdiffpatch/ hpatchz.exe (HDiffPatch, licença MIT) e a licença
```

O que **não** está aqui: nenhum arquivo original do jogo. Os patches só servem para quem já tem o jogo.

## Compilar o instalador você mesmo

1. Instale o [Inno Setup 6](https://jrsoftware.org/isdl.php).
2. Se preferir não usar o `hpatchz.exe` deste repositório, baixe o pacote `windows64` do [HDiffPatch](https://github.com/sisong/HDiffPatch/releases) e ponha o `hpatchz.exe` em `terceiros\hdiffpatch\windows64\`. O daqui tem SHA-256 `9703c694b5955c576d9f0e26e98b60941f0bbb53b382b1f1988d75d461e580cb`.
3. Na pasta `instalador`, rode:

```
"%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" instalador.iss
```

O `.exe` sai em `instalador\saida`. Ele **não** fica idêntico byte a byte ao do download (o Inno Setup grava data e hora), mas faz exatamente o que o roteiro diz.

## Limites desta transparência

Os patches `.hdiff` são binários: não dá para "ler" o que há neles. O que dá para conferir é o resultado, porque o instalador só aceita o arquivo gerado se o SHA-256 bater com o da tabela acima.

## Avisos

Attack on Titan e A.O.T. são marcas de seus respectivos donos. Este projeto não distribui o jogo nem partes dele em forma utilizável sem o jogo original. Continue pedindo a tradução oficial à KOEI TECMO. Texto completo em [`instalador/gerado/AVISOS LEGAIS.txt`](instalador/gerado/AVISOS%20LEGAIS.txt).

---

## English

Free, unofficial Brazilian Portuguese fan translation for the PC (Steam) version of Attack on Titan 3 / A.O.T. 3. It replaces the Spanish (Spain) language slot.

This repository holds the full installer source (`instalador/instalador.iss`, Inno Setup), the plain-text PowerShell scripts of the no-installer version (`manual/pacote`), and the binary patches. The installer checks the SHA-256 of 5 game files, backs them up, builds the translated files locally with HDiffPatch, verifies the result, and registers an uninstaller. It makes no network connections. No original game files are included.

The installer is an unsigned Inno Setup executable, which is why heuristic scanners may flag it. You can build it yourself with Inno Setup 6 (`ISCC.exe instalador.iss` inside `instalador`), or use the manual package instead.
