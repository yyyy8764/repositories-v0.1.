; Файл iichat3d.nsi
[Setup]
AppName=Iichat3D
AppVersion=1.0
DefaultDirName={pf}\Iichat3D
DefaultGroupName=Iichat3D
OutputBaseFilename=Iichat3D_Setup
Compression=lzma
SolidCompression=yes
PrivilegesRequired=admin
; Если вы хотите ставить только нужные файлы, поправьте Flags

[Files]
; front‑end build (где лежит electron.exe)
Source: "frontend\build\*"; DestDir: "{app}\frontend\build"; Flags: ignoreversion recursesubdirs overwrite
; backend (python‑сценарии, data, dll и т.п.)
Source: "backend\*"; DestDir: "{app}\backend"; Flags: ignoreversion recursesubdirs overwrite

[Icons]
Name: "{group}\Iichat3D"; Filename: "{app}\frontend\build\electron.exe"

[Run]
Filename: "{app}\frontend\build\electron.exe"; Description: "Запустить Iichат3D"; Flags: nowait postinstall
