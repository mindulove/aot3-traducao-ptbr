r"""Monta o instalador da tradução: patches (HDiffPatch) a partir dos pacotes em backup, textos (RTF/TXT),
gerado.iss / arquivos.iss com versão e hashes, e chama o ISCC.
Uso: py -3.12 montar.py [--versao 1.0] [--teste]
Antes: rodar aplicar2.py (e tex_pack.py, se mexeu em imagem) para atualizar os pacotes *.ptbr em backup."""
import os, sys, hashlib, subprocess, shutil, glob
AQUI = os.path.dirname(os.path.abspath(__file__))
LOC = r'C:\AOT3-Loc'; BK = os.path.join(LOC, 'backup')
HDIFFZ = os.path.join(LOC, r'terceiros\hdiffpatch\windows64\hdiffz.exe')
HPATCHZ = os.path.join(LOC, r'terceiros\hdiffpatch\windows64\hpatchz.exe')
ISCC = os.path.expandvars(r'%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe')
BS = chr(92)

# (caminho dentro da pasta do jogo, original, traduzido)
ARQUIVOS = [
    (r'asset\archive\data1.arc', os.path.join(BK, 'data1.arc.original'), os.path.join(BK, 'data1.arc.ptbr')),
    (r'asset\archive\data4.arc', os.path.join(BK, 'data4.arc.original'), os.path.join(BK, 'data4.arc.ptbr')),
    (r'asset\fdata\release\esES\0xd4e2f726.fdata', os.path.join(BK, '0xd4e2f726.fdata.original'), os.path.join(BK, '0xd4e2f726.fdata.ptbr')),
    (r'asset\fdata\release\root.SLE_Texture.esES.lang', os.path.join(BK, 'root.SLE_Texture.esES.lang.original'), os.path.join(BK, 'root.SLE_Texture.esES.lang.ptbr')),
    (r'asset\mr\TutorialMovie_Combat_92_1.webm', os.path.join(BK, r'mr\TutorialMovie_Combat_92_1.webm'), os.path.join(LOC, r'videos\novo\TutorialMovie_Combat_92_1.webm')),
]

def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''): h.update(b)
    return h.hexdigest()

def esc_rtf(s):
    o = []
    for c in s:
        if c in (BS, '{', '}'): o.append(BS + c)
        elif ord(c) < 128: o.append(c)
        else:
            n = ord(c); o.append(BS + 'u%d?' % (n - 65536 if n > 32767 else n))
    return ''.join(o)

def rtf(txt):
    out = [BS + 'rtf1' + BS + 'ansi' + BS + 'ansicpg1252' + BS + 'deff0{' + BS + 'fonttbl{' + BS + 'f0' + BS + 'fnil' + BS + 'fcharset0 Segoe UI;}}' + BS + 'uc1']
    P = lambda extra: BS + 'pard' + BS + 'sa70' + extra + BS + 'f0' + BS + 'fs19 '
    for ln in txt.splitlines():
        if ln.startswith('= '): out.append(P(BS + 'sa40') + '{' + BS + 'b' + BS + 'fs28 ' + esc_rtf(ln[2:]) + '}' + BS + 'par')
        elif ln.startswith('# '): out.append(P(BS + 'sb220') + '{' + BS + 'b' + BS + 'fs21 ' + esc_rtf(ln[2:]) + '}' + BS + 'par')
        elif ln.startswith('- '): out.append(P(BS + 'li360' + BS + 'fi-220') + BS + 'bullet' + BS + 'tab ' + esc_rtf(ln[2:]) + BS + 'par')
        elif ln.strip(): out.append(P('') + esc_rtf(ln) + BS + 'par')
    return '{' + chr(10).join(out) + '}'

def txt_simples(txt):
    o = []
    for ln in txt.splitlines():
        if ln.startswith('= '): o += [ln[2:].upper(), '']
        elif ln.startswith('# '): o += ['', ln[2:].upper()]
        elif ln.startswith('- '): o.append('  • ' + ln[2:])
        else: o.append(ln)
    return (chr(13) + chr(10)).join(o).strip() + chr(13) + chr(10)

def grava_bom(p, s):
    with open(p, 'w', encoding='utf-8-sig', newline='') as f: f.write(s)

def lista(padrao):
    fs = sorted(glob.glob(os.path.join(AQUI, padrao)))
    if not fs: sys.exit('faltam imagens: ' + padrao)
    return ','.join(os.path.relpath(f, AQUI) for f in fs)

