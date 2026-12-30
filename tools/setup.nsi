; The installer for Windows, made by tools/build.py with NSIS: https://nsis.sourceforge.io/Docs/
;
; It puts the game in the player's own folder for programs, so nobody needs to be an administrator. With /S it says
; nothing, and with /START it starts the game after that: so the game brings itself up to date (src/updates.lua).
;
; build.py gives VERSION, NUMBERS (four of them), FOLDER with what is installed, REMOVE with the lines that take those files
; away again, and OUT.

Unicode true
!include MUI2.nsh
!include FileFunc.nsh
!include LogicLib.nsh

!define NAME "Omnomnibus"
!define ENTRY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}"

Name "${NAME}"
BrandingText "${NAME} ${VERSION}"
OutFile "${OUT}"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\${NAME}"
; Where it is already, for an update.
InstallDirRegKey HKCU "${ENTRY}" InstallLocation
; What is in it is compressed already, so anything stronger only takes longer.
SetCompressor zlib

VIProductVersion "${NUMBERS}"
VIFileVersion "${NUMBERS}"
VIAddVersionKey ProductName "${NAME}"
VIAddVersionKey ProductVersion "${VERSION}"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey FileDescription "${NAME}"
VIAddVersionKey CompanyName "Langmans"
VIAddVersionKey LegalCopyright "Langmans"

!define MUI_ICON omnomnibus.ico
!define MUI_UNICON omnomnibus.ico
!define MUI_WELCOMEPAGE_TEXT "$(ABOUT)"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${NAME}.exe"
; The box meant for a readme asks for the shortcut.
!define MUI_FINISHPAGE_SHOWREADME ""
!define MUI_FINISHPAGE_SHOWREADME_TEXT "$(DESKTOP_ICON)"
!define MUI_FINISHPAGE_SHOWREADME_FUNCTION AddDesktopIcon
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

; The first is for who has another language.
!macro Language NAME ABOUT DESKTOP OPEN SCORES
    !insertmacro MUI_LANGUAGE "${NAME}"
    LangString ABOUT ${LANG_${NAME}} "${ABOUT}"
    LangString DESKTOP_ICON ${LANG_${NAME}} "${DESKTOP}"
    LangString OPEN ${LANG_${NAME}} "${OPEN}"
    LangString SCORES ${LANG_${NAME}} "${SCORES}"
!macroend
!insertmacro Language English \
    "An arcade maze game with many themes.$\r$\n$\r$\nIt only comes for you, on this account, and changes nothing else on this computer. You can remove it in the list of apps of Windows." \
    "Put a shortcut on the desktop" \
    "Omnomnibus is still open. Close it, and try again." \
    "Remove your best scores, your choices, your own themes and what was taken from your games too?"
!insertmacro Language Dutch \
    "Een doolhofspel met veel thema's.$\r$\n$\r$\nHet komt alleen voor jou, op dit account, en verandert verder niets aan deze computer. Verwijderen kan in de lijst met apps van Windows." \
    "Zet een snelkoppeling op het bureaublad" \
    "Omnomnibus staat nog open. Sluit het, en probeer het opnieuw." \
    "Ook je beste scores, je keuzes, je eigen thema's en wat uit je games is gehaald verwijderen?"
!insertmacro Language German \
    "Ein Labyrinthspiel mit vielen Themen.$\r$\n$\r$\nEs wird nur für dich installiert, in diesem Konto, und ändert sonst nichts an diesem Computer. Entfernen kannst du es in der App-Liste von Windows." \
    "Verknüpfung auf dem Desktop anlegen" \
    "Omnomnibus ist noch offen. Schließe es und versuche es noch einmal." \
    "Auch deine Bestwerte, deine Einstellungen, deine eigenen Themen und alles aus deinen Spielen entfernen?"
!insertmacro Language Spanish \
    "Un juego de laberintos con muchos temas.$\r$\n$\r$\nSe instala solo para ti, en esta cuenta, y no cambia nada más en este equipo. Puedes quitarlo en la lista de aplicaciones de Windows." \
    "Poner un acceso directo en el escritorio" \
    "Omnomnibus sigue abierto. Ciérralo e inténtalo de nuevo." \
    "¿Quitar también tus récords, tus ajustes, tus propios temas y lo que se tomó de tus juegos?"
