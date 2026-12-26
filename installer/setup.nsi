; Sinhala Pin installer. Installs for the current user only, so no admin password is needed.
Unicode true
SetCompressor /SOLID lzma
ManifestDPIAware true
!include "MUI2.nsh"
!include "FileFunc.nsh"
!include "LogicLib.nsh"
!define NAME "Sinhala Pin"
!define VERSION "1.0.0"
!define DEV "Tehan"
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\SinhalaPin"

Name "${NAME}"
OutFile "..\out\SinhalaPin-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Sinhala Pin"
InstallDirRegKey HKCU "${UNKEY}" "InstallLocation"
RequestExecutionLevel user
BrandingText "${NAME} ${VERSION} by ${DEV}"
VIProductVersion "1.0.0.0"
VIAddVersionKey "ProductName" "${NAME}"
VIAddVersionKey "CompanyName" "${DEV}"
VIAddVersionKey "LegalCopyright" "Copyright © 2026 ${DEV}"
VIAddVersionKey "FileDescription" "${NAME} Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"

!define MUI_ICON "SinhalaPin.ico"
!define MUI_UNICON "SinhalaPin.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_WELCOMEPAGE_TITLE "Install Sinhala Pin"
!define MUI_WELCOMEPAGE_TEXT "Write Sinhala captions for CapCut in a small window that stays on top while you edit.$\r$\n$\r$\nIt installs for your Windows account only, so you don't need an admin password.$\r$\n$\r$\nMade by ${DEV}"
!define MUI_FINISHPAGE_TITLE "Sinhala Pin is ready"
!define MUI_FINISHPAGE_TEXT "Copy a line in Sinhala Pin, paste it into CapCut, then choose an FM font such as FM Abhaya.$\r$\n$\r$\nYou need an FM font on this PC. Without one, the caption shows English letters instead of Sinhala."
!define MUI_FINISHPAGE_RUN "$INSTDIR\SinhalaPin.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Open Sinhala Pin now"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; An open window would lock the files, so ask for it to be closed first.
!macro WaitForClose
  ${Do}
    FindWindow $0 "" "Sinhala Pin"
    ${If} $0 == 0
      ${ExitDo}
    ${EndIf}
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Sinhala Pin is open. Close it, then click Retry." /SD IDCANCEL IDRETRY +2
    Abort "Sinhala Pin is still open."
  ${Loop}
!macroend

Section "Install"
  !insertmacro WaitForClose
  SetOutPath "$INSTDIR"
  File "build\SinhalaPin.exe"
  File "..\SinhalaPin.ps1"
  File "..\fm.ps1"
  ${IfNot} ${FileExists} "$INSTDIR\settings.json"      ; keep settings when updating
    File "/oname=settings.json" "settings.default.json"
  ${EndIf}
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Sinhala Pin.lnk" "$INSTDIR\SinhalaPin.exe"
  ${GetParameters} $1                                   ; /NODESKTOP skips the desktop shortcut
  ClearErrors
  ${GetOptions} $1 "/NODESKTOP" $2
  ${If} ${Errors}
    CreateShortcut "$DESKTOP\Sinhala Pin.lnk" "$INSTDIR\SinhalaPin.exe"
    WriteRegDWORD HKCU "${UNKEY}" "DesktopShortcut" 1
  ${EndIf}
  WriteRegStr HKCU "${UNKEY}" "DisplayName" "${NAME}"
  WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNKEY}" "Publisher" "${DEV}"
  WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\SinhalaPin.exe"
  WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${UNKEY}" "EstimatedSize" "$0"
SectionEnd

Section "Uninstall"
  !insertmacro WaitForClose
  Delete "$INSTDIR\SinhalaPin.exe"
  Delete "$INSTDIR\SinhalaPin.ps1"
  Delete "$INSTDIR\fm.ps1"
  Delete "$INSTDIR\settings.json"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\Sinhala Pin.lnk"
  ReadRegDWORD $0 HKCU "${UNKEY}" "DesktopShortcut"      ; only remove a desktop shortcut that setup made
  ${If} $0 == 1
    Delete "$DESKTOP\Sinhala Pin.lnk"
  ${EndIf}
  DeleteRegKey HKCU "${UNKEY}"
SectionEnd
