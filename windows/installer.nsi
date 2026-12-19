; NSIS script for the Space Anarchy Windows installer.
;
; Built by windows/build-installer.sh, which first collects the game into
; dist/SpaceAnarchy. To run it by hand from the top of the source tree:
;   makensis -DVERSION=1.0.0 windows/installer.nsi

Unicode true

!ifndef VERSION
  !define VERSION "1.0.0"
!endif

!define APPNAME   "Space Anarchy"
!define EXENAME   "spaceanarchy.exe"
!define DISTDIR   "..\dist\SpaceAnarchy"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\SpaceAnarchy"

Name "${APPNAME}"
OutFile "..\dist\SpaceAnarchy-Setup-${VERSION}.exe"
InstallDir "$PROGRAMFILES64\${APPNAME}"
InstallDirRegKey HKLM "Software\SpaceAnarchy" "InstallDir"
RequestExecutionLevel admin
SetCompressor /SOLID lzma

!include "MUI2.nsh"

!define MUI_ICON   "spaceanarchy.ico"
!define MUI_UNICON "spaceanarchy.ico"
!define MUI_ABORTWARNING

!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXENAME}"
!define MUI_FINISHPAGE_RUN_TEXT "Play Space Anarchy now"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Space Anarchy (required)" SecGame
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "${DISTDIR}\${EXENAME}"
  File "${DISTDIR}\*.dll"
  File "spaceanarchy.ico"
  SetOutPath "$INSTDIR\data"
  File /r "${DISTDIR}\data\*.*"
  SetOutPath "$INSTDIR"

  WriteUninstaller "$INSTDIR\uninstall.exe"

  ; Start Menu shortcuts
  CreateDirectory "$SMPROGRAMS\${APPNAME}"
  CreateShortcut "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk" "$INSTDIR\${EXENAME}" "" "$INSTDIR\${EXENAME}" 0
  CreateShortcut "$SMPROGRAMS\${APPNAME}\Uninstall ${APPNAME}.lnk" "$INSTDIR\uninstall.exe"

  ; Entry in Settings > Apps / Add or Remove Programs
  WriteRegStr HKLM "Software\SpaceAnarchy" "InstallDir" "$INSTDIR"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\${EXENAME}"
  WriteRegStr HKLM "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNINSTKEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKLM "${UNINSTKEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoRepair" 1
SectionEnd

Section "Desktop shortcut" SecDesktop
  CreateShortcut "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\${EXENAME}" "" "$INSTDIR\${EXENAME}" 0
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecGame}    "The game, its artwork, sound and music, and a Start Menu entry."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop} "Put a Space Anarchy shortcut on the desktop."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  ; Remove only what the installer put there, so choosing an install folder
  ; that already held other files never deletes them
  Delete "$INSTDIR\${EXENAME}"
  Delete "$INSTDIR\*.dll"
  Delete "$INSTDIR\spaceanarchy.ico"
  RMDir /r "$INSTDIR\data"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"

  Delete "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk"
  Delete "$SMPROGRAMS\${APPNAME}\Uninstall ${APPNAME}.lnk"
  RMDir "$SMPROGRAMS\${APPNAME}"
  Delete "$DESKTOP\${APPNAME}.lnk"

  DeleteRegKey HKLM "${UNINSTKEY}"
  DeleteRegKey HKLM "Software\SpaceAnarchy"
SectionEnd
