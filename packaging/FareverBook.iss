; Inno Setup script for Farever Book.
;
; Compiled by packaging/build.ps1, which passes AppVersion from meter/common.py:
;
;   ISCC.exe /DAppVersion=2.1 packaging\FareverBook.iss
;
; Installs per-user under %LOCALAPPDATA%\Programs: no UAC prompt.

#ifndef AppVersion
  #define AppVersion "0.0"
#endif

#define AppName "Farever Book"
#define AppExe "FareverBook.exe"

[Setup]
; Never regenerate: it's how Windows recognises an upgrade.
AppId={{8B4B1F2E-9C6A-4E7D-93A5-2F1D6C0B7A34}
AppName={#AppName}
AppVersion={#AppVersion}
; {code:InstallDir}: the former name's folder (FareverFrance) moves to
; FareverBook beside it, any other previous folder is kept
DefaultDirName={code:InstallDir}
UsePreviousAppDir=no
DefaultGroupName={#AppName}
; the Start menu's "Farever France" folder of the former name is not reused
UsePreviousGroup=no
DisableProgramGroupPage=yes
DisableDirPage=auto
; under `lowest`, {autopf} is %LOCALAPPDATA%\Programs
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=FareverBook-{#AppVersion}-Setup
SetupIconFile=..\assets\fareverbook.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName} {#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; The app must be stopped from its tray icon to detach its hook cleanly: the
; Restart Manager would force-kill it. [Code] asks instead.
CloseApplications=no
; its log always written, in %TEMP% ("Setup Log <date> #NNN.txt"): what an
; install that failed did, a player can send it
SetupLogging=yes

[Languages]
; English first: the default when Windows is in neither language
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[CustomMessages]
english.DesktopIcon=Create a &desktop shortcut
french.DesktopIcon=Créer un raccourci sur le &Bureau
english.Shortcuts=Shortcuts:
french.Shortcuts=Raccourcis :
english.LogFolder=Farever Book log folder
french.LogFolder=Dossier du journal de Farever Book
english.LaunchNow=Launch Farever Book now
french.LaunchNow=Lancer Farever Book maintenant
english.StillOpen=Farever Book is still open.%n%nRight-click its icon in the notification area (near the clock, click the ^ arrow if you don't see it) and choose "Stop the meter".%n%nStopping it this way detaches it cleanly from Farever. Then click Retry to continue %1.
french.StillOpen=Farever Book est encore ouvert.%n%nFais un clic droit sur son icône dans la zone de notification (près de l'horloge, clique sur la flèche ^ si tu ne la vois pas) et choisis « Arrêter le compteur ».%n%nL'arrêter ainsi le détache proprement de Farever. Clique ensuite sur Réessayer pour continuer %1.
english.StillBusy=Farever Book is still closing (its files are in use). Wait a few seconds, check that no FareverBook.exe is left in the Task Manager, then run the installation again.
french.StillBusy=Farever Book est encore en train de se fermer (ses fichiers sont utilisés). Patiente quelques secondes, vérifie qu'aucun FareverBook.exe ne reste dans le Gestionnaire des tâches, puis relance l'installation.
english.NoRights=Farever Book's folder can't be written to (Windows error %1):%n%n%2%n%nAn antivirus may protect it (Controlled folder access in Windows Security, say), or it was installed with administrator rights. Allow Farever Book in the antivirus, or uninstall Farever Book then install it again.
french.NoRights=Le dossier de Farever Book ne peut pas être modifié (erreur Windows %1) :%n%n%2%n%nUn antivirus le protège peut-être (Accès contrôlé aux dossiers dans Sécurité Windows, par exemple), ou il a été installé avec les droits administrateur. Autorise Farever Book dans l'antivirus, ou désinstalle Farever Book puis réinstalle-le.
english.TheInstall=the installation
french.TheInstall=l'installation
english.TheUninstall=the uninstallation
french.TheUninstall=la désinstallation

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopIcon}"; GroupDescription: "{cm:Shortcuts}"

[Files]
; the whole PyInstaller onedir output (exe + _internal)
Source: "..\dist\FareverBook\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\{cm:LogFolder}"; Filename: "{localappdata}\FareverBook"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchNow}"; Flags: nowait postinstall skipifsilent
; the app's own update (/SILENT): started again by itself
Filename: "{app}\{#AppExe}"; Flags: nowait skipifnotsilent

[InstallDelete]
; what the app's former name (Farever France) left behind: its executable and
; shortcuts (an upgrade keeps the folder it was installed in)
Type: files; Name: "{app}\FareverFrance.exe"
Type: filesandordirs; Name: "{autoprograms}\Farever France"
Type: files; Name: "{autodesktop}\Farever France.lnk"

[UninstallDelete]
; The bundle only: %LOCALAPPDATA%\FareverBook (the user's data) is kept,
; an upgrade uninstalls too.
Type: filesandordirs; Name: "{app}\_internal"

[Code]
{ The tray icon's hidden window class (TrayIcon._run in meter/winsys.py):
  more reliable than the executable name. }
const
  TrayClass = 'FareverBookTray';
  { the former name's, while an old version may still be the one running }
  OldTrayClass = 'FareverFranceTray';

function MeterRunning(): Boolean;
begin
  Result := (FindWindowByClassName(TrayClass) <> 0)
            or (FindWindowByClassName(OldTrayClass) <> 0);
end;

function AskToStopMeter(const Verb: String; Silent: Boolean): Boolean;
var
  i: Integer;
begin
  Result := True;
  { The app's own update (silent) closes it right after: wait up to 10 s
    first. }
  for i := 1 to 40 do
  begin
    if not MeterRunning() then
      Exit;
    Sleep(250);
  end;
  { Silent: a suppressed MsgBox returns Retry and would loop forever. }
  if Silent then
  begin
    Result := False;
    Exit;
  end;
  while MeterRunning() do
  begin
    if MsgBox(FmtMessage(CustomMessage('StillOpen'), [Verb]),
              mbError, MB_RETRYCANCEL) = IDCANCEL then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

const
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{8B4B1F2E-9C6A-4E7D-93A5-2F1D6C0B7A34}_is1';
  OldDirName = 'FareverFrance';

{ Where the previous version is installed, or ''. }
function PreviousDir(): String;
begin
  if not RegQueryStringValue(HKCU, UninstallKey, 'Inno Setup: App Path', Result) then
    Result := '';
  Result := RemoveBackslashUnlessRoot(Result);
end;

function IsOldDir(const Dir: String): Boolean;
begin
  Result := (Dir <> '') and (CompareText(ExtractFileName(Dir), OldDirName) = 0);
end;

function InstallDir(Param: String): String;
var
  Prev: String;
begin
  Prev := PreviousDir();
  if Prev = '' then
    Result := ExpandConstant('{autopf}\FareverBook')
  else if IsOldDir(Prev) then
    Result := AddBackslash(ExtractFileDir(Prev)) + 'FareverBook'
  else
    Result := Prev;
end;

var
  MovedFrom: String;

{ The former name's folder, once the new one is installed: only the app's
  files were there (the player's data lives in %LOCALAPPDATA%). }
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
    MovedFrom := PreviousDir();
  if (CurStep = ssPostInstall) and IsOldDir(MovedFrom)
     and (CompareText(MovedFrom, RemoveBackslashUnlessRoot(ExpandConstant('{app}'))) <> 0)
     and (FileExists(MovedFrom + '\FareverBook.exe') or FileExists(MovedFrom + '\FareverFrance.exe')) then
    DelTree(MovedFrom, True, True, True);
end;

{ The app's executable still open by one of its processes (the app, its
  overlays' host): it can't be opened for writing. The tray icon goes first,
  the processes may end a moment later (the game given back its display,
  the overlays closed): copying then failed, and a silent update (its
  messages suppressed) rolled back (2026-10-16). }
const
  GENERIC_WRITE = $40000000;
  OPEN_EXISTING = 3;
  INVALID_HANDLE_VALUE = -1;

function CreateFileW(Name: String; Access, Share: Cardinal; Security: Cardinal;
  Disposition, Flags: Cardinal; Template: Cardinal): Integer;
  external 'CreateFileW@kernel32.dll stdcall';
function CloseHandle(Handle: Integer): Boolean;
  external 'CloseHandle@kernel32.dll stdcall';
function GetLastError(): Cardinal;
  external 'GetLastError@kernel32.dll stdcall';

const
  ERROR_SHARING_VIOLATION = 32;

{ Opened for writing alone: 0 when it can be (or is not there), else
  Windows' error (32: still open by a process; 5: no right to write it). }
function WriteError(const Path: String): Cardinal;
var
  H: Integer;
begin
  Result := 0;
  if not FileExists(Path) then
    Exit;
  H := CreateFileW(Path, GENERIC_WRITE, 0, 0, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if H = INVALID_HANDLE_VALUE then
    Result := GetLastError()
  else
    CloseHandle(H);
end;

{ Before copying: up to 30 s for the app's processes to end. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Exe: String;
  i: Integer;
  Err: Cardinal;
begin
  Result := '';
  Exe := AddBackslash(ExpandConstant('{app}')) + '{#AppExe}';
  Log('Install folder: ' + ExpandConstant('{app}'));
  for i := 1 to 120 do
  begin
    Err := WriteError(Exe);
    if Err = 0 then
    begin
      Log('Executable free to replace: ' + Exe);
      Exit;
    end;
    if (i = 1) or (i mod 8 = 0) then
      Log(Format('Executable not writable (Windows error %d): %s', [Err, Exe]));
    { no right to write it: waiting won't help }
    if Err <> ERROR_SHARING_VIOLATION then
    begin
      Result := FmtMessage(CustomMessage('NoRights'), [IntToStr(Err), ExpandConstant('{app}')]);
      Log(Result);
      Exit;
    end;
    Sleep(250);
  end;
  Result := CustomMessage('StillBusy');
  Log(Result);
end;

function InitializeSetup(): Boolean;
begin
  Result := AskToStopMeter(CustomMessage('TheInstall'), WizardSilent);
end;

function InitializeUninstall(): Boolean;
begin
  Result := AskToStopMeter(CustomMessage('TheUninstall'), UninstallSilent);
end;