!insertmacro Language French \
    "Un jeu de labyrinthe avec beaucoup de thèmes.$\r$\n$\r$\nIl s'installe seulement pour toi, sur ce compte, et ne change rien d'autre sur cet ordinateur. Tu peux le supprimer dans la liste des applications de Windows." \
    "Mettre un raccourci sur le bureau" \
    "Omnomnibus est encore ouvert. Ferme-le et réessaie." \
    "Supprimer aussi tes records, tes réglages, tes propres thèmes et ce qui vient de tes jeux ?"
!insertmacro Language Russian \
    "Аркадная игра в лабиринте со множеством тем.$\r$\n$\r$\nОна ставится только для тебя, в этой учётной записи, и больше ничего на компьютере не меняет. Удалить её можно в списке приложений Windows." \
    "Поместить ярлык на рабочий стол" \
    "Omnomnibus ещё открыт. Закрой его и попробуй снова." \
    "Удалить также рекорды, настройки, свои темы и всё, что взято из твоих игр?"
!insertmacro Language Korean \
    "여러 테마가 있는 미로 게임입니다.$\r$\n$\r$\n이 계정에만 설치되며 컴퓨터의 다른 것은 바꾸지 않습니다. Windows의 앱 목록에서 제거할 수 있습니다." \
    "바탕 화면에 바로 가기 만들기" \
    "Omnomnibus가 아직 열려 있습니다. 닫고 다시 시도하세요." \
    "최고 점수, 설정, 직접 만든 테마, 게임에서 가져온 파일도 제거할까요?"

Function AddDesktopIcon
    CreateShortcut "$DESKTOP\${NAME}.lnk" "$INSTDIR\${NAME}.exe"
FunctionEnd

; Waits until the game is closed: a program that runs cannot be written to. An update comes while it is closing, so it gets
; ten seconds before anybody is asked something.
!macro WaitUntilClosed
    StrCpy $0 0
    ${DoWhile} ${FileExists} "$INSTDIR\${NAME}.exe"
        ClearErrors
        FileOpen $1 "$INSTDIR\${NAME}.exe" a
        ${IfNot} ${Errors}
            FileClose $1
            ${ExitDo}
        ${EndIf}
        IntOp $0 $0 + 1
        ${If} $0 > 40
            MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(OPEN)" IDRETRY +2
            Abort
        ${EndIf}
        Sleep 250
    ${Loop}
!macroend

Section
    !insertmacro WaitUntilClosed
    SetOutPath "$INSTDIR"
    File /r "${FOLDER}\*"
    WriteUninstaller "$INSTDIR\uninstall.exe"
    CreateShortcut "$SMPROGRAMS\${NAME}.lnk" "$INSTDIR\${NAME}.exe"

    WriteRegStr HKCU "${ENTRY}" DisplayName "${NAME}"
    WriteRegStr HKCU "${ENTRY}" DisplayVersion "${VERSION}"
    WriteRegStr HKCU "${ENTRY}" DisplayIcon "$INSTDIR\${NAME}.exe"
    WriteRegStr HKCU "${ENTRY}" Publisher "Langmans"
    WriteRegStr HKCU "${ENTRY}" URLInfoAbout "https://github.com/Langmans/Omnomnibus"
    WriteRegStr HKCU "${ENTRY}" InstallLocation "$INSTDIR"
    WriteRegStr HKCU "${ENTRY}" UninstallString '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKCU "${ENTRY}" QuietUninstallString '"$INSTDIR\uninstall.exe" /S'
    WriteRegDWORD HKCU "${ENTRY}" NoModify 1
    WriteRegDWORD HKCU "${ENTRY}" NoRepair 1
    ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
    WriteRegDWORD HKCU "${ENTRY}" EstimatedSize $0

    ${GetParameters} $0
    ClearErrors
    ${GetOptions} $0 "/START" $1
    ${IfNot} ${Errors}
        Exec '"$INSTDIR\${NAME}.exe"'
    ${EndIf}
SectionEnd

Section Uninstall
    !insertmacro WaitUntilClosed
    ; Only what was put there, as somebody may have chosen a folder with other things in it (/D=).
    !include "${REMOVE}"
    Delete "$INSTDIR\uninstall.exe"
    RMDir "$INSTDIR"
    Delete "$SMPROGRAMS\${NAME}.lnk"
    Delete "$DESKTOP\${NAME}.lnk"
    DeleteRegKey HKCU "${ENTRY}"
    MessageBox MB_YESNO|MB_ICONQUESTION|MB_DEFBUTTON2 "$(SCORES)" /SD IDNO IDNO +2
    RMDir /r "$APPDATA\${NAME}"
SectionEnd
