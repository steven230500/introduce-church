Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!define ProductKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\Introduce"
Name "Introduce"
OutFile "..\Introduce-Windows-Setup-${VERSION}.exe"
RequestExecutionLevel user
SetCompressor /SOLID lzma
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "Introduce"
VIAddVersionKey "FileDescription" "Introduce Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" ""
!define MUI_ICON "..\windows\runner\resources\app_icon.ico"
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\app\Introduce.exe"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Spanish"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Introduce requires 64-bit Windows."
    Abort
  ${EndIf}
  StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Introduce"
FunctionEnd

Section
  SetOutPath "$INSTDIR\app"
  File /r "..\dist\Introduce\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Introduce.lnk" "$INSTDIR\app\Introduce.exe"
  WriteRegStr HKCU "${ProductKey}" "DisplayName" "Introduce"
  WriteRegStr HKCU "${ProductKey}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${ProductKey}" "DisplayIcon" "$INSTDIR\app\Introduce.exe"
  WriteRegStr HKCU "${ProductKey}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${ProductKey}" "NoModify" 1
  WriteRegDWORD HKCU "${ProductKey}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Introduce"
  Delete "$SMPROGRAMS\Introduce.lnk"
  RMDir /r "$INSTDIR\app"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${ProductKey}"
SectionEnd
