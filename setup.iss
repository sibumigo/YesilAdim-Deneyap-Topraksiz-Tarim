[Setup]
AppId={{B7D9A2F1-4E3C-4891-A6F2-8D9E7C4B1A10}
AppName=YeşilAdım - Topraksız Tarım Asistanı
AppVersion=1.0.0
AppVerName=YeşilAdım 1.0.0
AppPublisher=YeşilAdım / Deneyap Tarım
AppPublisherURL=https://github.com/sibumigo/YesilAdim-Deneyap-Topraksiz-Tarim
AppSupportURL=https://github.com/sibumigo/YesilAdim-Deneyap-Topraksiz-Tarim/issues
DefaultDirName={autopf}\YesilAdim
DefaultGroupName=YeşilAdım
AllowNoIcons=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=installer
OutputBaseFilename=YesilAdim_Setup_v1.0.0
SetupIconFile=assets\icon.ico
UninstallDisplayIcon={app}\YesilAdim.exe
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "dist\YesilAdim.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "2_kurulum_ve_baglanti_rehberi.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "1_sistem_semasi.png"; DestDir: "{app}"; Flags: ignoreversion
Source: "3_deneyap_kart_kodu\3_deneyap_kart_kodu.ino"; DestDir: "{app}\3_deneyap_kart_kodu"; Flags: ignoreversion

[Icons]
Name: "{group}\YeşilAdım Topraksız Tarım Asistanı"; Filename: "{app}\YesilAdim.exe"
Name: "{group}\Kurulum ve Bağlantı Rehberi"; Filename: "{app}\2_kurulum_ve_baglanti_rehberi.md"
Name: "{group}\Deneyap Kart Kodu"; Filename: "{app}\3_deneyap_kart_kodu\3_deneyap_kart_kodu.ino"
Name: "{group}\{cm:UninstallProgram,YeşilAdım}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\YeşilAdım Topraksız Tarım Asistanı"; Filename: "{app}\YesilAdim.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\YesilAdim.exe"; Description: "{cm:LaunchProgram,YeşilAdım}"; Flags: nowait postinstall skipifsilent