def main():
    versao = sys.argv[sys.argv.index('--versao') + 1] if '--versao' in sys.argv else '1.0'
    teste = '--teste' in sys.argv
    num = '.'.join((versao.split('.') + ['0', '0', '0'])[:4])
    os.makedirs(os.path.join(AQUI, 'patch'), exist_ok=True); os.makedirs(os.path.join(AQUI, 'gerado'), exist_ok=True)
    # patches
    pas = []
    for rel, orig, novo in ARQUIVOS:
        nome = os.path.basename(rel) + '.hdiff'; p = os.path.join(AQUI, 'patch', nome)
        r = subprocess.run([HDIFFZ, '-f', orig, novo, p], capture_output=True, text=True)
        if r.returncode: sys.exit('hdiffz falhou em %s: %s' % (rel, r.stdout + r.stderr))
        chk = os.path.join(AQUI, 'gerado', 'confere.tmp')
        r = subprocess.run([HPATCHZ, '-f', orig, p, chk], capture_output=True, text=True)
        ho, hn = sha(orig), sha(novo)
        if r.returncode or sha(chk) != hn: sys.exit('patch nao reproduz o arquivo: ' + rel)
        os.remove(chk); pas.append((rel, nome, ho, hn))
        print('%-48s patch %9d bytes  orig %s..  novo %s..' % (rel, os.path.getsize(p), ho[:12], hn[:12]))
    # textos
    for src, rtfn, txtn in (('avisos_legais.txt', 'avisos_legais.rtf', 'AVISOS LEGAIS.txt'), ('leia-me.txt', 'leia-me.rtf', 'LEIA-ME.txt')):
        t = open(os.path.join(AQUI, 'textos', src), encoding='utf-8').read().replace('{VERSAO}', versao)
        open(os.path.join(AQUI, 'gerado', rtfn), 'w', encoding='ascii', newline='').write(rtf(t))
        grava_bom(os.path.join(AQUI, 'gerado', txtn), txt_simples(t))
    shutil.copy2(os.path.join(LOC, r'terceiros\hdiffpatch\LICENSE.txt'), os.path.join(AQUI, 'gerado', 'LICENCA HDiffPatch.txt'))
    # includes do Inno
    q = lambda s: s.replace("'", "''")
    g = ['#define VERSAO "%s"' % versao, '#define VERSAO_NUM "%s"' % num, '#define HPATCHZ "%s"' % HPATCHZ,
         '#define FUNDOS "%s"' % lista(r'arte\final\fundo_*.png'), '#define LATERAIS "%s"' % lista(r'arte\final\lateral_*.png'),
         '#define SELOS "%s"' % lista(r'arte\final\selo_*.png')]
    grava_bom(os.path.join(AQUI, 'gerado.iss'), (chr(13) + chr(10)).join(g) + chr(13) + chr(10))
    a = ['procedure InitArquivos;', 'begin', '  SetArrayLength(Rel, %d); SetArrayLength(Patch, %d); SetArrayLength(HOrig, %d);' % ((len(pas),) * 3),
         '  SetArrayLength(HNovo, %d); SetArrayLength(Gerado, %d); SetArrayLength(Estado, %d);' % ((len(pas),) * 3)]
    for i, (rel, nome, ho, hn) in enumerate(pas):
        a.append("  Rel[%d] := '%s'; Patch[%d] := '%s';" % (i, q(rel), i, q(nome)))
        a.append("  HOrig[%d] := '%s'; HNovo[%d] := '%s';" % (i, ho, i, hn))
    a.append('end;')
    grava_bom(os.path.join(AQUI, 'arquivos.iss'), (chr(13) + chr(10)).join(a) + chr(13) + chr(10))
    # o .iss principal precisa de BOM para o ISCC ler os acentos como UTF-8
    iss = os.path.join(AQUI, 'instalador.iss'); s = open(iss, encoding='utf-8-sig').read()
    grava_bom(iss, s)
    cmd = [ISCC, '/Q'] + (['/DTESTE=1'] if teste else []) + [iss]
    r = subprocess.run(cmd, capture_output=True, text=True, encoding='utf-8', errors='replace', cwd=AQUI)
    print(r.stdout[-3000:], r.stderr[-3000:])
    if r.returncode: sys.exit('ISCC falhou')
    for f in sorted(glob.glob(os.path.join(AQUI, 'saida', '*.exe'))):
        print('saida:', f, os.path.getsize(f), 'bytes')

main()
