"""Monta o pacote manual (sem instalador) da tradução e gera o zip.
Uso: py -3 montar_manual.py
Os scripts (.ps1, .bat) e o LEIA-ME.txt ficam em pacote/ e são editados à mão; este script copia os
patches, o hpatchz.exe e a licença, adapta os avisos legais, normaliza a codificação e gera o zip."""
import os, shutil, sys, zipfile, hashlib, glob
AQUI = os.path.dirname(os.path.abspath(__file__))
INST = os.path.dirname(AQUI)
LOC = os.path.dirname(INST)
PAC = os.path.join(AQUI, 'pacote')
ZIP = os.path.join(AQUI, 'AOT3_Traducao_PTBR_RNR_v1.0_manual.zip')
CRLF = chr(13) + chr(10)

def le(p):
    return open(p, encoding='utf-8-sig', newline='').read()

def grava(p, s, bom):
    s = CRLF.join(s.replace(CRLF, chr(10)).split(chr(10)))
    with open(p, 'w', encoding='utf-8-sig' if bom else 'ascii', newline='') as f:
        f.write(s)

def troca(s, a, b):
    if a not in s: sys.exit('trecho nao encontrado nos avisos legais: ' + a)
    return s.replace(a, b)

# patches, hpatchz e licença
os.makedirs(os.path.join(PAC, 'patch'), exist_ok=True)
for f in sorted(glob.glob(os.path.join(INST, 'patch', '*.hdiff'))):
    shutil.copy2(f, os.path.join(PAC, 'patch', os.path.basename(f)))
shutil.copy2(os.path.join(LOC, 'terceiros', 'hdiffpatch', 'windows64', 'hpatchz.exe'), os.path.join(PAC, 'hpatchz.exe'))
# licença em CRLF, como os outros textos (o conteúdo não muda)
grava(os.path.join(PAC, 'LICENCA HDiffPatch.txt'), le(os.path.join(LOC, 'terceiros', 'hdiffpatch', 'LICENSE.txt')), False)

# avisos legais: os do instalador, trocando o que só vale para o instalador .exe
av = le(os.path.join(INST, 'gerado', 'AVISOS LEGAIS.txt'))
av = troca(av, 'as imagens refeitas e este instalador são trabalho', 'as imagens refeitas e este pacote de instalação são trabalho')
av = troca(av, 'Você pode compartilhar este instalador, sem alterações', 'Você pode compartilhar este pacote, completo, sem alterações')
av = troca(av, 'O instalador confere a versão dos arquivos', 'O script de instalação confere a versão dos arquivos')
av = troca(av, 'cópia original de Attack on Titan 3 para PC, já instalada', 'cópia original de Attack on Titan 3 para PC (Steam), já instalada')
# o item 7 entra antes da frase de encerramento, que fica por último
FECHO = 'Ao escolher "Eu aceito o acordo", você declara'
if FECHO not in av: sys.exit('frase de encerramento nao encontrada nos avisos legais')
corpo, fim = av.split(FECHO, 1)
fim = 'Ao instalar ou usar esta tradução, você declara' + fim
av = corpo.rstrip() + CRLF + CRLF + CRLF + '7. PROGRAMA DE TERCEIROS' + CRLF + \
    'Este pacote inclui o hpatchz.exe, do projeto HDiffPatch (Copyright (c) HouSisong), distribuído sob a licença MIT. ' \
    'O texto da licença está em "LICENCA HDiffPatch.txt".' + CRLF + CRLF + CRLF + fim.rstrip() + CRLF
grava(os.path.join(PAC, 'AVISOS LEGAIS.txt'), av, True)

# codificação: .ps1 e .txt em UTF-8 com BOM e CRLF; .bat em ASCII puro e CRLF
for n in ('instalar.ps1', 'desinstalar.ps1', 'LEIA-ME.txt'):
    grava(os.path.join(PAC, n), le(os.path.join(PAC, n)), True)
for n in ('INSTALAR.bat', 'DESINSTALAR.bat'):
    grava(os.path.join(PAC, n), le(os.path.join(PAC, n)), False)

# zip
if os.path.exists(ZIP): os.remove(ZIP)
nomes = []
for raiz, _, arqs in os.walk(PAC):
    for a in arqs:
        nomes.append(os.path.relpath(os.path.join(raiz, a), PAC))
nomes.sort(key=lambda n: (os.sep in n, n.lower()))
with zipfile.ZipFile(ZIP, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for n in nomes:
        z.write(os.path.join(PAC, n), n.replace(os.sep, '/'))
        print('  %-52s %9d bytes' % (n, os.path.getsize(os.path.join(PAC, n))))
h = hashlib.sha256(open(ZIP, 'rb').read()).hexdigest()
print('zip:', ZIP, os.path.getsize(ZIP), 'bytes  sha256', h)
