; Instalador da tradução PT-BR de Attack on Titan 3 — RNR traduções e desenvolvimento
; Compile com:  py -3.12 montar.py   (gera textos, patches e gerado.iss / arquivos.iss antes de chamar o ISCC)
; Build de teste (sem pedir administrador):  py -3.12 montar.py --teste

#include "gerado.iss"

#define NOME "Attack on Titan 3 — Tradução PT-BR"
#define EMPRESA "RNR traduções e desenvolvimento"
#define PASTA "RNR_Traducao_PTBR"

[Setup]
; Não troque o AppId: é ele que liga versões novas à instalação anterior.
AppId={{3FDAC625-8ED4-4CB0-885A-06341664C045}
AppName={#NOME}
AppVersion={#VERSAO}
AppVerName={#NOME} {#VERSAO}
AppPublisher={#EMPRESA}
AppCopyright=Tradução: {#EMPRESA}. Distribuição gratuita, venda proibida.
VersionInfoVersion={#VERSAO_NUM}
VersionInfoCompany={#EMPRESA}
VersionInfoDescription=Instalador da tradução PT-BR de Attack on Titan 3
VersionInfoProductName={#NOME}
VersionInfoCopyright=Tradução: {#EMPRESA}. Gratuita, venda proibida.
DefaultDirName={code:PastaPadrao}
AppendDefaultDirName=no
DirExistsWarning=no
UsePreviousAppDir=yes
DisableProgramGroupPage=yes
DisableWelcomePage=no
DisableDirPage=no
DefaultGroupName={#EMPRESA}\Attack on Titan 3 PT-BR
UninstallFilesDir={app}\{#PASTA}
UninstallDisplayName={#NOME} (RNR)
UninstallDisplayIcon={app}\{#PASTA}\rnr.ico
SetupIconFile=arte\rnr.ico
LicenseFile=gerado\avisos_legais.rtf
InfoBeforeFile=gerado\leia-me.rtf
OutputDir=saida
#ifdef TESTE
PrivilegesRequired=lowest
OutputBaseFilename=TESTE_AOT3_Traducao_PTBR_RNR_v{#VERSAO}
#else
PrivilegesRequired=admin
OutputBaseFilename=AOT3_Traducao_PTBR_RNR_v{#VERSAO}
#endif
Compression=lzma2/ultra64
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
ShowLanguageDialog=no
SetupLogging=yes
; espaço para a cópia de segurança dos arquivos originais do jogo
ExtraDiskSpaceRequired=104857600
WizardStyle=modern dark hidebevels
WizardBackImageFile={#FUNDOS}
WizardImageFile={#LATERAIS}
WizardSmallImageFile={#SELOS}

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
WizardLicense=Avisos legais e termos de uso
WizardInfoBefore=Leia-me
WizardSelectDir=Pasta do jogo
WizardReady=Pronto para instalar
WizardInstalling=Instalando a tradução
SetupAppTitle=Tradução PT-BR — RNR
SetupWindowTitle=Attack on Titan 3 — Tradução PT-BR (RNR traduções e desenvolvimento)
UninstallAppTitle=Desinstalar tradução PT-BR — RNR
WelcomeLabel1=Attack on Titan 3%nTradução para o português do Brasil
WelcomeLabel2=Este assistente vai instalar a tradução PT-BR de Attack on Titan 3, versão {#VERSAO}, feita pela RNR traduções e desenvolvimento.%n%nA tradução é gratuita. Se você pagou por ela, foi enganado.%n%nFeche o jogo antes de continuar.
LicenseLabel=Leia com atenção antes de continuar.
LicenseLabel3=Leia os avisos legais e os termos de uso abaixo. Para continuar, você precisa aceitar os termos.
InfoBeforeLabel=Leia com atenção antes de continuar.
SelectDirDesc=Onde o Attack on Titan 3 está instalado?
SelectDirLabel3=Confira a pasta do jogo (a que tem o arquivo AOT3.exe). O instalador já procurou por ela.
SelectDirBrowseLabel=Para continuar, clique em Avançar. Se a pasta estiver errada, clique em Procurar.
ReadyLabel1=Tudo pronto para instalar a tradução.
ReadyLabel2a=Clique em Instalar. Antes de mudar qualquer arquivo, o instalador confere a versão do jogo e guarda uma cópia dos originais.
FinishedHeadingLabel=Tradução instalada!
FinishedLabelNoIcons=A tradução foi instalada.%n%nPara jogar em português: nas opções do jogo, em Idioma, escolha "Español (España)". Com a tradução, essa opção aparece como "Português (Brasil)".
FinishedLabel=A tradução foi instalada.%n%nPara jogar em português: nas opções do jogo, em Idioma, escolha "Español (España)". Com a tradução, essa opção aparece como "Português (Brasil)".%n%nPara desinstalar, use o menu Iniciar ou Configurações > Aplicativos.
ConfirmUninstall=Desinstalar a tradução PT-BR e devolver os arquivos originais do jogo?
UninstalledAll=A tradução foi removida e os arquivos originais do jogo foram devolvidos.

[Files]
Source: "{#HPATCHZ}"; Flags: dontcopy
Source: "patch\*.hdiff"; Flags: dontcopy
Source: "arte\rnr.ico"; DestDir: "{app}\{#PASTA}"; Flags: ignoreversion
Source: "gerado\LEIA-ME.txt"; DestDir: "{app}\{#PASTA}"; Flags: ignoreversion
Source: "gerado\AVISOS LEGAIS.txt"; DestDir: "{app}\{#PASTA}"; Flags: ignoreversion
Source: "gerado\LICENCA HDiffPatch.txt"; DestDir: "{app}\{#PASTA}"; Flags: ignoreversion

[Icons]
Name: "{group}\Desinstalar a tradução"; Filename: "{uninstallexe}"; IconFilename: "{app}\{#PASTA}\rnr.ico"
Name: "{group}\Leia-me da tradução"; Filename: "{app}\{#PASTA}\LEIA-ME.txt"
Name: "{group}\Avisos legais"; Filename: "{app}\{#PASTA}\AVISOS LEGAIS.txt"

[Run]
Filename: "{app}\{#PASTA}\LEIA-ME.txt"; Description: "Abrir o leia-me"; Flags: postinstall shellexec skipifsilent unchecked

[UninstallDelete]
Type: dirifempty; Name: "{app}\{#PASTA}"

[Code]
const
  PASTA_RNR = '{#PASTA}';
  CHAVE_DESINST = 'Software\Microsoft\Windows\CurrentVersion\Uninstall';

var
  Rel, Patch, HOrig, HNovo, Gerado: array of String;
  Estado: array of Integer;   { 0 = gerar a partir do arquivo do jogo, 1 = a partir da cópia de segurança, 2 = já traduzido }

#include "arquivos.iss"

function MesmoHash(const A, B: String): Boolean;
begin
  Result := CompareText(A, B) = 0;
end;

function HashDe(const Arq: String): String;
begin
  Result := '';
  if FileExists(Arq) then
    try
      Result := GetSHA256OfFile(Arq);
    except
      Result := '';
    end;
end;

function TemJogo(const D: String): Boolean;
begin
  Result := (D <> '') and FileExists(AddBackslash(D) + 'AOT3.exe') and FileExists(AddBackslash(D) + 'asset\archive\data1.arc');
end;

function Pasta(const D: String): String;
begin
  Result := RemoveBackslashUnlessRoot(D);
end;

{ O jogo está aberto a partir desta pasta? Se não der para ler o caminho do processo, considera aberto. }
function JogoAbertoEm(const D: String): Boolean;
var
  Loc, Svc, Res, P: Variant;
  i: Integer;
  Exe: String;
begin
  Result := False;
  try
    Loc := CreateOleObject('WbemScripting.SWbemLocator');
    Svc := Loc.ConnectServer('.', 'root\CIMV2');
    Res := Svc.ExecQuery('SELECT ExecutablePath FROM Win32_Process WHERE Name = ''AOT3.exe''');
    for i := 0 to Res.Count - 1 do
    begin
      P := Res.ItemIndex(i);
      Exe := '';
      if not VarIsNull(P.ExecutablePath) then
        Exe := P.ExecutablePath;
      if (Exe = '') or (CompareText(Exe, AddBackslash(D) + 'AOT3.exe') = 0) then
      begin
        Result := True;
        Exit;
      end;
    end;
  except
    Result := False;
  end;
end;

function ProcuraNoRegistro(Raiz: Integer): String;
var
  Subs: TArrayOfString;
  i: Integer;
  N, L: String;
begin
  Result := '';
  if not RegGetSubkeyNames(Raiz, CHAVE_DESINST, Subs) then Exit;
  for i := 0 to GetArrayLength(Subs) - 1 do
    if RegQueryStringValue(Raiz, CHAVE_DESINST + '\' + Subs[i], 'DisplayName', N) then
      if (Pos('attack on titan 3', Lowercase(N)) > 0) and (Pos('tradu', Lowercase(N)) = 0) then
        if RegQueryStringValue(Raiz, CHAVE_DESINST + '\' + Subs[i], 'InstallLocation', L) then
          if TemJogo(Pasta(L)) then
          begin
            Result := Pasta(L);
            Exit;
          end;
end;

function ProcuraNaSteam: String;
var
  Steam, L: String;
  Linhas, Libs: TArrayOfString;
  i, n: Integer;
  FR: TFindRec;
begin
  Result := '';
  if not RegQueryStringValue(HKCU, 'Software\Valve\Steam', 'SteamPath', Steam) then Exit;
  StringChangeEx(Steam, '/', '\', True);
  n := 1;
  SetArrayLength(Libs, 1);
  Libs[0] := Steam;
  if LoadStringsFromFile(Steam + '\steamapps\libraryfolders.vdf', Linhas) then
    for i := 0 to GetArrayLength(Linhas) - 1 do
    begin
      L := Trim(Linhas[i]);
      if Pos('"path"', Lowercase(L)) = 1 then
      begin
        Delete(L, 1, 6);
        L := Trim(L);
        if Length(L) > 2 then
        begin
          L := Copy(L, 2, Length(L) - 2);
          StringChangeEx(L, '\\', '\', True);
          SetArrayLength(Libs, n + 1);
          Libs[n] := L;
          n := n + 1;
        end;
      end;
    end;
  for i := 0 to n - 1 do
    if FindFirst(Libs[i] + '\steamapps\common\*', FR) then
    begin
      try
        repeat
          if ((FR.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) and (FR.Name <> '.') and (FR.Name <> '..') then
            if TemJogo(Libs[i] + '\steamapps\common\' + FR.Name) then
            begin
              Result := Libs[i] + '\steamapps\common\' + FR.Name;
              Exit;
            end;
        until not FindNext(FR);
      finally
        FindClose(FR);
      end;
    end;
end;

function PastaPadrao(Param: String): String;
begin
  Result := ProcuraNoRegistro(HKLM64);
  if Result = '' then Result := ProcuraNoRegistro(HKLM32);
  if Result = '' then Result := ProcuraNoRegistro(HKCU);
  if Result = '' then Result := ProcuraNaSteam;
  if (Result = '') and TemJogo('C:\Attack on Titan 3') then Result := 'C:\Attack on Titan 3';
  if Result = '' then Result := ExpandConstant('{commonpf32}\Steam\steamapps\common\Attack on Titan 3');
end;

function InitializeSetup: Boolean;
begin
  InitArquivos;
  Result := True;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    if not TemJogo(WizardDirValue) then
    begin
      SuppressibleMsgBox('Não encontrei o Attack on Titan 3 nesta pasta.' + #13#10#13#10 +
             'Escolha a pasta onde o jogo está instalado: a que tem o arquivo AOT3.exe.', mbError, MB_OK, IDOK);
      Result := False;
    end
    else if JogoAbertoEm(WizardDirValue) then
    begin
      SuppressibleMsgBox('O Attack on Titan 3 está aberto. Feche o jogo e clique em Avançar de novo.', mbError, MB_OK, IDOK);
      Result := False;
    end;
  end;
end;

{ Confere todos os arquivos e gera as versões traduzidas na pasta temporária, antes de mexer no jogo. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  i, rc: Integer;
  App, Tgt, Bak, Src, H, Saida, SemCopia: String;
begin
  Result := '';
  App := WizardDirValue;
  if not TemJogo(App) then
  begin
    Result := 'Não encontrei o Attack on Titan 3 na pasta escolhida (falta o AOT3.exe). Volte e escolha a pasta do jogo.';
    Exit;
  end;
  if JogoAbertoEm(App) then
  begin
    Result := 'O Attack on Titan 3 está aberto. Feche o jogo, clique em Voltar e depois em Avançar para tentar de novo.';
    Exit;
  end;
  ExtractTemporaryFile('hpatchz.exe');
  SemCopia := '';
  for i := 0 to GetArrayLength(Rel) - 1 do
  begin
    Tgt := App + '\' + Rel[i];
    Bak := App + '\' + PASTA_RNR + '\backup\' + Rel[i];
    Src := '';
    Gerado[i] := '';
    if MesmoHash(HashDe(Bak), HOrig[i]) then
    begin
      Src := Bak;
      Estado[i] := 1;
    end
    else if not FileExists(Tgt) then
    begin
      Result := 'Arquivo do jogo não encontrado:' + #13#10 + Rel[i] + #13#10#13#10 +
                'Confira se a pasta escolhida é a do Attack on Titan 3 e se o jogo está completo.';
      Exit;
    end
    else
    begin
      H := HashDe(Tgt);
      if MesmoHash(H, HOrig[i]) then
      begin
        Src := Tgt;
        Estado[i] := 0;
      end
      else if MesmoHash(H, HNovo[i]) then
      begin
        Estado[i] := 2;
        SemCopia := SemCopia + #13#10 + Rel[i];
      end
      else
      begin
        Result := 'Este arquivo do jogo não é a versão esperada pela tradução:' + #13#10 + Rel[i] + #13#10#13#10 +
                  'O jogo pode ter sido atualizado, ou outro mod ou tradução já mudou esse arquivo. ' +
                  'Restaure os arquivos originais (na Steam: Propriedades > Arquivos instalados > Verificar integridade) ' +
                  'e rode o instalador de novo. Se o jogo foi atualizado, procure uma versão nova da tradução.' + #13#10#13#10 +
                  'Nenhum arquivo do jogo foi alterado.';
        Exit;
      end;
    end;
    if Src <> '' then
    begin
      ExtractTemporaryFile(Patch[i]);
      Saida := ExpandConstant('{tmp}\novo_') + IntToStr(i);
      rc := -1;
      if not Exec(ExpandConstant('{tmp}\hpatchz.exe'), '-f "' + Src + '" "' + ExpandConstant('{tmp}\') + Patch[i] + '" "' + Saida + '"',
                  '', SW_HIDE, ewWaitUntilTerminated, rc) then rc := -1;
      if (rc <> 0) or not MesmoHash(HashDe(Saida), HNovo[i]) then
      begin
        Result := 'Não foi possível gerar o arquivo traduzido:' + #13#10 + Rel[i] + #13#10#13#10 +
                  'Confira se há espaço livre no disco. Nenhum arquivo do jogo foi alterado.';
        Exit;
      end;
      Gerado[i] := Saida;
    end;
  end;
  if SemCopia <> '' then
    SuppressibleMsgBox('A tradução já estava instalada nestes arquivos, sem cópia de segurança dos originais:' + SemCopia + #13#10#13#10 +
                       'Eles continuam traduzidos, mas o desinstalador não vai conseguir devolver os originais deles. ' +
                       'Para voltar ao original depois, use a verificação de integridade dos arquivos na Steam.',
                       mbInformation, MB_OK, IDOK);
end;

procedure DesfazAplicacao(Ate: Integer);
var
  i: Integer;
  Bak: String;
begin
  for i := 0 to Ate do
    if Gerado[i] <> '' then
    begin
      Bak := WizardDirValue + '\' + PASTA_RNR + '\backup\' + Rel[i];
      if FileExists(Bak) then FileCopy(Bak, WizardDirValue + '\' + Rel[i], False);
    end;
end;

procedure AplicaTraducao;
var
  i: Integer;
  Tgt, Bak, Erro: String;
begin
  Erro := '';
  for i := 0 to GetArrayLength(Rel) - 1 do
    if (Erro = '') and (Gerado[i] <> '') then
    begin
      Tgt := WizardDirValue + '\' + Rel[i];
      Bak := WizardDirValue + '\' + PASTA_RNR + '\backup\' + Rel[i];
      WizardForm.StatusLabel.Caption := 'Aplicando a tradução: ' + ExtractFileName(Rel[i]);
      if Estado[i] = 0 then
      begin
        ForceDirectories(ExtractFileDir(Bak));
        if not FileCopy(Tgt, Bak, False) or not MesmoHash(HashDe(Bak), HOrig[i]) then
          Erro := 'Não foi possível guardar a cópia de segurança de ' + Rel[i] + '.';
      end;
      if Erro = '' then
        if not FileCopy(Gerado[i], Tgt, False) or not MesmoHash(HashDe(Tgt), HNovo[i]) then
          Erro := 'Não foi possível gravar ' + Rel[i] + '. O arquivo pode estar em uso ou protegido.';
      if Erro <> '' then
      begin
        DesfazAplicacao(i);
        SuppressibleMsgBox(Erro + #13#10#13#10 + 'A instalação foi cancelada e os arquivos originais foram devolvidos.', mbError, MB_OK, IDOK);
        Abort;
      end;
    end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then AplicaTraducao;
end;

{ ---------- Desinstalação ---------- }

function InitializeUninstall: Boolean;
begin
  InitArquivos;
  Result := True;
  if JogoAbertoEm(ExpandConstant('{app}')) then
  begin
    SuppressibleMsgBox('O Attack on Titan 3 está aberto. Feche o jogo e rode o desinstalador de novo.', mbError, MB_OK, IDOK);
    Result := False;
  end;
end;

procedure RestauraOriginais;
var
  i: Integer;
  App, Tgt, Bak, H, Falhas: String;
begin
  App := ExpandConstant('{app}');
  Falhas := '';
  for i := 0 to GetArrayLength(Rel) - 1 do
  begin
    Tgt := App + '\' + Rel[i];
    Bak := App + '\' + PASTA_RNR + '\backup\' + Rel[i];
    if FileExists(Bak) then
    begin
      H := HashDe(Tgt);
      if (H = '') or MesmoHash(H, HNovo[i]) then
      begin
        if FileCopy(Bak, Tgt, False) and MesmoHash(HashDe(Tgt), HOrig[i]) then
          DeleteFile(Bak)
        else
          Falhas := Falhas + #13#10 + Rel[i];
      end
      else
        { o arquivo do jogo já é o original, ou o jogo foi atualizado: a cópia não é mais necessária }
        DeleteFile(Bak);
    end;
  end;
  if Falhas = '' then
    DelTree(App + '\' + PASTA_RNR + '\backup', True, True, True)
  else
    SuppressibleMsgBox('Não foi possível devolver estes arquivos originais:' + Falhas + #13#10#13#10 +
           'A cópia de segurança ficou em ' + App + '\' + PASTA_RNR + '\backup. ' +
           'Copie os arquivos de lá para a pasta do jogo, ou use a verificação de integridade na Steam.', mbError, MB_OK, IDOK);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then RestauraOriginais;
end;
