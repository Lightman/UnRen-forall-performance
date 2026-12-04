@echo off

:: Original Author:
:: UnRen.bat by Sam - https://f95zone.com/members/sam.7899/ ^& Gideon - https://f95zone.to/members/gideon.21585/
:: https://f95zone.to/threads/unren-bat-v1-0-11d-rpa-extractor-rpyc-decompiler-console-developer-menu-enabler.3083/

:: Modified by VepsrP - https://f95zone.to/members/vepsrp.329951/
:: https://f95zone.to/threads/unrengui-unren-forall-v9-4-unren-powershell-forall-v9-4-unren-old.92717/

:: UnRen-current.bat - UnRen Script for Ren'Py >= 8
:: heavily modified by (SM) aka JoeLurmel @ f95zone.to, https://f95zone.to/threads/92717/post-17110063/
:: This script is licensed under GNU GPL v3 — see LICENSE for details

:: Purpose:
:: This script is designed to automate the process of extracting and decompiling Ren'Py games.

:: Using:
:: rpatool - https://github.com/Shizmob/rpatool
:: rpatool2 - extract RPA via renpy.loader, Version 0.1 by JoeLurmel
:: unrpyc - https://github.com/CensoredUsername/unrpyc
:: altrpatool - Modified version of rpatool by JoeLurmel based on the version found in UnRen script by VepsrP.

:: Get the current code page
for /f "tokens=2 delims=:" %%a in ('%SystemRoot%\System32\chcp.com') do set "OLD_CP=%%a"
set "OLD_CP=%OLD_CP: =%"
:: Switch to code page 65001 for UTF-8
"%SystemRoot%\System32\chcp.com" 65001 >nul


:: In case it contains spaces, we need to use a temporary variable to avoid issues with delayed expansion
set "TEMPDIR=%~1"
if "%~1" == "--norelaunch" set "TEMPDIR=%~2"

set "NEW_COLS=110"
set "NEW_LINES=60"
set /a "NEW_LINES_UP=%NEW_LINES%+5"
if not defined WT_SESSION goto :_no_wt
if "%~1" == "--norelaunch" goto :_no_wt
wt.exe --size %NEW_COLS%,%NEW_LINES% "%SystemRoot%\System32\cmd.exe" /c ""%~f0" --norelaunch "%TEMPDIR%""
exit /b
:_no_wt


setlocal enabledelayedexpansion
:: DO NOT MODIFY BELOW THIS LINE unless you know what you're doing
:: Define various global names
set "NAME=current"
set "VERSION=v9.8.26 - 11/28/26"
title UnRen-%NAME%.bat - %VERSION%
set "URL_REF=https://f95zone.to/threads/92717/post-17110063/"
set "SCRIPTDIR=%~dp0"
set "SCRIPTNAME=%~nx0"
set "BASENAME=%SCRIPTNAME:.bat=%"
set "UNRENLOG=%TEMP%\%BASENAME%.log"
set "REGEXE=%SystemRoot%\System32\reg.exe"


:: Initializing debug mode
set "DEBUGREDIR=1>nul 2>>"%UNRENLOG%""
set "DEBUGLEVEL=0"
set "NOCLS=0"
if exist "%UNRENLOG%" del /f /q "%UNRENLOG%" >nul

:: Definition of reusable texts not language dependent
set "GRY=[90m"
set "RED=[91m"
set "ORG=[38;5;208m"
set "GRE=[92m"
set "YEL=[93m"
set "MAG=[95m"
set "CYA=[96m"
set "RES=[0m"

set "EMPTY=[      ]"
set "NOK=[  %RED%NOK%RES% ]"
set "OK=[  %GRE%OK%RES%  ]"
set "SKIP=[ %CYA%SKIP%RES% ]"
set "WARN=[ %ORG%WARN%RES% ]"
set "INFO=[ %CYA%INFO%RES% ]"


:: Set default values
set "MDEFS=acefg"
set "MDEFS2=12acefg"
set "_7ZIPLOC=%ProgramFiles%\7-Zip\7z.exe"
set "CTIME=5"
set "PROCESSALL=0"
set "OVERWRITE=0"
set "NOBACKUP=0"
:: External configuration file for LNG, MDEFS, MDEFS2 and CTIME.
set "UNREN_CFG=%SCRIPTDIR%UnRen-cfg.txt"
set "OLD_UNREN_CFG=%SCRIPTDIR%UnRen-cfg.bat"
if exist "%OLD_UNREN_CFG%" if not exist "%UNREN_CFG%" (
    move /y "%OLD_UNREN_CFG%" "%UNREN_CFG%" %DEBUGREDIR%
)
:: Load external configuration
if exist "%UNREN_CFG%" (
    for /f "usebackq tokens=1,* delims== " %%A in ("%UNREN_CFG%") do (
        if /i "%%A"=="set" (
            set %%B
        )
    )
)

:: Defined from external configuration file
if defined LNG call :lngtest

if not defined LNG call :CheckLanguage

if "%LNG%" == "zh" (
    if "%LOCALE%" == "fr-FR" (
        "%SystemRoot%\System32\chcp.com" 936 %DEBUGREDIR%
    ) else (
        "%SystemRoot%\System32\chcp.com" %OLD_CP% %DEBUGREDIR%
    )
) else if "%LNG%" == "ru" (
    "%SystemRoot%\System32\chcp.com" %OLD_CP% %DEBUGREDIR%
)

call :CheckPowershell

:: Use built-in DATE and TIME variables for instant startup logging
set "formatted_date=%DATE%"
set "formatted_time=%TIME:~0,8%"
set "formatted_time=!formatted_time: =0!"


:: Start the Log
>> "%UNRENLOG%" echo.
echo UnRen-%NAME%.bat %VERSION%, started on %formatted_date% at %formatted_time% >> "%UNRENLOG%"
>> "%UNRENLOG%" echo.


set "ANYKEY.en=Press any key to exit"
set "ANYKEY.fr=Appuyez sur une touche pour quitter"
set "ANYKEY.es=Presione cualquier tecla para salir"
set "ANYKEY.it=Premere un tasto per uscire"
set "ANYKEY.de=Drücken Sie eine beliebige Taste, um zu beenden"
set "ANYKEY.ru=Нажмите любую клавишу для выхода"
set "ANYKEY.zh=按任意键退出"

:: Specific check for Windows 7, as it does not support ANSI colors by default.
::If Ansicon is not installed, display a warning message and exit the script.
set "OSVERS=10.0"
if not exist "%SystemRoot%\System32\curl.exe" for /f "tokens=4-5 delims=. " %%i in ('ver') do set OSVERS=%%i.%%j
if "%OSVERS%" == "6.1" (
    if exist "%SystemRoot%\ansicon.exe" (
        "%SystemRoot%\ansicon.exe" -i %DEBUGREDIR%
    ) else (
        set "ansmsg1.en=Warning: ANSI colors not supported on Windows 7 without Ansicon."
        set "ansmsg1.fr=Attention : les couleurs ANSI ne sont pas prises en charge sur Windows 7 sans Ansicon."
        set "ansmsg1.es=Advertencia: Colores ANSI no soportados en Windows 7 sin Ansicon."
        set "ansmsg1.it=Attenzione: colori ANSI non supportati su Windows 7 senza Ansicon."
        set "ansmsg1.de=Warnung: ANSI Farben nicht unterstuetzt auf Windows 7 ohne Ansicon."
        set "ansmsg1.ru=Предупреждение: ANSI-цвета не поддерживаются на Windows 7 без Ansicon."
        set "ansmsg1.zh=注意：Windows 7 无 Ansicon 不支持 ANSI 颜色。"

        set "ansmsg2.en=Please download Ansicon from https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.fr=Veuillez télécharger Ansicon depuis https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.es=Por favor, descargue Ansicon desde https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.it=Per favore, scarica Ansicon da https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.de=Bitte laden Sie Ansicon von https://github.com/adoxa/ansicon/releases herunter"
        set "ansmsg2.ru=Пожалуйста, загрузите Ansicon с https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.zh=请从 https://github.com/adoxa/ansicon/releases 下载 Ansicon"

        set "ansmsg3.en=Extract x86/x64 directory content to %SystemRoot% and it will be used automatically."
        set "ansmsg3.fr=Extrayez le contenu du répertoire x86/x64 dans %SystemRoot% et il sera utilisé automatiquement."
        set "ansmsg3.es=Extraiga el contenido del directorio x86/x64 a %SystemRoot% y se usara automaticamente."
        set "ansmsg3.it=Estrae il contenuto del cartella x86/x64 in %SystemRoot% e verra' usato automaticamente."
        set "ansmsg3.de=Extrahieren Sie den Inhalt des Verzeichnisses x86/x64 in %SystemRoot% und es wird automatisch verwendet."
        set "ansmsg3.ru=Извлеките содержимое каталога x86/x64 в %SystemRoot% и он будет использоваться автоматически."
        set "ansmsg3.zh=将 x86/x64 目录内容提取到 %SystemRoot% 并且它将自动使用。"

        echo.
        echo !ansmsg1.%LNG%!
        echo.
        echo !ansmsg2.%LNG%!
        echo !ansmsg3.%LNG%!
        echo.
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    )
)


:: Definition of reusable texts
:: language dependent here, defined for each supported language.
:: The script will use the appropriate one based on the detected or selected language.
(
set "ARIGHT.en=Please run this script as an administrator to add the entry."
set "ARIGHT.fr=Veuillez exécuter ce script en tant qu'administrateur pour ajouter l'entrée."
set "ARIGHT.es=Por favor, ejecute este script como administrador para agregar la entrada."
set "ARIGHT.it=Per favore, esegui questo script come amministratore per aggiungere la voce."
set "ARIGHT.de=Bitte führen Sie dieses Skript als Administrator aus, um den Eintrag hinzuzufügen."
set "ARIGHT.ru=Пожалуйста, запустите этот скрипт от имени администратора, чтобы добавить элемент."
set "ARIGHT.zh=请以管理员身份运行此脚本以添加条目。"

set "FDELETE.en=Failed to delete:"
set "FDELETE.fr=Échec de la suppression :"
set "FDELETE.es=No se pudo eliminar:"
set "FDELETE.it=Impossibile eliminare:"
set "FDELETE.de=Fehler beim Löschen von:"
set "FDELETE.ru=Не удалось удалить:"
set "FDELETE.zh=无法删除："

set "FCREATE.en=Failed to create:"
set "FCREATE.fr=Impossible de créer :"
set "FCREATE.es=No se pudo crear:"
set "FCREATE.it=Impossibile creare:"
set "FCREATE.de=Die Erstellung von ist fehlgeschlagen:"
set "FCREATE.ru=Не удалось создать:"
set "FCREATE.zh=创建失败："

set "FMOVE.en=Failed to move:"
set "FMOVE.fr=Impossible de déplacer :"
set "FMOVE.es=No se pudo mover:"
set "FMOVE.it=Impossibile spostare:"
set "FMOVE.de=Fehler beim Verschieben von:"
set "FMOVE.ru=Не удалось переместить:"
set "FMOVE.zh=移动失败："

set "APRESENT.en=Option already installed."
set "APRESENT.fr=Option déjà installée."
set "APRESENT.it=Opzione già installata."
set "APRESENT.es=Opción ya instalada."
set "APRESENT.de=Option bereits installiert."
set "APRESENT.ru=Опция уже установлена."
set "APRESENT.zh=选项已安装。"

set "TWRM.en=This will remove:"
set "TWRM.fr=Cela supprimera :"
set "TWRM.it=Questo rimuoverà:"
set "TWRM.es=Esto eliminará:"
set "TWRM.de=Dies wird entfernen:"
set "TWRM.ru=Это удалит:"
set "TWRM.zh=这将移除："

set "TWADD.en=This will add:"
set "TWADD.fr=Cela ajoutera:"
set "TWADD.it=Questo aggiungerà:"
set "TWADD.es=Esto añadirá:"
set "TWADD.de=Dies wird hinzufügen:"
set "TWADD.ru=Это добавит:"
set "TWADD.zh=这将添加："

set "INCASEOF.en=In case of problem, please refer to:"
set "INCASEOF.fr=En cas de problème, veuillez vous référer à :"
set "INCASEOF.it=In caso di problemi, si prega di fare riferimento a:"
set "INCASEOF.es=En caso de problemas, consulte:"
set "INCASEOF.de=Im Falle von Problemen wenden Sie sich bitte an:"
set "INCASEOF.ru=В случае проблемы обратитесь к:"
set "INCASEOF.zh=如果出现问题，请参考："

set "INCASEDEL.en=In case of problem, delete the following files/dirs:"
set "INCASEDEL.fr=En cas de problème, supprimez le(s) fichier(s)/répertoire(s) suivants :"
set "INCASEDEL.it=In caso di problemi, eliminare i seguenti file/directory:"
set "INCASEDEL.es=En caso de problemas, elimine los siguientes archivos/directorios:"
set "INCASEDEL.de=Im Falle von Problemen löschen Sie die folgenden Dateien/Verzeichnisse:"
set "INCASEDEL.ru=В случае проблемы удалите следующие файлы/каталоги:"
set "INCASEDEL.zh=如果出现问题，请删除以下文件/目录："

set "UNDWNLD.en=Unable to download:"
set "UNDWNLD.fr=Impossible de télécharger :"
set "UNDWNLD.es=No se puede descargar:"
set "UNDWNLD.it=Impossibile scaricare:"
set "UNDWNLD.de=Download nicht möglich:"
set "UNDWNLD.ru=Не удалось загрузить:"
set "UNDWNLD.zh=无法下载："

set "UNINSTALL.en=Unable to install:"
set "UNINSTALL.fr=Impossible d'installer :"
set "UNINSTALL.es=No se puede instalar:"
set "UNINSTALL.it=Impossibile installare:"
set "UNINSTALL.de=Installation nicht möglich:"
set "UNINSTALL.ru=Не удалось установить:"
set "UNINSTALL.zh=无法安装："

set "UNEXTRACT.en=Unable to extract:"
set "UNEXTRACT.fr=Impossible d'extraire :"
set "UNEXTRACT.es=No se puede extraer:"
set "UNEXTRACT.it=Impossibile estrarre:"
set "UNEXTRACT.de=Fehler beim Entpacken von:"
set "UNEXTRACT.ru=Не удалось извлечь:"
set "UNEXTRACT.zh=无法提取："

set "FNOTFOUND.en=File not found:"
set "FNOTFOUND.fr=Fichier introuvable :"
set "FNOTFOUND.es=Archivo no encontrado:"
set "FNOTFOUND.it=File non trovato:"
set "FNOTFOUND.de=Datei nicht gefunden:"
set "FNOTFOUND.ru=Файл не найден:"
set "FNOTFOUND.zh=找不到文件："

set "ENTERYN.en=Enter [Y/N] (default N):"
set "ENTERYN.fr=Entrez [O/N] (par défaut N) :"
set "ENTERYN.es=Ingrese [S/N] (predeterminado N):"
set "ENTERYN.it=Inserisci [S/N] (predefinito N):"
set "ENTERYN.de=Geben Sie [J/N] ein (Standard N):"
set "ENTERYN.ru=Введите [Y/N] (по умолчанию N):"
set "ENTERYN.zh=输入 [Y/N]（默认 N）："

set "CLEANUP.en=Cleaning up temporary files"
set "CLEANUP.fr=Nettoyage des fichiers temporaires"
set "CLEANUP.es=Limpiando archivos temporales"
set "CLEANUP.it=Pulizia dei file temporanei"
set "CLEANUP.de=Bereinigen temporärer Dateien"
set "CLEANUP.ru=Очистка временных файлов"
set "CLEANUP.zh=清理临时文件"

set "UNACONT.en=Unable to continue."
set "UNACONT.fr=Impossible de continuer."
set "UNACONT.es=No se puede continuar."
set "UNACONT.it=Impossibile continuare."
set "UNACONT.de=Kann nicht fortgesetzt werden."
set "UNACONT.ru=Не удалось продолжить."
set "UNACONT.zh=无法继续。"

set "NOTFOUND.en=No file(s) found"
set "NOTFOUND.fr=Pas de fichier(s) trouvé(s)"
set "NOTFOUND.es=No se han encontrado archivos(s)"
set "NOTFOUND.it=Nessun file trovato"
set "NOTFOUND.de=Keine Datei(en) gefunden"
set "NOTFOUND.ru=Файл(ы) не найден(ы)"
set "NOTFOUND.zh=找不到檔案"

set "LOGCHK.en=Please check the '%UNRENLOG%' for details."
set "LOGCHK.fr=Veuillez consulter le '%UNRENLOG%' pour plus de détails."
set "LOGCHK.es=Por favor, consulte el '%UNRENLOG%' para más detalles."
set "LOGCHK.it=Controlla il '%UNRENLOG%' per ulteriori dettagli."
set "LOGCHK.de=Bitte überprüfen Sie das '%UNRENLOG%' auf Einzelheiten."
set "LOGCHK.ru=Пожалуйста, проверьте '%UNRENLOG%' для получения дополнительных сведений."
set "LOGCHK.zh=请查看 '%UNRENLOG%' 以了解详情。"

set "UNIT.en=bytes"
set "UNIT.fr=octets"
set "UNIT.es=bytes"
set "UNIT.it=byte"
set "UNIT.de=Bytes"
set "UNIT.ru=байт"
set "UNIT.zh=字节"

set "decm10a.en=to"
set "decm10a.fr=vers"
set "decm10a.es=a"
set "decm10a.it=a"
set "decm10a.de=nach"
set "decm10a.ru=в"
set "decm10a.zh=到"
)
:: End of reusable texts


:: Window size variables already initialized above

if not defined WT_SESSION (
    REM Set the cmd screen size with backup of old settings (pure batch numeric check)
    set "count=0"
    for /f "tokens=*" %%A in ('"%SystemRoot%\System32\mode.com" con') do (
        for %%B in (%%A) do (
            set "num="
            set /a "num=%%B" 2>nul
            if "!num!" == "%%B" if !num! GEQ 10 (
                set /a count+=1
                if !count! EQU 1 set "ORIG_LINES=!num!"
                if !count! EQU 2 set "ORIG_COLS=!num!"
            )
        )
    )
    %SystemRoot%\System32\mode.com con: cols=%NEW_COLS% lines=%NEW_LINES% %DEBUGREDIR%
)

:: Run only one time
:thanks
%REGEXE% query "HKCU\Software\UnRen" /v Thanks %DEBUGREDIR%
if %errorlevel% EQU 0 (
    goto :nothanks
)

set "thanks4.en=May the Force be with those who support me:"
set "thanks4.fr=Que la Force soit avec celles et ceux qui me soutiennent :"
set "thanks4.es=Que la Fuerza esté con quienes me apoyan:"
set "thanks4.it=Che la Forza sia con chi mi supporta:"
set "thanks4.de=Möge die Macht mit denen sein, die mich unterstützen:"
set "thanks4.ru=Пусть Сила будет с теми, кто поддерживает меня:"
set "thanks4.zh=愿原力与你们这些支持我的人同在："

set "thanks5.en=Like the Force, I'm grateful to all who support me on f95zone. Thank you"
set "thanks5.fr=Comme la Force, je remercie tous ceux qui me soutiennent sur f95zone. Merci"
set "thanks5.es=Como la Fuerza, estoy agradecido a todos los que me apoyan en f95zone. Gracias"
set "thanks5.it=Come la Forza, sono grato a tutti quelli che mi supportano su f95zone. Grazie"
set "thanks5.de=Wie die Macht, bin ich dankbar zu allen, die mich auf f95zone unterstutzen. Danke"
set "thanks5.ru=Как Сила, я благодарен всем, кто поддерживает меня на f95zone. Спасибо"
set "thanks5.zh=就如原力,我深感所有支持我的人。 谢谢"

color 0f
echo.
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠟⣛⣉⣉⣁⣀⡨⣭⣙⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⢛⣡⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣜⢿⡿⠿⠿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⠋⣁⣈⣉⡙⠛⠋⠉⠉⠉⣉⣩⣭⣭⣭⣭⣿⣿⣿⣿⣿⣿⣶⣶⣬⣭⣭⣛⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢋⡴⠿⣻⣿⣷⣶⣶⣶⣾⣿⣿⣿⣿⣿⣛⣻⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣝⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⢀⣤⠾⠟⠛⠛⠛⠛⠻⠿⢿⣿⣟⠿⠿⠿⠿⠷⠀⠈⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢿⣿⣷⢻⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⣠⡾⠋⠀⠠⠶⠶⣶⣶⣶⣶⣿⣿⣿⣿⣷⣤⣤⣤⣤⡤⠄⠀⠙⠿⠿⠿⠿⣿⣿⣿⣿⣿⣷⡻⣿⣆⢿⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⣵⣿⣴⠶⠛⠁⣀⣀⣀⣉⠛⠿⠿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣄⣤⣦⡘⢿⣶⣿⣿⣿⣿⣿⣿⣮⢻⡘⣿⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⣼⠟⢋⣤⣶⠾⠿⠿⠿⠿⠿⡿⠦⠀⠀⠀⠀⠠⠴⠒⠲⠿⣿⡀⠀⠁⠀⠀⣙⢿⣿⣿⠻⣷⣍⡛⠿⠻⣷⣷⡘⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⣼⠃⣴⣿⣯⠔⣀⣤⣤⡤⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠷⠀⠀⠀⠤⣌⠻⣿⣿⡶⣶⣍⡻⣷⣄⠈⢿⣧⠸⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠏⣼⠃⣼⣿⣿⡿⣾⡿⠛⠁⣠⣴⣾⣿⠿⠛⠁⠀⣀⣀⣠⣤⣤⣤⣤⣤⣀⠀⣠⣄⠈⢧⠘⣏⠇⢻⣏⠻⣿⣿⣆⠀⢿⣇⢻⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⢠⠃⠠⠟⣩⡟⠀⠟⢀⣴⣿⣿⣿⢏⣡⡄⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⡈⠃⠀⠀⠀⠙⢷⡀⠙⠿⠀⠸⣿⢸⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⡟⠀⠈⠀⢀⣼⣿⠇⡰⢀⣾⣿⣿⣿⣿⣿⣿⢠⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧⠀⢰⡀⠀⠀⠀⠃⠀⠀⠀⠀⢿⢸⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⡿⢰⠀⠀⠀⠾⠟⢻⣿⠃⣼⣿⣿⣿⣿⣿⣿⣿⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡆⣿⣷⡀⠀⠀⠀⠀⠀⠀⠀⢸⢀⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⢡⡇⢠⠀⠀⠀⢀⡟⠁⢰⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠸⢸⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⢃⣿⡓⠛⠀⠀⠀⠀⡄⠀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⢸⠛⠋⠀⠀⠀⠀⢰⠁⢠⣿⣿⣯⣴⣶⣤⡉⠙⠛⠛⠛⠿⣿⣿⣿⡿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⡸⣆⠀⠀⠀⠀⠀⢸⠀⣾⣿⣿⣿⣿⣉⣴⡖⠐⠀⣤⡘⢷⣿⣿⣿⣷⣿⠿⠿⠛⠉⠉⠁⠀⠀⠈⠛⢿⡿⠉⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⢱⡯⠴⠒⠀⢀⣇⠀⢰⣿⣿⣿⣿⣿⣿⣿⣝⣷⣿⣿⣭⣿⣿⣿⣿⣿⡟⠀⣠⠠⢤⣄⠢⢀⣄⡀⠀⠀⣀⣤⡄⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⡄⣀⡀⠀⠀⣿⣿⣆⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⣿⣿⣿⣧⣿⣿⣿⣿⣟⡿⠿⢟⣡⣶⣾⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⠿⣋⣵⠞⠉⠀⠀⠀⠘⢿⡟⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⣤⢄⣿⣿⣿⣿⣿⣿
echo                          ⡿⢛⣵⠾⠋⠀⠀⠀⠀⠀⢠⡞⠀⣰⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⣿⣿⣿⣿⣿⣿⣧⣿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⢀⣀⢀⣾⡟⣼⣿⣿⣿⣿⣿⣿
echo                          ⡴⠟⠁⠀⠀⠀⠀⠀⠀⣰⡟⠀⢠⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⢟⣵⣿⣿⣿⣿⣿⣿⣿⣦⡌⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⢠⡿⠿⡿⢋⣼⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⠀⢀⣿⡇⠀⣼⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣡⣾⣿⡛⣻⣿⣿⣿⠿⢿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠁⠀⢠⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⡇⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣦⣀⣠⣴⣦⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠏⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⠀⣾⣿⡇⢸⣿⣿⣿⡻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⢻⣿⣿⣿⣿⣿⣿⣧⢻⣿⣿⣿⣿⣿⣿⠏⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣧⠘⣿⣿⣿⣷⠹⣿⣿⣿⣿⣟⣥⣬⣍⣉⣉⡙⠛⠿⠛⠿⢿⣿⣿⣿⣿⣷⣿⣿⣿⣿⡿⢫⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⠀⢹⣿⣿⡄⢻⣿⣿⣿⣧⡹⣿⣿⣿⣿⣿⣿⣿⣻⢿⣿⣷⣶⣶⣶⣶⣴⢶⣬⡟⣿⣿⣿⡿⢋⢴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣷⡈⢿⣿⣿⣿⣷⡘⢿⣿⣿⣿⣿⣿⣿⣷⣶⣭⣭⣭⣭⣭⣶⣿⣿⣷⣿⣿⠟⠁⠹⣷⡙⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⠀⡄⠀⢿⣿⣿⣷⡈⢿⣿⣿⣿⣷⣄⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⣿⣿⡿⠟⠁⠀⠢⡱⠌⠻⣮⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⠀⢸⡇⠀⠈⢿⣿⣿⣿⡌⢿⣿⣿⣿⣿⣧⡈⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠋⢰⡆⢧⠀⠀⠀⠀⢰⣝⢷⣜⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⠀⠀⠀⣰⠟⠁⠀⠀⠈⣿⡟⣿⣿⣆⠻⣿⣿⣿⣿⣷⡀⣭⣛⡛⠛⠛⠙⠛⠛⠛⠛⠋⠀⠀⢸⣿⠸⠀⠀⠀⠀⠀⢻⣦⡹⣦⡻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⠀⠀⢀⣤⣾⣥⣶⠀⠀⠀⠀⠘⢿⣞⣿⣿⣦⠙⣿⣿⣿⣿⣿⣿⣿⣿⣦⡀⠀⣀⡀⠀⠀⠀⠀⠀⢸⡏⠀⡇⢀⣀⣀⣀⣠⣿⣿⣌⢳⡙⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo                          ⢸⣷⣿⣿⣿⣿⣿⠀⣾⡆⠀⠀⠈⢻⣎⢿⣿⣷⡌⢿⣿⣿⣿⣿⣿⣿⣿⡿⠿⢟⡁⠀⠀⠀⢀⣴⡟⢀⡀⠁⢸⣿⣿⣿⣿⣿⣿⣿⣷⡙⣄⢪⣝⡻⢿⣿⣿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⠀⣿⣿⠀⠀⠀⠀⠙⣷⣿⣿⣿⣦⠙⣿⣿⣿⣿⣿⣶⣾⣿⣿⠟⠁⢀⣴⣿⡟⢠⣿⣿⡄⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⡌⣦⠹⣿⣷⡝⢿⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⠀⣿⣿⡄⠀⠀⠀⠀⠈⠻⣿⣿⣿⣷⣌⠻⣿⣿⣿⣿⣿⠟⠁⠀⢠⣿⡿⠋⠀⣾⣿⣿⣷⠀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⠟⣰⣿⣿⣿⡌⣿⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣦⣿⣿⣇⠀⠀⠀⠀⠀⠀⠀⠙⠻⢿⡿⢃⣿⣿⣿⠟⣠⣾⣿⠂⣼⡿⠁⠀⢸⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⡿⢟⣥⣾⣿⣿⣿⣿⣿⡘⣿⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⣿⣿⣿⣿⣿⣿⡟⢀⣿⡇⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⢋⣴⣿⣿⣿⣿⣿⣿⡟⢻⣷⢹⣿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣿⢃⣾⣿⠀⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⡿⢋⣴⣿⣿⣿⣿⣿⣿⣿⣿⡇⢤⣿⡇⢿
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⢃⣾⣿⣿⣆⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣷⣄⡻⢿⣿⣿⣿⣿⣿⣿⣿⣿⠠⣤⣹⣿⢸
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⢃⣾⣿⣿⣿⣿⣆⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣍⡛⢿⣿⣿⣿⣿⣿⢠⣈⢿⣿⡾
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⢃⣾⣿⣿⣿⣿⣿⣿⣧⡈⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣌⣻⣿⣿⣿⠀⣿⣷⢹⡇
echo                          ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡆⠀⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⢃⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣽⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠇⣿⣿⣿⣿⠀⣿⣇⣾⡇
echo.
echo.
call :center "%YEL%!thanks4.%LNG%!%RES%"
echo.
call :center "%MAG%https://ko-fi.com/Y8Y21X6CZD%RES%"
echo.
call :center "!thanks5.%LNG%!"
echo.
call :center "%CYA%Gen Urobuchi%RES%."

timeout /T 5 >nul
color

%REGEXE% add "HKCU\Software\UnRen" /v Thanks /t REG_DWORD /d 1 /f >nul

:nothanks
cls


:: Set the working directory
(
set "wdir1.en=Error The specified directory does not exist."
set "wdir1.fr=Erreur Le répertoire spécifié n'existe pas."
set "wdir1.es=Error El directorio especificado no existe."
set "wdir1.it=Errore la directory specificata non esiste."
set "wdir1.de=Fehler Das angegebene Verzeichnis existiert nicht."
set "wdir1.ru=Ошибка Указанный каталог не существует."
set "wdir1.zh=错误：指定的目录不存在。"

set "wdir2.en=Are you sure we're in the game's root directory?"
set "wdir2.fr=Êtes-vous sûr que nous sommes dans le répertoire racine du jeu ?"
set "wdir2.es=¿Está seguro de que estamos en el directorio raíz del juego?"
set "wdir2.it=Sei sicuro che siamo nella directory principale del gioco?"
set "wdir2.de=Sind Sie sicher, dass wir uns im Stammverzeichnis des Spiels befinden?"
set "wdir2.ru=Вы уверены, что находимся в корневом каталоге игры?"
set "wdir2.zh=确定我们在游戏根目录中吗？"

set "wdir3.en=Testing write access to game directory"
set "wdir3.fr=Test de l'accès en écriture au répertoire du jeu"
set "wdir3.es=Prueba de acceso de escritura al directorio del juego"
set "wdir3.it=Verifica l'accesso in scrittura alla directory di gioco"
set "wdir3.de=Testen des Schreibzugriffs auf das Spieledirectory"
set "wdir3.ru=Проверка доступа на запись в каталог игры"
set "wdir3.zh=测试对游戏目录的写入权限"
)

:: Check if game path is provided and set it
set "LAUNCHED_WDIR=0"
set "WORKDIR="
:: Remove surrounding quotes if any
if not "!TEMPDIR!" == "" set "TEMPDIR=!TEMPDIR:"=!"
if "!TEMPDIR!" == "" (
    set "setpath1.en=Enter the path to the game, drag'n'drop it here,"
    set "setpath1.fr=Entrez le chemin vers le jeu, faites-le glisser ici,"
    set "setpath1.es=Introduzca la ruta al juego, arrástrelo aquí,"
    set "setpath1.it=Inserisci il percorso del gioco, trascinalo qui,"
    set "setpath1.de=Geben Sie den Pfad zum Spiel ein, ziehen Sie es hierher,"
    set "setpath1.ru=Введите путь к игре, перетащите его сюда,"
    set "setpath1.zh=输入游戏路径，将其拖放到此处，"

    set "setpath2.en=or press Enter if this tool is already in the desired folder."
    set "setpath2.fr=ou appuyez sur Entrée si cet outil se trouve déjà dans le dossier souhaité."
    set "setpath2.es=o presione Entrar si esta herramienta ya se encuentra en la carpeta deseada."
    set "setpath2.it=oppure premi Invio se questo strumento si trova già nella cartella desiderata."
    set "setpath2.de=oder drücken Sie die Eingabetaste, wenn sich dieses Tool bereits im gewünschten Ordner befindet."
    set "setpath2.ru=или нажмите Enter, если этот инструмент уже находится в нужной папке."
    set "setpath2.zh=或者如果此工具已在所需文件夹中，请按 Enter 键。"

    set "setpath3.en=If drag'n'drop does not work, please copy/paste the path instead: "
    set "setpath3.fr=Si le glisser-déposer ne fonctionne pas, veuillez copier/coller le chemin à la place : "
    set "setpath3.es=Si arrastrar y soltar no funciona, copie/pegue la ruta en su lugar: "
    set "setpath3.it=Se il trascinamento della selezione non funziona, copia/incolla il percorso invece: "
    set "setpath3.de=Wenn das Ziehen und Ablegen nicht funktioniert, kopieren Sie den Pfad bitte stattdessen hierher: "
    set "setpath3.ru=Если перетаскивание не работает, пожалуйста, скопируйте/вставьте путь вместо этого: "
    set "setpath3.zh=如果拖放不起作用，请复制/粘贴路径："

    setlocal enabledelayedexpansion
    echo.
    echo !setpath1.%LNG%!
    echo !setpath2.%LNG%!
    echo.
    set "_question=!setpath3.%LNG%!"
    for /f "delims=" %%A in ("!_question!") do (
        endlocal
        set /p "WORKDIR=%%A"
    )
    if not defined WORKDIR (
        set "WORKDIR=%cd%"
    )
) else (
    set "WORKDIR=!TEMPDIR!"
    if "!WORKDIR!" == "." (
        set "WORKDIR=%cd%"
    )
    set "LAUNCHED_WDIR=1"
)

setlocal disabledelayedexpansion
:: Remove surrounding quotes if any
set "WORKDIR=%WORKDIR:"=%"

:: Normalize WORKDIR to an absolute path
for %%A in ("%WORKDIR%") do set "WORKDIR=%%~fA"

:: If game, lib, or renpy is missing in WORKDIR, check 1-2 subfolder levels for the actual game root
if not exist "%WORKDIR%\game" goto :_check_subfolders
if not exist "%WORKDIR%\lib" goto :_check_subfolders
if not exist "%WORKDIR%\renpy" goto :_check_subfolders
goto :_subfolders_done
:_check_subfolders
for /d %%D in ("%WORKDIR%\*") do (
    if exist "%%~fD\game" if exist "%%~fD\lib" if exist "%%~fD\renpy" (
        set "WORKDIR=%%~fD"
        goto :_subfolders_done
    )
)
for /d %%D in ("%WORKDIR%\*") do (
    for /d %%E in ("%%~fD\*") do (
        if exist "%%~fE\game" if exist "%%~fE\lib" if exist "%%~fE\renpy" (
            set "WORKDIR=%%~fE"
            goto :_subfolders_done
        )
    )
)
:_subfolders_done

:: Check if WORKDIR is a valid path (fast-path in-memory check; only runs findstr if bad char exists)
set "HAS_BAD="
set "_NEEDS_CHECK="
for /f "tokens=1* delims=!&=;'`[]{}+~" %%A in ("_%WORKDIR%_") do if not "%%B" == "" set "_NEEDS_CHECK=1"
if defined _NEEDS_CHECK (
    echo "%WORKDIR%" | "%SystemRoot%\System32\findstr.exe" /C:"!" >nul && (
        call set "HAS_BAD=!"
    )
    echo "%WORKDIR%" | "%SystemRoot%\System32\findstr.exe" /C:"&" >nul && (
        if not defined HAS_BAD (
            call set "HAS_BAD=&"
        ) else (
            call set "HAS_BAD=%%HAS_BAD%%,&"
        )
    )
    for %%C in ("=" ";" "'" "`" "[" "]" "{" "}" "+" "~") do (
        echo "%WORKDIR%" | "%SystemRoot%\System32\findstr.exe" /C:"%%~C" >nul && (
            if not defined HAS_BAD (
                call set "HAS_BAD=%%~C"
            ) else (
                call set "HAS_BAD=%%HAS_BAD%%,%%~C"
            )
        )
    )
)
setlocal enabledelayedexpansion
if defined HAS_BAD (
    set "invchars.en=Invalid character detected in the path"
    set "invchars.fr=Caractère invalide détecté dans le chemin"
    set "invchars.es=Se ha detectado un carácter no válido en la ruta de acceso"
    set "invchars.it=Carattere non valido rilevato nel percorso di accesso"
    set "invchars.de=Ungültiges Zeichen im Pfad gefunden"
    set "invchars.ru=Обнаружен недействительный символ в пути доступа"
    set "invchars.zh=路径中检测到无效字符"

    echo %NOK% !invchars.%LNG%! '%RED%!HAS_BAD!%RES%'. !UNACONT.%LNG%!
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
)

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
    if errorlevel 1 (
        call :elog "%NOK%" "!wdir1.%LNG%!%RES%"
        call :elog .
        call :elog "    !wdir2.%LNG%!"
        call :elog .
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    )
)

:: Analysis of debug arguments
if /i "%~3" == "-d" (
    set "DEBUGREDIR=>>"%UNRENLOG%" 2>&1"
    set "DEBUGLEVEL=1"
    set "NOCLS=1"
    echo "%PWRSHELL%" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,5000)" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,5000)" %DEBUGREDIR%
)
if /i "%~3" == "-dd" (
    echo on
    set "DEBUGREDIR=>>"%UNRENLOG%" 2>&1"
    set "DEBUGLEVEL=2"
    set "NOCLS=1"
    echo "%PWRSHELL%" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,9000)" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,9000)" %DEBUGREDIR%
)


:: Check that you are in the root directory of the game.
set "reqdir1.en=Checking if game, lib, renpy directories exist"
set "reqdir1.fr=Vérification de l'existence des répertoires game, lib et renpy"
set "reqdir1.es=Comprobando si existen los directorios game, lib, renpy"
set "reqdir1.it=Controllo dell'esistenza delle directory game, lib, renpy"
set "reqdir1.de=Überprüfung der Existenz der Verzeichnisse game, lib, renpy"
set "reqdir1.ru=Проверка наличия каталогов game, lib, renpy"
set "reqdir1.zh=检查 game、lib、renpy 目录是否存在"

call :elog -n "%EMPTY%" "!reqdir1.%LNG%!..."
set "missing="
if not exist ".\game" (
    set "missing=%YEL%.\game%RES%"
)
if not exist ".\lib" (
    if defined missing (
        set "missing=!missing!, %YEL%.\lib%RES%"
    ) else (
        set "missing=%YEL%.\lib%RES%"
    )
)
if not exist ".\renpy" (
    if defined missing (
        set "missing=!missing!, %YEL%.\renpy%RES%"
    ) else (
        set "missing=%YEL%.\renpy%RES%"
    )
)

set "reqdir2.en=Cannot locate %missing% directories."
set "reqdir2.fr=Erreur Impossible de localiser les répertoires %missing%."
set "reqdir2.es=Error No se pueden localizar los directorios %missing%."
set "reqdir2.it=Errore Impossibile localizzare le directory %missing%."
set "reqdir2.de=Fehler Unmöglich, die Verzeichnisse %missing% zu finden."
set "reqdir2.ru=Ошибка Не удалось найти каталоги %missing%."
set "reqdir2.zh=找不到 %missing% 目录。"
if defined missing (
    call :elog "%NOK%"
    call :elog .
    call :elog "    !reqdir2.%LNG%!. !UNACONT.%LNG%!"
    call :elog "    !wdir2.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    call :elog "%OK%"
)

:: Check if .\game is writable
call :elog -n "%EMPTY%" "!wdir3.%LNG%!..."
echo copy /y nul ".\game\test.txt" >> "%UNRENLOG%"
copy /y nul ".\game\test.txt" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
    call :elog "%NOK%"
    call :elog .
    call :elog "    !wdir2.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    echo del /f /q ".\game\test.txt" >> "%UNRENLOG%"
    del /f /q ".\game\test.txt" %DEBUGREDIR%
    call :elog "%OK%"
)


:: Set UNRENLOG for debugging purpose
If exist "%TEMP%\%BASENAME%.log" (
    echo move /y "%TEMP%\%BASENAME%.log" "%WORKDIR%\%BASENAME%.log" >> "%UNRENLOG%"
    move /y "%TEMP%\%BASENAME%.log" "%WORKDIR%\%BASENAME%.log" >nul
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!FMOVE.%LNG%! %YEL%%TEMP%\%BASENAME%.log%RES% !decm10a.%LNG%! %YEL%%WORKDIR%\%BASENAME%.log%RES%"
        call :elog .
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    )
)
set "UNRENLOG=%WORKDIR%\%BASENAME%.log"
set "UNRENLOG=%UNRENLOG:"=%"
if %DEBUGLEVEL% GEQ 1 set "DEBUGREDIR=>>"!UNRENLOG!" 2>&1"
if %DEBUGLEVEL% EQU 0 set "DEBUGREDIR=1>nul 2>>"!UNRENLOG!""
set "LOGCHK.en=Please check the '%UNRENLOG%' for details."
set "LOGCHK.fr=Veuillez consulter le '%UNRENLOG%' pour plus de détails."
set "LOGCHK.es=Por favor, consulte el '%UNRENLOG%' para más detalles."
set "LOGCHK.it=Controlla il '%UNRENLOG%' per ulteriori dettagli."
set "LOGCHK.de=Bitte überprüfen Sie das '%UNRENLOG%' auf Einzelheiten."
set "LOGCHK.ru=Пожалуйста, проверьте '%UNRENLOG%' для получения дополнительных сведений."
set "LOGCHK.zh=请查看 '%UNRENLOG%' 以了解详情。"

call :DisplayVars "Startup phase"

:: Used later for base64 decoding
>"%TEMP%\b64decode.py" (
    echo import base64, sys, os
    echo.
    echo if len^(sys.argv^) ^< 3:
    echo     sys.stderr.write^("Usage: script.py <src> <dst>\n"^)
    echo     sys.exit^(1^)
    echo.
    echo src, dst = sys.argv[1], sys.argv[2]
    echo.
    echo try:
    echo    with open^(src, 'rb'^) as f:
    echo        raw = f.read^(^)
    echo except IOError as e:
    echo    sys.stderr.write^("Failed to read source file '%%s': %%s\n" %% ^(src, e^)^)
    echo    sys.exit^(1^)
    echo.
    echo try:
    echo    raw = raw.replace^(b'\r', b''^).replace^(b'\n', b''^)
    echo    missing = len^(raw^) %% 4
    echo    if missing:
    echo        raw += b'=' * ^(4 - missing^)
    echo    data = base64.b64decode^(raw^)
    echo except Exception as e:
    echo    sys.stderr.write^("Failed to decode base64 from '%%s': %%s\n" %% ^(src, e^)^)
    echo    sys.exit^(1^)
    echo.
    echo try:
    echo    with open^(dst, 'wb'^) as f:
    echo        f.write^(data^)
    echo except IOError as e:
    echo    sys.stderr.write^("Failed to write destination file '%%s': %%s\n" %% ^(dst, e^)^)
    echo    if os.path.exists^(dst^):
    echo        try:
    echo            os.remove^(dst^)
    echo            sys.stderr.write^("Cleaned up partial file '%%s'\n" %% dst^)
    echo        except OSError as e2:
    echo            sys.stderr.write^("Failed to clean up '%%s': %%s\n" %% ^(dst, e2^)^)
    echo    sys.exit^(1^)
)


::Check different Python available the system and select the best one and Ren'Py version
call :CheckPythonSystem
call :CheckPythonGame

:: Pre-select PYTHONSYST from PYTHONMAJOR before CheckRenPyVersion so b64decode uses Python instead of PowerShell
set "PYTHONSYST="
set "PYOPTS="
if "%PYTHONMAJOR%" == "3" if defined PYTHONV3 (
    set "PYTHONSYST=!PYTHONV3!"
    set "PYOPTS=!PYTHONV3OPTS!"
)
if "%PYTHONMAJOR%" == "2" if defined PYTHONV2 (
    set "PYTHONSYST=!PYTHONV2!"
    set "PYOPTS=!PYTHONV2OPTS!"
)
if not defined PYTHONSYST (
    set "PYTHONSYST=!PYTHONGAME!"
    set "PYOPTS=!PYNOASSERT!"
)

call :CheckRenPyVersion

:: Refine PYTHONSYST based on the detected Ren'Py version
set "PYTHONSYST="
set "PYOPTS="
if %RENPYVERSION% GEQ 8 if defined PYTHONV3 (
    set "PYTHONSYST=!PYTHONV3!"
    set "PYOPTS=!PYTHONV3OPTS!"
)
if %RENPYVERSION% LEQ 7 if defined PYTHONV2 (
    set "PYTHONSYST=!PYTHONV2!"
    set "PYOPTS=!PYTHONV2OPTS!"
)
if not defined PYTHONSYST (
    set "PYTHONSYST=!PYTHONGAME!"
    set "PYOPTS=!PYNOASSERT!"
)


:: Display all the variables in the log for debugging purpose
call :DisplayVars "Init phase"


:: Splash screen
:menu
set "sscreen.en=Made with %RED%<3%RES% for the fans - by JoeLurmel @ f95zone.to"
set "sscreen.fr=Fait avec %RED%<3%RES% pour les fans - par JoeLurmel @ f95zone.to"
set "sscreen.es=Hecho con %RED%<3%RES% para los fans - por JoeLurmel @ f95zone.to"
set "sscreen.it=Fatto con %RED%<3%RES% per i fan - di JoeLurmel @ f95zone.to"
set "sscreen.de=Hergestellt mit %RED%<3%RES% für die Fans - von JoeLurmel @ f95zone.to"
set "sscreen.ru=Сделано с %RED%<3%RES% для фанатов - JoeLurmel @ f95zone.to"
set "sscreen.zh=由 JoeLurmel @ f95zone.to 为粉丝制作 - %RED%<3%RES%"

if "%NOCLS%" == "0" cls
:: call :center "%ORG%__________________________________________________________________________________%RES%"
call :center "%ORG%╔═══════════════════════════════════════════════════════════════════════════════════╗%RES%"
echo               %ORG%    __  __      ____                  __          __%RES%
echo               %ORG%   / / / /___  / __ \___  ____       / /_  ____ _/ /_%RES%
echo               %ORG%  / / / / __ \/ /_/ / _ \/ __ \     / __ \/ __ ^`/ __/%RES%
echo               %ORG% / /_/ / / / / __  /  __/ / / / _  / /_/ / /_/ / /_%RES%
echo               %ORG% \____/_/ /_/_/  \_\___/_/ /_/ (_) \_.__/\__^,_/\__/ - %NAME% %CYA%%VERSION%%RES%
echo.
call :center "Sam @ www.f95zone.to & Gideon"
call :center "Modified by VepsrP @ www.f95zone.to"
call :center "!sscreen.%LNG%!"
echo.
call :center "%YEL%!INCASEOF.%LNG%!%RES%"
call :center "%MAG%%URL_REF%%RES%"
echo.
set /a rand=%random% %%17
if %rand% == 0 call :center "“ Hack the planet! ” – Dade Murphy"
if %rand% == 1 call :center "“ Resistance is futile. ” – Borg"
if %rand% == 2 call :center "“ There is no spoon. ” – Neo"
if %rand% == 3 call :center "“ I'm in. ” – Mr. Robot"
if %rand% == 4 call :center "“ All your base are belong to us. ” – CATS"
if %rand% == 5 call :center "“ Would you like to know more? ” – Various"
if %rand% == 6 call :center "“ This message will self-destruct in 5... 4... 3... ” – Impossible Mission"
if %rand% == 7 call :center "“ If you're reading this, you're already better than 90% of users... ”"
if %rand% == 8 call :center "“ I'm not a hacker. I'm a code poet. ” – Various"
if %rand% == 9 call :center "“ Welcome to the command line. Abandon all GUIs, ye who enter here. ”"
if %rand% == 10 call :center "“ rm -rf / — because chaos is an art form. ”"
if %rand% == 11 call :center "“ This script runs faster than your Wi-Fi on a Monday. ”"
if %rand% == 12 call :center "“ The cake is a lie. ” – Portal"
if %rand% == 13 call :center "“ I am Groot. ” – Groot"
if %rand% == 14 call :center "“ Do or do not. There is no try. ” – Yoda"
if %rand% == 15 call :center "“ I know kung fu. ” – Neo"
if %rand% == 16 call :center "“ You have been recruited by the Star League to defend the frontier. ” – The Last Starfighter"
REM call :center "%ORG%__________________________________________________________________________________%RES%"
call :center "%ORG%╚═══════════════════════════════════════════════════════════════════════════════════╝%RES%"

if not defined MTITLE1.en (
set "MTITLE1.en=Working directory: "
set "MTITLE1.fr=Répertoire de travail : "
set "MTITLE1.es=Directorio de trabajo: "
set "MTITLE1.it=Directory di lavoro: "
set "MTITLE1.de=Aktuelles Verzeichnis: "
set "MTITLE1.ru=Рабочий каталог: "
set "MTITLE1.zh=工作目录："

set "MTITLE2.en=Extract directory: "
set "MTITLE2.fr=Répertoire d'extraction : "
set "MTITLE2.es=Directorio de extracción: "
set "MTITLE2.it=Directory di estrazione: "
set "MTITLE2.de=Extraktionsverzeichnis: "
set "MTITLE2.ru=Каталог извлечения: "
set "MTITLE2.zh=提取目录："

set "choice1.en=Unpack RPA packages."
set "choice1.fr=Décompresser les archives RPA."
set "choice1.es=Descomprimir paquetes RPA."
set "choice1.it=Decomprimere pacchetti RPA."
set "choice1.de=RPA-Pakete entpacken."
set "choice1.ru=Распаковать пакеты RPA."
set "choice1.zh=解包 RPA 包。"

set "choice2.en=Decompile RPYC files."
set "choice2.fr=Décompiler les fichiers RPYC."
set "choice2.es=Descompilar archivos RPYC."
set "choice2.it=Decompilare i file RPYC."
set "choice2.de=RPYC-Dateien dekompilieren."
set "choice2.ru=Декомпилировать файлы RPYC."
set "choice2.zh=反编译 RPYC 文件。"

set "choice3.en=Unpack RPA packages, even if it's crypted."
set "choice3.fr=Décompresser les paquets RPA, même s'ils sont cryptés."
set "choice3.es=Descomprimir paquetes RPA, incluso si están cifrados."
set "choice3.it=Decomprimere i pacchetti RPA, anche se sono crittografati."
set "choice3.de=RPA-Pakete entpacken, auch wenn sie verschlüsselt sind."
set "choice3.ru=Распаковать пакеты RPA, даже если они зашифрованы."
set "choice3.zh=解包 RPA 包，即使它是加密的。"

set "choice4.en=Deobfuscate when decompile RPYC files %YEL%(basic code used)."
set "choice4.fr=Déobfusquer lors de la décompilation des fichiers RPYC %YEL%(code de base utilisé)."
set "choice4.es=Desofuscar al descompilar archivos RPYC %YEL%(código básico utilizado)."
set "choice4.it=Deoffuscare durante la decompilazione dei file RPYC %YEL%(codice di base utilizzato)."
set "choice4.de=Deobfuscate beim Dekompilieren von RPYC-Dateien %YEL%(Basiscode verwendet)."
set "choice4.ru=Деобфусцировать при декомпиляции файлов RPYC %YEL%(Использовать базовый код)."
set "choice4.zh=反编译 RPYC 文件时进行反混淆 %YEL%（使用基础代码）"

set "choice5.en=Unpack and decompile (RPA and RPYC)."
set "choice5.fr=Décompresser et décompiler (RPA et RPYC)."
set "choice5.es=Descomprimir y descompilar (RPA y RPYC)."
set "choice5.it=Decomprimere e decompilare (RPA e RPYC)."
set "choice5.de=RPA- und RPYC-Dateien entpacken und dekompilieren.."
set "choice5.ru=Распаковать и декомпилировать (RPA и RPYC)."
set "choice5.zh=解包并反编译（RPA 和 RPYC）"

set "choice6.en=Deobfuscate, unpack and decompile for both RPA and RPYC files %YEL%(basic code used)."
set "choice6.fr=Déobfusquer, décompresser et décompiler les fichiers RPA et RPYC %YEL%(code de base utilisé)."
set "choice6.es=Desofuscar, descomprimir y descompilar archivos RPA y RPYC. %YEL%(código básico utilizado)."
set "choice6.it=Deoffuscare, decomprimere e decompilare sia i file RPA che RPYC %YEL%(codice di base utilizzato)."
set "choice6.de=Entschlüsseln, entpacken und dekompilieren Sie sowohl RPA- als auch RPYC-Dateien. %YEL%(Basiscode verwendet)."
set "choice6.ru=Деобфускация, распаковка и декомпиляция файлов RPA и RPYC %YEL%(Использовать базовый код)."
set "choice6.zh=对 RPA 和 RPYC 文件进行反混淆、解包和反编译 %YEL%（使用基础代码）"

set "choice7.en=Unpack RPA packages using alternative method."
set "choice7.fr=Décompresser les paquets RPA en utilisant une méthode alternative."
set "choice7.es=Descomprimir paquetes RPA utilizando un método alternativo."
set "choice7.it=Decomprimere i pacchetti RPA utilizzando un metodo alternativo."
set "choice7.de=RPA-Pakete mit alternativer Methode entpacken."
set "choice7.ru=Распаковать пакеты RPA с использованием альтернативного метода."
set "choice7.zh=使用替代方法解包 RPA 包。"

set "minfo1.en=The following options are independent of the Ren'Py version."
set "minfo1.fr=Les options suivantes sont indépendantes de la version de Ren'Py."
set "minfo1.es=Las siguientes opciones son independientes de la versión de Ren'Py."
set "minfo1.it=Le seguenti opzioni sono indipendenti dalla versione di Ren'Py."
set "minfo1.de=Die folgenden Optionen sind unabhängig von der Ren'Py-Version."
set "minfo1.ru=Следующие параметры независимы от версии Ren'Py."
set "minfo1.zh=以下选项与 Ren'Py 版本无关。"

set "choicea.en=Enable Console (Shift+O) and Developer menu (Shift+D)."
set "choicea.fr=Activer la Console (Maj+O) et le menu Développeur (Maj+D)."
set "choicea.es=Activar la Consola (Mayús+O) y el menú de desarrollador (Mayús+D)."
set "choicea.it=Attiva la Console (Maiusc+O) e il menu sviluppatore (Maiusc+D)."
set "choicea.de=Aktiviert die Konsole (Umschalt+O) und das Entwicklermenü (Umschalt+D)."
set "choicea.ru=Активируйте консоль (Shift+O) и меню «Разработчик» (Shift+D)."
set "choicea.zh=启用控制台（Shift+O）和开发者菜单（Shift+D）"

set "choiceb.en=Enable debug mode %RED%(Can break your game)%RES%."
set "choiceb.fr=Activer le mode debug %RED%(peut casser le jeu)%RES%."
set "choiceb.es=Activar el modo debug %RED%(puede romper el juego)%RES%."
set "choiceb.it=Attiva la modalità debug %RED%(può rompere il gioco)%RES%."
set "choiceb.de=Aktiviert Sie den Debug-Modus %RED%(kann Ihr Spiel beschädigen)%RES%."
set "choiceb.ru=Включить режим отладки %RED%(может сломать игру)%RES%."
set "choiceb.zh=启用调试模式 %RED%（可能会破坏游戏）%RES%"

set "choicec.en=Force Skip (Unseen Text, After Choices)."
set "choicec.fr=Forcer Skip (Unseen Text, After Choices)."
set "choicec.es=Forzar Skip (Unseen Text, After Choices)."
set "choicec.it=Forza Skip (Unseen Text, After Choices)."
set "choicec.de=Zwangsweise überspringen (Unseen Text, After Choices)."
set "choicec.ru=Принудить Skip (Unseen Text, After Choices)."
set "choicec.zh=强制跳过（未读文本、选择后）"

set "choiced.en=Force all Skip (Unseen Text, After Choices, Transitions)."
set "choiced.fr=Forcer tous les Skip (Unseen Text, After Choices, Transitions)."
set "choiced.es=Forzar todos los Skip (Unseen Text, After Choices, Transitions)."
set "choiced.it=Forza tutti gli Skip (Unseen Text, After Choices, Transitions)."
set "choiced.de=Zwangsweise überspringen (Unseen Text, After Choices, Transitions)."
set "choiced.ru=Принудить все пропуски (Unseen Text, After Choices, Transitions)."
set "choiced.zh=强制全部跳过（未读文本、选择后、过渡）"

set "choicee.en=Force enable rollback (scroll wheel)."
set "choicee.fr=Activer le 'Rollback' (molette de défilement)."
set "choicee.es=Forzar la activación del 'Rollback' (rueda de desplazamiento)."
set "choicee.it=Forza l'attivazione del 'Rollback' (rotella di scorrimento)."
set "choicee.de=Aktivieren Sie 'Rollback' (Scrollrad)."
set "choicee.ru=Принудить активацию 'Rollback' (колесо прокрутки)."
set "choicee.zh=强制启用 'Rollback'（滚轮）"

set "choicef.en=Enable 'Quick Save' (Shift+S, F5) and 'Quick Load' (Shift+L, F9)."
set "choicef.fr=Activer 'Quick Save' (Shift+S, F5) et 'Quick Load' (Shift+L, F9)."
set "choicef.es=Activar 'Quick Save' (Shift+S, F5) y 'Quick Load' (Shift+L, F9)."
set "choicef.it=Attiva 'Quick Save' (Shift+S, F5) e 'Quick Load' (Shift+L, F9)."
set "choicef.de=Aktivieren Sie 'Quick Save' (Shift+S, F5) und 'Quick Load' (Shift+L, F9)."
set "choicef.ru=Включить 'Quick Save' (Shift+S, F5) и 'Quick Load' (Shift+L, F9)."
set "choicef.zh=启用 'Quick Save' (Shift+S, F5) 和 'Quick Load' (Shift+L, F9)。"

set "choiceg.en=Try forcing the 'Quick Menu' to display."
set "choiceg.fr=Essayer de forcer l'affichage du 'Quick Menu'."
set "choiceg.es=Intenta forzar la visualización del 'Quick Menu'."
set "choiceg.it=Prova a forzare la visualizzazione del 'Quick Menu'."
set "choiceg.de=Versuche, die Anzeige des 'Quick Menu' zu erzwingen."
set "choiceg.ru=Попробуй заставить отобразиться 'Quick Menu'."
set "choiceg.zh=尝试强制显示 'Quick Menu'。"

set "choiceh.en=Download and add Universal Gallery Unlocker ZLZK."
set "choiceh.fr=Télécharger et ajouter le Universal Gallery Unlocker ZLZK."
set "choiceh.es=Descargar y agregar el Universal Gallery Unlocker ZLZK."
set "choiceh.it=Scarica e aggiungi il Universal Gallery Unlocker ZLZK."
set "choiceh.de=Universal Gallery Unlocker ZLZK herunterladen und hinzufügen."
set "choiceh.ru=Скачать и добавить Universal Gallery Unlocker ZLZK."
set "choiceh.zh=下载并添加 ZLZK 的通用画廊解锁器"

set "choicei.en=Download and add Universal Choice Descriptor ZLZK."
set "choicei.fr=Télécharger et ajouter le Universal Choice Descriptor ZLZK."
set "choicei.es=Descargar y agregar el Universal Choice Descriptor ZLZK."
set "choicei.it=Scarica e aggiungi il Universal Choice Descriptor ZLZK."
set "choicei.de=Universal Choice Descriptor ZLZK herunterladen und hinzufügen."
set "choicei.ru=Скачать и добавить Universal Choice Descriptor ZLZK."
set "choicei.zh=下载并添加 ZLZK 的通用选择描述器"

set "choicej.en=Download and add Universal Transparent Text Box Mod by Penfold Mole."
set "choicej.fr=Télécharger et ajouter le Universal Transparent Text Box Mod par Penfold Mole."
set "choicej.es=Descargar y agregar el Universal Transparent Text Box Mod de Penfold Mole."
set "choicej.it=Scarica e aggiungi il Universal Transparent Text Box Mod di Penfold Mole."
set "choicej.de=Universal Transparent Text Box Mod von Penfold Mole herunterladen und hinzufügen."
set "choicej.ru=Скачать и добавить Universal Transparent Text Box Mod от Penfold Mole."
set "choicej.zh=下载并添加 Penfold Mole 的通用透明文本框 Mod"

set "choicek.en=Download and add 0x52_URM by 0x52."
set "choicek.fr=Télécharger et ajouter 0x52_URM de 0x52."
set "choicek.es=Descargar y agregar 0x52_URM de 0x52."
set "choicek.it=Scarica e aggiungi 0x52_URM di 0x52."
set "choicek.de=Lade 0x52_URM von 0x52 herunterladen und hinzufügen."
set "choicek.ru=Скачать и добавить 0x52_URM от 0x52."
set "choicek.zh=下載並加入 0x52_URM by 0x52。"

set "choicel.en=Replace the name of any character name."
set "choicel.fr=Remplacer le nom de n'importe quel personnage."
set "choicel.es=Reemplazar el nombre de cualquier personaje."
set "choicel.it=Sostituire il nome di qualsiasi personaggio."
set "choicel.de=Ersetze den Namen eines beliebigen Charakters."
set "choicel.ru=Заменить имя любого персонажа."
set "choicel.zh=替换任何角色的名字。"

set "choicen.en=Remove the nasty sync folder in the %YEL%AppData subfolder%RES%."
set "choicen.fr=Supprimer le dossier de synchronisation nuisible dans le %YEL%sous dossier AppData%RES%."
set "choicen.es=Eliminar el carpeta de sincronización peligrosa en el %YEL%subcarpeta AppData%RES%."
set "choicen.it=Rimuovi la cartella di sincronizzazione pericolosa nel %YEL%sotto cartella AppData%RES%."
set "choicen.de=Entferne das schmutzige Synchronisationsverzeichnis im %YEL%Unterverzeichnis AppData%RES%."
set "choicen.ru=Удалить нежелательную папку синхронизации в подпапке %YEL%AppData%RES%."
set "choicen.zh=在 %YEL%AppData%RES% 子文件夹中删除那个不好的同步文件夹。"

set "choiceo.en=Change the game directory or extract directory."
set "choiceo.fr=Changer le répertoire du jeu ou le répertoire d'extraction."
set "choiceo.es=Cambiar el directorio del juego o el directorio de extracción."
set "choiceo.it=Cambia la directory del gioco o la directory di estrazione."
set "choiceo.de=Ändern Sie das Spielverzeichnis oder das Extraktionsverzeichnis."
set "choiceo.ru=Изменить каталог игры или каталог извлечения."
set "choiceo.zh=更改游戏目录或提取目录。"

set "choicep.en=Add a custom add-on."
set "choicep.fr=Ajouter un add-on personnalisé."
set "choicep.es=Agregar un add-on personalizado."
set "choicep.it=Aggiungi un add-on personalizzato."
set "choicep.de=Eigenes Add-on hinzufügen."
set "choicep.ru=Добавить пользовательский аддон."
set "choicep.zh=添加自定义插件。"

set "choicer.en=Restoration of the original files."
set "choicer.fr=Restauration des fichiers originaux."
set "choicer.es=Recuperación de los archivos originales."
set "choicer.it=Ripristino dei file originali."
set "choicer.de=Wiederherstellung der Originaldateien."
set "choicer.ru=Восстановление исходных файлов."
set "choicer.zh=還原原始檔案。"

set "choices.en=Deleting backups."
set "choices.fr=Suppression des sauvegardes."
set "choices.es=Eliminación de las copias de seguridad."
set "choices.it=Eliminazione dei backup."
set "choices.de=Löschen der Sicherungskopien."
set "choices.ru=Удаление резервных копий."
set "choices.zh=刪除備份。"

set "choicet.en=Extract text for translation purposes"
set "choicet.fr=Extraire le texte à des fins de traduction"
set "choicet.es=Extraer texto con fines de traducción"
set "choicet.it=Estrai il testo a scopo di traduzione"
set "choicet.de=Text zum Übersetzen extrahieren"
set "choicet.ru=Извлечь текст для перевода"
set "choicet.zh=提取文本用于翻译目的"

set "minfo2.en=The following choices require administrative privileges."
set "minfo2.fr=Les choix suivants nécessitent des privilèges administrateurs."
set "minfo2.es=Las siguientes opciones requieren privilegios administrativos."
set "minfo2.it=Le seguenti opzioni richiedono privilegi amministrativi."
set "minfo2.de=Die folgenden Optionen erfordern administrative Berechtigungen."
set "minfo2.ru=Следующие варианты требуют административных прав."
set "minfo2.zh=以下选项需要管理员权限。"

set "minfo2a.en=The following choices no longer require administrative privileges."
set "minfo2a.fr=Les choix suivants ne nécessitent plus de privilèges administrateurs."
set "minfo2a.es=Las siguientes opciones ya no requieren privilegios administrativos."
set "minfo2a.it=Le seguenti opzioni non richiedono più privilegi amministrativi."
set "minfo2a.de=Die folgenden Optionen erfordern keine administrativen Berechtigungen mehr."
set "minfo2a.ru=Следующие варианты больше не требуют административных прав."
set "minfo2a.zh=以下选项不再需要管理员权限。"

set "choice+.en=Add a right-click menu entry to run the script."
set "choice+.fr=Ajouter une entrée de menu contextuel pour exécuter le script."
set "choice+.es=Agregar una entrada de menú contextual para ejecutar el script."
set "choice+.it=Aggiungi una voce al menu contestuale per eseguire lo script."
set "choice+.de=Fügen Sie einen Eintrag im Kontextmenü hinzu, um das Skript auszuführen."
set "choice+.ru=Добавить элемент контекстного меню для запуска скрипта."
set "choice+.zh=添加右键菜单项以运行脚本。"

set "choice-.en=Remove the right-click menu entry from the registry."
set "choice-.fr=Supprimer l'entrée de menu contextuel du registre."
set "choice-.es=Eliminar la entrada de menú contextual del registro."
set "choice-.it=Rimuovi la voce del menu contestuale dal registro."
set "choice-.de=Einträge im Kontextmenü aus der Registrierung entfernen."
set "choice-.ru=Удалить элемент контекстного меню из реестра."
set "choice-.zh=从注册表中移除右键菜单项。"

set "choicex.en=Exit"
set "choicex.fr=Quitter"
set "choicex.es=Salir"
set "choicex.it=Esci"
set "choicex.de=Beenden"
set "choicex.ru=Выход"
set "choicex.zh=退出"

set "choicez.en=Suppress all your username from logfile."
set "choicez.fr=Supprimer tous vos noms d'utilisateur du fichier journal."
set "choicez.es=Suprimir todos sus nombres de usuario del archivo de registro."
set "choicez.it=Eliminare tutti i tuoi nomi utente dal file di log."
set "choicez.de=Alle Benutzernamen aus dem Protokoll entfernen."
set "choicez.ru=Удалить все имена пользователей из журнала."
set "choicez.zh=从日志文件中删除所有用户名。"

set "uchoice.en=Unknown choice:"
set "uchoice.fr=Choix inconnu :"
set "uchoice.es=Opción desconocida:"
set "uchoice.it=Scelta sconosciuta:"
set "uchoice.de=Unbekannte Wahl:"
set "uchoice.ru=Неизвестный выбор:"
set "uchoice.zh=未知选择："
)

set "mquest.en=Your choice (1-7,a-l,n,o,p,r,s,t,+,-,x,z by default [%YEL%%MDEFS2%%RES%]): "
set "mquest.fr=Votre choix (1-7, a-l, n, o, p, r, s, t, +, -, x, z par défaut [%YEL%%MDEFS2%%RES%]) : "
set "mquest.es=Su elección (1-7,a-l,n,o,p,r,s,t,+,-,x,z por defecto [%YEL%%MDEFS2%%RES%]): "
set "mquest.it=La tua scelta (1-7,a-l,n,o,p,r,s,t,+,-,x,z predefinito [%YEL%%MDEFS2%%RES%]): "
set "mquest.de=Ihre Wahl (1-7,a-l,n,o,p,r,s,t,+,-,x,z für Standard [%YEL%%MDEFS2%%RES%]): "
set "mquest.ru=Ваш выбор (1-7,a-l,n,o,p,r,s,t,+,-,x,z по умолчанию [%YEL%%MDEFS2%%RES%]): "
set "mquest.zh=您的选择（1-7, a-l, n, o, p, r, s, t, +, -，x, z 默认 [%YEL%%MDEFS2%%RES%]）："

:: Menu display
if not defined MTITLE.%LNG% set "MTITLE.%LNG%=!MTITLE1.%LNG%!"
echo.
call :center "!MTITLE1.%LNG%!%YEL%!WORKDIR!%RES%"
if not defined EXTRACTDIR set "EXTRACTDIR=!WORKDIR!\game"
call :center "!MTITLE2.%LNG%!%YEL%!EXTRACTDIR!%RES%"
echo.
echo        1) %GRE%!choice1.%LNG%!%RES%
echo        2) %GRE%!choice2.%LNG%!%RES%
echo        3) %GRE%!choice3.%LNG%!%RES%
echo        4) %GRE%!choice4.%LNG%!%RES%
echo        5) %GRE%!choice5.%LNG%!%RES%
echo        6) %GRE%!choice6.%LNG%!%RES%
echo        7) %GRE%!choice7.%LNG%!%RES%
echo.
echo        %YEL%!minfo1.%LNG%!%RES%
echo        a) %CYA%!choicea.%LNG%!%RES%
echo        b) %CYA%!choiceb.%LNG%!%RES%
echo        c) %CYA%!choicec.%LNG%!%RES%
echo        d) %CYA%!choiced.%LNG%!%RES%
echo        e) %CYA%!choicee.%LNG%!%RES%
echo        f) %CYA%!choicef.%LNG%!%RES%
echo        g) %CYA%!choiceg.%LNG%!%RES%
echo        h) %CYA%!choiceh.%LNG%!%RES%
echo        i) %CYA%!choicei.%LNG%!%RES%
echo        j) %CYA%!choicej.%LNG%!%RES%
echo        k) %CYA%!choicek.%LNG%!%RES%
echo        l) %CYA%!choicel.%LNG%!%RES%
echo        n) %CYA%!choicen.%LNG%!%RES%
echo        o) %CYA%!choiceo.%LNG%!%RES%
echo        p) %CYA%!choicep.%LNG%!%RES%
echo        r) %YEL%!choicer.%LNG%!%RES%
echo        s) %YEL%!choices.%LNG%!%RES%
echo        t) %CYA%!choicet.%LNG%!%RES%
echo        z) %ORG%!choicez.%LNG%!%RES%
echo.
if not defined OLDREG (
    set OLDREG=0
    call :check_old_reg
)
if %OLDREG% EQU 1 (
    echo        %YEL%!minfo2.%LNG%!%RES%
) else (
    echo        %YEL%!minfo2a.%LNG%!%RES%
)
echo        +) %CYA%!choice+.%LNG%!%RES%
echo        -) %CYA%!choice-.%LNG%!%RES%
echo.
echo        x) %YEL%!choicex.%LNG%!%RES%

:: Reading the selection
echo.
echo.
set "OPTIONS="
set /p "OPTIONS=!mquest.%LNG%!"
if not defined OPTIONS set "OPTIONS=!MDEFS2!"
set "OPTIONS=%OPTIONS: =%"

:: List of valid characters
(
set "VALID=1234567abcdefghijklnoprstz+-x"

:: Dispatch table: OPTION → LABEL
set "ACT.1=extract_rpa"
set "ACT.2=decompile"
set "ACT.3=extract_rpa"
set "ACT.4=decompile"
set "ACT.5=extract_rpa"
set "ACT.6=extract_rpa"
set "ACT.7=extract_rpa"

set "ACT.a=console"
set "ACT.b=debug"
set "ACT.c=skip"
set "ACT.d=skipall"
set "ACT.e=rollback"
set "ACT.f=quick"
set "ACT.g=qmenu"
set "ACT.h=add_ugu"
set "ACT.i=add_ucd"
set "ACT.j=add_utbox"
set "ACT.k=add_urm"
set "ACT.l=replace_anyname"
set "ACT.n=nasty_sync"
set "ACT.o=change_dirs"
set "ACT.p=add_custom_addon"
set "ACT.r=restore_files"
set "ACT.s=delete_backups"
set "ACT.t=extract_text"
set "ACT.z=remove_username"

set "ACT.+=add_reg"
set "ACT.-=remove_reg"
set "ACT.x=exitn"
)

:: Loop through each character in the input
:: First, check for invalid characters
:: Process each character in input, in order
for /L %%I in (0,1,15) do (
    set "OPTION=!OPTIONS:~%%I,1!"
    if "!OPTION!"=="" goto :end_process

    set "LABEL="
    REM Indirection: building ACT.<OPTION> properly
    for %%# in (!OPTION!) do set "LABEL=!ACT.%%#!"

    if not defined LABEL (
        echo.
        echo %RED%!uchoice.%LNG%! %YEL%!OPTION!%RES%
        timeout /T 2 >nul
        goto :end_process
    ) else (
        if /i "!LABEL!"=="exitn" goto :exitn
        call :!LABEL!
        set "MDEFS2=x"
    )
)

:end_process
timeout /T 2 >nul
goto :menu


:: Check if old registry key is present and require Administrator rights to remove it
:check_old_reg
echo %REGEXE% query "HKLM\Software\Classes\Directory\shell\Run%SCRIPTNAME%" >> "%UNRENLOG%"
%REGEXE% query "HKLM\Software\Classes\Directory\shell\Run%SCRIPTNAME%" %DEBUGREDIR%
if %errorlevel% EQU 0 (
    set OLDREG=1
) else (
    set OLDREG=0
)
exit /b


:: Remove username from the log file.
:remove_username
setlocal enabledelayedexpansion
set "templog=%UNRENLOG%.temp"

call :elog -n "%EMPTY%" "!choicez.%LNG%!..."
if exist "%UNRENLOG%" (
    echo "%PWRSHELL%" -NoProfile -Command "(Get-Content -Raw -Path '%UNRENLOG%') -replace '(?i)\\Users\\[^\\]+', '\Users\XXX' | Set-Content -Path '%templog%' -Encoding UTF8" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "(Get-Content -Raw -Path '%UNRENLOG%') -replace '(?i)\\Users\\[^\\]+', '\Users\XXX' | Set-Content -Path '%templog%' -Encoding UTF8" %DEBUGREDIR%
    if !errorlevel! EQU 0 (
        move /y "%templog%" "%UNRENLOG%" %DEBUGREDIR%
        call :elog "%OK%"
        timeout /T 2 >nul
    ) else (
        call :elog "%NOK%" "!LOGCHK.%LNG%!"
        timeout /T 2 >nul
    )
) else (
    call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%UNRENLOG%%RES%"
    timeout /T 2 >nul
)

endlocal
exit /b


:: Params:
:: 1 - Message to display
:: 2 - Choices list (e.g. "YN" for Yes/No)
:: 3 - Default choice (e.g. "N" for No)
:: 4 - Timeout in seconds (e.g. "10" for 10 seconds)
:: 5 - Additional options (optional) (e.g. "-rawMsg" to not encapsulate the default choice in the choice list)
:choiceEx
setlocal enabledelayedexpansion
set "choiceEx=%TEMP%\choiceEx.py"
if not exist "%choiceEx%" if not defined ALREADYCREATED (
    >"%choiceEx%.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQppbXBvcnQgc3lzDQppbXBvcnQgdGltZQ0KaW1wb3J0IG1zdmNydA0KaW1wb3J0IGNvZGVjcw0KDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMzoNCiAgICBpbXBvcnQgY3R5cGVzDQogICAgIyBGb3JjZSBsYSBjb25zb2xlIFdpbmRvd3MgZW4gVVRGLTgNCiAgICBjdHlwZXMud2luZGxsLmtlcm5lbDMyLlNldENvbnNvbGVDUCg2NTAwMSkNCiAgICBjdHlwZXMud2luZGxsLmtlcm5lbDMyLlNldENvbnNvbGVPdXRwdXRDUCg2NTAwMSkNCg0KICAgICMgQ1JVQ0lBTDogRW52ZWxvcHBlIHN0ZG91dCBhdmVjIHVuIHdyaXRlciBVVEYtOA0KICAgIHN5cy5zdGRvdXQgPSBjb2RlY3MuZ2V0d3JpdGVyKCd1dGYtOCcpKHN5cy5zdGRvdXQpDQogICAgc3lzLnN0ZGVyciA9IGNvZGVjcy5nZXR3cml0ZXIoJ3V0Zi04Jykoc3lzLnN0ZGVycikNCg0KIyBHw6hyZSBsZXMgZGV1eCBQeXRob24gMiBldCAzDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMzoNCiAgICByYXdfbXNnID0gc3lzLmFyZ3ZbMV0NCiAgICBpZiBpc2luc3RhbmNlKHJhd19tc2csIHN0cik6DQogICAgICAgIGZvciBfZW5jIGluICgndXRmLTgnLCAnbWJjcycsICdsYXRpbi0xJyk6DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgbXNnID0gcmF3X21zZy5kZWNvZGUoX2VuYykNCiAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgZXhjZXB0IFVuaWNvZGVEZWNvZGVFcnJvcjoNCiAgICAgICAgICAgICAgICBwYXNzDQogICAgZWxzZToNCiAgICAgICAgbXNnID0gcmF3X21zZw0KZWxzZToNCiAgICBtc2cgPSBzeXMuYXJndlsxXQ0KDQpjaG9pY2VzICAgICA9IHN5cy5hcmd2WzJdLnVwcGVyKCkNCmRlZmF1bHQgICAgID0gc3lzLmFyZ3ZbM10udXBwZXIoKQ0KdGltZW91dCAgICAgPSBpbnQoc3lzLmFyZ3ZbNF0pDQpyYXcgICAgICAgICA9IChsZW4oc3lzLmFyZ3YpID4gNSBhbmQgc3lzLmFyZ3ZbNV0gPT0gIi1yYXdNc2ciKQ0KDQppZiByYXc6DQogICAgZGlzcGxheSA9IG1zZw0KZWxzZToNCiAgICBkaXNwID0gWyJbJXNdIiAlIGMgaWYgYyA9PSBkZWZhdWx0IGVsc2UgYyBmb3IgYyBpbiBjaG9pY2VzXQ0KICAgIGRpc3BsYXkgPSAiJXMgKCVzLCB0aW1lb3V0ICVzcykgOiAiICUgKG1zZywgJy8nLmpvaW4oZGlzcCksIHRpbWVvdXQpDQoNCnN5cy5zdGRvdXQud3JpdGUoZGlzcGxheSkNCnN5cy5zdGRvdXQuZmx1c2goKQ0KDQplbmQgPSB0aW1lLnRpbWUoKSArIHRpbWVvdXQNCnJlc3VsdCA9IGRlZmF1bHQNCg0Kd2hpbGUgdGltZS50aW1lKCkgPCBlbmQ6DQogICAgaWYgbXN2Y3J0LmtiaGl0KCk6DQogICAgICAgIGtleSA9IG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICBpZiBrZXkgaW4gKHUnXHgwMCcsIHUnXHhlMCcpOg0KICAgICAgICAgICAgaWYgbXN2Y3J0LmtiaGl0KCk6DQogICAgICAgICAgICAgICAgbXN2Y3J0LmdldHdjaCgpDQogICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICBpZiBrZXkgPT0gdSJcciI6ICAjIEVudGVyDQogICAgICAgICAgICBicmVhaw0KICAgICAgICBrZXkgPSBrZXkudXBwZXIoKQ0KICAgICAgICBpZiBrZXkgaW4gY2hvaWNlczoNCiAgICAgICAgICAgIHJlc3VsdCA9IGtleQ0KICAgICAgICAgICAgYnJlYWsNCiAgICB0aW1lLnNsZWVwKDAuMDUpDQoNCnN5cy5zdGRvdXQud3JpdGUocmVzdWx0KQ0Kc3lzLnN0ZG91dC53cml0ZSgiXG4iKQ0Kc3lzLmV4aXQoY2hvaWNlcy5pbmRleChyZXN1bHQpICsgMSkNCg=="
    )
    if defined PYTHONSYST (
        echo "!PYTHONSYST!" !PYOPTS! "%TEMP%\b64decode.py" "%choiceEx%.b64" "%choiceEx%.tmp" >> "%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%TEMP%\b64decode.py" "%choiceEx%.b64" "%choiceEx%.tmp" %DEBUGREDIR%
    ) else (
        echo "%PWRSHELL%" -NoProfile -Command "& { [IO.File]::WriteAllBytes('%choiceEx%.tmp', [Convert]::FromBase64String([IO.File]::ReadAllText('%choiceEx%.b64')))}" >> "%UNRENLOG%"
        "%PWRSHELL%" -NoProfile -Command "& { [IO.File]::WriteAllBytes('%choiceEx%.tmp', [Convert]::FromBase64String([IO.File]::ReadAllText('%choiceEx%.b64')))}" %DEBUGREDIR%
    )
    echo move /y "%choiceEx%.tmp" "%choiceEx%" >> "%UNRENLOG%"
    move /y "%choiceEx%.tmp" "%choiceEx%" %DEBUGREDIR%
    echo del /f /q "%choiceEx%.b64" >> "%UNRENLOG%"
    del /f /q "%choiceEx%.b64" %DEBUGREDIR%
    set "alreadycreated=1"
)

echo "!PYTHONGAME!" !PYNOASSERT! "%choiceEx%" "%~1" "%~2" "%~3" "%~4" "%~5" >> "%UNRENLOG%"
"!PYTHONGAME!" !PYNOASSERT! "%choiceEx%" "%~1" "%~2" "%~3" "%~4" "%~5"

endlocal & set "ALREADYCREATED=%alreadycreated%" & exit /b %errorlevel%


:: For debugging help
:DisplayVars
set "emsg=%~1"
(
    echo.
    echo "%emsg%"
    echo LNG            = %LNG%
    echo POWERSHELL     = %PWRSHELL%
    echo SCRIPTDIR      = !SCRIPTDIR!
    echo WORKDIR        = !WORKDIR!
    echo PYTHONHOME     = !PYTHONHOME!
    echo PYTHONPATH     = !PYTHONPATH!
    echo PYTHONSYST     = [!PYTHONSYST!]
    echo PYTHONGAME     = !PYTHONGAME!
    echo PYNOASSERT     = [%PYNOASSERT%]
    echo PYTHONV2       = [!PYTHONV2!]
    echo PYTHONV2OPTS   = [!PYTHONV2OPTS!]
    echo PYTHONV3       = [!PYTHONV3!]
    echo PYTHONV3OPTS   = [!PYTHONV3OPTS!]
    echo PYTHONVERS     = [%PYTHONVERS%]
    echo RPATOOL_NEW    = %RPATOOL_NEW%
    echo UNRPYC_NEW     = %UNRPYC_NEW%
    echo RENPYVERSION   = [%RENPYVERSION%]
    echo OFFSET         = [%OFFSET%]
    echo.
) >> "%UNRENLOG%"
exit /b


:: Expand a b64-encoded and save it as a file
:: Usage:
::   call :pwsh_exp "Message to display while expanding" "path\to\file_to_expand"
:pwsh_exp
set "expmsg=%~1"
set "f2expand=%~2"
::set DEBUGLEVEL=1

if %DEBUGLEVEL% GEQ 1 (
    echo "expmsg=%expmsg%" >> "%UNRENLOG%"
    echo "f2expand=%f2expand%" >> "%UNRENLOG%"
    echo "PREVMSG=%PREVMSG%" >> "%UNRENLOG%"
    echo "PREVMOD=%PREVMOD%" >> "%UNRENLOG%"
)

call :elog -n "%EMPTY%" "%expmsg%"
if not exist "%f2expand%.b64" (
    call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%!f2expand!.b64%RES%"
    goto :eof
) else (
    set "f2ps=!f2expand:'=''!"
    if defined PYTHONSYST (
        echo "!PYTHONSYST!" !PYOPTS! "%TEMP%\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp" >> "%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%TEMP%\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp" %DEBUGREDIR%
    ) else (
        echo "%PWRSHELL%" -NoProfile -Command "& { $src='!f2ps!.b64'; $dst='!f2ps!.tmp'; [IO.File]::WriteAllBytes($dst, [Convert]::FromBase64String([IO.File]::ReadAllText($src)))}" >> "%UNRENLOG%"
        "%PWRSHELL%" -NoProfile -Command "& { $src='!f2ps!.b64'; $dst='!f2ps!.tmp'; [IO.File]::WriteAllBytes($dst, [Convert]::FromBase64String([IO.File]::ReadAllText($src)))}" %DEBUGREDIR%
    )
    echo del /f /q "!f2expand!.b64" >> "%UNRENLOG%"
    del /f /q "!f2expand!.b64" %DEBUGREDIR%
    if not exist "%f2expand%.tmp" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%!f2expand!.tmp%RES%"
        goto :eof
    ) else (
        echo move /y "!f2expand!.tmp" "!f2expand!" >> "%UNRENLOG%"
        move /y "!f2expand!.tmp" "!f2expand!" %DEBUGREDIR%
    )
)
set "expmsg=" & set "f2expand=" & set "f2ps="
::set DEBUGLEVEL=0
exit /b


:: Retrieves the system language via the registry
:CheckLanguage
setlocal enabledelayedexpansion
set "LOCALE="
for /f "tokens=1,2,3" %%A in ('%REGEXE% query "HKCU\Control Panel\International" /v LocaleName 2^>nul') do (
    if /i "%%A" == "LocaleName" set "LOCALE=%%C"
)

:: Extract the first two characters of the language code (e.g., fr-FR -> fr)
set "lng=!LOCALE:~0,2!"
goto :_lng_normalize

:: Language support test (pure batch case-insensitive substring check)
:lngtest
setlocal enabledelayedexpansion
set "lng=!LNG!"
:_lng_normalize
:: Converts to lowercase
set "lng=!lng:EN=en!"
set "lng=!lng:FR=fr!"
set "lng=!lng:ES=es!"
set "lng=!lng:IT=it!"
set "lng=!lng:DE=de!"
set "lng=!lng:RU=ru!"
set "lng=!lng:ZH=zh!"

set "SUPPORTED= de es en fr it ru zh "
for %%L in ("!lng!") do if "!SUPPORTED: %%~L =!" == "!SUPPORTED!" set "lng=en"

:: To be able to take screenshots for F95zone
if not "%~2" == "" (
    set "_arg2=%~2"
    set "_arg2=!_arg2:EN=en!"
    set "_arg2=!_arg2:FR=fr!"
    set "_arg2=!_arg2:ES=es!"
    set "_arg2=!_arg2:IT=it!"
    set "_arg2=!_arg2:DE=de!"
    set "_arg2=!_arg2:RU=ru!"
    set "_arg2=!_arg2:ZH=zh!"
    for %%L in ("!_arg2!") do if not "!SUPPORTED: %%~L =!" == "!SUPPORTED!" set "lng=%%~L"
)
endlocal & set "LNG=%lng%" & set "LOCALE=%LOCALE%"
exit /b


:: We need PowerShell for later, make sure it exists
:CheckPowershell
setlocal enabledelayedexpansion

set "pshell.en=Checking PowerShell Availability"
set "pshell.fr=Vérification de la disponibilité de PowerShell"
set "pshell.es=Comprobando la disponibilidad de PowerShell"
set "pshell.it=Verifica della disponibilità di PowerShell"
set "pshell.de=Überprüfung der Verfügbarkeit von PowerShell"
set "pshell.ru=Проверка доступности PowerShell"
set "pshell.zh=检查 PowerShell 是否可用"

set "pwrshell=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

call :elog -n "%EMPTY%" "!pshell.%LNG%!..."

if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" (
    set "pwrshell=%ProgramFiles%\PowerShell\7\pwsh.exe"
) else if not exist "%pwrshell%" (
    for /f "delims=" %%A in ('%SystemRoot%\System32\where.exe pwsh.exe 2^>nul') do (
        if not "%%A" == "" set "pwrshell=%%A"
    )
)

if not exist "%pwrshell%" (
    set "pshell1.en=Powershell is required"
    set "pshell1.fr=Erreur Powershell est requis"
    set "pshell1.es=Error Se requiere Powershell"
    set "pshell1.it=Errore Powershell è richiesto"
    set "pshell1.de=Fehler Powershell ist erforderlich"
    set "pshell1.ru=Ошибка требуется PowerShell"
    set "pshell1.zh=需要 PowerShell"

    set "pshell2.en=This is included in Windows 7, 8 and 10. XP/Vista users can"
    set "pshell2.fr=Ce programme est inclus dans Windows 7, 8 et 10. Les utilisateurs de XP/Vista peuvent"
    set "pshell2.es=Esto está incluido en Windows 7, 8 y 10. Los usuarios de XP/Vista pueden"
    set "pshell2.it=Questo programma è incluso in Windows 7, 8 e 10. Gli utenti di XP/Vista possono"
    set "pshell2.de=Dieses Programm ist in Windows 7, 8 und 10 enthalten. XP/Vista-Benutzer können"
    set "pshell2.ru=Это включено в Windows 7, 8 и 10. Пользователи XP/Vista могут"
    set "pshell2.zh=Windows 7、8 和 10 包含此组件。XP/Vista 用户可以"

    set "pshell3.en=download it here: %MAG%https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"
    set "pshell3.fr=le télécharger ici : %MAG%https://learn.microsoft.com/fr-fr/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"
    set "pshell3.es=descargarlo aquí: %MAG%https://learn.microsoft.com/es-es/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"
    set "pshell3.it=scaricarlo qui: %MAG%https://learn.microsoft.com/it-it/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"
    set "pshell3.de=es hier herunterladen: %MAG%https://learn.microsoft.com/de-de/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"
    set "pshell3.ru=скачать его здесь: %MAG%https://learn.microsoft.com/ru-ru/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"
    set "pshell3.zh=在此下载：%MAG%https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5%RES%"

    call :elog "%NOK%"
    call :elog .
    call :elog "    !pshell1.%LNG%!. !UNACONT.%LNG%!"
    call :elog "    !pshell2.%LNG%!"
    call :elog "    !pshell3.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    call :elog "%OK%"
)

endlocal & set "PWRSHELL=%pwrshell%"
exit /b


:: Check if Python is available and what version it is
:CheckPythonSystem
setlocal enabledelayedexpansion
(
    set "pysystem1.en=Checking for Python installation on the system"
    set "pysystem1.fr=Vérification de l'installation de Python sur le système"
    set "pysystem1.es=Comprobando la instalación de Python en el sistema"
    set "pysystem1.it=Controllo dell'installazione di Python sul sistema"
    set "pysystem1.de=Überprüfung der Python-Installation auf dem System"
    set "pysystem1.ru=Проверка установки Python на системе"
    set "pysystem1.zh=检查系统是否安装 Python"
    set "pysystem2.en=Python 2 and 3 are available on the system."
    set "pysystem2.fr=Python 2 et 3 sont disponibles sur le système."
    set "pysystem2.es=Python 2 y 3 están disponibles en el sistema."
    set "pysystem2.it=Python 2 e 3 sono disponibili sul sistema."
    set "pysystem2.de=Python 2 und 3 sind auf dem System verfügbar."
    set "pysystem2.ru=Python 2 и 3 доступны на системе."
    set "pysystem2.zh=系统上可用 Python 2 和 3。"
    set "pysystem3.en=Only Python 2 is available on the system."
    set "pysystem3.fr=Seul Python 2 est disponible sur le système."
    set "pysystem3.es=Solo Python 2 disponible en el sistema."
    set "pysystem3.it=Solo Python 2 è disponibile sul sistema."
    set "pysystem3.de=Nur Python 2 ist auf dem System verfügbar."
    set "pysystem3.ru=Только Python 2 доступен на системе."
    set "pysystem3.zh=只有 Python 2 可用于系统。"
    set "pysystem4.en=Only Python 3 is available on the system."
    set "pysystem4.fr=Seul Python 3 est disponible sur le système."
    set "pysystem4.es=Solo Python 3 disponible en el sistema."
    set "pysystem4.it=Solo Python 3 è disponibile sul sistema."
    set "pysystem4.de=Nur Python 3 ist auf dem System verfugbar."
    set "pysystem4.ru=Только Python 3 доступен на системе."
    set "pysystem4.zh=只有 Python 3 可用于系统。"
    set "pysystem5.en=Python is not available on the system."
    set "pysystem5.fr=Python n'est pas disponible sur le système."
    set "pysystem5.es=Python no disponible en el sistema."
    set "pysystem5.it=Python non disponibile sul sistema."
    set "pysystem5.de=Python ist auf dem System nicht verfugbar."
    set "pysystem5.ru=Python не доступен на системе."
    set "pysystem5.zh=系统上不可用 Python。"
    set "pythonv2="
    set "pythonv3="
)

call :elog -n "%EMPTY%" "!pysystem1.%LNG%!..."

:: Fast-path: check standard Windows Python install directories in-memory before spawning py.exe or where.exe
if exist "%SystemDrive%\Python27\python.exe" (
    set "pythonv2=%SystemDrive%\Python27\python.exe"
    set "pythonv2opts=-E"
)
for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*" "%ProgramFiles%\Python3*") do (
    if exist "%%~fD\python.exe" (
        set "_pydir=%%~nxD"
        set "_pymin=!_pydir:Python3=!"
        for /f "tokens=1 delims=-_." %%V in ("!_pymin!") do set "_pymin=%%V"
        set "_pynum="
        if defined _pymin set /a "_pynum=!_pymin!" 2>nul
        if defined _pynum if "!_pynum!" == "!_pymin!" if !_pynum! GEQ 9 (
            set "pythonv3=%%~fD\python.exe"
            set "pythonv3opts=-E"
        )
    )
)

if not defined pythonv3 if exist "%SystemRoot%\py.exe" (
    for /f "tokens=1,2 delims=:" %%A in ('%SystemRoot%\py.exe --list 2^>nul') do (
        if not "%%B" == "" (
            for /f "tokens=1,2 delims=." %%M in ("%%B") do (
                for /f "tokens=1 delims= -" %%V in ("%%N") do (
                    if "%%M" == "2" (
                        if "%%V" == "7" (
                            if not defined pythonv2 (
                                set "pythonv2=%SystemRoot%\py.exe"
                                set "pythonv2opts=-V:%%M.%%V -E"
                            )
                        )
                    ) else if "%%M" == "3" (
                        set "_pynum="
                        set /a "_pynum=%%V" 2>nul
                        if defined _pynum if "!_pynum!" == "%%V" if !_pynum! GEQ 9 (
                            if not defined pythonv3 (
                                set "pythonv3=%SystemRoot%\py.exe"
                                set "pythonv3opts=-V:%%M.%%V -E"
                            )
                        )
                    )
                )
            )
        )
    )
)

set "PATH=%SystemDrive%\Python27;%PATH%"
if not defined pythonv3 (
    for /f "delims=" %%A in ('%SystemRoot%\System32\where.exe python.exe 2^>nul') do (
        set "_pycand=%%A"
        if defined _pycand (
            if "!_pycand:WindowsApps=!" == "!_pycand!" (
                if exist "%%A" (
                    for /f "tokens=2 delims= " %%B in ('"%%A" -V 2^>^&1') do (
                        for /f "tokens=1,2 delims=." %%M in ("%%B") do (
                            if "%%M" == "2" (
                                if not defined pythonv2 (
                                    set "pythonv2=%%A"
                                    set "pythonv2opts=-E"
                                )
                            ) else if "%%M" == "3" (
                                set "_pynum="
                                set /a "_pynum=%%N" 2>nul
                                if defined _pynum if "!_pynum!" == "%%N" if !_pynum! GEQ 9 (
                                    if not defined pythonv3 (
                                        set "pythonv3=%%A"
                                        set "pythonv3opts=-E"
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
)
if defined pythonv2 if defined pythonv3 (
    call :elog "%OK%"
    call :elog "%INFO% !pysystem2.%LNG%!"
)
if defined pythonv2 if not defined pythonv3 (
    call :elog "%OK%"
    call :elog "%INFO% !pysystem3.%LNG%!"
)
if not defined pythonv2 if defined pythonv3 (
    call :elog "%OK%"
    call :elog "%INFO% !pysystem4.%LNG%!"
)
if not defined pythonv2 if not defined pythonv3 (
    call :elog "%SKIP%"
    call :elog "%INFO% !pysystem5.%LNG%!"
)

endlocal & set "PYTHONV2=%pythonv2%" & set "PYTHONV3=%pythonv3%" & set "PYTHONV2OPTS=%pythonv2opts%" & set "PYTHONV3OPTS=%pythonv3opts%"
exit /b


:: Check for Python Game
:CheckPythonGame
setlocal enabledelayedexpansion
set "_noexit=%~1"
set "python1.en=Checking if Python Game is available"
set "python1.fr=Vérification de la disponibilité de Python Jeu"
set "python1.es=Comprobando la disponibilidad de Python Juego"
set "python1.it=Controllo della disponibilità di Python Gioco"
set "python1.de=Python-Spiel verfugen"
set "python1.ru=Проверка доступности Python-игры"
set "python1.zh=检查 Python 游戏是否可用"

set "python2.en=Python version:"
set "python2.fr=Version de Python :"
set "python2.es=Versión de Python :"
set "python2.it=Versione di Python :"
set "python2.de=Python-Version :"
set "python2.ru=Версия Python :"
set "python2.zh=Python 版本："

set "python3.en=Cannot locate python directory."
set "python3.fr=Impossible de localiser le répertoire python."
set "python3.es=No se puede localizar el directorio de Python."
set "python3.it=Impossibile localizzare la directory di Python."
set "python3.de=Python-Verzeichnis kann nicht gefunden werden."
set "python3.ru=Не удалось найти каталог Python."
set "python3.zh=找不到 python 目录。"

call :elog -n "%EMPTY%" "!python1.%LNG%!..."

set "pythonhome="
set "pythonpath="
set "pythongame="
:: Doublecheck to avoid issues with Milfania games
if exist "%WORKDIR%\lib\py3-windows-x86_64\pythonw.exe" if exist "%WORKDIR%\lib\py3-windows-x86_64\python.exe" (
    if not "%PROCESSOR_ARCHITECTURE%" == "x86" (
        <nul set /p=.
        set "pythonhome=%WORKDIR%\lib\py3-windows-x86_64"
    ) else if exist "%WORKDIR%\lib\py3-windows-i686\python.exe" (
        <nul set /p=.
        set "pythonhome=%WORKDIR%\lib\py3-windows-i686"
    )
) else if exist "%WORKDIR%\lib\py3-windows-i686\python.exe" (
    <nul set /p=.
    set "pythonhome=%WORKDIR%\lib\py3-windows-i686"
)
if not defined pythonhome if exist "%WORKDIR%\lib\py2-windows-x86_64\python.exe" (
    if not "%PROCESSOR_ARCHITECTURE%" == "x86" (
        <nul set /p=.
        set "pythonhome=%WORKDIR%\lib\py2-windows-x86_64"
    ) else if exist "%WORKDIR%\lib\py2-windows-i686\python.exe" (
        <nul set /p=.
        set "pythonhome=%WORKDIR%\lib\py2-windows-i686"
    )
) else if exist "%WORKDIR%\lib\py2-windows-i686\python.exe" (
    <nul set /p=.
    set "pythonhome=%WORKDIR%\lib\py2-windows-i686"
)
if not defined pythonhome if exist "%WORKDIR%\lib\windows-x86_64\python.exe" (
    if not "%PROCESSOR_ARCHITECTURE%" == "x86" (
        <nul set /p=.
        set "pythonhome=%WORKDIR%\lib\windows-x86_64"
    ) else if exist "%WORKDIR%\lib\windows-i686\python.exe" (
        <nul set /p=.
        set "pythonhome=%WORKDIR%\lib\windows-i686"
    )
) else if exist "%WORKDIR%\lib\windows-i686\python.exe" (
    <nul set /p=.
    set "pythonhome=%WORKDIR%\lib\windows-i686"
)
set "rpatool_new=n"
set "unrpyc_new=n"
set "pythonvers="
set "pythonmajor="
set "pythonminor="
set "pynoassert="
if not defined pythonhome goto :pyend
set "pythonpath=!pythonhome!"

:: Set the pynoassert according to "!pythonhome!\Lib".
if exist "!pythonhome!\Lib" (
    set "pynoassert=-O"
) else (
    set "pynoassert="
)
set "pythongame=!pythonhome!\python.exe"

for /f "tokens=2 delims= " %%a in ('"!pythongame!" -V 2^>^&1') do set pythonvers=%%a
:: Extracting Major and Minor Versions
for /f "tokens=1,2 delims=." %%b in ("!pythonvers!") do (
    set pythonmajor=%%b
    set pythonminor=%%c
)
if not defined pythonmajor goto :pyend

:: Priority to Python 3.x if present
if !pythonmajor! GEQ 3 if exist "%WORKDIR%\lib\python!pythonmajor!.!pythonminor!" (
    <nul set /p=.
    set "pythonpath=%WORKDIR%\lib\python!pythonmajor!.!pythonminor!"
    set "rpatool_new=y"
    set "unrpyc_new=y"
    goto :pyend
)

:: Searching for the latest version of Python 2.x
if exist "%WORKDIR%\lib\pythonlib!pythonmajor!.!pythonminor!" (
    <nul set /p=.
    set "pythonpath=%WORKDIR%\lib\pythonlib!pythonmajor!.!pythonminor!"
) else if exist "%WORKDIR%\lib\python!pythonmajor!.!pythonminor!" (
    <nul set /p=.
    set "pythonpath=%WORKDIR%\lib\python!pythonmajor!.!pythonminor!"
)

:pyend
if not exist "%pythonpath%" (
    call :elog "%NOK%"
    call :elog .
    call :elog "    %RED%!python3.%LNG%!%RES%. !UNACONT.%LNG%!"
    call :elog "    !wdir2.%LNG%!"
    call :elog .
    if /i "!_noexit!" == "--noexit" endlocal & exit /b 1
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    set "pythonpath=!pythonhome!;!pythonpath!;!pythonpath!\site-packages"
    call :elog "%OK%" "!python2.%LNG%! %YEL%%PYTHONVERS%%RES%"
)
endlocal & set "PYTHONHOME=%pythonhome%" & set "PYTHONPATH=%pythonpath%" & set "PYTHONGAME=%pythongame%" & set "RPATOOL_NEW=%rpatool_new%" & set "UNRPYC_NEW=%unrpyc_new%" & set "PYTHONVERS=%pythonvers%" & set "PYTHONMAJOR=%pythonmajor%" & set "PYTHONMINOR=%pythonminor%" & set "PYNOASSERT=%pynoassert%"
exit /b 0


:: Check for Ren'Py version
:CheckRenpyVersion
setlocal enabledelayedexpansion
set "_noexit=%~1"
set "renpyvers1.en=Ren'Py version found:"
set "renpyvers1.fr=Version Ren'Py trouvée :"
set "renpyvers1.es=Versión de Ren'Py encontrada:"
set "renpyvers1.it=Versione Ren'Py rilevata:"
set "renpyvers1.de=Ren'Py-Version gefunden:"
set "renpyvers1.ru=Найдена версия Ren'Py:"
set "renpyvers1.zh=检测到的 Ren'Py 版本 :"

set "renpyvers2.en=Checking Ren'Py version"
set "renpyvers2.fr=Vérification de la version de Ren'Py"
set "renpyvers2.es=Comprobando la versión de Ren'Py"
set "renpyvers2.it=Controllo della versione di Ren'Py"
set "renpyvers2.de=Überprüfung der Ren'Py-Version"
set "renpyvers2.ru=Проверка версии Ren'Py"
set "renpyvers2.zh=检查 Ren'Py 版本"

set "renpyvers3.en=Unable to detect Ren'Py version,"
set "renpyvers3.fr=Impossible de détecter la version de Ren'Py,"
set "renpyvers3.es=No se puede detectar la versión de Ren'Py,"
set "renpyvers3.it=Impossibile rilevare la versione di Ren'Py,"
set "renpyvers3.de=Unmöglich, die Ren'Py-Version zu erkennen, bitte sicherstellen,"
set "renpyvers3.ru=Не удалось обнаружить версию Ren'Py, пожалуйста,"
set "renpyvers3.zh=无法检测 Ren'Py 版本，"

set "renpyvers4.en=please ensure the game is compatible with UnRen."
set "renpyvers4.fr=es-tu sûr que le jeu est compatible avec UnRen ?"
set "renpyvers4.es=asegúrese de que el juego sea compatible con UnRen."
set "renpyvers4.it=assicurati che il gioco sia compatibile con UnRen."
set "renpyvers4.de=dass das Spiel mit UnRen kompatibel ist."
set "renpyvers4.ru=убедитесь, что игра совместима с UnRen."
set "renpyvers4.zh=请确保游戏与 UnRen 兼容。"

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)

set "renpyversion="
if exist "%WORKDIR%\game\script_version.txt" (
    for /f "usebackq tokens=1 delims=(,. " %%A in ("%WORKDIR%\game\script_version.txt") do (
        if "%%A" == "6" set "renpyversion=6"
        if "%%A" == "7" set "renpyversion=7"
        if "%%A" == "8" set "renpyversion=8"
    )
)
if not defined renpyversion if exist "%WORKDIR%\renpy\vc_version.py" (
    for /f "usebackq tokens=1,2 delims== " %%A in ("%WORKDIR%\renpy\vc_version.py") do (
        if "%%A" == "version" (
            set "_rv=%%~B"
            set "_rv=!_rv:'=!"
            set "_rv=!_rv:u=!"
            for %%M in ("!_rv:~0,1!") do (
                if "%%~M" == "6" set "renpyversion=6"
                if "%%~M" == "7" set "renpyversion=7"
                if "%%~M" == "8" set "renpyversion=8"
            )
        )
    )
)
if not defined renpyversion if exist "%WORKDIR%\renpy\version.py" (
    for /f "usebackq tokens=1,2 delims== " %%A in ("%WORKDIR%\renpy\version.py") do (
        if "%%A" == "version" (
            set "_rv=%%~B"
            set "_rv=!_rv:'=!"
            set "_rv=!_rv:u=!"
            for %%M in ("!_rv:~0,1!") do (
                if "%%~M" == "6" set "renpyversion=6"
                if "%%~M" == "7" set "renpyversion=7"
                if "%%~M" == "8" set "renpyversion=8"
            )
        )
    )
)
if defined renpyversion (
    call :elog -n "%EMPTY%" "!renpyvers2.%LNG%!..."
    call :elog "%OK%" "!renpyvers1.%LNG%! %YEL%!renpyversion!%RES%"
    goto :_renpy_ver_done
)
set "detect_renpy_version=%WORKDIR%\detect_renpy_version.py"
>"%detect_renpy_version%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KaW1wb3J0IG9zDQppbXBvcnQgc3lzDQppbXBvcnQgcmUNCg0KIyAtLS0gMS4gU3RhbmRhcmQgbWV0aG9kOiBpbXBvcnQgcmVucHkgLS0tDQp0cnk6DQogICAgaW1wb3J0IHJlbnB5DQogICAgcHJpbnQocmVucHkudmVyc2lvbl90dXBsZVswXSkNCiAgICBzeXMuZXhpdCgwKQ0KZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICBwYXNzICAjIGZhbGxiYWNrIGJlbG93DQoNCmRlZiBkZXRlY3RfZnJvbV9zY3JpcHRfdmVyc2lvbihnYW1lX2Rpcik6DQogICAgIyAxKSBSZW4nUHkgNy84IDogc2NyaXB0X3ZlcnNpb24udHh0DQogICAgcGF0aCA9IG9zLnBhdGguam9pbihnYW1lX2RpciwgInNjcmlwdF92ZXJzaW9uLnR4dCIpDQogICAgaWYgb3MucGF0aC5pc2ZpbGUocGF0aCk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHdpdGggb3BlbihwYXRoLCAiciIpIGFzIGY6DQogICAgICAgICAgICAgICAgY29udGVudCA9IGYucmVhZCgpLnN0cmlwKCkNCg0KICAgICAgICAgICAgIyBUdXBsZSBmb3JtYXQgOiAoOCwgMSwgMCkNCiAgICAgICAgICAgIG0gPSByZS5zZWFyY2gocidcKFxzKihcZCspXHMqLCcsIGNvbnRlbnQpDQogICAgICAgICAgICBpZiBtOg0KICAgICAgICAgICAgICAgIHJldHVybiBpbnQobS5ncm91cCgxKSkNCg0KICAgICAgICAgICAgIyBTaW1wbGUgZm9ybWF0IDogOC4xLjAgb3UgOA0KICAgICAgICAgICAgbSA9IHJlLm1hdGNoKHInXHMqKFxkKyknLCBjb250ZW50KQ0KICAgICAgICAgICAgaWYgbToNCiAgICAgICAgICAgICAgICByZXR1cm4gaW50KG0uZ3JvdXAoMSkpDQoNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHBhc3MNCg0KICAgICMgMikgUmVuJ1B5IDYgOiByZW5weS92ZXJzaW9uLnB5DQogICAgdmVyc2lvbl9weSA9IG9zLnBhdGguam9pbihvcy5wYXRoLmRpcm5hbWUoZ2FtZV9kaXIpLCAicmVucHkiLCAidmVyc2lvbi5weSIpDQogICAgaWYgb3MucGF0aC5pc2ZpbGUodmVyc2lvbl9weSk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHdpdGggb3Blbih2ZXJzaW9uX3B5LCAiciIpIGFzIGY6DQogICAgICAgICAgICAgICAgY29udGVudCA9IGYucmVhZCgpDQoNCiAgICAgICAgICAgICMgdmVyc2lvbiA9ICI2Ljk5LjE0Ig0KICAgICAgICAgICAgbSA9IHJlLnNlYXJjaChyJ3ZlcnNpb25ccyo9XHMqIihcZCspJywgY29udGVudCkNCiAgICAgICAgICAgIGlmIG06DQogICAgICAgICAgICAgICAgcmV0dXJuIGludChtLmdyb3VwKDEpKQ0KDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICBwYXNzDQoNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBkZXRlY3RfZnJvbV9ycHljKGdhbWVfZGlyKToNCiAgICAiIiINCiAgICBSZWFkcyB0aGUgbWFnaWMgbnVtYmVyIG9mIC5ycHljIC8gLnJweW1jIGZpbGVzLg0KICAgIFJlbidQeSA2OiBtYWdpYyDigJxSRU5QWSBSUEMx4oCdICAtPiBtYWpvciA2IChhbmQgc29tZSBlYXJseSA3KQ0KICAgIFJlbidQeSA3OiBtYWdpYyDigJxSRU5QWSBSUEMy4oCdICAtPiBtYWpvciA3DQogICAgUmVuJ1B5IDg6IG1hZ2ljIOKAnFJFTlBZIFJQQzLigJ0gIHdpdGggUHl0aG9uIDMgKGNhbm5vdCBiZSBlYXNpbHkgZGlzdGluZ3Vpc2hlZA0KICAgICAgICAgICAgICAgIGZyb20gNyB1c2luZyBtYWdpYyBhbG9uZSwgb3RoZXIgbWV0aG9kcyBhcmUgdXNlZCB0byBjb21wbGV0ZSB0aGUgcHJvY2VzcykNCiAgICBOb3RlOiBzb21lIGVhcmx5IFJlbidQeSA3IG1heSBzdGlsbCB1c2Ug4oCcUkVOUFkgUlBDMeKAnSBtYWdpYywgYnV0IHRoZXkgYXJlIHJhcmUgYW5kIHdlIHByaW9yaXRpemUgdGhlIG1vcmUgY29tbW9uIGNhc2UuDQogICAgIiIiDQogICAgbWFnaWNfbWFwID0gew0KICAgICAgICBiIlJFTlBZIFJQQzEiOiA2LA0KICAgICAgICBiIlJFTlBZIFJQQzIiOiA3LCAgIyBjYW4gYWxzbyBiZSA4DQogICAgfQ0KICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKGdhbWVfZGlyKToNCiAgICAgICAgZm9yIGZuYW1lIGluIGZpbGVzOg0KICAgICAgICAgICAgaWYgZm5hbWUuZW5kc3dpdGgoIi5ycHljIikgb3IgZm5hbWUuZW5kc3dpdGgoIi5ycHltYyIpOg0KICAgICAgICAgICAgICAgIGZwYXRoID0gb3MucGF0aC5qb2luKHJvb3QsIGZuYW1lKQ0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZwYXRoLCAicmIiKSBhcyBmOg0KICAgICAgICAgICAgICAgICAgICAgICAgaGVhZGVyID0gZi5yZWFkKDEwKQ0KICAgICAgICAgICAgICAgICAgICBmb3IgbWFnaWMsIG1ham9yIGluIG1hZ2ljX21hcC5pdGVtcygpOg0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgaGVhZGVyLnN0YXJ0c3dpdGgobWFnaWMpOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiBtYWpvcg0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgcmV0dXJuIE5vbmUNCg0KDQpkZWYgZGV0ZWN0X2Zyb21fZXhlY3V0YWJsZShnYW1lX2Rpcik6DQogICAgIiIiDQogICAgTG9vayBmb3IgdmVyc2lvbiBjbHVlcyBpbiB0aGUgZXhlY3V0YWJsZXMvbGlicyBwcmVzZW50DQogICAgaW4gdGhlIGdhbWUgZm9sZGVyIChzdHJpbmdzIOKAnDcu4oCdIG9yIOKAnDgu4oCdIGNsb3NlIHRvIOKAnFJlbidQeeKAnSkuDQogICAgIiIiDQogICAgYmFzZSA9IG9zLnBhdGguZGlybmFtZShnYW1lX2RpcikgICMgcGFyZW50IGZvbGRlciBvZiB0aGUgZ2FtZS8gZm9sZGVyDQogICAgc2VhcmNoX2RpcnMgPSBbYmFzZSwgZ2FtZV9kaXJdDQogICAgcGF0dGVybnMgPSBbDQogICAgICAgIChyZS5jb21waWxlKHIiUmVuLj9QeVxzKyhcZClcLlxkIiksIE5vbmUpLA0KICAgICAgICAocmUuY29tcGlsZShyInJlbnB5W19cLV0oXGQpXC5cZCIsIHJlLklHTk9SRUNBU0UpLCBOb25lKSwNCiAgICBdDQogICAgZm9yIHNkaXIgaW4gc2VhcmNoX2RpcnM6DQogICAgICAgIGZvciBmbmFtZSBpbiBvcy5saXN0ZGlyKHNkaXIpOg0KICAgICAgICAgICAgZnBhdGggPSBvcy5wYXRoLmpvaW4oc2RpciwgZm5hbWUpDQogICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2ZpbGUoZnBhdGgpOg0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAjIE9ubHkgc21hbGwgdGV4dCBvciBsb2cgZmlsZXMgYXJlIHJlYWQuDQogICAgICAgICAgICBpZiBmbmFtZS5lbmRzd2l0aCgoIi50eHQiLCAiLmxvZyIsICIuaW5pIiwgIi5jZmciLCAiLmpzb24iKSk6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4oZnBhdGgsICJyIikgYXMgZjoNCiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnQgPSBmLnJlYWQoNDA5NikNCiAgICAgICAgICAgICAgICAgICAgZm9yIHBhdCwgZmxhZ3MgaW4gcGF0dGVybnM6DQogICAgICAgICAgICAgICAgICAgICAgICBtID0gcGF0LnNlYXJjaChjb250ZW50KQ0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgbToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBtYWpvciA9IGludChtLmdyb3VwKDEpKQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmIG1ham9yIGluICg2LCA3LCA4KToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuIG1ham9yDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgICAgICAgICAgcGFzcw0KICAgIHJldHVybiBOb25lDQoNCg0KZGVmIGRldGVjdF9mcm9tX2FyY2hpdmUoZ2FtZV9kaXIpOg0KICAgICIiIg0KICAgIEluc3BlY3QgdGhlIC5ycGEgYXJjaGl2ZXMgdG8gZGV0ZWN0IHRoZSB2ZXJzaW9uLg0KICAgIFJQQS0xLjAgLT4gUmVuJ1B5IDYgZWFybHkNCiAgICBSUEEtMi4wIC0+IFJlbidQeSA2DQogICAgUlBBLTMuMCAtPiBSZW4nUHkgNi83DQogICAgUlBBTjMuMCAtPiBSZW4nUHkgOCAobmV3IG5ldXRyb24gYXJjaGl2ZSkNCiAgICBaaVgtMTJBIC0+IFJlbidQeSA4IChuZXcgbmV1dHJvbiBhcmNoaXZlKQ0KICAgIFppWC0xMkIgLT4gUmVuJ1B5IDggKG5ldyBuZXV0cm9uIGFyY2hpdmUpDQogICAgIiIiDQogICAgcnBhX21ham9yX21hcCA9IHsNCiAgICAgICAgYiJSUEEtMS4wIjogNiwNCiAgICAgICAgYiJSUEEtMi4wIjogNiwNCiAgICAgICAgYiJSUEEtMy4wIjogNywgICAjIE1heWJlIDYgYXMgd2VsbCwgYnV0IHdlJ2xsIHJlZmluZSBpdCBsYXRlci4NCiAgICAgICAgYiJSUEFOMy4wIjogOCwNCiAgICAgICAgYiJaaVgtMTJBIjogOCwNCiAgICAgICAgYiJaaVgtMTJCIjogOCwNCiAgICB9DQogICAgZm91bmQgPSBOb25lDQogICAgZm9yIGZuYW1lIGluIG9zLmxpc3RkaXIoZ2FtZV9kaXIpOg0KICAgICAgICBpZiBub3QgZm5hbWUuZW5kc3dpdGgoIi5ycGEiKToNCiAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgIGZwYXRoID0gb3MucGF0aC5qb2luKGdhbWVfZGlyLCBmbmFtZSkNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgd2l0aCBvcGVuKGZwYXRoLCAicmIiKSBhcyBmOg0KICAgICAgICAgICAgICAgIGhlYWRlciA9IGYucmVhZCg4KQ0KICAgICAgICAgICAgZm9yIG1hZ2ljLCBtYWpvciBpbiBycGFfbWFqb3JfbWFwLml0ZW1zKCk6DQogICAgICAgICAgICAgICAgaWYgaGVhZGVyLnN0YXJ0c3dpdGgobWFnaWMpOg0KICAgICAgICAgICAgICAgICAgICAjIFdlIGtlZXAgdGhlIGhpZ2hlc3QgbWFqb3IgZm91bmQuDQogICAgICAgICAgICAgICAgICAgIGlmIGZvdW5kIGlzIE5vbmUgb3IgbWFqb3IgPiBmb3VuZDoNCiAgICAgICAgICAgICAgICAgICAgICAgIGZvdW5kID0gbWFqb3INCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHBhc3MNCiAgICByZXR1cm4gZm91bmQNCg0KDQpkZWYgZGV0ZWN0X3JlbnB5X21ham9yKGdhbWVfcGF0aCk6DQogICAgIiIiDQogICAgRGV0ZWN0cyB0aGUgbWFqb3IgUmVuJ1B5IHZlcnNpb24gKDYsIDcsIG9yIDgpIGZyb20gdGhlIGdhbWUgcGF0aC4NCiAgICBnYW1lX3BhdGggY2FuIGJlIHRoZSBnYW1lJ3Mgcm9vdCBmb2xkZXIgb3IgdGhlIOKAnGdhbWUv4oCdIHN1YmZvbGRlci4NCiAgICAiIiINCiAgICAjIE5vcm1hbGl6ZTogd2Ugd2FudCB0aGUg4oCcZ2FtZS/igJ0gZm9sZGVyDQogICAgaWYgb3MucGF0aC5iYXNlbmFtZShnYW1lX3BhdGgpID09ICJnYW1lIjoNCiAgICAgICAgZ2FtZV9kaXIgPSBnYW1lX3BhdGgNCiAgICBlbHNlOg0KICAgICAgICBjYW5kaWRhdGUgPSBvcy5wYXRoLmpvaW4oZ2FtZV9wYXRoLCAiZ2FtZSIpDQogICAgICAgIGlmIG9zLnBhdGguaXNkaXIoY2FuZGlkYXRlKToNCiAgICAgICAgICAgIGdhbWVfZGlyID0gY2FuZGlkYXRlDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBnYW1lX2RpciA9IGdhbWVfcGF0aCAgIyB3ZSB0cnkgZGlyZWN0bHkNCg0KICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGdhbWVfZGlyKToNCiAgICAgICAgc3lzLnN0ZGVyci53cml0ZSgiRVJST1I6IGRpcmVjdG9yeSBub3QgZm91bmQ6IHt9XG4iLmZvcm1hdChnYW1lX2RpcikpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICAjIDEuIHNjcmlwdF92ZXJzaW9uLnR4dCAocHJpb3JpdHkgYnV0IG9wdGlvbmFsKQ0KICAgIG1ham9yID0gZGV0ZWN0X2Zyb21fc2NyaXB0X3ZlcnNpb24oZ2FtZV9kaXIpDQogICAgaWYgbWFq"
    <nul set /p="b3IgaXMgbm90IE5vbmU6DQogICAgICAgIHJldHVybiBtYWpvcg0KDQogICAgIyAyLiBBcmNoaXZlcyAucnBhIChSZWxpYWJsZSBzaWduYXR1cmVzIGZvciBSZW4nUHkgOCkNCiAgICBtYWpvciA9IGRldGVjdF9mcm9tX2FyY2hpdmUoZ2FtZV9kaXIpDQogICAgaWYgbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgICMgUlBBLTMuMCBjYW4gYmUgNiBvciA3OyB3ZSByZWZpbmUgaXQgd2l0aCB0aGUgLnJweWMgZmlsZXMuDQogICAgICAgIGlmIG1ham9yID09IDc6DQogICAgICAgICAgICBycHljX21ham9yID0gZGV0ZWN0X2Zyb21fcnB5YyhnYW1lX2RpcikNCiAgICAgICAgICAgIGlmIHJweWNfbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgICAgICAgICAgcmV0dXJuIHJweWNfbWFqb3INCiAgICAgICAgcmV0dXJuIG1ham9yDQoNCiAgICAjIDMuIC5ycHljIGZpbGVzICh2ZXJ5IHJlbGlhYmxlIGZvciBSZW4nUHkgNiBhbmQgNywgYnV0IGRvIG5vdCBkaXN0aW5ndWlzaCBiZXR3ZWVuIDcgYW5kIDgpOg0KICAgIG1ham9yID0gZGV0ZWN0X2Zyb21fcnB5YyhnYW1lX2RpcikNCiAgICBpZiBtYWpvciBpcyBub3QgTm9uZToNCiAgICAgICAgcmV0dXJuIG1ham9yDQoNCiAgICAjIDQuIFRleHQgZmlsZXMgaW4gdGhlIHJvb3QgZm9sZGVyIChtYXkgY29udGFpbiB2ZXJzaW9uIGluZm8sIGVzcGVjaWFsbHkgZm9yIFJlbidQeSA4KToNCiAgICBtYWpvciA9IGRldGVjdF9mcm9tX2V4ZWN1dGFibGUoZ2FtZV9kaXIpDQogICAgaWYgbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgIHJldHVybiBtYWpvcg0KDQogICAgcmV0dXJuIE5vbmUNCg0KDQpkZWYgbWFpbigpOg0KICAgIGlmIGxlbihzeXMuYXJndikgPCAyOg0KICAgICAgICBzeXMuc3RkZXJyLndyaXRlKCJVc2FnZToge30gPGdhbWVfcGF0aD5cbiIuZm9ybWF0KHN5cy5hcmd2WzBdKSkNCiAgICAgICAgc3lzLmV4aXQoMSkNCg0KICAgIGdhbWVfcGF0aCA9IHN5cy5hcmd2WzFdDQoNCiAgICBtYWpvciA9IGRldGVjdF9yZW5weV9tYWpvcihnYW1lX3BhdGgpDQoNCiAgICBpZiBtYWpvciBpcyBOb25lOg0KICAgICAgICBzeXMuc3RkZXJyLndyaXRlKCJFUlJPUjogaW1wb3NzaWJsZSB0byBkZXRlY3QgUmVuJ1B5IHZlcnNpb24gaW4gOiB7fVxuIi5mb3JtYXQoZ2FtZV9wYXRoKSkNCiAgICAgICAgc3lzLmV4aXQoMSkNCg0KICAgIGlmIG1ham9yIG5vdCBpbiAoNiwgNywgOCk6DQogICAgICAgIHN5cy5zdGRlcnIud3JpdGUoIkVSUk9SOiB1bmV4cGVjdGVkIFJlbidQeSB2ZXJzaW9uIGRldGVjdGVkIDoge31cbiIuZm9ybWF0KG1ham9yKSkNCiAgICAgICAgc3lzLmV4aXQoMSkNCg0KICAgIHByaW50KG1ham9yKQ0KDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgbWFpbigpDQo="
)

call :pwsh_exp "!renpyvers2.%LNG%!..." "%detect_renpy_version%"
if not exist "%detect_renpy_version%" (
    call :elog "%NOK%"
    call :elog .
    call :elog "!FCREATE.%LNG%! %YEL%%detect_renpy_version%%RES%. !UNACONT.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    echo "!PYTHONGAME!" !PYNOASSERT! "%detect_renpy_version%" "%WORKDIR%" >> "%UNRENLOG%"
    "!PYTHONGAME!" !PYNOASSERT! "%detect_renpy_version%" "%WORKDIR%" > "%TEMP%\renpy_version.tmp" 2>> "%UNRENLOG%"
    if !errorlevel! EQU 0 set /p renpyversion=<"%TEMP%\renpy_version.tmp"
    del /f /q "%TEMP%\renpy_version.tmp" 2>nul
    if not defined RENPYVERSION (
        call :elog "%NOK%"
        call :elog .
        call :elog "    !renpyvers3.%LNG%!"
        call :elog "    !renpyvers4.%LNG%!. !UNACONT.%LNG%!"
        call :elog .
        if /i "!_noexit!" == "--noexit" (
            del /f /q "%detect_renpy_version%" %DEBUGREDIR%
            endlocal & exit /b 1
        )
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    ) else (
        call :elog "%OK%" "!renpyvers1.%LNG%! %YEL%!renpyversion!%RES%"
    )
)
echo del /f /q "%detect_renpy_version%" >> "%UNRENLOG%"
del /f /q "%detect_renpy_version%" %DEBUGREDIR%

:_renpy_ver_done
set "renpyvers5.en=You have launched %SCRIPTNAME% but Ren'Py %renpyversion% is found. Please use UnRen-legacy.bat instead."
set "renpyvers5.fr=Vous avez lancé %SCRIPTNAME% mais Ren'Py %renpyversion% a été trouvé. Veuillez utiliser UnRen-legacy.bat à la place."
set "renpyvers5.es=Ha iniciado %SCRIPTNAME% pero se ha encontrado Ren'Py %renpyversion%. Utilice UnRen-legacy.bat en su lugar."
set "renpyvers5.it=Hai avviato %SCRIPTNAME% ma è stato trovato Ren'Py %renpyversion%. Usa invece UnRen-legacy.bat."
set "renpyvers5.de=Sie haben %SCRIPTNAME% gestartet, aber Ren'Py %renpyversion% wurde gefunden. Bitte verwenden Sie stattdessen UnRen-legacy.bat."
set "renpyvers5.ru=Вы запустили %SCRIPTNAME%, но найден Ren'Py %renpyversion%. Пожалуйста, используйте UnRen-legacy.bat вместо этого."
set "renpyvers5.zh=您已启动 %SCRIPTNAME% 但检测到 Ren'Py %renpyversion%。请改用 UnRen-legacy.bat。"

set "renpyvers6.en=You have launched %SCRIPTNAME% but Ren'Py %renpyversion% is found. Please use UnRen-current.bat instead."
set "renpyvers6.fr=Vous avez lancé %SCRIPTNAME% mais Ren'Py %renpyversion% a été trouvé. Veuillez utiliser UnRen-current.bat à la place."
set "renpyvers6.es=Ha iniciado %SCRIPTNAME% pero se ha encontrado Ren'Py %renpyversion%. Utilice UnRen-current.bat en su lugar."
set "renpyvers6.it=Hai avviato %SCRIPTNAME% ma è stato trovato Ren'Py %renpyversion%. Usa invece UnRen-current.bat."
set "renpyvers6.de=Sie haben %SCRIPTNAME% gestartet, aber Ren'Py %renpyversion% wurde gefunden. Bitte verwenden Sie stattdessen UnRen-current.bat."
set "renpyvers6.ru=Вы запустили %SCRIPTNAME%, но найден Ren'Py %renpyversion%. Пожалуйста, используйте UnRen-current.bat вместо этого."
set "renpyvers6.zh=您已启动 %SCRIPTNAME% 但检测到 Ren'Py %renpyversion%。请改用 UnRen-current.bat。"
:: Check to ensure you are using the correct UnRen version
if !renpyversion! GEQ 8 goto :_renpy_guard_ok
if not exist "!SCRIPTDIR!UnRen-legacy.bat" goto :_renpy_guard_missing
set "renpyvers7.en=Ren'Py !renpyversion! detected. Launching UnRen-legacy.bat automatically..."
set "renpyvers7.fr=Ren'Py !renpyversion! détecté. Lancement automatique de UnRen-legacy.bat..."
set "renpyvers7.es=Ren'Py !renpyversion! detectado. Iniciando UnRen-legacy.bat automáticamente..."
set "renpyvers7.it=Ren'Py !renpyversion! rilevato. Avvio automatico di UnRen-legacy.bat..."
set "renpyvers7.de=Ren'Py !renpyversion! erkannt. UnRen-legacy.bat wird automatisch gestartet..."
set "renpyvers7.ru=Обнаружен Ren'Py !renpyversion!. Автоматический запуск UnRen-legacy.bat..."
set "renpyvers7.zh=检测到 Ren'Py !renpyversion!。正在自动启动 UnRen-legacy.bat..."
call :elog .
call :elog "%INFO% !renpyvers7.%LNG%!"
set "_legacy_dbg="
if %DEBUGLEVEL% EQU 1 set "_legacy_dbg=-d"
if %DEBUGLEVEL% EQU 2 set "_legacy_dbg=-dd"
if defined OLD_CP "%SystemRoot%\System32\chcp.com" %OLD_CP% >nul
endlocal & set "EXTRACTDIR=" & set "OLDREG=" & set "ALREADYCREATED=" & set "MTITLE1.en=" & set "_legacy_dbg=%_legacy_dbg%"
call "!SCRIPTDIR!UnRen-legacy.bat" --norelaunch "!WORKDIR!" !_legacy_dbg!
goto :exitn
:_renpy_guard_missing
call :elog .
call :elog .
call :elog "!renpyvers5.%LNG%!"
call :elog .
if /i "!_noexit!" == "--noexit" endlocal & exit /b 1
pause>nul|set /p=".      !ANYKEY.%LNG%!..."

call :exitn 3
:_renpy_guard_ok
endlocal & set "RENPYVERSION=%renpyversion%"
exit /b 0


:: elog  —  Enhanced echo with optional no-newline mode
:elog
setlocal EnableDelayedExpansion
if %DEBUGLEVEL% GEQ 1 (
    set "arg2=%~2"
    set "arg2=!arg2:(=^(!"
    set "arg2=!arg2:)=^)!"
    echo arg2=!arg2! >> "%UNRENLOG%"
)
if "%~1" == "-n" (
    <nul set /p="[2K[1000D%~2 %~3"
    endlocal & set "PREVMOD=%~2" & set "PREVMSG=%~3"
    exit /b
)

set "msg=%~1"
set "msg2=%~2"

:: Calculation of cleanmsg (without ANSI codes)
if defined PREVMOD (
    if defined msg2 (
        set "cleanmsg=%~1 %PREVMSG% %~2"
    ) else (
        set "cleanmsg=%~1 %PREVMSG%"
    )
) else (
    if defined msg2 (
        set "cleanmsg=%~1 %~2"
    ) else (
        set "cleanmsg=%~1"
    )
)

:: Strip ANSI codes from cleanmsg without `call set`
for %%E in ("!RES:~0,1!") do (
    set "cleanmsg=!cleanmsg:%%~E[90m=!"
    set "cleanmsg=!cleanmsg:%%~E[91m=!"
    set "cleanmsg=!cleanmsg:%%~E[38;5;208m=!"
    set "cleanmsg=!cleanmsg:%%~E[92m=!"
    set "cleanmsg=!cleanmsg:%%~E[93m=!"
    set "cleanmsg=!cleanmsg:%%~E[95m=!"
    set "cleanmsg=!cleanmsg:%%~E[96m=!"
    set "cleanmsg=!cleanmsg:%%~E[0m=!"
)

:: Console display
if "!msg!" == "." (
    if defined PREVMOD (
        <nul set /p="[2K[1000D!PREVMSG!"
        echo.
        if exist "%UNRENLOG%" >> "%UNRENLOG%" echo !cleanmsg!
    ) else (
        echo.
        if exist "%UNRENLOG%" >> "%UNRENLOG%" echo.
    )
    endlocal & set "PREVMOD=" & set "PREVMSG="
    exit /b
)

if defined PREVMOD (
    if defined msg2 (
        <nul set /p="[2K[1000D!msg! !PREVMSG! !msg2!"
    ) else (
        <nul set /p="[2K[1000D!msg! !PREVMSG!"
    )
    echo.
    if exist "%UNRENLOG%" >> "%UNRENLOG%" echo !cleanmsg!
    endlocal & set "PREVMOD=" & set "PREVMSG="
    exit /b
)

if defined msg2 (
    echo !msg! !msg2!
) else (
    echo !msg!
)
if exist "%UNRENLOG%" >> "%UNRENLOG%" echo !cleanmsg!
endlocal & set "PREVMOD=" & set "PREVMSG="
exit /b


:: Auto centering message (binary-search length, zero goto, zero call)
:center
setlocal EnableDelayedExpansion
set "msg=%~1"
set "cleanmsg=!msg!"
for %%E in ("!RES:~0,1!") do (
    set "cleanmsg=!cleanmsg:%%~E[90m=!"
    set "cleanmsg=!cleanmsg:%%~E[91m=!"
    set "cleanmsg=!cleanmsg:%%~E[38;5;208m=!"
    set "cleanmsg=!cleanmsg:%%~E[92m=!"
    set "cleanmsg=!cleanmsg:%%~E[93m=!"
    set "cleanmsg=!cleanmsg:%%~E[95m=!"
    set "cleanmsg=!cleanmsg:%%~E[96m=!"
    set "cleanmsg=!cleanmsg:%%~E[0m=!"
)
set "s=!cleanmsg!"
set "len=0"
if defined s (
    for %%P in (128 64 32 16 8 4 2 1) do (
        if not "!s:~%%P,1!" == "" (
            set /a "len+=%%P"
            set "s=!s:~%%P!"
        )
    )
    set /a "len+=1"
)
set /a "pad=(%NEW_COLS% - len) / 2"
if !pad! LSS 0 set "pad=0"
set "spaces=                                                                                                              "
for %%N in (!pad!) do echo(!spaces:~0,%%N!!msg!
endlocal
exit /b


:: Call :exitn for cleanup only or goto :exitn for ending script
:exitn
set "val=%~1"
set "_ec="
if defined val for /f "delims=0123456789" %%A in ("!val!") do set "_ec=1"
if defined _ec set "val="

if exist "%TEMP%\b64decode.py" (
    echo del /f /q "%TEMP%\b64decode.py" >> "%UNRENLOG%"
    del /f /q "%TEMP%\b64decode.py" %DEBUGREDIR%
)
if exist "%TEMP%\choiceEx.py" (
    echo del /f /q "%TEMP%\choiceEx.py" >> "%UNRENLOG%"
    del /f /q "%TEMP%\choiceEx.py" %DEBUGREDIR%
)

if %DEBUGLEVEL% GEQ 1 (
    echo === Variables === >> "%UNRENLOG%"
    set >> "%UNRENLOG%"
    echo === Variables === >> "%UNRENLOG%"
)

:: Restore modified configuration and we exit with the appropriate code
"%SystemRoot%\System32\chcp.com" %OLD_CP% %DEBUGREDIR%

:: Restore original console mode
if not defined WT_SESSION (
    echo "%SystemRoot%\System32\mode.com" con: cols=%ORIG_COLS% lines=%ORIG_LINES% >> "%UNRENLOG%"
    "%SystemRoot%\System32\mode.com" con: cols=%ORIG_COLS% lines=%ORIG_LINES% %DEBUGREDIR%
)

if defined val endlocal & exit !val!

endlocal & exit 0
:extract_rpa
:: set extm13 to extm15, extm18 to extm22, and extm24 are set later in the code because of the dynamic variables.
if "%LNG%" == "en" (
    set "extm1.en=Remove RPA archives after extraction? Enter [Y/N] (default N): "
    set "extm2.en=RPA archives will be renamed with .org extension."
    set "extm3.en=RPA archives will be deleted after extraction."
    set "extm4.en=Unpack all or select RPA archives? Enter [A/S] (default A): "
    set "extm5.en=You will select the RPA archives to unpack."
    set "extm6.en=All RPA archives will be unpacked."
    set "extm7.en=Creating RPA version detection script"
    set "extm8.en=Searching for RPA files in the game directory"
    set "extm9.en=Creating rpatool script"
    set "extm9a.en=Creating altrpatool script"
    set "extm10.en=RPA extension renamed to:"
    set "extm11.en=No RPA archive detected."
    set "extm12.en=Error processing RPA files in"
    set "extm16.en=Unpacking file"
    set "extm17.en=Do you want to unpack the RPA archive:"
    set "extm23.en=Extension found:"
    set "extm27.en=Creating RPA archive detection script"
) else if "%LNG%" == "fr" (
    set "extm1.fr=Supprimer les archives RPA après extraction ? Entrer [O/N] (par défaut N) : "
    set "extm2.fr=Les archives RPA seront renommées avec l'extension .org."
    set "extm3.fr=Les archives RPA seront supprimées après extraction."
    set "extm4.fr=Décompresser toutes les archives RPA ou sélectionner ? Entrer [T/S] (par défaut T) : "
    set "extm5.fr=Vous allez sélectionner les archives RPA à décompresser."
    set "extm6.fr=Toutes les archives RPA seront décompressées."
    set "extm7.fr=Création du script de détection de la version RPA"
    set "extm8.fr=Recherche de fichiers RPA dans le répertoire du jeu"
    set "extm9.fr=Création du script rpatool"
    set "extm9a.fr=Création du script altrpatool"
    set "extm10.fr=Extension RPA renommée en :"
    set "extm11.fr=Aucune archive RPA détectée."
    set "extm12.fr=Erreur lors du traitement des fichiers RPA dans"
    set "extm16.fr=Décompression du fichier"
    set "extm17.fr=Voulez-vous décompresser l'archive RPA :"
    set "extm23.fr=Extension trouvée :"
    set "extm27.fr=Création du script de détection des archives RPA"
) else if "%LNG%" == "es" (
    set "extm1.es=¿Eliminar los archivos RPA después de la extracción? Ingrese [S/N] (predeterminado N): "
    set "extm2.es=Los archivos RPA se renombrarán con la extensión .org."
    set "extm3.es=Los archivos RPA se eliminarán después de la extracción."
    set "extm4.es=¿Descomprimir todos o seleccionar archivos RPA? Ingrese [T/S] (predeterminado T): "
    set "extm5.es=Seleccionará los archivos RPA para descomprimir."
    set "extm6.es=Se descomprimirán todos los archivos RPA."
    set "extm7.es=Creando script de detección de versión RPA"
    set "extm8.es=Buscando archivos RPA en el directorio del juego"
    set "extm9.es=Creando rpatool script"
    set "extm9a.es=Creando altrpatool script"
    set "extm10.es=Extensión RPA renombrada a:"
    set "extm11.es=No se detectó ningún archivo RPA."
    set "extm12.es=Error al procesar archivos RPA en"
    set "extm16.es=Descomprimiendo archivo"
    set "extm17.es=¿Quieres descomprimir el archivo RPA:"
    set "extm23.es=Extensión encontrada:"
    set "extm27.es=Creando script de detección de archivos RPA"
) else if "%LNG%" == "it" (
    set "extm1.it=Rimuovere gli archivi RPA dopo l'estrazione? Inserisci [S/N] (predefinito N): "
    set "extm2.it=Gli archivi RPA verranno rinominati con estensione .org."
    set "extm3.it=Gli archivi RPA verranno eliminati dopo l'estrazione."
    set "extm4.it=Decomprimere tutti o selezionare gli archivi RPA? Inserisci [T/S] (predefinito T): "
    set "extm5.it=Selezionerai gli archivi RPA da decomprimere."
    set "extm6.it=Verranno decompressi tutti gli archivi RPA."
    set "extm7.it=Creazione dello script di rilevamento della versione RPA"
    set "extm8.it=Cercando file RPA nella directory di gioco"
    set "extm9.it=Creazione di rpatool script"
    set "extm9a.it=Creazione di altrpatool script"
    set "extm10.it=Estensione RPA rinominata in:"
    set "extm11.it=Nessun archivio RPA rilevato."
    set "extm12.it=Errore durante l'elaborazione dei file RPA in"
    set "extm16.it=Decompressione del file"
    set "extm17.it=Vuoi decomprimere l'archivio RPA:"
    set "extm23.it=Estensione trovata:"
    set "extm27.it=Creazione dello script di rilevamento degli archivi RPA"
) else if "%LNG%" == "de" (
    set "extm1.de=RPA-Archive nach der Extraktion entfernen? Geben Sie [Y/N] ein (Standard N): "
    set "extm2.de=RPA-Archive werden mit der Erweiterung .org umbenannt."
    set "extm3.de=RPA-Archive werden nach der Extraktion gelöscht."
    set "extm4.de=Alle oder ausgewählte RPA-Archive entpacken? Geben Sie [A/S] ein (Standard A): "
    set "extm5.de=Sie werden die RPA-Archive zum Entpacken auswählen."
    set "extm6.de=Alle RPA-Archive werden entpackt."
    set "extm7.de=Erstellen des Skripts zur Erkennung der RPA-Version"
    set "extm8.de=Suche nach RPA-Dateien im Spieledirectory"
    set "extm9.de=Erstellen des rpatool Skripts"
    set "extm9a.de=Erstellen von altrpatool Skript"
    set "extm10.de=RPA-Erweiterung umbenannt in:"
    set "extm11.de=Kein RPA-Archiv erkannt."
    set "extm12.de=Fehler beim Verarbeiten von RPA-Dateien in"
    set "extm16.de=Entpacken der Datei"
    set "extm17.de=Möchten Sie das RPA-Archiv entpacken:"
    set "extm23.de=Erweiterung gefunden:"
    set "extm27.de=Erstellen des Skripts zur Erkennung von RPA-Archiven"
) else if "%LNG%" == "ru" (
    set "extm1.ru=Удалить архивы RPA после извлечения? Введите [Y/N] (по умолчанию N): "
    set "extm2.ru=Архивы RPA будут переименованы с расширением .org."
    set "extm3.ru=Архивы RPA будут удалены после извлечения."
    set "extm4.ru=Извлечь все или выбрать архивы RPA? Введите [A/S] (по умолчанию A): "
    set "extm5.ru=Вы выберете архивы RPA для распаковки."
    set "extm6.ru=Все архивы RPA будут распакованы."
    set "extm7.ru=Создание скрипта для определения версии RPA"
    set "extm8.ru=Поиск файлов RPA в каталоге игры"
    set "extm9.ru=Создание rpatool скрипта"
    set "extm9a.ru=Создание altrpatool скрипта"
    set "extm10.ru=Расширение RPA переименовано в:"
    set "extm11.ru=Архив RPA не обнаружен."
    set "extm12.ru=Ошибка при обработке файлов RPA в"
    set "extm16.ru=Распаковка файла"
    set "extm17.ru=Вы хотите распаковать архив RPA:"
    set "extm23.ru=Найдено расширение:"
    set "extm27.ru=Создание скрипта для определения архивов RPA"
) else if "%LNG%" == "zh" (
    set "extm1.zh=提取后是否删除 RPA 存档？输入 [Y/N]（默认 N）："
    set "extm2.zh=RPA 存档将被重命名为 .org 扩展名。"
    set "extm3.zh=RPA 存档将在提取后被删除。"
    set "extm4.zh=解包全部还是选择 RPA 存档？输入 [A/S]（默认 A）："
    set "extm5.zh=您将选择要解包的 RPA 存档。"
    set "extm6.zh=所有 RPA 存档将被解包。"
    set "extm7.zh=正在创建 RPA 版本检测脚本"
    set "extm8.zh=在游戏目录中搜索 RPA 文件"
    set "extm9.zh=正在创建 rpatool 脚本"
    set "extm9a.zh=正在创建 altrpatool 脚本"
    set "extm10.zh=RPA 扩展名已重命名为："
    set "extm11.zh=未检测到 RPA 存档。"
    set "extm12.zh=处理 RPA 文件时出错："
    set "extm16.zh=正在解包文件"
    set "extm17.zh=是否要解包 RPA 存档："
    set "extm23.zh=找到扩展名："
    set "extm27.zh=正在创建 RPA 存档检测脚本"
)

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)

call :DisplayVars "RPA extract phase"

:: Detect all archive extensions present (supports mixed .rpa + .jas / custom archives)
set "rpaExt="
set "foundExts="
set "file_found="
call :elog .
set "detect_rpa_ext=%WORKDIR%\detect_rpa_ext.py"
>"%detect_rpa_ext%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIFdyaXR0ZW4gYnkgU00gYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCiMgVmVyc2lvbiAwLjUgLSBzdXBwb3J0cyBtaXhlZCBhcmNoaXZlIGV4dGVuc2lvbnMgJiBQeXRob24gMi8zDQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCmltcG9ydCBvcw0KaW1wb3J0IHN5cw0KDQoNCl9TS0lQX0VYVFMgPSBzZXQoWw0KICAgICIucG5nIiwgIi5qcGciLCAiLmpwZWciLCAiLndlYnAiLCAiLmdpZiIsICIuYm1wIiwgIi5pY28iLCAiLmN1ciIsICIuc3ZnIiwNCiAgICAiLm9nZyIsICIub2dhIiwgIi5vZ3YiLCAiLm9wdXMiLCAiLm1wMyIsICIud2F2IiwgIi5mbGFjIiwgIi53ZWJtIiwgIi5tcDQiLA0KICAgICIubWt2IiwgIi5hdmkiLCAiLnJweWMiLCAiLnJweSIsICIucnB5bSIsICIucnB5bWMiLCAiLnR0ZiIsICIub3RmIiwNCiAgICAiLndvZmYiLCAiLndvZmYyIiwgIi50eHQiLCAiLmpzb24iLCAiLnhtbCIsICIuaW5pIiwgIi5jZmciLCAiLmxvZyIsDQogICAgIi5vcmciLCAiLnB5IiwgIi5weWMiLCAiLnB5byIsICIuZGxsIiwgIi5weWQiLCAiLnNvIiwgIi5leGUiLCAiLmJhdCIsDQogICAgIi5zaCIsICIubWQiLCAiLmh0bWwiLCAiLmNzcyIsICIuanMiLCAiLnppcCIsICIuN3oiLCAiLnJhciIsICIuYmFrIiwNCiAgICAiLnRtcCIsICIuc2F2ZSIsICIucGVyc2lzdGVudCIsDQpdKQ0KDQpfU0tJUF9ESVJTID0gc2V0KFsic2F2ZXMiLCAiY2FjaGUiXSkNCl9NQUdJQ19QUkVGSVhFUyA9IChiIlJQQS0iLCBiIlJXQS0iLCBiIlNWQUMtIikNCg0KDQpkZWYgbm9ybWFsaXplX3BhdGgoYXJnKToNCiAgICByZXR1cm4gYXJnLnN0cmlwKCkuc3RyaXAoIlwnXCIiKQ0KDQoNCmRlZiBfY2xlYW5fZXh0KGV4dCk6DQogICAgaWYgaXNpbnN0YW5jZShleHQsIGJ5dGVzKToNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgZXh0ID0gZXh0LmRlY29kZSgiYXNjaWkiLCAiaWdub3JlIikNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHJldHVybiAiIg0KICAgIGV4dCA9IHN0cihleHQpLnN0cmlwKCkubG93ZXIoKS5sc3RyaXAoIi4iKQ0KICAgIGlmIG5vdCBleHQgb3IgYW55KGMgaW4gZXh0IGZvciBjIGluICIgXHRcclxuL1xcOio/XCI8PnxbXScsIik6DQogICAgICAgIHJldHVybiAiIg0KICAgIHJldHVybiBleHQNCg0KDQpkZWYgdHJ5X3JlbnB5X2hhbmRsZXJzKCk6DQogICAgdHJ5Og0KICAgICAgICB0cnk6DQogICAgICAgICAgICBpbXBvcnQgcmVucHkuZXJyb3IgICMgbm9xYQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgcGFzcw0KICAgICAgICBpbXBvcnQgcmVucHkub2JqZWN0ICAjIG5vcWENCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgaW1wb3J0IHJlbnB5LmNvbmZpZyAgIyBub3FhDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICBwYXNzDQogICAgICAgIGltcG9ydCByZW5weS5sb2FkZXINCg0KICAgICAgICBhaCA9IGdldGF0dHIocmVucHkubG9hZGVyLCAiYXJjaGl2ZV9oYW5kbGVycyIsIE5vbmUpDQogICAgICAgIGlmIG5vdCBhaDoNCiAgICAgICAgICAgIHJldHVybiBbXQ0KICAgICAgICBoYW5kbGVycyA9IGdldGF0dHIoYWgsICJoYW5kbGVycyIsIGFoKQ0KICAgICAgICBleHRzID0gc2V0KCkNCiAgICAgICAgZm9yIGggaW4gaGFuZGxlcnM6DQogICAgICAgICAgICBpZiBoYXNhdHRyKGgsICJnZXRfc3VwcG9ydGVkX2V4dGVuc2lvbnMiKToNCiAgICAgICAgICAgICAgICByYXdfZXh0cyA9IGguZ2V0X3N1cHBvcnRlZF9leHRlbnNpb25zKCkNCiAgICAgICAgICAgIGVsaWYgaGFzYXR0cihoLCAiZ2V0X3N1cHBvcnRlZF9leHQiKToNCiAgICAgICAgICAgICAgICByYXdfZXh0cyA9IGguZ2V0X3N1cHBvcnRlZF9leHQoKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgZm9yIGUgaW4gcmF3X2V4dHM6DQogICAgICAgICAgICAgICAgY2UgPSBfY2xlYW5fZXh0KGUpDQogICAgICAgICAgICAgICAgaWYgY2U6DQogICAgICAgICAgICAgICAgICAgIGV4dHMuYWRkKGNlKQ0KICAgICAgICByZXR1cm4gc29ydGVkKGV4dHMpDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcmV0dXJuIFtdDQoNCg0KZGVmIGlzX3JwYV9maWxlKHBhdGgpOg0KICAgIHRyeToNCiAgICAgICAgd2l0aCBvcGVuKHBhdGgsICJyYiIpIGFzIGY6DQogICAgICAgICAgICBzaWcgPSBmLnJlYWQoOCkNCiAgICAgICAgZm9yIHByZWZpeCBpbiBfTUFHSUNfUFJFRklYRVM6DQogICAgICAgICAgICBpZiBzaWcuc3RhcnRzd2l0aChwcmVmaXgpOg0KICAgICAgICAgICAgICAgIHJldHVybiBUcnVlDQogICAgICAgIHJldHVybiBGYWxzZQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIHJldHVybiBGYWxzZQ0KDQoNCmRlZiBzY2FuX3ByZXNlbnRfYXJjaGl2ZXMoYmFzZV9kaXIpOg0KICAgIGV4dHMgPSBzZXQoKQ0KDQogICAgZGVmIGNoZWNrX2ZpbGUoZnVsbCwgbmFtZSk6DQogICAgICAgIGlmIG5hbWUubG93ZXIoKSA9PSAiMHg1Ml91cm0ucnBhIjoNCiAgICAgICAgICAgIHJldHVybg0KICAgICAgICBfLCBleHQgPSBvcy5wYXRoLnNwbGl0ZXh0KG5hbWUpDQogICAgICAgIGV4dF9sb3cgPSBleHQubG93ZXIoKQ0KICAgICAgICBpZiBub3QgZXh0X2xvdyBvciBleHRfbG93IGluIF9TS0lQX0VYVFM6DQogICAgICAgICAgICByZXR1cm4NCiAgICAgICAgaWYgZXh0X2xvdyA9PSAiLmphcyIgb3IgaXNfcnBhX2ZpbGUoZnVsbCk6DQogICAgICAgICAgICBjZSA9IF9jbGVhbl9leHQoZXh0X2xvdykNCiAgICAgICAgICAgIGlmIGNlOg0KICAgICAgICAgICAgICAgIGV4dHMuYWRkKGNlKQ0KDQogICAgdHJ5Og0KICAgICAgICBmb3IgbmFtZSBpbiBvcy5saXN0ZGlyKGJhc2VfZGlyKToNCiAgICAgICAgICAgIGZ1bGwgPSBvcy5wYXRoLmpvaW4oYmFzZV9kaXIsIG5hbWUpDQogICAgICAgICAgICBpZiBvcy5wYXRoLmlzZmlsZShmdWxsKToNCiAgICAgICAgICAgICAgICBjaGVja19maWxlKGZ1bGwsIG5hbWUpDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcGFzcw0KDQogICAgZ2FtZV9zdWIgPSBvcy5wYXRoLmpvaW4oYmFzZV9kaXIsICJnYW1lIikNCiAgICBpZiBvcy5wYXRoLmlzZGlyKGdhbWVfc3ViKToNCiAgICAgICAgZm9yIHJvb3QsIGRpcnMsIGZpbGVzIGluIG9zLndhbGsoZ2FtZV9zdWIpOg0KICAgICAgICAgICAgZGlyc1s6XSA9IFtkIGZvciBkIGluIGRpcnMgaWYgZC5sb3dlcigpIG5vdCBpbiBfU0tJUF9ESVJTXQ0KICAgICAgICAgICAgZm9yIG5hbWUgaW4gZmlsZXM6DQogICAgICAgICAgICAgICAgY2hlY2tfZmlsZShvcy5wYXRoLmpvaW4ocm9vdCwgbmFtZSksIG5hbWUpDQoNCiAgICByZXR1cm4gc29ydGVkKGV4dHMpDQoNCg0KZGVmIGRldGVjdF9hcmNoaXZlX2V4dGVuc2lvbnMoYmFzZV9kaXIpOg0KICAgIGV4dHMgPSBzZXQodHJ5X3JlbnB5X2hhbmRsZXJzKCkpDQogICAgZXh0cy51cGRhdGUoc2Nhbl9wcmVzZW50X2FyY2hpdmVzKGJhc2VfZGlyKSkNCiAgICBleHRzLmFkZCgicnBhIikNCiAgICByZXR1cm4gc29ydGVkKGV4dHMpDQoNCg0KZGVmIG1haW4oKToNCiAgICBpZiBsZW4oc3lzLmFyZ3YpID4gMToNCiAgICAgICAgZ2FtZV9kaXIgPSBub3JtYWxpemVfcGF0aChzeXMuYXJndlsxXSkNCiAgICBlbHNlOg0KICAgICAgICBnYW1lX2RpciA9IG9zLmdldGN3ZCgpDQoNCiAgICBnYW1lX2RpciA9IG9zLnBhdGguYWJzcGF0aChnYW1lX2RpcikNCiAgICBpZiBvcy5wYXRoLmlzZGlyKGdhbWVfZGlyKToNCiAgICAgICAgb3MuY2hkaXIoZ2FtZV9kaXIpDQoNCiAgICBleHRzID0gZGV0ZWN0X2FyY2hpdmVfZXh0ZW5zaW9ucyhnYW1lX2RpcikNCiAgICBsaW5lID0gIiAiLmpvaW4oZXh0cykNCiAgICB0cnk6DQogICAgICAgIG91dCA9IHN5cy5zdGRvdXQNCiAgICAgICAgaWYgaGFzYXR0cihvdXQsICJidWZmZXIiKToNCiAgICAgICAgICAgIG91dC5idWZmZXIud3JpdGUoKGxpbmUgKyAiXG4iKS5lbmNvZGUoInV0Zi04IiwgInJlcGxhY2UiKSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHByaW50KGxpbmUpDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcHJpbnQobGluZSkNCg0KICAgIHN5cy5leGl0KDAgaWYgZXh0cyBlbHNlIDEpDQoNCg0KaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoNCiAgICBtYWluKCkNCg=="
)

call :elog .
call :pwsh_exp "!extm7.%LNG%!..." "%detect_rpa_ext%"
if not exist "!detect_rpa_ext!" (
    call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%!detect_rpa_ext!%RES%"
    goto :rpa_cleanup
) else (
    call :elog "%OK%"
)

:: Run the script and capture the output
echo "!PYTHONGAME!" !PYNOASSERT! "%detect_rpa_ext%" "%WORKDIR%" >> "%UNRENLOG%"
"!PYTHONGAME!" !PYNOASSERT! "%detect_rpa_ext%" "%WORKDIR%" > "%TEMP%\extlist.tmp" 2>> "%UNRENLOG%"
set "EXTLINE="
set /p EXTLINE=<"%TEMP%\extlist.tmp"
del /f /q "%TEMP%\extlist.tmp" %DEBUGREDIR%
del /f /q "%detect_rpa_ext%" %DEBUGREDIR%

:: Normalize extension list
if defined EXTLINE (
    set EXTLINE=!EXTLINE:[=!
    set EXTLINE=!EXTLINE:]=!
    set EXTLINE=!EXTLINE:'=!
    set EXTLINE=!EXTLINE:,= !
    set EXTLINE=!EXTLINE:.=!
    if /i "!EXTLINE:rpa=!" == "!EXTLINE!" (
        set "rpaExt=!EXTLINE! rpa"
    ) else (
        set "rpaExt=!EXTLINE!"
    )
) else (
    set "rpaExt=rpa"
)

echo.
call :elog -n "%EMPTY%" "!extm8.%LNG%!..."
:: Collect ALL archive extensions that actually have files in .\game
set "file_found="
set "foundExts="
for %%e in (!rpaExt!) do (
    set "_ext_hit="
    for /R .\game %%f in (*.%%e) do (
        if exist "%%f" if /i not "%%~nxf" == "0x52_URM.rpa" (
            set "_ext_hit=1"
            set "file_found=1"
        )
    )
    if defined _ext_hit (
        if not defined foundExts (
            set "foundExts=%%e"
        ) else (
            set "foundExts=!foundExts! %%e"
        )
    )
)

:: If no RPA found
if not defined file_found (
    call :elog "%SKIP%" "%YEL%!extm11.%LNG%!%RES%"
    timeout /T 2 >nul
    call :elog .
    goto :rpa_cleanup
)
if /I not "!foundExts!" == "rpa" (
    call :elog "%OK%" "!extm10.%LNG%! %YEL%!foundExts!%RES%"
) else (
    call :elog "%OK%" "!extm23.%LNG%! %YEL%!foundExts!%RES%"
)


:found_ext
if %NOBACKUP% EQU 0 (
    call :elog .
    set "extans="
    call :choiceEx "!extm1.%LNG%!" "OSJYN" "N" "%CTIME%" "-rawMsg"
    if errorlevel 5 (
        set "extans=n"
    ) else if errorlevel 4 (
        set "extans=y"
    ) else if errorlevel 3 (
        set "extans=y"
    ) else if errorlevel 2 (
        set "extans=y"
    ) else if errorlevel 1 (
        set "extans=y"
    )
) else if %NOBACKUP% EQU 1 (
    set "extans=y"
)
set "extans=%extans: =%"
set "delrpa="
if /i "%extans%" == "n" (
	set "delrpa=n"
	call :elog "    %YEL%!extm2.%LNG%!%RES%"
) else (
	set "delrpa=y"
	call :elog "    %YEL%!extm3.%LNG%!%RES%"
)

:: Ask if we want to extract all RPA or select
if %PROCESSALL% EQU 0 (
    call :elog .
    set "extans="
    set "def=A"
    if "%LNG%" == "fr" set "def=T"
    if "%LNG%" == "es" set "def=T"
    if "%LNG%" == "it" set "def=T"
    call :choiceEx "!extm4.%LNG%! " "ATS" "%def%" "%CTIME%" "-rawMsg"
    if errorlevel 3 (
        set "extans=s"
    ) else if errorlevel 2 (
        set "extans=a"
    ) else if errorlevel 1 (
        set "extans=a"
    )
) else if %PROCESSALL% EQU 1 (
    set "extans=a"
)
set "extans=%extans: =%"
if /i "%extans%" == "s" (
    set "extract_all_rpa=n"
    call :elog "    %YEL%!extm5.%LNG%!%RES%"
) else (
    set "extract_all_rpa=y"
    call :elog "    %YEL%!extm6.%LNG%!%RES%"
)

call :elog .
:: Creating rpatool and altrpatool from our base64 strings
:: rpatool (fast multi-threaded) & rpatool2 (renpy.loader) for Ren'Py >= 8
set "rpatool=%WORKDIR%\rpatool.py"
set "altrpatool=%WORKDIR%\altrpatool.py"
set "detect_archive="
set "_use_fast_rpatool=0"
if "%OPTION%" == "1" set "_use_fast_rpatool=1"
if "%OPTION%" == "5" set "_use_fast_rpatool=1"
if "%OPTION%" == "7" (
    call :ensure_altrpatool
    if not exist "%altrpatool%" goto :rpa_cleanup
    goto :rpatool_ready
)
if "!_use_fast_rpatool!" == "1" (
    >"%rpatool%.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uMw0KDQpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHByaW50X2Z1bmN0aW9uDQoNCmltcG9ydCBzeXMNCmltcG9ydCBvcw0KaW1wb3J0IGNvZGVjcw0KaW1wb3J0IHpsaWINCmltcG9ydCBlcnJubw0KaW1wb3J0IHRocmVhZGluZw0KZnJvbSBjb2xsZWN0aW9ucyBpbXBvcnQgZGVxdWUNCg0KaWYgc3lzLnZlcnNpb25faW5mbyA8ICgzLCA4KToNCiAgICB0cnk6DQogICAgICAgIGltcG9ydCBwaWNrbGU1IGFzIHBpY2tsZQ0KICAgIGV4Y2VwdDoNCiAgICAgICAgaW1wb3J0IHBpY2tsZQ0KICAgICAgICBwcmludCgnd2FybmluZzogcGlja2xlNSBtb2R1bGUgY291bGQgbm90IGJlIGxvYWRlZCBhbmQgUHl0aG9uIHZlcnNpb24gaXMgPCAzLjgsJywgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBwcmludCgnICAgICAgICAgbmV3ZXIgUmVuXCdQeSBnYW1lcyBtYXkgZmFpbCB0byB1bnBhY2shJywgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBpZiBzeXMudmVyc2lvbl9pbmZvID49ICgzLCA1KToNCiAgICAgICAgICAgIHByaW50KCcgICAgICAgICBpZiB0aGlzIG9jY3VycywgZml4IGl0IGJ5IGluc3RhbGxpbmcgcGlja2xlNTonLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICBwcmludCgnICAgICAgICAgICAgIHt9IC1tIHBpcCBpbnN0YWxsIHBpY2tsZTUnLmZvcm1hdChzeXMuZXhlY3V0YWJsZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHByaW50KCcgICAgICAgICBpZiB0aGlzIG9jY3VycywgcGxlYXNlIHVwZ3JhZGUgdG8gYSBuZXdlciBQeXRob24gKD49IDMuNSkuJywgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBwcmludChmaWxlPXN5cy5zdGRlcnIpDQplbHNlOg0KICAgIGltcG9ydCBwaWNrbGUNCg0KDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDM6DQogICAgZGVmIF91bmljb2RlKHRleHQpOg0KICAgICAgICByZXR1cm4gdGV4dA0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0DQoNCiAgICBkZWYgX3VubWFuZ2xlKGRhdGEpOg0KICAgICAgICBpZiB0eXBlKGRhdGEpID09IGJ5dGVzOg0KICAgICAgICAgICAgcmV0dXJuIGRhdGENCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHJldHVybiBkYXRhLmVuY29kZSgnbGF0aW4xJykNCg0KICAgIGRlZiBfdW5waWNrbGUoZGF0YSk6DQogICAgICAgICMgU3BlY2lmeSBsYXRpbjEgZW5jb2RpbmcgdG8gcHJldmVudCByYXcgYnl0ZSB2YWx1ZXMgZnJvbSBjYXVzaW5nIGFuIEFTQ0lJIGRlY29kZSBlcnJvci4NCiAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhkYXRhLCBlbmNvZGluZz0nbGF0aW4xJykNCmVsaWYgc3lzLnZlcnNpb25faW5mb1swXSA9PSAyOg0KICAgIGRlZiBfdW5pY29kZSh0ZXh0KToNCiAgICAgICAgaWYgaXNpbnN0YW5jZSh0ZXh0LCB1bmljb2RlKToNCiAgICAgICAgICAgIHJldHVybiB0ZXh0DQogICAgICAgIHJldHVybiB0ZXh0LmRlY29kZSgndXRmLTgnKQ0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0LmVuY29kZSgndXRmLTgnKQ0KDQogICAgZGVmIF91bm1hbmdsZShkYXRhKToNCiAgICAgICAgcmV0dXJuIGRhdGENCg0KICAgIGRlZiBfdW5waWNrbGUoZGF0YSk6DQogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMoZGF0YSkNCg0KY2xhc3MgUmVuUHlBcmNoaXZlOg0KICAgIGZpbGUgPSBOb25lDQogICAgaGFuZGxlID0gTm9uZQ0KDQogICAgZmlsZXMgPSB7fQ0KICAgIGluZGV4ZXMgPSB7fQ0KDQogICAgdmVyc2lvbiA9IE5vbmUNCiAgICBwYWRsZW5ndGggPSAwDQogICAga2V5ID0gTm9uZQ0KICAgIHZlcmJvc2UgPSBGYWxzZQ0KDQogICAgUlBBMl9NQUdJQyA9ICdSUEEtMi4wICcNCiAgICBSUEEzX01BR0lDID0gJ1JQQS0zLjAgJw0KICAgIFJXQTNfTUFHSUMgPSAnUldBLTMuMCAnDQogICAgUlBBM18yX01BR0lDID0gJ1JQQS0zLjIgJw0KICAgIFNWQUMxX01BR0lDID0gJ1NWQUMtMS4wICcNCg0KICAgICMgRm9yIGJhY2t3YXJkIGNvbXBhdGliaWxpdHksIG90aGVyd2lzZSBQeXRob24zLXBhY2tlZCBhcmNoaXZlcyB3b24ndCBiZSByZWFkIGJ5IFB5dGhvbjINCiAgICBQSUNLTEVfUFJPVE9DT0wgPSAyDQoNCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSA9IE5vbmUsIHZlcnNpb24gPSAzLCBwYWRsZW5ndGggPSAwLCBrZXkgPSAweERFQURCRUVGLCB2ZXJib3NlID0gRmFsc2UpOg0KICAgICAgICBzZWxmLnBhZGxlbmd0aCA9IHBhZGxlbmd0aA0KICAgICAgICBzZWxmLmtleSA9IGtleQ0KICAgICAgICBzZWxmLnZlcmJvc2UgPSB2ZXJib3NlDQoNCiAgICAgICAgaWYgZmlsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYubG9hZChmaWxlKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgc2VsZi52ZXJzaW9uID0gdmVyc2lvbg0KDQogICAgZGVmIF9fZGVsX18oc2VsZik6DQogICAgICAgIGlmIHNlbGYuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KDQogICAgIyBEZXRlcm1pbmUgYXJjaGl2ZSB2ZXJzaW9uLg0KICAgIGRlZiBnZXRfdmVyc2lvbihzZWxmKToNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlaygwKQ0KICAgICAgICBtYWdpYyA9IHNlbGYuaGFuZGxlLnJlYWRsaW5lKDI1NikuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykNCg0KICAgICAgICBpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuU1ZBQzFfTUFHSUMpOg0KICAgICAgICAgICAgcGFydHMgPSBtYWdpYy5zcGxpdCgpDQogICAgICAgICAgICBpZiBsZW4ocGFydHMpID09IDQ6DQogICAgICAgICAgICAgICAgcmV0dXJuIDQgICAgICAjIHRydWUgU1ZBQy0xLjAgYXJjaGl2ZQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICByZXR1cm4gMyAgICAjIGZhbHNlIFNWQUMsIGFjdHVhbGx5IFJQQS0zLjAgd2l0aCBhIGN1c3RvbSBoZWFkZXINCiAgICAgICAgZWxpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuUlBBM18yX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzLjINCiAgICAgICAgZWxpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuUlBBM19NQUdJQyk6DQogICAgICAgICAgICByZXR1cm4gMw0KICAgICAgICBlbGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SV0EzX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzDQogICAgICAgIGVsaWYgbWFnaWMuc3RhcnRzd2l0aChzZWxmLlJQQTJfTUFHSUMpOg0KICAgICAgICAgICAgcmV0dXJuIDINCiAgICAgICAgZWxpZiBzZWxmLmZpbGUuZW5kc3dpdGgoJy5ycGknKToNCiAgICAgICAgICAgIHJldHVybiAxDQoNCiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigndGhlIGdpdmVuIGZpbGUgaXMgbm90IGEgdmFsaWQgUmVuXCdQeSBhcmNoaXZlLCBvciBhbiB1bnN1cHBvcnRlZCB2ZXJzaW9uJykNCg0KICAgICMgRXh0cmFjdCBmaWxlIGluZGV4ZXMgZnJvbSBvcGVuZWQgYXJjaGl2ZS4NCiAgICBkZWYgZXh0cmFjdF9pbmRleGVzKHNlbGYpOg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIGluZGV4ZXMgPSBOb25lDQoNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFsyLCAzLCAzLjJdOg0KICAgICAgICAgICAgIyBGZXRjaCBtZXRhZGF0YS4NCiAgICAgICAgICAgIG1ldGFkYXRhID0gc2VsZi5oYW5kbGUucmVhZGxpbmUoKQ0KICAgICAgICAgICAgdmFscyA9IG1ldGFkYXRhLnNwbGl0KCkNCiAgICAgICAgICAgIG9mZnNldCA9IGludCh2YWxzWzFdLCAxNikNCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1syOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KICAgICAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMy4yOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1szOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KDQogICAgICAgICAgICAjIExvYWQgaW4gaW5kZXhlcy4NCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgY29udGVudHMgPSB6bGliLmRlY29tcHJlc3Moc2VsZi5oYW5kbGUucmVhZCgpKQ0KICAgICAgICAgICAgaW5kZXhlcyA9IF91bnBpY2tsZShjb250ZW50cykNCg0KICAgICAgICAgICAgIyBEZW9iZnVzY2F0ZSBpbmRleGVzLg0KICAgICAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFszLCAzLjJdOg0KICAgICAgICAgICAgICAgIG9iZnVzY2F0ZWRfaW5kZXhlcyA9IGluZGV4ZXMNCiAgICAgICAgICAgICAgICBpbmRleGVzID0ge30NCiAgICAgICAgICAgICAgICBmb3IgaSBpbiBvYmZ1c2NhdGVkX2luZGV4ZXMua2V5cygpOg0KICAgICAgICAgICAgICAgICAgICBpZiBsZW4ob2JmdXNjYXRlZF9pbmRleGVzW2ldWzBdKSA9PSAyOg0KICAgICAgICAgICAgICAgICAgICAgICAgaW5kZXhlc1tpXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW5ndGggXiBzZWxmLmtleSkgZm9yIG9mZnNldCwgbGVuZ3RoIGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgICAgICBpbmRleGVzW2ldID0gWyAob2Zmc2V0IF4gc2VsZi5rZXksIGxlbmd0aCBeIHNlbGYua2V5LCBwcmVmaXgpIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4IGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBpbmRleGVzID0gcGlja2xlLmxvYWRzKHpsaWIuZGVjb21wcmVzcyhzZWxmLmhhbmRsZS5yZWFkKCkpKQ0KDQogICAgICAgIHJldHVybiBpbmRleGVzDQoNCiAgICAjIEdlbmVyYXRlIHBzZXVkb3JhbmRvbSBwYWRkaW5nIChmb3Igd2hhdGV2ZXIgcmVhc29uKS4NCiAgICBkZWYgZ2VuZXJhdGVfcGFkZGluZyhzZWxmKToNCiAgICAgICAgaW1wb3J0IHJhbmRvbQ0KICAgICAgICBsZW5ndGggPSByYW5kb20ucmFuZGludCgxLCBzZWxmLnBhZGxlbmd0aCkNCg0KICAgICAgICBwYWRkaW5nID0gJycNCiAgICAgICAgd2hpbGUgbGVuZ3RoID4gMDoNCiAgICAgICAgICAgIHBhZGRpbmcgKz0gY2hyKHJhbmRvbS5yYW5kaW50KDEsIDI1NSkpDQogICAgICAgICAgICBsZW5ndGggLT0gMQ0KDQogICAgICAgIHJldHVybiBieXRlcyhwYWRkaW5nLCAndXRmLTgnKQ0KDQogICAgIyBDb252ZXJ0cyBhIGZpbGVuYW1lIHRvIGFyY2hpdmUgZm9ybWF0Lg0KICAgIGRlZiBjb252ZXJ0X2ZpbGVuYW1lKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpDQogICAgICAgIHJldHVybiBmaWxlbmFtZQ0KDQogICAgIyBEZWJ1ZyAodmVyYm9zZSkgbWVzc2FnZXMuDQogICAgZGVmIHZlcmJvc2VfcHJpbnQoc2VsZiwgbWVzc2FnZSk6DQogICAgICAgIGlmIHNlbGYudmVyYm9zZToNCiAgICAgICAgICAgIHByaW50KG1lc3NhZ2UpDQoNCg0KICAgICMgTGlzdCBmaWxlcyBpbiBhcmNoaXZlIGFuZCBjdXJyZW50IGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGxpc3Qoc2VsZik6DQogICAgICAg"
        <nul set /p="IHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcy5rZXlzKCkpICsgbGlzdChzZWxmLmZpbGVzLmtleXMoKSkNCg0KICAgICMgQ2hlY2sgaWYgYSBmaWxlIGV4aXN0cyBpbiB0aGUgYXJjaGl2ZS4NCiAgICBkZWYgaGFzX2ZpbGUoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KICAgICAgICByZXR1cm4gZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzLmtleXMoKSBvciBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzLmtleXMoKQ0KDQogICAgIyBSZWFkIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIHJlYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShfdW5pY29kZShmaWxlbmFtZSkpDQoNCiAgICAgICAgIyBDaGVjayBpZiB0aGUgZmlsZSBleGlzdHMgaW4gb3VyIGluZGV4ZXMuDQogICAgICAgIGlmIGZpbGVuYW1lIG5vdCBpbiBzZWxmLmZpbGVzIGFuZCBmaWxlbmFtZSBub3QgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoZSBnaXZlbiBSZW5cJ1B5IGFyY2hpdmUnLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgIyBJZiBpdCdzIGluIG91ciBvcGVuZWQgYXJjaGl2ZSBpbmRleCwgYW5kIG91ciBhcmNoaXZlIGhhbmRsZSBpc24ndCB2YWxpZCwgc29tZXRoaW5nIGlzIG9idmlvdXNseSB3cm9uZy4NCiAgICAgICAgaWYgZmlsZW5hbWUgbm90IGluIHNlbGYuZmlsZXMgYW5kIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlcyBhbmQgc2VsZi5oYW5kbGUgaXMgTm9uZToNCiAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoZXJybm8uRU5PRU5ULCAndGhlIHJlcXVlc3RlZCBmaWxlIHswfSBkb2VzIG5vdCBleGlzdCBpbiB0aGUgZ2l2ZW4gUmVuXCdQeSBhcmNoaXZlJy5mb3JtYXQoDQogICAgICAgICAgICAgICAgX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KDQogICAgICAgICMgQ2hlY2sgb3VyIHNpbXBsaWZpZWQgaW50ZXJuYWwgaW5kZXhlcyBmaXJzdCwgaW4gY2FzZSBzb21lb25lIHdhbnRzIHRvIHJlYWQgYSBmaWxlIHRoZXkgYWRkZWQgYmVmb3JlIHdpdGhvdXQgc2F2aW5nLCBmb3Igc29tZSB1bmhvbHkgcmVhc29uLg0KICAgICAgICBpZiBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzOg0KICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZWFkaW5nIGZpbGUgezB9IGZyb20gaW50ZXJuYWwgc3RvcmFnZS4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIHJldHVybiBzZWxmLmZpbGVzW2ZpbGVuYW1lXQ0KICAgICAgICAjIFdlIG5lZWQgdG8gcmVhZCB0aGUgZmlsZSBmcm9tIG91ciBvcGVuIGFyY2hpdmUuDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICAjIFJlYWQgb2Zmc2V0IGFuZCBsZW5ndGgsIHNlZWsgdG8gdGhlIG9mZnNldCBhbmQgcmVhZCB0aGUgZmlsZSBjb250ZW50cy4NCiAgICAgICAgICAgIGlmIGxlbihzZWxmLmluZGV4ZXNbZmlsZW5hbWVdWzBdKSA9PSAzOg0KICAgICAgICAgICAgICAgIChvZmZzZXQsIGxlbmd0aCwgcHJlZml4KSA9IHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0NCiAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgKG9mZnNldCwgbGVuZ3RoKSA9IHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0NCiAgICAgICAgICAgICAgICBwcmVmaXggPSAnJw0KDQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBkYXRhIGZpbGUgezF9Li4uIChvZmZzZXQgPSB7Mn0sIGxlbmd0aCA9IHszfSBieXRlcyknLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgc2VsZi5maWxlLCBvZmZzZXQsIGxlbmd0aCkpDQogICAgICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgIHJldHVybiBfdW5tYW5nbGUocHJlZml4KSArIHNlbGYuaGFuZGxlLnJlYWQobGVuZ3RoIC0gbGVuKHByZWZpeCkpDQoNCiAgICAjIE1vZGlmeSBhIGZpbGUgaW4gYXJjaGl2ZSBvciBpbnRlcm5hbCBzdG9yYWdlLg0KICAgIGRlZiBjaGFuZ2Uoc2VsZiwgZmlsZW5hbWUsIGNvbnRlbnRzKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICAjIE91ciAnY2hhbmdlJyBpcyBiYXNpY2FsbHkgcmVtb3ZpbmcgdGhlIGZpbGUgZnJvbSBvdXIgaW5kZXhlcyBmaXJzdCwgYW5kIHRoZW4gcmUtYWRkaW5nIGl0Lg0KICAgICAgICBzZWxmLnJlbW92ZShmaWxlbmFtZSkNCiAgICAgICAgc2VsZi5hZGQoZmlsZW5hbWUsIGNvbnRlbnRzKQ0KDQogICAgIyBBZGQgYSBmaWxlIHRvIHRoZSBpbnRlcm5hbCBzdG9yYWdlLg0KICAgIGRlZiBhZGQoc2VsZiwgZmlsZW5hbWUsIGNvbnRlbnRzKToNCiAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmNvbnZlcnRfZmlsZW5hbWUoX3VuaWNvZGUoZmlsZW5hbWUpKQ0KICAgICAgICBpZiBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzIG9yIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlczoNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ2ZpbGUgezB9IGFscmVhZHkgZXhpc3RzIGluIGFyY2hpdmUnLmZvcm1hdChfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdBZGRpbmcgZmlsZSB7MH0gdG8gYXJjaGl2ZS4uLiAobGVuZ3RoID0gezF9IGJ5dGVzKScuZm9ybWF0KA0KICAgICAgICAgICAgX3ByaW50YWJsZShmaWxlbmFtZSksIGxlbihjb250ZW50cykpKQ0KICAgICAgICBzZWxmLmZpbGVzW2ZpbGVuYW1lXSA9IGNvbnRlbnRzDQoNCiAgICAjIFJlbW92ZSBhIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIHJlbW92ZShzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gX3VuaWNvZGUoZmlsZW5hbWUpDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXM6DQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlbW92aW5nIGZpbGUgezB9IGZyb20gaW50ZXJuYWwgc3RvcmFnZS4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIGRlbCBzZWxmLmZpbGVzW2ZpbGVuYW1lXQ0KICAgICAgICBlbGlmIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlczoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVtb3ZpbmcgZmlsZSB7MH0gZnJvbSBhcmNoaXZlIGluZGV4ZXMuLi4nLmZvcm1hdChfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQogICAgICAgICAgICBkZWwgc2VsZi5pbmRleGVzW2ZpbGVuYW1lXQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoaXMgYXJjaGl2ZScuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICMgTG9hZCBhcmNoaXZlLg0KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICBpZiBzZWxmLmhhbmRsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLmNsb3NlKCkNCiAgICAgICAgc2VsZi5maWxlID0gZmlsZW5hbWUNCiAgICAgICAgc2VsZi5maWxlcyA9IHt9DQogICAgICAgIHNlbGYuaGFuZGxlID0gb3BlbihzZWxmLmZpbGUsICdyYicpDQogICAgICAgIHNlbGYudmVyc2lvbiA9IHNlbGYuZ2V0X3ZlcnNpb24oKQ0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gaW4gWzEsIDIsIDMsIDMuMl06DQogICAgICAgICAgICBzZWxmLmluZGV4ZXMgPSBzZWxmLmV4dHJhY3RfaW5kZXhlcygpDQogICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDQ6DQogICAgICAgICAgICBzZWxmLmluZGV4ZXMgPSBzZWxmLmV4dHJhY3Rfc3ZhYzFfaW5kZXhlcygpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCd1bnN1cHBvcnRlZCBSZW5cJ1B5IGFyY2hpdmUgdmVyc2lvbicpDQoNCiAgICAjIEV4dHJhY3QgZmlsZSBpbmRleGVzIGZyb20gb3BlbmVkIFNWQUMtMS4wIGFyY2hpdmUuDQogICAgZGVmIGV4dHJhY3Rfc3ZhYzFfaW5kZXhlcyhzZWxmKToNCiAgICAgICAgaW1wb3J0IGpzb24sIHpsaWINCg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIGhlYWRlciA9IHNlbGYuaGFuZGxlLnJlYWRsaW5lKCkuZGVjb2RlKCd1dGYtOCcpDQogICAgICAgIHBhcnRzID0gaGVhZGVyLnNwbGl0KCkNCg0KICAgICAgICAjIHBhcnRzWzFdID0gb2Zmc2V0IGhleA0KICAgICAgICBpbmRleF9vZmZzZXQgPSBpbnQocGFydHNbMV0sIDE2KQ0KDQogICAgICAgICMgR28gdG8gdGhlIE9nZ1MgYmxvY2sgY29udGFpbmluZyB0aGUgY29tcHJlc3NlZCBKU09OIGRhdGEsDQogICAgICAgICMgcmVhZCBpdCBhbmQgdHJ5IHRvIGRlY29kZSBpdCBhcyB6bGliIGZpcnN0LCBpZiB0aGF0IGZhaWxzLA0KICAgICAgICAjIGRlY29kZSBpdCBhcyBPZ2cgZW5jYXBzdWxhdGVkIFZvcmJpcyBjb21tZW50cy4NCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlayhpbmRleF9vZmZzZXQpDQogICAgICAgIGNvbXByZXNzZWQgPSBzZWxmLmhhbmRsZS5yZWFkKCkNCg0KICAgICAgICB0cnk6DQogICAgICAgICAgICAjIFZhcmlhbnQgQjogRGlyZWN0IHpsaWIgc3RyZWFtLCBubyBPZ2cgZW5jYXBzdWxhdGlvbg0KICAgICAgICAgICAganNvbl9kYXRhID0gemxpYi5kZWNvbXByZXNzKGNvbXByZXNzZWQpLmRlY29kZSgidXRmLTgiKQ0KICAgICAgICBleGNlcHQ6DQogICAgICAgICAgICAjIFZhcmlhbnQgQTogRW5jYXBzdWxhdGVkIE9nZyBzdHJlYW0sIGRlY29kZSBpdCB0byBleHRyYWN0IHRoZSBKU09OIGZyb20gVm9yYmlzIGNvbW1lbnRzDQogICAgICAgICAgICBqc29uX2RhdGEgPSBzZWxmLmRlY29kZV9zdmFjMV9vZ2coY29tcHJlc3NlZCkNCg0KICAgICAgICAjIExvYWQgSlNPTiBkYXRhIGludG8gYSBQeXRob24gZGljdA0KICAgICAgICByYXcgPSBqc29uLmxvYWRzKGpzb25fZGF0YSkNCg0KICAgICAgICAjIENvbnZlcnQgdG8gaW50ZXJuYWwgaW5kZXggZm9ybWF0DQogICAgICAgIGluZGV4ZXMgPSB7fQ0KICAgICAgICBmb3IgbmFtZSwgaW5mbyBpbiByYXdbImZpbGVzIl0uaXRlbXMoKToNCiAgICAgICAgICAgIG9mZnNldCwgbGVuZ3RoID0gaW5mbw0KICAgICAgICAgICAgaW5kZXhlc1tuYW1lXSA9IFsob2Zmc2V0LCBsZW5ndGgpXQ0KDQogICAgICAgIHJldHVybiBpbmRleGVzDQoNCiAgICBkZWYgZGVjb2RlX3N2YWMxX29nZyhzZWxmLCBkYXRhKToNCiAgICAgICAgIyBTZWFyY2ggZm9yIHBhY2tldCB0eXBlIDMg4oCcdm9yYmlz4oCdLCB3aGljaCBjb250YWlucyB0aGUgY29tbWVudHMgd2l0aCB0aGUgSlNPTiBkYXRhLg0KICAgICAgICBtYXJrZXIgPSBiIlx4MDN2b3JiaXMiDQogICAgICAgIHBvcyA9IGRhdGEuZmluZChtYXJrZXIpDQogICAgICAgIGlmIHBvcyA9PSAtMToNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlNWQUMtMS4wOiBWb3JiaXMgcGFja2FnZSAodHlwZSAzKSBub3QgZm91bmQgaW4gT2dnIHN0cmVhbSIpDQoNCiAgICAgICAgIyBBZnRlciB0aGUgbWFya2VyLCB0"
        <nul set /p="aGVyZSBpcyBhIOKAnHZlbmRvcl9sZW5ndGjigJ0gZmllbGQgKDQgbGl0dGxlLWVuZGlhbiBieXRlcykuDQogICAgICAgIHZlbmRvcl9sZW4gPSBpbnQuZnJvbV9ieXRlcyhkYXRhW3Bvcys3OnBvcysxMV0sICJsaXR0bGUiKQ0KDQogICAgICAgICMgU2tpcCB0aGUgdmVuZG9yIHN0cmluZyAodmVuZG9yX2xlbmd0aCBieXRlcykgdG8gZ2V0IHRvIHRoZSBjb21tZW50IGxpc3QuDQogICAgICAgIGNvbW1lbnRfc3RhcnQgPSBwb3MgKyAxMSArIHZlbmRvcl9sZW4NCg0KICAgICAgICAjIFJlYWQgdGhlIG51bWJlciBvZiBjb21tZW50cyAoNCBieXRlcyBMRSkNCiAgICAgICAgY29tbWVudF9jb3VudCA9IGludC5mcm9tX2J5dGVzKGRhdGFbY29tbWVudF9zdGFydDpjb21tZW50X3N0YXJ0KzRdLCAibGl0dGxlIikNCiAgICAgICAgcCA9IGNvbW1lbnRfc3RhcnQgKyA0DQoNCiAgICAgICAgIyBCcm93c2UgVm9yYmlzIGNvbW1lbnRzIHRvIGZpbmQgdGhlIG9uZSBzdGFydGluZyB3aXRoICJKU09OPSIsIHdoaWNoIGNvbnRhaW5zIHRoZSBKU09OIGRhdGEuDQogICAgICAgIGZvciBfIGluIHJhbmdlKGNvbW1lbnRfY291bnQpOg0KICAgICAgICAgICAgbGVuZ3RoID0gaW50LmZyb21fYnl0ZXMoZGF0YVtwOnArNF0sICJsaXR0bGUiKQ0KICAgICAgICAgICAgcCArPSA0DQogICAgICAgICAgICBjb21tZW50ID0gZGF0YVtwOnArbGVuZ3RoXQ0KICAgICAgICAgICAgcCArPSBsZW5ndGgNCg0KICAgICAgICAgICAgIyBUaGUgSlNPTiBpcyBpbiBhIGNvbW1lbnQuDQogICAgICAgICAgICBpZiBjb21tZW50LnN0YXJ0c3dpdGgoYiJKU09OPSIpOg0KICAgICAgICAgICAgICAgIHJldHVybiBjb21tZW50WzU6XS5kZWNvZGUoInV0Zi04IikNCg0KICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJTVkFDLTEuMDogSlNPTiBub3QgZm91bmQgaW4gVm9yYmlzIGNvbW1lbnRzLiIpDQoNCiAgICAjIFNhdmUgY3VycmVudCBzdGF0ZSBpbnRvIGEgbmV3IGZpbGUsIG1lcmdpbmcgYXJjaGl2ZSBhbmQgaW50ZXJuYWwgc3RvcmFnZSwgcmVidWlsZGluZyBpbmRleGVzLCBhbmQgb3B0aW9uYWxseSBzYXZpbmcgaW4gYW5vdGhlciBmb3JtYXQgdmVyc2lvbi4NCiAgICBkZWYgc2F2ZShzZWxmLCBmaWxlbmFtZSA9IE5vbmUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KDQogICAgICAgIGlmIGZpbGVuYW1lIGlzIE5vbmU6DQogICAgICAgICAgICBmaWxlbmFtZSA9IHNlbGYuZmlsZQ0KICAgICAgICBpZiBmaWxlbmFtZSBpcyBOb25lOg0KICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignbm8gdGFyZ2V0IGZpbGUgZm91bmQgZm9yIHNhdmluZyBhcmNoaXZlJykNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uICE9IDIgYW5kIHNlbGYudmVyc2lvbiAhPSAzOg0KICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignc2F2aW5nIGlzIG9ubHkgc3VwcG9ydGVkIGZvciB2ZXJzaW9uIDIgYW5kIDMgYXJjaGl2ZXMnKQ0KDQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVidWlsZGluZyBhcmNoaXZlIGluZGV4Li4uJykNCiAgICAgICAgIyBGaWxsIG91ciBvd24gZmlsZXMgc3RydWN0dXJlIHdpdGggdGhlIGZpbGVzIGFkZGVkIG9yIGNoYW5nZWQgaW4gdGhpcyBzZXNzaW9uLg0KICAgICAgICBmaWxlcyA9IHNlbGYuZmlsZXMNCiAgICAgICAgIyBGaXJzdCwgcmVhZCBmaWxlcyBmcm9tIHRoZSBjdXJyZW50IGFyY2hpdmUgaW50byBvdXIgZmlsZXMgc3RydWN0dXJlLg0KICAgICAgICBmb3IgZmlsZSBpbiBsaXN0KHNlbGYuaW5kZXhlcy5rZXlzKCkpOg0KICAgICAgICAgICAgY29udGVudCA9IHNlbGYucmVhZChmaWxlKQ0KICAgICAgICAgICAgIyBSZW1vdmUgZnJvbSBpbmRleGVzIGFycmF5IG9uY2UgcmVhZCwgYWRkIHRvIG91ciBvd24gYXJyYXkuDQogICAgICAgICAgICBkZWwgc2VsZi5pbmRleGVzW2ZpbGVdDQogICAgICAgICAgICBmaWxlc1tmaWxlXSA9IGNvbnRlbnQNCg0KICAgICAgICAjIFByZWRpY3QgaGVhZGVyIGxlbmd0aCwgd2UnbGwgd3JpdGUgdGhhdCBvbmUgbGFzdC4NCiAgICAgICAgb2Zmc2V0ID0gMA0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gPT0gMzoNCiAgICAgICAgICAgIG9mZnNldCA9IDM0DQogICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDI6DQogICAgICAgICAgICBvZmZzZXQgPSAyNQ0KICAgICAgICBhcmNoaXZlID0gb3BlbihmaWxlbmFtZSwgJ3diJykNCiAgICAgICAgYXJjaGl2ZS5zZWVrKG9mZnNldCkNCg0KICAgICAgICAjIEJ1aWxkIG91ciBvd24gaW5kZXhlcyB3aGlsZSB3cml0aW5nIGZpbGVzIHRvIHRoZSBhcmNoaXZlLg0KICAgICAgICBpbmRleGVzID0ge30NCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdXcml0aW5nIGZpbGVzIHRvIGFyY2hpdmUgZmlsZS4uLicpDQogICAgICAgIGZvciBmaWxlLCBjb250ZW50IGluIGZpbGVzLml0ZW1zKCk6DQogICAgICAgICAgICAjIEdlbmVyYXRlIHJhbmRvbSBwYWRkaW5nLCBmb3Igd2hhdGV2ZXIgcmVhc29uLg0KICAgICAgICAgICAgaWYgc2VsZi5wYWRsZW5ndGggPiAwOg0KICAgICAgICAgICAgICAgIHBhZGRpbmcgPSBzZWxmLmdlbmVyYXRlX3BhZGRpbmcoKQ0KICAgICAgICAgICAgICAgIGFyY2hpdmUud3JpdGUocGFkZGluZykNCiAgICAgICAgICAgICAgICBvZmZzZXQgKz0gbGVuKHBhZGRpbmcpDQoNCiAgICAgICAgICAgIGFyY2hpdmUud3JpdGUoY29udGVudCkNCiAgICAgICAgICAgICMgVXBkYXRlIGluZGV4Lg0KICAgICAgICAgICAgaWYgc2VsZi52ZXJzaW9uID09IDM6DQogICAgICAgICAgICAgICAgaW5kZXhlc1tmaWxlXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW4oY29udGVudCkgXiBzZWxmLmtleSkgXQ0KICAgICAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMjoNCiAgICAgICAgICAgICAgICBpbmRleGVzW2ZpbGVdID0gWyAob2Zmc2V0LCBsZW4oY29udGVudCkpIF0NCiAgICAgICAgICAgIG9mZnNldCArPSBsZW4oY29udGVudCkNCg0KICAgICAgICAjIFdyaXRlIHRoZSBpbmRleGVzLg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1dyaXRpbmcgYXJjaGl2ZSBpbmRleCB0byBhcmNoaXZlIGZpbGUuLi4nKQ0KICAgICAgICBhcmNoaXZlLndyaXRlKGNvZGVjcy5lbmNvZGUocGlja2xlLmR1bXBzKGluZGV4ZXMsIHNlbGYuUElDS0xFX1BST1RPQ09MKSwgJ3psaWInKSkNCiAgICAgICAgIyBOb3cgd3JpdGUgdGhlIGhlYWRlci4NCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdXcml0aW5nIGhlYWRlciB0byBhcmNoaXZlIGZpbGUuLi4gKHZlcnNpb24gPSBSUEF2ezB9KScuZm9ybWF0KHNlbGYudmVyc2lvbikpDQogICAgICAgIGFyY2hpdmUuc2VlaygwKQ0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gPT0gMzoNCiAgICAgICAgICAgIGFyY2hpdmUud3JpdGUoY29kZWNzLmVuY29kZSgne317OjAxNnh9IHs6MDh4fVxuJy5mb3JtYXQoc2VsZi5SUEEzX01BR0lDLCBvZmZzZXQsIHNlbGYua2V5KSkpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBhcmNoaXZlLndyaXRlKGNvZGVjcy5lbmNvZGUoJ3t9ezowMTZ4fVxuJy5mb3JtYXQoc2VsZi5SUEEyX01BR0lDLCBvZmZzZXQpKSkNCiAgICAgICAgIyBXZSdyZSBkb25lLCBjbG9zZSBpdC4NCiAgICAgICAgYXJjaGl2ZS5jbG9zZSgpDQoNCiAgICAgICAgIyBSZWxvYWQgdGhlIGZpbGUgaW4gb3VyIGlubmVyIGRhdGFiYXNlLg0KICAgICAgICBzZWxmLmxvYWQoZmlsZW5hbWUpDQoNCiAgICBkZWYgZXh0cmFjdF9mYXN0KHNlbGYsIG91dHB1dCwgZmlsZXM9Tm9uZSk6DQogICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKG91dHB1dCk6DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgb3MubWFrZWRpcnMob3V0cHV0KQ0KICAgICAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICAgICAgaWYgbm90IG9zLnBhdGguaXNkaXIob3V0cHV0KToNCiAgICAgICAgICAgICAgICAgICAgcmFpc2UNCg0KICAgICAgICBpZiBmaWxlczoNCiAgICAgICAgICAgIGZvciBmaWxlbmFtZSBpbiBmaWxlczoNCiAgICAgICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6DQogICAgICAgICAgICAgICAgICAgIChvdXRmaWxlLCBmaWxlbmFtZSkgPSBmaWxlbmFtZS5zcGxpdCgnPScsIDIpDQogICAgICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBjb250ZW50cyA9IHNlbGYucmVhZChmaWxlbmFtZSkNCiAgICAgICAgICAgICAgICAgICAgb3V0X3BhdGggPSBvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKQ0KICAgICAgICAgICAgICAgICAgICBvdXRfZGlyID0gb3MucGF0aC5kaXJuYW1lKG91dF9wYXRoKQ0KICAgICAgICAgICAgICAgICAgICBpZiBvdXRfZGlyIGFuZCBub3Qgb3MucGF0aC5pc2RpcihvdXRfZGlyKToNCiAgICAgICAgICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKG91dF9kaXIpDQogICAgICAgICAgICAgICAgICAgIHdpdGggb3BlbihvdXRfcGF0aCwgJ3diJykgYXMgZmlsZToNCiAgICAgICAgICAgICAgICAgICAgICAgIGZpbGUud3JpdGUoY29udGVudHMpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHJldHVybg0KDQogICAgICAgIGl0ZW1zID0gW10NCiAgICAgICAgZGlycyA9IHNldCgpDQogICAgICAgIGZvciBmaWxlbmFtZSwgZW50cmllcyBpbiBzZWxmLmluZGV4ZXMuaXRlbXMoKToNCiAgICAgICAgICAgIG91dF9wYXRoID0gb3MucGF0aC5qb2luKG91dHB1dCwgZmlsZW5hbWUpDQogICAgICAgICAgICBkaXJzLmFkZChvcy5wYXRoLmRpcm5hbWUob3V0X3BhdGgpKQ0KICAgICAgICAgICAgZW50cnkgPSBlbnRyaWVzWzBdDQogICAgICAgICAgICBpZiBsZW4oZW50cnkpID09IDM6DQogICAgICAgICAgICAgICAgb2Zmc2V0LCBsZW5ndGgsIHByZWZpeCA9IGVudHJ5DQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIG9mZnNldCwgbGVuZ3RoID0gZW50cnkNCiAgICAgICAgICAgICAgICBwcmVmaXggPSBiJycNCiAgICAgICAgICAgIGl0ZW1zLmFwcGVuZCgob2Zmc2V0LCBsZW5ndGgsIHByZWZpeCwgb3V0X3BhdGgsIGZpbGVuYW1lKSkNCg0KICAgICAgICBmb3IgZCBpbiBzb3J0ZWQoZGlycyk6DQogICAgICAgICAgICBpZiBkIGFuZCBub3Qgb3MucGF0aC5pc2RpcihkKToNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKGQpDQogICAgICAgICAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGQpOg0KICAgICAgICAgICAgICAgICAgICAgICAgcmFpc2UNCg0KICAgICAgICBpdGVtcy5zb3J0KGtleT1sYW1iZGEgeDogeFswXSkNCiAgICAgICAgaCA9IHNlbGYuaGFuZGxlDQoNCiAgICAgICAgaWYgbGVuKGl0ZW1zKSA8PSA0Og0KICAgICAgICAgICAgZm9yIG9mZnNldCwgbGVuZ3RoLCBwcmVmaXgsIG91dF9wYXRoLCBmaWxlbmFtZSBpbiBpdGVtczoNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAg"
        <nul set /p="ICAgICAgICAgICAgIGguc2VlayhvZmZzZXQpDQogICAgICAgICAgICAgICAgICAgIHBmeCA9IF91bm1hbmdsZShwcmVmaXgpIGlmIHByZWZpeCBlbHNlIGInJw0KICAgICAgICAgICAgICAgICAgICBkYXRhID0gcGZ4ICsgaC5yZWFkKGxlbmd0aCAtIGxlbihwZngpKQ0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIHdmOg0KICAgICAgICAgICAgICAgICAgICAgICAgd2Yud3JpdGUoZGF0YSkNCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgcmV0dXJuDQoNCiAgICAgICAgcSA9IGRlcXVlKCkNCiAgICAgICAgY29uZCA9IHRocmVhZGluZy5Db25kaXRpb24oKQ0KICAgICAgICBzdGF0ZSA9IFtGYWxzZSwgMF0NCiAgICAgICAgTUFYX0lURU1TID0gMzINCiAgICAgICAgTUFYX0JZVEVTID0gNjcxMDg4NjQNCg0KICAgICAgICBkZWYgd3JpdGVyKCk6DQogICAgICAgICAgICB3aGlsZSBUcnVlOg0KICAgICAgICAgICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgICAgICAgICAgd2hpbGUgbm90IHEgYW5kIG5vdCBzdGF0ZVswXToNCiAgICAgICAgICAgICAgICAgICAgICAgIGNvbmQud2FpdCgpDQogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBxOg0KICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgICAgICAgICAgICAgIG91dF9wYXRoLCBkYXRhLCBmaWxlbmFtZSA9IHEucG9wbGVmdCgpDQogICAgICAgICAgICAgICAgICAgIHN0YXRlWzFdIC09IGxlbihkYXRhKQ0KICAgICAgICAgICAgICAgICAgICBjb25kLm5vdGlmeSgpDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIHdmOg0KICAgICAgICAgICAgICAgICAgICAgICAgd2Yud3JpdGUoZGF0YSkNCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KDQogICAgICAgIHRocmVhZHMgPSBbdGhyZWFkaW5nLlRocmVhZCh0YXJnZXQ9d3JpdGVyKSBmb3IgXyBpbiByYW5nZSg2KV0NCiAgICAgICAgZm9yIHQgaW4gdGhyZWFkczoNCiAgICAgICAgICAgIHQuc3RhcnQoKQ0KDQogICAgICAgIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUgaW4gaXRlbXM6DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgaWYgc2VsZi52ZXJib3NlOg0KICAgICAgICAgICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBkYXRhIGZpbGUgezF9Li4uIChvZmZzZXQgPSB7Mn0sIGxlbmd0aCA9IHszfSBieXRlcyknLmZvcm1hdCgNCiAgICAgICAgICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpLCBzZWxmLmZpbGUsIG9mZnNldCwgbGVuZ3RoKSkNCiAgICAgICAgICAgICAgICBoLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgICAgIHBmeCA9IF91bm1hbmdsZShwcmVmaXgpIGlmIHByZWZpeCBlbHNlIGInJw0KICAgICAgICAgICAgICAgIGRhdGEgPSBwZnggKyBoLnJlYWQobGVuZ3RoIC0gbGVuKHBmeCkpDQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIGRsZW4gPSBsZW4oZGF0YSkNCiAgICAgICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgICAgICB3aGlsZSBsZW4ocSkgPj0gTUFYX0lURU1TIG9yIChxIGFuZCBzdGF0ZVsxXSA+PSBNQVhfQllURVMpOg0KICAgICAgICAgICAgICAgICAgICBjb25kLndhaXQoKQ0KICAgICAgICAgICAgICAgIHEuYXBwZW5kKChvdXRfcGF0aCwgZGF0YSwgZmlsZW5hbWUpKQ0KICAgICAgICAgICAgICAgIHN0YXRlWzFdICs9IGRsZW4NCiAgICAgICAgICAgICAgICBjb25kLm5vdGlmeSgpDQoNCiAgICAgICAgd2l0aCBjb25kOg0KICAgICAgICAgICAgc3RhdGVbMF0gPSBUcnVlDQogICAgICAgICAgICBjb25kLm5vdGlmeV9hbGwoKQ0KICAgICAgICBmb3IgdCBpbiB0aHJlYWRzOg0KICAgICAgICAgICAgdC5qb2luKCkNCg0KaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoNCiAgICBpZiBsZW4oc3lzLmFyZ3YpID09IDUgYW5kIHN5cy5hcmd2WzFdID09ICctbycgYW5kIHN5cy5hcmd2WzNdID09ICcteCc6DQogICAgICAgIG91dHB1dCA9IF91bmljb2RlKHN5cy5hcmd2WzJdKQ0KICAgICAgICBhcmNoaXZlX3BhdGggPSBfdW5pY29kZShzeXMuYXJndls0XSkNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgYXJjaGl2ZSA9IFJlblB5QXJjaGl2ZShhcmNoaXZlX3BhdGgpDQogICAgICAgIGV4Y2VwdCAoVmFsdWVFcnJvciwgemxpYi5lcnJvciwgSW5kZXhFcnJvciwgRU9GRXJyb3IsIHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IpIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgc3lzLmV4aXQoMikNCiAgICAgICAgZXhjZXB0IElPRXJyb3IgYXMgZToNCiAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlX3BhdGgsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICBzeXMuZXhpdCgxKQ0KICAgICAgICBhcmNoaXZlLmV4dHJhY3RfZmFzdChvdXRwdXQpDQogICAgICAgIGlmIGFyY2hpdmUuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgYXJjaGl2ZS5oYW5kbGUuY2xvc2UoKQ0KICAgICAgICAgICAgYXJjaGl2ZS5oYW5kbGUgPSBOb25lDQogICAgICAgIHN5cy5leGl0KDApDQoNCiAgICBpbXBvcnQgYXJncGFyc2UNCg0KICAgIHBhcnNlciA9IGFyZ3BhcnNlLkFyZ3VtZW50UGFyc2VyKA0KICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzLicsDQogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sIC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLA0KICAgICAgICBhZGRfaGVscD1GYWxzZSkNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdmaWxlcycsIG1ldGF2YXI9J0ZJTEUnLCBuYXJncz0nKicsIGFjdGlvbj0nYXBwZW5kJywgaGVscD0nWmVybyBvciBtb3JlIGZpbGVzIHRvIG9wZXJhdGUgb24uJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgZmlsZXMgaW4gYXJjaGl2ZSBBUkNISVZFLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXgnLCAnLS1leHRyYWN0JywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nRXh0cmFjdCBGSUxFcyBmcm9tIEFSQ0hJVkUuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctYycsICctLWNyZWF0ZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0NyZWF0aXZlIEFSQ0hJVkUgZnJvbSBGSUxFcy4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1kJywgJy0tZGVsZXRlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nRGVsZXRlIEZJTEVzIGZyb20gQVJDSElWRS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1hJywgJy0tYXBwZW5kJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQXBwZW5kIEZJTEVzIHRvIEFSQ0hJVkUuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0yJywgJy0tdHdvJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nVXNlIHRoZSBSUEF2MiBmb3JtYXQgZm9yIGNyZWF0aW5nL2FwcGVuZGluZyB0byBhcmNoaXZlcy4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0zJywgJy0tdGhyZWUnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdVc2UgdGhlIFJQQXYzIGZvcm1hdCBmb3IgY3JlYXRpbmcvYXBwZW5kaW5nIHRvIGFyY2hpdmVzIChkZWZhdWx0KS4nKQ0KDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWsnLCAnLS1rZXknLCBtZXRhdmFyPSdLRVknLCBoZWxwPSdUaGUgb2JmdXNjYXRpb24ga2V5IHVzZWQgZm9yIGNyZWF0aW5nIFJQQXYzIGFyY2hpdmVzLCBpbiBoZXhhZGVjaW1hbCAoZGVmYXVsdDogMHhERUFEQkVFRikuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctcCcsICctLXBhZGRpbmcnLCBtZXRhdmFyPSdDT1VOVCcsIGhlbHA9J1RoZSBtYXhpbXVtIG51bWJlciBvZiBieXRlcyBvZiBwYWRkaW5nIHRvIGFkZCBiZXR3ZWVuIGZpbGVzIChkZWZhdWx0OiAwKS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1vJywgJy0tb3V0ZmlsZScsIGhlbHA9J0FuIGFsdGVybmF0aXZlIG91dHB1dCBhcmNoaXZlIGZpbGUgd2hlbiBhcHBlbmRpbmcgdG8gb3IgZGVsZXRpbmcgZnJvbSBhcmNoaXZlcywgb3Igb3V0cHV0IGRpcmVjdG9yeSB3aGVuIGV4dHJhY3RpbmcuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy12JywgJy0tdmVyYm9zZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0JlIGEgYml0IG1vcmUgdmVyYm9zZSB3aGlsZSBwZXJmb3JtaW5nIG9wZXJhdGlvbnMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctVicsICctLXZlcnNpb24nLCBhY3Rpb249J3ZlcnNpb24nLCB2ZXJzaW9uPSdycGF0b29sIHYwLjgnLCBoZWxwPSdTaG93IHZlcnNpb24gaW5mb3JtYXRpb24uJykNCiAgICBhcmd1bWVudHMgPSBwYXJzZXIucGFyc2VfYXJncygpDQoNCiAgICAjIERldGVybWluZSBSUEEgdmVyc2lvbi4NCiAgICBpZiBhcmd1bWVudHMudHdvOg0KICAgICAgICB2ZXJzaW9uID0gMg0KICAgIGVsc2U6DQogICAgICAgIHZlcnNpb24gPSAzDQoNCiAgICAjIERldGVybWluZSBSUEF2MyBrZXkuDQogICAgaWYgJ2tleScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMua2V5IGlzIG5vdCBOb25lOg0KICAgICAgICBrZXkgPSBpbnQoYXJndW1lbnRzLmtleSwgMTYpDQogICAgZWxzZToNCiAgICAgICAga2V5ID0gMHhERUFEQkVFRg0KDQogICAgIyBEZXRl"
        <nul set /p="cm1pbmUgcGFkZGluZyBieXRlcy4NCiAgICBpZiAncGFkZGluZycgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMucGFkZGluZyBpcyBub3QgTm9uZToNCiAgICAgICAgcGFkZGluZyA9IGludChhcmd1bWVudHMucGFkZGluZykNCiAgICBlbHNlOg0KICAgICAgICBwYWRkaW5nID0gMA0KDQogICAgIyBEZXRlcm1pbmUgb3V0cHV0IGZpbGUvZGlyZWN0b3J5IGFuZCBpbnB1dCBhcmNoaXZlDQogICAgaWYgYXJndW1lbnRzLmNyZWF0ZToNCiAgICAgICAgYXJjaGl2ZSA9IE5vbmUNCiAgICAgICAgb3V0cHV0ID0gX3VuaWNvZGUoYXJndW1lbnRzLmFyY2hpdmUpDQogICAgZWxzZToNCiAgICAgICAgYXJjaGl2ZSA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KICAgICAgICBpZiAnb3V0ZmlsZScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMub3V0ZmlsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5vdXRmaWxlKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgIyBEZWZhdWx0IG91dHB1dCBkaXJlY3RvcnkgZm9yIGV4dHJhY3Rpb24gaXMgdGhlIGN1cnJlbnQgZGlyZWN0b3J5Lg0KICAgICAgICAgICAgaWYgYXJndW1lbnRzLmV4dHJhY3Q6DQogICAgICAgICAgICAgICAgb3V0cHV0ID0gJy4nDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KDQogICAgIyBOb3JtYWxpemUgZmlsZXMuDQogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6DQogICAgICAgIGFyZ3VtZW50cy5maWxlcyA9IGFyZ3VtZW50cy5maWxlc1swXQ0KDQogICAgdHJ5Og0KICAgICAgICBhcmNoaXZlID0gUmVuUHlBcmNoaXZlKGFyY2hpdmUsIHBhZGxlbmd0aD1wYWRkaW5nLCBrZXk9a2V5LCB2ZXJzaW9uPXZlcnNpb24sIHZlcmJvc2U9YXJndW1lbnRzLnZlcmJvc2UpDQogICAgZXhjZXB0IChWYWx1ZUVycm9yLCB6bGliLmVycm9yLCBJbmRleEVycm9yLCBFT0ZFcnJvciwgcGlja2xlLlVucGlja2xpbmdFcnJvcikgYXMgZToNCiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDIpDQogICAgZXhjZXB0IElPRXJyb3IgYXMgZToNCiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICBpZiBhcmd1bWVudHMuY3JlYXRlIG9yIGFyZ3VtZW50cy5hcHBlbmQ6DQogICAgICAgICMgV2UgbmVlZCB0aGlzIHNlcGVyYXRlIGZ1bmN0aW9uIHRvIHJlY3Vyc2l2ZWx5IHByb2Nlc3MgZGlyZWN0b3JpZXMuDQogICAgICAgIGRlZiBhZGRfZmlsZShmaWxlbmFtZSk6DQogICAgICAgICAgICAjIElmIHRoZSBhcmNoaXZlIHBhdGggZGlmZmVycyBmcm9tIHRoZSBhY3R1YWwgZmlsZSBwYXRoLCBhcyBnaXZlbiBpbiB0aGUgYXJndW1lbnQsDQogICAgICAgICAgICAjIGV4dHJhY3QgdGhlIGFyY2hpdmUgcGF0aCBhbmQgYWN0dWFsIGZpbGUgcGF0aC4NCiAgICAgICAgICAgIGlmIGZpbGVuYW1lLmZpbmQoJz0nKSAhPSAtMToNCiAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvdXRmaWxlID0gZmlsZW5hbWUNCg0KICAgICAgICAgICAgaWYgb3MucGF0aC5pc2RpcihmaWxlbmFtZSk6DQogICAgICAgICAgICAgICAgZm9yIGZpbGUgaW4gb3MubGlzdGRpcihmaWxlbmFtZSk6DQogICAgICAgICAgICAgICAgICAgICMgV2UgbmVlZCB0byBkbyB0aGlzIGluIG9yZGVyIHRvIG1haW50YWluIGEgcG9zc2libGUgQVJDSElWRT1SRUFMIG1hcHBpbmcgYmV0d2VlbiBkaXJlY3Rvcmllcy4NCiAgICAgICAgICAgICAgICAgICAgYWRkX2ZpbGUob3V0ZmlsZSArIG9zLnNlcCArIGZpbGUgKyAnPScgKyBmaWxlbmFtZSArIG9zLnNlcCArIGZpbGUpDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZpbGVuYW1lLCAncmInKSBhcyBmaWxlOg0KICAgICAgICAgICAgICAgICAgICAgICAgYXJjaGl2ZS5hZGQob3V0ZmlsZSwgZmlsZS5yZWFkKCkpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGFkZCBmaWxlIHswfSB0byBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCg0KICAgICAgICAjIEl0ZXJhdGUgb3ZlciB0aGUgZ2l2ZW4gZmlsZXMgdG8gYWRkIHRvIGFyY2hpdmUuDQogICAgICAgIGZvciBmaWxlbmFtZSBpbiBhcmd1bWVudHMuZmlsZXM6DQogICAgICAgICAgICBhZGRfZmlsZShfdW5pY29kZShmaWxlbmFtZSkpDQoNCiAgICAgICAgIyBTZXQgdmVyc2lvbiBmb3Igc2F2aW5nLCBhbmQgc2F2ZS4NCiAgICAgICAgYXJjaGl2ZS52ZXJzaW9uID0gdmVyc2lvbg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBhcmNoaXZlLnNhdmUob3V0cHV0KQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IHNhdmUgYXJjaGl2ZSBmaWxlOiB7MH0nLmZvcm1hdChlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgIGVsaWYgYXJndW1lbnRzLmRlbGV0ZToNCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgdGhlIGdpdmVuIGZpbGVzIHRvIGRlbGV0ZSBmcm9tIHRoZSBhcmNoaXZlLg0KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gYXJndW1lbnRzLmZpbGVzOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGFyY2hpdmUucmVtb3ZlKGZpbGVuYW1lKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZGVsZXRlIGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQoNCiAgICAgICAgIyBTZXQgdmVyc2lvbiBmb3Igc2F2aW5nLCBhbmQgc2F2ZS4NCiAgICAgICAgYXJjaGl2ZS52ZXJzaW9uID0gdmVyc2lvbg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBhcmNoaXZlLnNhdmUob3V0cHV0KQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IHNhdmUgYXJjaGl2ZSBmaWxlOiB7MH0nLmZvcm1hdChlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgIGVsaWYgYXJndW1lbnRzLmV4dHJhY3Q6DQogICAgICAgIGFyY2hpdmUuZXh0cmFjdF9mYXN0KG91dHB1dCwgYXJndW1lbnRzLmZpbGVzIGlmIGxlbihhcmd1bWVudHMuZmlsZXMpID4gMCBlbHNlIE5vbmUpDQogICAgZWxpZiBhcmd1bWVudHMubGlzdDoNCiAgICAgICAgIyBQcmludCB0aGUgc29ydGVkIGZpbGUgbGlzdC4NCiAgICAgICAgbGlzdCA9IGFyY2hpdmUubGlzdCgpDQogICAgICAgIGxpc3Quc29ydCgpDQogICAgICAgIGZvciBmaWxlIGluIGxpc3Q6DQogICAgICAgICAgICBwcmludChmaWxlKQ0KICAgIGVsc2U6DQogICAgICAgIHByaW50KCdObyBvcGVyYXRpb24gZ2l2ZW4gOignKQ0KICAgICAgICBwcmludCgnVXNlIHswfSAtLWhlbHAgZm9yIHVzYWdlIGRldGFpbHMuJy5mb3JtYXQoc3lzLmFyZ3ZbMF0pKQ0KDQo="
    )
) else (
    >"%rpatool%.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24KaW1wb3J0IHN5cwppbXBvcnQgb3MKCmltcG9ydCByZW5weQp0cnk6CiAgICBpbXBvcnQgcmVucHkuZXJyb3IKZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOgogICAgaWYgb3MuZW52aXJvbi5nZXQoJ1JQQVRPT0xfREVCVUcnKToKICAgICAgICBwcmludCgnREVCVUc6IGltcG9ydCByZW5weS5lcnJvciBmYWlsZWQ6IHswIXJ9Jy5mb3JtYXQoZSkpCmltcG9ydCByZW5weS5vYmplY3QKaW1wb3J0IHJlbnB5LmNvbmZpZwppbXBvcnQgcmVucHkubG9hZGVyCnRyeToKICAgIGltcG9ydCByZW5weS51dGlsCmV4Y2VwdDoKICAgIHBhc3MKCgpjbGFzcyBSZW5QeUFyY2hpdmU6CiAgICBmaWxlID0gTm9uZQogICAgaGFuZGxlID0gTm9uZQoKICAgIGZpbGVzID0ge30KICAgIGluZGV4ZXMgPSB7fQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlKToKICAgICAgICBzZWxmLmxvYWQoZmlsZSkKCiAgICAjIENvbnZlcnRzIGEgZmlsZW5hbWUgdG8gYXJjaGl2ZSBmb3JtYXQuCiAgICBkZWYgY29udmVydF9maWxlbmFtZShzZWxmLCBmaWxlbmFtZSk6CiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpCiAgICAgICAgcmV0dXJuIGZpbGVuYW1lCgogICAgIyBMaXN0IGZpbGVzIGluIGFyY2hpdmUgYW5kIGN1cnJlbnQgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiBsaXN0KHNlbGYpOgogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcykKCiAgICAjIFJlYWQgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiByZWFkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShmaWxlbmFtZSkKICAgICAgICBpZiBmaWxlbmFtZSAhPSAnLicgYW5kIGlzaW5zdGFuY2Uoc2VsZi5pbmRleGVzW2ZpbGVuYW1lXSwgbGlzdCk6CiAgICAgICAgICAgIGlmIGhhc2F0dHIocmVucHkubG9hZGVyLCAibG9hZF9mcm9tX2FyY2hpdmUiKToKICAgICAgICAgICAgICAgIHN1YmZpbGUgPSByZW5weS5sb2FkZXIubG9hZF9mcm9tX2FyY2hpdmUoZmlsZW5hbWUpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShmaWxlbmFtZSkKICAgICAgICAgICAgcmV0dXJuIHN1YmZpbGUucmVhZCgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAjIExvYWQgYXJjaGl2ZS4KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBzZWxmLmZpbGUgPSBmaWxlbmFtZQogICAgICAgIHNlbGYuZmlsZXMgPSB7fQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHt9CgogICAgICAgIGFic19wYXRoID0gb3MucGF0aC5yZWFscGF0aChmaWxlbmFtZSkKICAgICAgICBhcmNoaXZlX2RpciA9IG9zLnBhdGguZGlybmFtZShhYnNfcGF0aCkKICAgICAgICBhcmNoaXZlX2Jhc2VuYW1lID0gb3MucGF0aC5iYXNlbmFtZShhYnNfcGF0aCkKICAgICAgICBiYXNlLCBleHQgPSBhcmNoaXZlX2Jhc2VuYW1lLnJzcGxpdCgiLiIsIDEpCgogICAgICAgICMgY29uZmlnLmFyY2hpdmVzIGxpc3RzIGFyY2hpdmUgYmFzZW5hbWVzICh3aXRob3V0IGV4dGVuc2lvbikgdGhhdAogICAgICAgICMgUmVuJ1B5IGlzIGFsbG93ZWQgdG8gdXNlOyBjb25maWcuc2VhcmNocGF0aCBpcyB3aGVyZSBpdCBsb29rcyBmb3IKICAgICAgICAjIGFyY2hpdmUgZmlsZXMgYW5kIG90aGVyIGFzc2V0cy4KICAgICAgICByZW5weS5jb25maWcuYXJjaGl2ZXMuYXBwZW5kKGJhc2UpCiAgICAgICAgcmVucHkuY29uZmlnLnNlYXJjaHBhdGggPSBbYXJjaGl2ZV9kaXJdCiAgICAgICAgcmVucHkuY29uZmlnLmJhc2VkaXIgPSBvcy5wYXRoLmRpcm5hbWUoYXJjaGl2ZV9kaXIpCgogICAgICAgICMgTmV3ZXIgUmVuJ1B5IGJ1aWxkcyAoOC41Kykgbm8gbG9uZ2VyIGhhdmUgaW5kZXhfYXJjaGl2ZXMoKSBzY2FuCiAgICAgICAgIyB0aGUgc2VhcmNocGF0aCBpdHNlbGY6IGl0IG5vdyBvbmx5IHByb2Nlc3NlcyB0aGUgZ2xvYmFsIGFyY19maWxlcwogICAgICAgICMgbGlzdCwgd2hpY2ggbXVzdCBmaXJzdCBiZSBwb3B1bGF0ZWQgYnkgc2NhbmRpcmZpbGVzKCkgd2Fsa2luZyB0aGUKICAgICAgICAjIGZpbGVzeXN0ZW0gdmlhIHRoZSBzY2FuZGlyZmlsZXNfZnJvbV9maWxlc3lzdGVtIGNhbGxiYWNrLiBPbGRlcgogICAgICAgICMgYnVpbGRzIGRvbid0IGhhdmUgdGhpcyB0d28tc3RlcCBzcGxpdCwgc28gd2UgY2FsbCBpdCBvbmx5IGlmCiAgICAgICAgIyBhdmFpbGFibGUuCiAgICAgICAgaWYgaGFzYXR0cihyZW5weS5sb2FkZXIsICJzY2FuZGlyZmlsZXMiKToKICAgICAgICAgICAgcmVucHkubG9hZGVyLnNjYW5kaXJmaWxlcygpCgogICAgICAgIHJlbnB5LmxvYWRlci5pbmRleF9hcmNoaXZlcygpCgogICAgICAgICMgTG9vayB1cCB0aGUgbWF0Y2hpbmcgYXJjaGl2ZSBhbW9uZyB0aGUgb25lcyBpbmRleGVkIGJ5IFJlbidQeSwKICAgICAgICAjIGluc3RlYWQgb2YgYXNzdW1pbmcgYSBmaXhlZCBpbmRleCAodGhlIG9yaWdpbmFsIHNjcmlwdCBwaWNrZWQKICAgICAgICAjIHRoZSBhcmNoaXZlIGJhc2VkIG9uIGl0cyBwb3NpdGlvbiBpbiBhIGxpc3Qgb2Ygc2Nhbm5lZCBmaWxlcykuCiAgICAgICAgIyBOb3RlOiBvbiBuZXdlciBSZW4nUHkgYnVpbGRzLCByZW5weS5sb2FkZXIuYXJjaGl2ZXMgZW50cmllcyBhcmUKICAgICAgICAjIChmdWxsX2ZpbGVfcGF0aCwgaW5kZXgpIHR1cGxlcywgc28gd2UgY29tcGFyZSBhZ2FpbnN0IHRoZSBmdWxsCiAgICAgICAgIyBiYXNlbmFtZSAoaW5jbHVkaW5nIGV4dGVuc2lvbikgcmF0aGVyIHRoYW4gdGhlIGV4dGVuc2lvbi1sZXNzIGJhc2UuCiAgICAgICAgYXJjaGl2ZV9pbmRleCA9IE5vbmUKICAgICAgICBmb3IgaSwgKGFyY2hpdmVfYmFzZSwgXykgaW4gZW51bWVyYXRlKHJlbnB5LmxvYWRlci5hcmNoaXZlcyk6CiAgICAgICAgICAgIGlmIG9zLnBhdGguYmFzZW5hbWUoYXJjaGl2ZV9iYXNlKSBpbiAoYXJjaGl2ZV9iYXNlbmFtZSwgYmFzZSk6CiAgICAgICAgICAgICAgICBhcmNoaXZlX2luZGV4ID0gaQogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBpZiBhcmNoaXZlX2luZGV4IGlzIE5vbmU6CiAgICAgICAgICAgICMgRmFsbGJhY2s6IGlmIG9ubHkgb25lIGFyY2hpdmUgd2FzIGluZGV4ZWQsIHVzZSB0aGF0IG9uZS4KICAgICAgICAgICAgaWYgbGVuKHJlbnB5LmxvYWRlci5hcmNoaXZlcykgPT0gMToKICAgICAgICAgICAgICAgIGFyY2hpdmVfaW5kZXggPSAwCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpbmRleGVkID0gW2FbMF0gZm9yIGEgaW4gcmVucHkubG9hZGVyLmFyY2hpdmVzXQogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigKICAgICAgICAgICAgICAgICAgICAnY291bGQgbm90IGZpbmQgYXJjaGl2ZSAiezB9IiBhbW9uZyB0aGUgYXJjaGl2ZXMgaW5kZXhlZCBieSAnCiAgICAgICAgICAgICAgICAgICAgJ1JlblwnUHkuIExvb2tlZCBmb3IgYmFzZW5hbWUgInsxfSIgaW4gc2VhcmNocGF0aCAiezJ9Ii4gJwogICAgICAgICAgICAgICAgICAgICdBcmNoaXZlcyBSZW5cJ1B5IGFjdHVhbGx5IGluZGV4ZWQ6IHszfScuZm9ybWF0KAogICAgICAgICAgICAgICAgICAgICAgICBmaWxlbmFtZSwgYmFzZSwgYXJjaGl2ZV9kaXIsIGluZGV4ZWQpKQoKICAgICAgICBpdGVtcyA9IHJlbnB5LmxvYWRlci5hcmNoaXZlc1thcmNoaXZlX2luZGV4XVsxXS5pdGVtcygpCiAgICAgICAgZm9yIGZpbGUsIGluZGV4IGluIGl0ZW1zOgogICAgICAgICAgICBzZWxmLmluZGV4ZXNbZmlsZV0gPSBpbmRleAoKCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6CiAgICBpbXBvcnQgYXJncGFyc2UKCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigKICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzICh1c2VzIFJlblwnUHlcJ3MgaW50ZXJuYWwgbG9hZGVyLCBzdXBwb3J0cyBlbmNyeXB0ZWQvY3VzdG9tIGFyY2hpdmVzKS4nLAogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sX3JlbnB5LnB5IC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLAogICAgICAgIGFkZF9oZWxwPUZhbHNlKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2ZpbGVzJywgbWV0YXZhcj0nRklMRScsIG5hcmdzPScqJywgYWN0aW9uPSdhcHBlbmQnLCBoZWxwPSdaZXJvIG9yIG1vcmUgZmlsZXMgdG8gb3BlcmF0ZSBvbi4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgRklMRShTKSBpbiBhcmNoaXZlIEFSQ0hJVkUuJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy14JywgJy0tZXh0cmFjdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0V4dHJhY3QgRklMRShTKSBmcm9tIEFSQ0hJVkUuJykKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsICctLW91dGZpbGUnLCBoZWxwPSdBbiBhbHRlcm5hdGl2ZSBvdXRwdXQgZGlyZWN0b3J5IHdoZW4gZXh0cmFjdGluZy4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXYnLCAnLS12ZXJib3NlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQmUgYSBiaXQgbW9yZSB2ZXJib3NlIHdoaWxlIHBlcmZvcm1pbmcgb3BlcmF0aW9ucy4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLVYnLCAnLS12ZXJzaW9uJywgYWN0aW9uPSd2ZXJzaW9uJywgdmVyc2lvbj0ncnBhdG9vbHYzLnB5IHYwLjEgKHJlbnB5LmxvYWRlciBiYWNrZW5kKScsIGhlbHA9J1Nob3cgdmVyc2lvbiBpbmZvcm1hdGlvbi4nKQoKICAgIGFyZ3VtZW50cyA9IHBhcnNlci5wYXJzZV9hcmdzKCkKCiAgICBhcmNoaXZlX3BhdGggPSBhcmd1bWVudHMuYXJjaGl2ZQoKICAgIGlmICdvdXRmaWxlJyBpbiBhcmd1bWVudHMgYW5kIGFyZ3VtZW50cy5vdXRmaWxlIGlzIG5vdCBOb25lOgogICAgICAgIG91dHB1dCA9IGFyZ3VtZW50cy5vdXRmaWxlCiAgICBlbHNlOgogICAgICAgIG91dHB1dCA9ICcuJwoKICAgICMgTm9ybWFsaXplIGZpbGVzLgogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6CiAgICAgICAgYXJndW1lbnRzLmZpbGVzID0gYXJndW1lbnRzLmZpbGVzWzBdCgogICAgdHJ5OgogICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQogICAgZXhjZXB0"
        <nul set /p="IFZhbHVlRXJyb3IgYXMgZToKICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQogICAgICAgIHN5cy5leGl0KDIpCiAgICBleGNlcHQgSU9FcnJvciBhcyBlOgogICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlX3BhdGgsIGUpLCBmaWxlPXN5cy5zdGRlcnIpCiAgICAgICAgc3lzLmV4aXQoMSkKCiAgICBpZiBhcmd1bWVudHMuZXh0cmFjdDoKICAgICAgICAjIEVpdGhlciBleHRyYWN0IHRoZSBnaXZlbiBmaWxlcywgb3IgYWxsIGZpbGVzIGlmIG5vIGZpbGVzIGFyZSBnaXZlbi4KICAgICAgICBpZiBsZW4oYXJndW1lbnRzLmZpbGVzKSA+IDA6CiAgICAgICAgICAgIGZpbGVzID0gYXJndW1lbnRzLmZpbGVzCiAgICAgICAgZWxzZToKICAgICAgICAgICAgZmlsZXMgPSBhcmNoaXZlLmxpc3QoKQoKICAgICAgICAjIENyZWF0ZSBvdXRwdXQgZGlyZWN0b3J5IGlmIG5vdCBwcmVzZW50LgogICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhvdXRwdXQpOgogICAgICAgICAgICBvcy5tYWtlZGlycyhvdXRwdXQpCiAgICAgICAgY3JlYXRlZF9kaXJzID0ge291dHB1dH0KCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgZmlsZXMgdG8gZXh0cmFjdC4KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gZmlsZXM6CiAgICAgICAgICAgIGlmIGZpbGVuYW1lLmZpbmQoJz0nKSAhPSAtMToKICAgICAgICAgICAgICAgIChvdXRmaWxlLCBmaWxlbmFtZSkgPSBmaWxlbmFtZS5zcGxpdCgnPScsIDIpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBvdXRmaWxlID0gZmlsZW5hbWUKCiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIGlmIGFyZ3VtZW50cy52ZXJib3NlOgogICAgICAgICAgICAgICAgICAgIHByaW50KCdFeHRyYWN0aW5nIHswfS4uLicuZm9ybWF0KGZpbGVuYW1lKSkKCiAgICAgICAgICAgICAgICBjb250ZW50cyA9IGFyY2hpdmUucmVhZChmaWxlbmFtZSkKICAgICAgICAgICAgICAgIGlmIGNvbnRlbnRzIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgcmFpc2UgSU9FcnJvcigndGhlIHJlcXVlc3RlZCBmaWxlIHswfSBkb2VzIG5vdCBleGlzdCBpbiB0aGUgZ2l2ZW4gUmVuXCdQeSBhcmNoaXZlJy5mb3JtYXQoZmlsZW5hbWUpKQoKICAgICAgICAgICAgICAgICMgQ3JlYXRlIG91dHB1dCBkaXJlY3RvcnkgZm9yIGZpbGUgaWYgbm90IHByZXNlbnQuCiAgICAgICAgICAgICAgICBkZXN0X2RpciA9IG9zLnBhdGguZGlybmFtZShvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKSkKICAgICAgICAgICAgICAgIGlmIGRlc3RfZGlyIGFuZCBkZXN0X2RpciBub3QgaW4gY3JlYXRlZF9kaXJzOgogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhkZXN0X2Rpcik6CiAgICAgICAgICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKGRlc3RfZGlyKQogICAgICAgICAgICAgICAgICAgIGNyZWF0ZWRfZGlycy5hZGQoZGVzdF9kaXIpCgogICAgICAgICAgICAgICAgd2l0aCBvcGVuKG9zLnBhdGguam9pbihvdXRwdXQsIG91dGZpbGUpLCAnd2InKSBhcyBmaWxlOgogICAgICAgICAgICAgICAgICAgIGZpbGUud3JpdGUoY29udGVudHMpCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQogICAgZWxpZiBhcmd1bWVudHMubGlzdDoKICAgICAgICAjIFByaW50IHRoZSBzb3J0ZWQgZmlsZSBsaXN0LgogICAgICAgIGZpbGVfbGlzdCA9IGFyY2hpdmUubGlzdCgpCiAgICAgICAgZmlsZV9saXN0LnNvcnQoKQogICAgICAgIGZvciBmaWxlIGluIGZpbGVfbGlzdDoKICAgICAgICAgICAgcHJpbnQoZmlsZSkKICAgIGVsc2U6CiAgICAgICAgcHJpbnQoJ05vIG9wZXJhdGlvbiBnaXZlbiA6KCcpCiAgICAgICAgcHJpbnQoJ1VzZSB7MH0gLS1oZWxwIGZvciB1c2FnZSBkZXRhaWxzLicuZm9ybWF0KHN5cy5hcmd2WzBdKSkK"
    )
)

call :pwsh_exp "!extm9.%LNG%!..." "%rpatool%"
if not exist "%rpatool%" (
    call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%rpatool%%RES%"
    goto :rpa_cleanup
) else (
    call :elog "%OK%"
)
:rpatool_ready

call :elog .
:: Unpack RPA
setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)
set "prevDir="
set "rpaPatterns="
for %%e in (!foundExts!) do set "rpaPatterns=!rpaPatterns! *.%%e"
for /R "game" %%f in (!rpaPatterns!) do (
    set "currDir=%%~dpf"
    set "rpafile=%%~f"
    set "rpasize=%%~zf"
    set "relativePath=%%f"
    set "relativePath=!relativePath:%WORKDIR%\game\=!"
    set "usealt=0"

    if "%LNG%" == "en" (
        set "extm18.en=RPA file %YEL%!relativePath!%RES% ignored."
        set "extm19.en=Error processing RPA file: %YEL%!relativePath!%RES%."
        set "extm20.en=RPA file unpacked: %YEL%!relativePath!%RES%"
        set "extm21.en=Deleting RPA file: %YEL%!relativePath!%RES%"
        set "extm22.en=Renaming RPA file %RES%%YEL%!relativePath!%RES% in %YEL%!relativePath!.org%RES%."
        set "extm24.en=Modified %YEL%!relativePath!%RES% RPA archive detected, using altrpatool.py to extract."
    ) else if "%LNG%" == "fr" (
        set "extm18.fr=fichier RPA %YEL%!relativePath!%RES% ignoré."
        set "extm19.fr=Erreur lors du traitement du fichier RPA : %YEL%!relativePath!%RES%."
        set "extm20.fr=Fichier RPA décompressé : %YEL%!relativePath!%RES%"
        set "extm21.fr=Suppression du fichier RPA : %YEL%!relativePath!%RES%"
        set "extm22.fr=Renommage du fichier RPA %RES%%YEL%!relativePath!%RES% en %YEL%!relativePath!.org%RES%."
        set "extm24.fr=Archive %YEL%!relativePath!%RES% RPA modifiée détectée, utilisation de altrpatool.py pour l'extraction."
    ) else if "%LNG%" == "es" (
        set "extm18.es=RPA archivo %YEL%!relativePath!%RES% ignorado."
        set "extm19.es=Error al procesar el archivo RPA: %YEL%!relativePath!%RES%."
        set "extm20.es=Archivo RPA descomprimido: %YEL%!relativePath!%RES%"
        set "extm21.es=Eliminando RPA archivo: %YEL%!relativePath!%RES%"
        set "extm22.es=Renombrando RPA archivo %RES%%YEL%!relativePath!%RES% a %YEL%!relativePath!.org%RES%."
        set "extm24.es=Archivo %YEL%!relativePath!%RES% RPA modificado detectado, usando altrpatool.py para extraer."
    ) else if "%LNG%" == "it" (
        set "extm18.it=RPA file %YEL%!relativePath!%RES% ignorato."
        set "extm19.it=Errore durante l'elaborazione del file RPA: %YEL%!relativePath!%RES%."
        set "extm20.it=File RPA decompresso: %YEL%!relativePath!%RES%"
        set "extm21.it=Eliminazione di RPA file: %YEL%!relativePath!%RES%"
        set "extm22.it=Rinominando RPA file %RES%%YEL%!relativePath!%RES% in %YEL%!relativePath!.org%RES%."
        set "extm24.it=Archivio %YEL%!relativePath!%RES% RPA modificato rilevato, utilizzando altrpatool.py per estrarre."
    ) else if "%LNG%" == "de" (
        set "extm18.de=RPA Datei %YEL%!relativePath!%RES% ignoriert."
        set "extm19.de=Fehler beim Verarbeiten der RPA: %YEL%!relativePath!%RES%."
        set "extm20.de=RPA-Datei entpackt: %YEL%!relativePath!%RES%"
        set "extm21.de=Löschen von RPA Datei: %YEL%!relativePath!%RES%"
        set "extm22.de=Umbenennen von RPA Datei %RES%%YEL%!relativePath!%RES% in %YEL%!relativePath!.org%RES%."
        set "extm24.de=Modifizierte %YEL%!relativePath!%RES% RPA-Archiv erkannt, Verwendung von altrpatool.py zum Extrahieren."
    ) else if "%LNG%" == "ru" (
        set "extm18.ru=RPA файл %YEL%!relativePath!%RES% проигнорирован."
        set "extm19.ru=Ошибка при обработке файла RPA: %YEL%!relativePath!%RES%."
        set "extm20.ru=Распакованный файл RPA: %YEL%!relativePath!%RES%"
        set "extm21.ru=Удаление RPA файл: %YEL%!relativePath!%RES%"
        set "extm22.ru=Переименование RPA файл %RES%%YEL%!relativePath!%RES% в %YEL%!relativePath!.org%RES%."
        set "extm24.ru=Обнаружен измененный архив %YEL%!relativePath!%RES% RPA, используется altrpatool.py для извлечения."
    ) else if "%LNG%" == "zh" (
        set "extm18.zh=RPA 文件 %YEL%!relativePath!%RES% 被忽略。"
        set "extm19.zh=處理 RPA 檔案時發生錯誤：%YEL%!relativePath!%RES%。"
        set "extm20.zh=RPA 文件已解包: %YEL%!relativePath!%RES%"
        set "extm21.zh=正在删除 RPA 文件: %YEL%!relativePath!%RES%"
        set "extm22.zh=正在将 RPA 文件 %RES%%YEL%!relativePath!%RES% 重命名为 %YEL%!relativePath!.org%RES%。"
        set "extm24.zh=检测到修改过的 %YEL%!relativePath!%RES% RPA 存档，使用 altrpatool.py 进行提取。"
    )

    if not "!prevDir!" == "!currDir!" (
        call :elog .
        call :elog "!MTITLE1.%LNG%! %YEL%!currDir!%RES%"
        set "prevDir=!currDir!"
    )

    if !OPTION! EQU 7 (
        set "usealt=1"
        call :elog .
        call :elog "!extm24.%LNG%!"
    ) else if !OPTION! EQU 3 (
        set "usealt=0"
    )
    if exist "!rpafile!" if /i not "%%~nxf" == "0x52_URM.rpa" if not "!relativePath!" == "saves\persistent" (
        if "!extract_all_rpa!" == "n" (
            call :elog .
            set "qmark=?"
            if "%LNG%" == "fr" set "qmark= ?"
            echo !extm16.%LNG%! !relativePath! - !rpasize! !UNIT.%LNG%!!qmark! >> "%UNRENLOG%"
            call :choiceEx "!extm16.%LNG%! %YEL%!relativePath!%RES% - %YEL%!rpasize!%RES% !UNIT.%LNG%!!qmark! !ENTERYN.%LNG%! " "OSJYN" "N" "%CTIME%" "-rawMsg"
            if errorlevel 5 (
                call :elog "%SKIP%" "!extm18.%LNG%!%RES%"
            ) else (
                set "elevel=0"
                if !usealt! EQU 0 (
                    if "!_use_fast_rpatool!" == "1" (
                        echo "!PYTHONSYST!" !PYOPTS! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" >> "%UNRENLOG%"
                        "!PYTHONSYST!" !PYOPTS! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" %DEBUGREDIR%
                    ) else (
                        echo "!PYTHONGAME!" !PYNOASSERT! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" >> "%UNRENLOG%"
                        "!PYTHONGAME!" !PYNOASSERT! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" %DEBUGREDIR%
                    )
                    set "elevel=!errorlevel!"
                    if !OPTION! NEQ 3 if !elevel! EQU 2 (
                        set "usealt=1"
                        call :elog .
                        call :elog "!extm24.%LNG%!"
                        call :ensure_altrpatool
                    )
                )
                if !usealt! EQU 1 (
                    echo "!PYTHONGAME!" !PYNOASSERT! "!altrpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" >> "%UNRENLOG%"
                    "!PYTHONGAME!" !PYNOASSERT! "!altrpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" %DEBUGREDIR%
                    set "elevel=!errorlevel!"
                )
                if !elevel! NEQ 0 (
                    call :elog "%NOK%" "!extm19.%LNG%! %YEL%!LOGCHK.%LNG%!%RES%"
                ) else (
                    call :elog "%OK%" "!extm20.%LNG%!%RES%"
                    if "!delrpa!" == "y" (
                        call :elog -n "%EMPTY%" "!extm21.%LNG%!%RES%"
                        echo del /f /q "!rpafile!" >> "%UNRENLOG%"
                        del /f /q "!rpafile!" %DEBUGREDIR%
                        call :elog "%OK%"
                    ) else (
                        if not exist "!rpafile!.org" (
                            if %NOBACKUP% EQU 0 (
                                call :elog -n "%EMPTY%" "!extm22.%LNG%!%RES%"
                                echo move /y "!rpafile!" "!rpafile!.org" >> "%UNRENLOG%"
                                move /y "!rpafile!" "!rpafile!.org" %DEBUGREDIR%
                                if !errorlevel! NEQ 0 (
                                    call :elog "%NOK%" "%YEL%!LOGCHK.%LNG%!%RES%"
                                ) else (
                                    call :elog "%OK%"
                                )
                            )
                        )
                    )
                )
            )
        ) else (
            call :elog .
            call :elog -n "%EMPTY%" "!extm16.%LNG%! %YEL%!relativePath!%RES% - %YEL%!rpasize!%RES% !UNIT.%LNG%!"
            set "elevel=0"
            if !usealt! EQU 0 (
                if "!_use_fast_rpatool!" == "1" (
                    echo "!PYTHONSYST!" !PYOPTS! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" >> "%UNRENLOG%"
                    "!PYTHONSYST!" !PYOPTS! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" %DEBUGREDIR%
                ) else (
                    echo "!PYTHONGAME!" !PYNOASSERT! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" >> "%UNRENLOG%"
                    "!PYTHONGAME!" !PYNOASSERT! "!rpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" %DEBUGREDIR%
                )
                set "elevel=!errorlevel!"
                if !OPTION! NEQ 3 if !elevel! EQU 2 (
                    set "usealt=1"
                    call :elog "%SKIP%"
                    call :elog "!extm24.%LNG%!"
                    call :ensure_altrpatool
                    call :elog -n "%EMPTY%" "!extm16.%LNG%! %YEL%!relativePath!%RES% - %YEL%!rpasize!%RES% !UNIT.%LNG%!"
                )
            )
            if !usealt! EQU 1 (
                echo "!PYTHONGAME!" !PYNOASSERT! "!altrpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" >> "%UNRENLOG%"
                "!PYTHONGAME!" !PYNOASSERT! "!altrpatool!" -o "!EXTRACTDIR!" -x "!rpafile!" %DEBUGREDIR%
                set "elevel=!errorlevel!"
            )
            if !elevel! NEQ 0 (
                call :elog "%NOK%" "%YEL%!LOGCHK.%LNG%!%RES%"
            ) else (
                call :elog "%OK%"
                if "!delrpa!" == "y" (
                    call :elog -n "%EMPTY%" "!extm21.%LNG%!%RES%"
                    echo del /f /q "!rpafile!" >> "%UNRENLOG%"
                    del /f /q "!rpafile!" %DEBUGREDIR%
                    call :elog "%OK%"
                ) else (
                    if not exist "!rpafile!.org" (
                        call :elog -n "%EMPTY%" "!extm22.%LNG%!%RES%"
                        echo move /y "!rpafile!" "!rpafile!.org" >> "%UNRENLOG%"
                        move /y "!rpafile!" "!rpafile!.org" %DEBUGREDIR%
                        if !errorlevel! NEQ 0 (
                            call :elog "%NOK%" "%YEL%!LOGCHK.%LNG%!%RES%"
                        ) else (
                            call :elog "%OK%"
                        )
                    )
                )
            )
        )
    )
)

:: Clean up
:rpa_cleanup
call :elog .
call :elog -n "%EMPTY%" "!CLEANUP.%LNG%!..."

set "error=0"
if not "%rpatool%" == "" if exist "%rpatool%" (
    echo del /f /q "%rpatool%" >> "%UNRENLOG%"
    del /f /q "%rpatool%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if not "%altrpatool%" == "" if exist "%altrpatool%" (
    echo del /f /q "%altrpatool%" >> "%UNRENLOG%"
    del /f /q "%altrpatool%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if exist "%WORKDIR%\__pycache__" (
    echo rmdir /q /s "%WORKDIR%\__pycache__" >> "%UNRENLOG%"
    rmdir /q /s "%WORKDIR%\__pycache__" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if not "%detect_archive%" == "" if exist "%detect_archive%" (
    echo del /f /q "%detect_archive%" >> "%UNRENLOG%"
    del /f /q "%detect_archive%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if not "%detect_rpa_ext%" == "" if exist "%detect_rpa_ext%" (
    echo del /f /q "%detect_rpa_ext%" >> "%UNRENLOG%"
    del /f /q "%detect_rpa_ext%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)

if !error! NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
) else (
    call :elog "%OK%"
)

if "%OPTION%" == "5" call :decompile
if "%OPTION%" == "6" call :decompile
goto :eof

:ensure_altrpatool
if exist "%altrpatool%" goto :eof
>"%altrpatool%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIE1hZGUgYnkgKFNNKSBha2EgSm9lTHVybWVsIEAgZjk1em9uZS50bw0KIyBUaGlzIHNjcmlwdCBpcyBsaWNlbnNlZCB1bmRlciBHTlUgR1BMIHYzIC0gc2VlIExJQ0VOU0UgZm9yIGRldGFpbHMNCiMNCiMgQ29tcGF0aWJsZSB3aXRoIFB5dGhvbiAyLjcgYW5kIFB5dGhvbiAzLnguDQojDQojIERlZmF1bHQgYmVoYXZpb3I6IGV4dHJhY3QgcmVndWxhciBSZW4nUHkgYXJjaGl2ZXMgKC5ycGEpLg0KIyBPcHRpb25hbCBmZWF0dXJlcywgb25seSB1c2VkIHdoZW4gdGhlIGNvcnJlc3BvbmRpbmcgZGF0YSBpcyBlbmNvdW50ZXJlZDoNCiMgICAtIC5qYXMgYXJjaGl2ZXMgICAgICAgICAgICAtPiBKQVNBcmNoaXZlSGFuZGxlckxvY2FsDQojICAgLSAiSUwiLWVuY3J5cHRlZCBmaWxlcyAgICAgLT4gZGV0ZWN0ZWQgdGhyb3VnaCB0aGVpciBtYWdpYyBoZWFkZXIgYW5kDQojICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZGVjcnlwdGVkIGxpa2UgdGhlIGdhbWUncyBsb2FkZXIgaG9vayBkb2VzDQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCmltcG9ydCBzeXMNCmltcG9ydCBvcw0KaW1wb3J0IGFyZ3BhcnNlDQppbXBvcnQgaGFzaGxpYg0KaW1wb3J0IHBpY2tsZQ0KaW1wb3J0IHpsaWINCmltcG9ydCBzdHJ1Y3QNCmltcG9ydCBiaW5hc2NpaQ0KaW1wb3J0IHVuaWNvZGVkYXRhDQoNCnN5cy5wYXRoLmFwcGVuZCgnLi4nKQ0KdHJ5Og0KICAgIGltcG9ydCBtYWluICAjIG5vcWE6IEY0MDENCmV4Y2VwdDoNCiAgICBwYXNzDQoNCmltcG9ydCByZW5weS5vYmplY3QgICMgbm9xYTogRjQwMQ0KIyBSZWNlbnQgUmVuJ1B5ICg4LjQrKTogcmVucHkvY29uZmlnLnB5IHJlZmVyZW5jZXMgcmVucHkuZXJyb3IgaW4gYSB0eXBlDQojIGFubm90YXRpb24sIHNvIGl0IG11c3QgYmUgaW1wb3J0ZWQgYmVmb3JlIHJlbnB5LmNvbmZpZy4gTWlzc2luZyBvbiBvbGRlciB2ZXJzaW9ucy4NCnRyeToNCiAgICBpbXBvcnQgcmVucHkuZXJyb3IgICMgbm9xYTogRjQwMQ0KZXhjZXB0IEltcG9ydEVycm9yOg0KICAgIHBhc3MNCmltcG9ydCByZW5weS5jb25maWcNCmltcG9ydCByZW5weS5sb2FkZXINCnRyeToNCiAgICBpbXBvcnQgcmVucHkudXRpbCAgIyBub3FhOiBGNDAxDQpleGNlcHQ6DQogICAgcGFzcw0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIFB5dGhvbiAyIC8gMyBoZWxwZXJzDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KDQpfVEVYVCA9IHR5cGUodScnKQ0KDQoNCmRlZiBfdG9fYnl0ZXMocyk6DQogICAgaWYgaXNpbnN0YW5jZShzLCBieXRlcyk6DQogICAgICAgIHJldHVybiBzDQogICAgcmV0dXJuIHMuZW5jb2RlKCd1dGYtOCcsICdyZXBsYWNlJykNCg0KDQpfQ1JFQVRFRF9ESVJTID0gc2V0KCkNCg0KDQpkZWYgX21ha2VkaXJzKHBhdGgpOg0KICAgIGlmIG5vdCBwYXRoIG9yIHBhdGggaW4gX0NSRUFURURfRElSUzoNCiAgICAgICAgcmV0dXJuDQogICAgaWYgbm90IG9zLnBhdGguaXNkaXIocGF0aCk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIG9zLm1ha2VkaXJzKHBhdGgpDQogICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgaWYgbm90IG9zLnBhdGguaXNkaXIocGF0aCk6DQogICAgICAgICAgICAgICAgcmFpc2UNCiAgICBfQ1JFQVRFRF9ESVJTLmFkZChwYXRoKQ0KDQoNCmRlZiBfc2FmZV9qb2luKGJhc2UsIG5hbWUpOg0KICAgICIiIkpvaW4gcGF0aHMsIHJlZnVzaW5nIG5hbWVzIHRoYXQgd291bGQgZXNjYXBlIHRoZSBvdXRwdXQgZGlyZWN0b3J5LiIiIg0KICAgIG5hbWUgPSBuYW1lLnJlcGxhY2UoJ1xcJywgJy8nKQ0KICAgIHBhcnRzID0gW3AgZm9yIHAgaW4gbmFtZS5zcGxpdCgnLycpIGlmIHAgbm90IGluICgnJywgJy4nKV0NCiAgICBpZiBub3QgcGFydHMgb3IgJy4uJyBpbiBwYXJ0czoNCiAgICAgICAgcmV0dXJuIE5vbmUNCiAgICByZXR1cm4gb3MucGF0aC5qb2luKGJhc2UsICpwYXJ0cykNCg0KDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KIyBTSEFLRS0yNTY6IGhhc2hsaWIgd2hlbiBhdmFpbGFibGUgKFB5dGhvbiAzLjYrKSwgb3RoZXJ3aXNlIGEgcHVyZSBQeXRob24NCiMgaW1wbGVtZW50YXRpb24gKG5lZWRlZCBmb3IgUHl0aG9uIDIuNykuIFNsb3dlciwgYnV0IGdpdmVzIGlkZW50aWNhbCBvdXRwdXQuDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KDQpfTTY0ID0gMHhGRkZGRkZGRkZGRkZGRkZGDQoNCl9LRUNDQUtfUkMgPSBbDQogICAgMHgwMDAwMDAwMDAwMDAwMDAxLCAweDAwMDAwMDAwMDAwMDgwODIsIDB4ODAwMDAwMDAwMDAwODA4QSwNCiAgICAweDgwMDAwMDAwODAwMDgwMDAsIDB4MDAwMDAwMDAwMDAwODA4QiwgMHgwMDAwMDAwMDgwMDAwMDAxLA0KICAgIDB4ODAwMDAwMDA4MDAwODA4MSwgMHg4MDAwMDAwMDAwMDA4MDA5LCAweDAwMDAwMDAwMDAwMDAwOEEsDQogICAgMHgwMDAwMDAwMDAwMDAwMDg4LCAweDAwMDAwMDAwODAwMDgwMDksIDB4MDAwMDAwMDA4MDAwMDAwQSwNCiAgICAweDAwMDAwMDAwODAwMDgwOEIsIDB4ODAwMDAwMDAwMDAwMDA4QiwgMHg4MDAwMDAwMDAwMDA4MDg5LA0KICAgIDB4ODAwMDAwMDAwMDAwODAwMywgMHg4MDAwMDAwMDAwMDA4MDAyLCAweDgwMDAwMDAwMDAwMDAwODAsDQogICAgMHgwMDAwMDAwMDAwMDA4MDBBLCAweDgwMDAwMDAwODAwMDAwMEEsIDB4ODAwMDAwMDA4MDAwODA4MSwNCiAgICAweDgwMDAwMDAwMDAwMDgwODAsIDB4MDAwMDAwMDA4MDAwMDAwMSwgMHg4MDAwMDAwMDgwMDA4MDA4LA0KXQ0KDQpfS0VDQ0FLX1JPVCA9IFsNCiAgICBbMCwgMzYsIDMsIDQxLCAxOF0sDQogICAgWzEsIDQ0LCAxMCwgNDUsIDJdLA0KICAgIFs2MiwgNiwgNDMsIDE1LCA2MV0sDQogICAgWzI4LCA1NSwgMjUsIDIxLCA1Nl0sDQogICAgWzI3LCAyMCwgMzksIDgsIDE0XSwNCl0NCg0KDQpkZWYgX3JvbDY0KGEsIG4pOg0KICAgIG4gJT0gNjQNCiAgICBpZiBuID09IDA6DQogICAgICAgIHJldHVybiBhDQogICAgcmV0dXJuICgoYSA8PCBuKSB8IChhID4+ICg2NCAtIG4pKSkgJiBfTTY0DQoNCg0KZGVmIF9rZWNjYWtfZihsYW5lcyk6DQogICAgZm9yIHJuZCBpbiByYW5nZSgyNCk6DQogICAgICAgICMgdGhldGENCiAgICAgICAgYyA9IFtsYW5lc1t4XSBeIGxhbmVzW3ggKyA1XSBeIGxhbmVzW3ggKyAxMF0gXiBsYW5lc1t4ICsgMTVdIF4gbGFuZXNbeCArIDIwXQ0KICAgICAgICAgICAgIGZvciB4IGluIHJhbmdlKDUpXQ0KICAgICAgICBkID0gW2NbKHggLSAxKSAlIDVdIF4gX3JvbDY0KGNbKHggKyAxKSAlIDVdLCAxKSBmb3IgeCBpbiByYW5nZSg1KV0NCiAgICAgICAgbGFuZXMgPSBbbGFuZXNbaV0gXiBkW2kgJSA1XSBmb3IgaSBpbiByYW5nZSgyNSldDQogICAgICAgICMgcmhvICsgcGkNCiAgICAgICAgYiA9IFswXSAqIDI1DQogICAgICAgIGZvciB4IGluIHJhbmdlKDUpOg0KICAgICAgICAgICAgZm9yIHkgaW4gcmFuZ2UoNSk6DQogICAgICAgICAgICAgICAgYlt5ICsgNSAqICgoMiAqIHggKyAzICogeSkgJSA1KV0gPSBfcm9sNjQobGFuZXNbeCArIDUgKiB5XSwNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBfS0VDQ0FLX1JPVFt4XVt5XSkNCiAgICAgICAgIyBjaGkNCiAgICAgICAgbGFuZXMgPSBbYlt4ICsgNSAqIHldIF4gKCh+YlsoeCArIDEpICUgNSArIDUgKiB5XSkgJiBiWyh4ICsgMikgJSA1ICsgNSAqIHldKQ0KICAgICAgICAgICAgICAgICBmb3IgeSBpbiByYW5nZSg1KSBmb3IgeCBpbiByYW5nZSg1KV0NCiAgICAgICAgIyBpb3RhDQogICAgICAgIGxhbmVzWzBdIF49IF9LRUNDQUtfUkNbcm5kXQ0KICAgIHJldHVybiBsYW5lcw0KDQoNCmRlZiBfc2hha2UyNTZfcHVyZShkYXRhLCBuKToNCiAgICByYXRlID0gMTM2DQogICAgYnVmID0gYnl0ZWFycmF5KGRhdGEpDQogICAgYnVmLmFwcGVuZCgweDFGKQ0KICAgIHdoaWxlIGxlbihidWYpICUgcmF0ZToNCiAgICAgICAgYnVmLmFwcGVuZCgwKQ0KICAgIGJ1ZlstMV0gfD0gMHg4MA0KDQogICAgbGFuZXMgPSBbMF0gKiAyNQ0KICAgIGZvciBvZmYgaW4gcmFuZ2UoMCwgbGVuKGJ1ZiksIHJhdGUpOg0KICAgICAgICBibG9jayA9IHN0cnVjdC51bnBhY2soJzwxN1EnLCBieXRlcyhidWZbb2ZmOm9mZiArIHJhdGVdKSkNCiAgICAgICAgZm9yIGkgaW4gcmFuZ2UoMTcpOg0KICAgICAgICAgICAgbGFuZXNbaV0gXj0gYmxvY2tbaV0NCiAgICAgICAgbGFuZXMgPSBfa2VjY2FrX2YobGFuZXMpDQoNCiAgICBvdXQgPSBieXRlYXJyYXkoKQ0KICAgIHdoaWxlIFRydWU6DQogICAgICAgIG91dCArPSBzdHJ1Y3QucGFjaygnPDE3UScsICpsYW5lc1s6MTddKQ0KICAgICAgICBpZiBsZW4ob3V0KSA+PSBuOg0KICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgbGFuZXMgPSBfa2VjY2FrX2YobGFuZXMpDQogICAgcmV0dXJuIGJ5dGVzKG91dFs6bl0pDQoNCg0KZGVmIF9zaGFrZTI1NihkYXRhLCBuKToNCiAgICBpZiBoYXNhdHRyKGhhc2hsaWIsICdzaGFrZV8yNTYnKToNCiAgICAgICAgcmV0dXJuIGhhc2hsaWIuc2hha2VfMjU2KGRhdGEpLmRpZ2VzdChuKQ0KICAgIHJldHVybiBfc2hha2UyNTZfcHVyZShkYXRhLCBuKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojICJJTCIgZW5jcnlwdGlvbiAob3B0aW9uYWw6IG9ubHkgYXBwbGllZCB3aGVuIHRoZSBtYWdpYyBoZWFkZXIgaXMgcHJlc2VudCkNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCl9LRCA9IFsweDEzLCAweDE2LCAweDA1LCAweDBBLCAweDA4LCAweDE1LCAweDBFLCAweDFGLA0KICAgICAgIDB4MTksIDB4MEUsIDB4MDUsIDB4NjgsIDB4NkEsIDB4NjgsIDB4NkYsIDB4MDUsIDB4MkMsIDB4NjhdDQpfU0sgPSBieXRlcyhieXRlYXJyYXkoYiBeIDB4NUEgZm9yIGIgaW4gX0tEKSkNCg0KX01IID0gYidceDAwXHg0OVx4NENceDAxJw0KX01ITCA9IGxlbihfTUgpDQoNCg0KZGVmIF9rcyhmaWxlbmFtZSwgbik6DQogICAgIiIiS2V5c3RyZWFtIGZvciBhIGZpbGU6IFNIQUtFLTI1NihzZWNyZXQgKyBmaWxlIG5hbWUpLiIiIg0KICAgIHJldHVybiBfc2hha2UyNTYoX1NLICsgX3RvX2J5dGVzKGZpbGVuYW1lKSwgbikNCg0KDQpkZWYgX3hvcihhLCBiKToNCiAgICAiIiJYT1IgdHdvIGJ5dGUgc3RyaW5ncyBvZiBlcXVhbCBsZW5ndGggKGZhc3QsIHdvcmtzIG9uIFB5dGhvbiAyIGFuZCAzKS4iIiINCiAgICBuID0gbGVuKGEpDQogICAgaWYgbiA9PSAwOg0KICAgICAgICByZXR1cm4gYicnDQogICAgdmFsID0gaW50KGJpbmFzY2lpLmhleGxpZnkoYSksIDE2KSBeIGludChiaW5hc2NpaS5oZXhsaWZ5KGIpLCAxNikNCiAgICByZXR1cm4gYmluYXNjaWkudW5oZXhs"
    <nul set /p="aWZ5KCclMCp4JyAlICgyICogbiwgdmFsKSkNCg0KDQpkZWYgaXNfaWxfZW5jcnlwdGVkKGRhdGEpOg0KICAgIHJldHVybiBib29sKGRhdGEpIGFuZCBsZW4oZGF0YSkgPiBfTUhMIGFuZCBkYXRhWzpfTUhMXSA9PSBfTUgNCg0KDQpkZWYgX3NpZ19jaGVjayhleHQsIGhlYWQpOg0KICAgICIiIkNoZWNrIHRoZSBmaWxlIHNpZ25hdHVyZSBmb3IgYW4gZXh0ZW5zaW9uLg0KDQogICAgUmV0dXJucyBUcnVlL0ZhbHNlIHdoZW4gdGhlIHNpZ25hdHVyZSBmb3IgYGV4dGAgaXMga25vd24sIE5vbmUgb3RoZXJ3aXNlLg0KICAgICIiIg0KICAgIGlmIGV4dCA9PSAnLnBuZyc6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidceDg5UE5HJykNCiAgICBpZiBleHQgaW4gKCcuanBnJywgJy5qcGVnJywgJy5qcGUnKToNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ1x4ZmZceGQ4XHhmZicpDQogICAgaWYgZXh0ID09ICcuZ2lmJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0dJRjgnKQ0KICAgIGlmIGV4dCA9PSAnLmJtcCc6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidCTScpDQogICAgaWYgZXh0ID09ICcud2VicCc6DQogICAgICAgIHJldHVybiBoZWFkWzo0XSA9PSBiJ1JJRkYnIGFuZCBoZWFkWzg6MTJdID09IGInV0VCUCcNCiAgICBpZiBleHQgPT0gJy53YXYnOg0KICAgICAgICByZXR1cm4gaGVhZFs6NF0gPT0gYidSSUZGJyBhbmQgaGVhZFs4OjEyXSA9PSBiJ1dBVkUnDQogICAgaWYgZXh0IGluICgnLm9nZycsICcub2dhJywgJy5vZ3YnLCAnLm9wdXMnKToNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ09nZ1MnKQ0KICAgIGlmIGV4dCA9PSAnLmZsYWMnOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInZkxhQycpDQogICAgaWYgZXh0ID09ICcubXAzJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0lEMycpIG9yICgNCiAgICAgICAgICAgIGxlbihoZWFkKSA+IDEgYW5kIGJ5dGVhcnJheShoZWFkWzoyXSlbMF0gPT0gMHhGRg0KICAgICAgICAgICAgYW5kIChieXRlYXJyYXkoaGVhZFs6Ml0pWzFdICYgMHhFMCkgPT0gMHhFMCkNCiAgICBpZiBleHQgaW4gKCcud2VibScsICcubWt2Jyk6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidceDFhXHg0NVx4ZGZceGEzJykNCiAgICBpZiBleHQgaW4gKCcubXA0JywgJy5tNGEnLCAnLm00dicsICcuYXZpZicpOg0KICAgICAgICByZXR1cm4gaGVhZFs0OjhdID09IGInZnR5cCcNCiAgICBpZiBleHQgPT0gJy50dGYnOg0KICAgICAgICByZXR1cm4gaGVhZFs6NF0gaW4gKGInXHgwMFx4MDFceDAwXHgwMCcsIGIndHJ1ZScsIGIndHRjZicpDQogICAgaWYgZXh0ID09ICcub3RmJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ09UVE8nKQ0KICAgIHJldHVybiBOb25lDQoNCg0KX1NOSUZGX0VYVFMgPSAoJy5wbmcnLCAnLmpwZycsICcuZ2lmJywgJy53ZWJwJywgJy53YXYnLCAnLm9nZycsICcuZmxhYycsDQogICAgICAgICAgICAgICAnLm1wMycsICcud2VibScsICcubXA0JywgJy50dGYnLCAnLm90ZicsICcuYm1wJykNCg0KDQpkZWYgX3NuaWZmX2FueShoZWFkKToNCiAgICAiIiJUcnVlIGlmIHRoZSBkYXRhIGxvb2tzIGxpa2UgYW55IGtub3duIGZvcm1hdCwgd2hhdGV2ZXIgdGhlIGV4dGVuc2lvbi4iIiINCiAgICBmb3IgZXh0IGluIF9TTklGRl9FWFRTOg0KICAgICAgICBpZiBfc2lnX2NoZWNrKGV4dCwgaGVhZCk6DQogICAgICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgIHJldHVybiBGYWxzZQ0KDQoNCmRlZiBfbmFtZV92YXJpYW50cyhmaWxlbmFtZSk6DQogICAgIiIiQ2FuZGlkYXRlIGtleSBuYW1lczogdGhlIGdhbWUgbWF5IHJlcXVlc3QgYSBuYW1lIHRoYXQgZGlmZmVycyBmcm9tIHRoZSBpbmRleC4iIiINCiAgICBvdXQgPSBbXQ0KDQogICAgZGVmIGFkZChuKToNCiAgICAgICAgaWYgbiBub3QgaW4gb3V0Og0KICAgICAgICAgICAgb3V0LmFwcGVuZChuKQ0KDQogICAgYWRkKGZpbGVuYW1lKQ0KICAgIG4gPSBmaWxlbmFtZS5yZXBsYWNlKCdcXCcsICcvJykNCiAgICBhZGQobikNCiAgICBpZiBuLnN0YXJ0c3dpdGgoJ2dhbWUvJyk6DQogICAgICAgIGFkZChuWzU6XSkNCiAgICBlbHNlOg0KICAgICAgICBhZGQoJ2dhbWUvJyArIG4pDQogICAgYWRkKG4ubG93ZXIoKSkNCiAgICBhZGQobi5zcGxpdCgnLycpWy0xXSkNCiAgICBpZiBpc2luc3RhbmNlKG4sIF9URVhUKToNCiAgICAgICAgYWRkKHVuaWNvZGVkYXRhLm5vcm1hbGl6ZSgnTkZDJywgbikpDQogICAgICAgIGFkZCh1bmljb2RlZGF0YS5ub3JtYWxpemUoJ05GRCcsIG4pKQ0KICAgIHJldHVybiBvdXQNCg0KDQpkZWYgZGVjcnlwdF9pbF9jaGVja2VkKGZpbGVuYW1lLCBkYXRhKToNCiAgICAiIiJEZWNyeXB0IElMIGRhdGEgKG1hZ2ljIGhlYWRlciBpbmNsdWRlZCkgYW5kIHZlcmlmeSB0aGUgcmVzdWx0Lg0KDQogICAgUmV0dXJucyAoY29udGVudCwgc3RhdHVzKSB3aGVyZSBzdGF0dXMgaXM6DQogICAgICAnb2snICAgICAgICAgICB0aGUgZGVjcnlwdGVkIGRhdGEgaGFzIGEgdmFsaWQgZmlsZSBzaWduYXR1cmUNCiAgICAgICd1bnZlcmlmaWVkJyAgIG5vIGtub3duIHNpZ25hdHVyZSBmb3IgdGhpcyBleHRlbnNpb24gKGZpbGUgbmFtZSB1c2VkIGFzIGtleSkNCiAgICAgICd1bnJlY29nbml6ZWQnIG5vIGtleSBuYW1lIHByb2R1Y2VkIGEgcmVjb2duaXphYmxlIGZpbGUNCiAgICAiIiINCiAgICBwYXlsb2FkID0gZGF0YVtfTUhMOl0NCiAgICBleHQgPSBvcy5wYXRoLnNwbGl0ZXh0KGZpbGVuYW1lKVsxXS5sb3dlcigpDQogICAgaGVhZF9sZW4gPSBtaW4oMTYsIGxlbihwYXlsb2FkKSkNCg0KICAgIGlmIF9zaWdfY2hlY2soZXh0LCBiJycpIGlzIE5vbmU6DQogICAgICAgICMgTm8ga25vd24gc2lnbmF0dXJlIGZvciB0aGlzIGV4dGVuc2lvbjogbm90aGluZyB0byB2ZXJpZnkgYWdhaW5zdC4NCiAgICAgICAgcmV0dXJuIF94b3IocGF5bG9hZCwgX2tzKGZpbGVuYW1lLCBsZW4ocGF5bG9hZCkpKSwgJ3VudmVyaWZpZWQnDQoNCiAgICBoZWFkID0gcGF5bG9hZFs6aGVhZF9sZW5dDQogICAgZm9yIGNhbmQgaW4gX25hbWVfdmFyaWFudHMoZmlsZW5hbWUpOg0KICAgICAgICAjIFNIQUtFIGlzIGEgc3RyZWFtOiBkaWdlc3QoMTYpIGlzIHRoZSBiZWdpbm5pbmcgb2YgZGlnZXN0KG4pLg0KICAgICAgICBpZiBfc2lnX2NoZWNrKGV4dCwgX3hvcihoZWFkLCBfa3MoY2FuZCwgaGVhZF9sZW4pKSk6DQogICAgICAgICAgICByZXR1cm4gX3hvcihwYXlsb2FkLCBfa3MoY2FuZCwgbGVuKHBheWxvYWQpKSksICdvaycNCg0KICAgICMgTm8gbmFtZSBtYXRjaGVzIHRoZSBleHRlbnNpb246IHRoZSBjb250ZW50IG1heSBzaW1wbHkgYmUgYW5vdGhlciBmb3JtYXQNCiAgICAjIHRoYW4gaXRzIGV4dGVuc2lvbiBzYXlzIChlLmcuIGFuIE1QMyBuYW1lZCAub2dnKS4gQWNjZXB0IGFueSBrbm93biBmb3JtYXQuDQogICAgaWYgX3NuaWZmX2FueShfeG9yKGhlYWQsIF9rcyhmaWxlbmFtZSwgaGVhZF9sZW4pKSk6DQogICAgICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhmaWxlbmFtZSwgbGVuKHBheWxvYWQpKSksICdvaycNCg0KICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhmaWxlbmFtZSwgbGVuKHBheWxvYWQpKSksICd1bnJlY29nbml6ZWQnDQoNCg0KY2xhc3MgSUxTdGF0cyhvYmplY3QpOg0KICAgICIiIkNvbGxlY3RzIHRoZSByZXN1bHRzIG9mIElMIGRlY3J5cHRpb24gYW5kIHByaW50cyBhIHNob3J0IHJlcG9ydC4iIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCB1bnJlY29nbml6ZWRfd3JpdHRlbj1UcnVlKToNCiAgICAgICAgc2VsZi51bnJlY29nbml6ZWRfd3JpdHRlbiA9IHVucmVjb2duaXplZF93cml0dGVuDQogICAgICAgIHNlbGYub2sgPSAwDQogICAgICAgIHNlbGYudW52ZXJpZmllZCA9IDANCiAgICAgICAgc2VsZi51bnJlY29nbml6ZWQgPSBbXQ0KDQogICAgZGVmIGFkZChzZWxmLCBmaWxlbmFtZSwgc3RhdHVzKToNCiAgICAgICAgaWYgc3RhdHVzID09ICdvayc6DQogICAgICAgICAgICBzZWxmLm9rICs9IDENCiAgICAgICAgZWxpZiBzdGF0dXMgPT0gJ3VudmVyaWZpZWQnOg0KICAgICAgICAgICAgc2VsZi51bnZlcmlmaWVkICs9IDENCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHNlbGYudW5yZWNvZ25pemVkLmFwcGVuZChmaWxlbmFtZSkNCg0KICAgIGRlZiB0b3RhbChzZWxmKToNCiAgICAgICAgcmV0dXJuIHNlbGYub2sgKyBzZWxmLnVudmVyaWZpZWQgKyBsZW4oc2VsZi51bnJlY29nbml6ZWQpDQoNCiAgICBkZWYgcmVwb3J0KHNlbGYpOg0KICAgICAgICBpZiBub3Qgc2VsZi50b3RhbCgpOg0KICAgICAgICAgICAgcmV0dXJuDQogICAgICAgIHByaW50KCcgIElMOiAlZCBmaWxlKHMpIGRlY3J5cHRlZCAoJWQgdmVyaWZpZWQsICVkIHVudmVyaWZpZWQsICVkIHVucmVjb2duaXplZCknDQogICAgICAgICAgICAgICUgKHNlbGYudG90YWwoKSwgc2VsZi5vaywgc2VsZi51bnZlcmlmaWVkLCBsZW4oc2VsZi51bnJlY29nbml6ZWQpKSkNCiAgICAgICAgbm90ZSA9ICd3cml0dGVuJyBpZiBzZWxmLnVucmVjb2duaXplZF93cml0dGVuIGVsc2UgJ2xlZnQgdW50b3VjaGVkJw0KICAgICAgICBmb3IgbmFtZSBpbiBzZWxmLnVucmVjb2duaXplZFs6MTBdOg0KICAgICAgICAgICAgcHJpbnQoJyAgWyFdIFVucmVjb2duaXplZCBzaWduYXR1cmUgKCVzKTogJXMnICUgKG5vdGUsIG5hbWUpKQ0KICAgICAgICBpZiBsZW4oc2VsZi51bnJlY29nbml6ZWQpID4gMTA6DQogICAgICAgICAgICBwcmludCgnICBbIV0gLi4uIGFuZCAlZCBtb3JlJyAlIChsZW4oc2VsZi51bnJlY29nbml6ZWQpIC0gMTApKQ0KICAgICAgICBpZiBub3QgaGFzYXR0cihoYXNobGliLCAnc2hha2VfMjU2Jyk6DQogICAgICAgICAgICBwcmludCgnICAocHVyZSBQeXRob24gU0hBS0UtMjU2IGluIHVzZTogc2xvd2VyIHRoYW4gaGFzaGxpYiknKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIEFyY2hpdmUgaGFuZGxlcnMNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCmNsYXNzIEpBU0FyY2hpdmVIYW5kbGVyTG9jYWwob2JqZWN0KToNCiAgICAiIiINCiAgICBTdGFuZGFsb25lIEpBUyBIYW5kbGVyICh3aXRob3V0IFJlbidQeSkNCiAgICAiIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlX3BhdGgpOg0KICAgICAgICBzZWxmLmZpbGUgPSBzdHIoZmlsZV9wYXRoKQ0KICAgICAgICBzZWxmLmluZGV4ID0ge30NCiAgICAgICAgc2VsZi5fbG9hZF9pbmRleCgpDQoNCiAgICBkZWYgX2RlY29kZV9oZWFkZXIoc2VsZiwgaGVhZGVyKToNCiAgICAgICAgIyBUaGUgZGV2IGFsd2F5cyByZXR1cm5zIHRoaXMgc3RyaW5nLCBzbyB3ZSBjYW4gdXNlIGl0IHRvIGZpbmQgdGhlIG9mZnNldHMgYW5kIGtleQ0KICAgICAgICByZXR1cm4gImRhbnN0b25jdWxsYWJhbGF5ZXR0ZSINCg0KICAgIEBzdGF0aWNtZXRob2QNCiAgICBkZWYgX2xvYWRzKHJhdyk6DQogICAgICAgIGlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPj0gMzoNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICByZXR1cm4gcGlja2xl"
    <nul set /p="LmxvYWRzKHJhdywgZW5jb2Rpbmc9InV0Zi04IikNCiAgICAgICAgICAgIGV4Y2VwdCBVbmljb2RlRGVjb2RlRXJyb3I6DQogICAgICAgICAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhyYXcsIGVuY29kaW5nPSJsYXRpbjEiKQ0KICAgICAgICByZXR1cm4gcGlja2xlLmxvYWRzKHJhdykNCg0KICAgIGRlZiBfbG9hZF9pbmRleChzZWxmKToNCiAgICAgICAgd2l0aCBvcGVuKHNlbGYuZmlsZSwgInJiIikgYXMgZjoNCiAgICAgICAgICAgIGhlYWRlciA9IGYucmVhZCg0MCkNCg0KICAgICAgICAgICAgIyAxKSBkZWNvZGUoKSAtPiByZXR1cm5zIGEgZml4ZWQgc3RyaW5nDQogICAgICAgICAgICBkZWNvZGVkID0gc2VsZi5fZGVjb2RlX2hlYWRlcihoZWFkZXIpDQoNCiAgICAgICAgICAgICMgMikgTUQ1DQogICAgICAgICAgICBtZDVoZXggPSBoYXNobGliLm1kNShkZWNvZGVkLmVuY29kZSgpKS5oZXhkaWdlc3QoKQ0KICAgICAgICAgICAgeDUwID0gaW50KG1kNWhleFswXSwgMTYpICUgOA0KICAgICAgICAgICAgeDRCID0gaW50KG1kNWhleFsxXSwgMTYpICUgNA0KDQogICAgICAgICAgICAjIDMpIGV4dHJhY3Rpb24gb2YgaGV4IGZpZWxkcw0KICAgICAgICAgICAgeDIyID0gaGVhZGVyWzggKyB4NTA6IDI0ICsgeDUwXS5kZWNvZGUoKS5yZXBsYWNlKCJYIiwgIjAiKQ0KICAgICAgICAgICAgeDIzID0gaGVhZGVyWzI1ICsgeDRCOiAzMyArIHg0Ql0uZGVjb2RlKCkucmVwbGFjZSgiWCIsICIwIikNCg0KICAgICAgICAgICAgeDRGID0gaW50KHgyMiwgMTYpICAjIG9mZnNldCBpbmRleA0KICAgICAgICAgICAgeDZCID0gaW50KHgyMywgMTYpICAjIFhPUiBrZXkNCg0KICAgICAgICAgICAgIyA0KSByZWFkaW5nIHRoZSBpbmRleA0KICAgICAgICAgICAgZi5zZWVrKHg0RikNCiAgICAgICAgICAgIHJhdyA9IGYucmVhZCgpDQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgaW5kZXggPSBzZWxmLl9sb2Fkcyh6bGliLmRlY29tcHJlc3MocmF3KSkNCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICAgICAgcmFpc2UgUnVudGltZUVycm9yKCJVbmFibGUgdG8gZGVjb21wcmVzcyB0aGUgSkFTIGluZGV4IikNCg0KICAgICAgICAgICAgIyA1KSBkZWNvZGluZyB0aGUgb2Zmc2V0cw0KICAgICAgICAgICAgZml4ZWQgPSB7fQ0KICAgICAgICAgICAgZm9yIG5hbWUsIGVudHJpZXMgaW4gaW5kZXguaXRlbXMoKToNCiAgICAgICAgICAgICAgICBuZXdfZW50cmllcyA9IFtdDQogICAgICAgICAgICAgICAgZm9yIGUgaW4gZW50cmllczoNCiAgICAgICAgICAgICAgICAgICAgaWYgbGVuKGUpID09IDI6DQogICAgICAgICAgICAgICAgICAgICAgICBvZmYsIHNpemUgPSBlDQogICAgICAgICAgICAgICAgICAgICAgICBuZXdfZW50cmllcy5hcHBlbmQoKG9mZiBeIHg2Qiwgc2l6ZSBeIHg2QikpDQogICAgICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgICAgICBvZmYsIHNpemUsIGV4dHJhID0gZQ0KICAgICAgICAgICAgICAgICAgICAgICAgbmV3X2VudHJpZXMuYXBwZW5kKChvZmYgXiB4NkIsIHNpemUgXiB4NkIsIGV4dHJhKSkNCiAgICAgICAgICAgICAgICBmaXhlZFtuYW1lXSA9IG5ld19lbnRyaWVzDQoNCiAgICAgICAgICAgIHNlbGYuaW5kZXggPSBmaXhlZA0KDQogICAgZGVmIGxpc3Qoc2VsZik6DQogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXgua2V5cygpKQ0KDQogICAgZGVmIF9fZGVsX18oc2VsZik6DQogICAgICAgIGlmIGdldGF0dHIoc2VsZiwgImhhbmRsZSIsIE5vbmUpIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KDQogICAgZGVmIHJlYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBlbnRyaWVzID0gc2VsZi5pbmRleC5nZXQoZmlsZW5hbWUpDQogICAgICAgIGlmIG5vdCBlbnRyaWVzOg0KICAgICAgICAgICAgcmV0dXJuIE5vbmUNCg0KICAgICAgICBvZmYsIHNpemUgPSBlbnRyaWVzWzBdWzoyXQ0KICAgICAgICBpZiBnZXRhdHRyKHNlbGYsICJoYW5kbGUiLCBOb25lKSBpcyBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgInJiIikNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlayhvZmYpDQogICAgICAgIHJldHVybiBzZWxmLmhhbmRsZS5yZWFkKHNpemUpDQoNCg0KY2xhc3MgUmVuUHlBcmNoaXZlKG9iamVjdCk6DQogICAgIiIiQXJjaGl2ZSByZWFkZXIgYmFzZWQgb24gUmVuJ1B5J3Mgb3duIGxvYWRlci4iIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlX3BhdGgsIGluZGV4PTApOg0KICAgICAgICBzZWxmLmZpbGUgPSBzdHIoZmlsZV9wYXRoKQ0KICAgICAgICBzZWxmLmluZGV4ZXMgPSB7fQ0KICAgICAgICBzZWxmLmxvYWQoc2VsZi5maWxlLCBpbmRleCkNCg0KICAgIGRlZiBjb252ZXJ0X2ZpbGVuYW1lKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZHJpdmUsIGZpbGVuYW1lID0gb3MucGF0aC5zcGxpdGRyaXZlKA0KICAgICAgICAgICAgb3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykNCiAgICAgICAgKQ0KICAgICAgICByZXR1cm4gZmlsZW5hbWUNCg0KICAgIGRlZiBsaXN0KHNlbGYpOg0KICAgICAgICByZXR1cm4gbGlzdChzZWxmLmluZGV4ZXMpDQoNCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gc2VsZi5jb252ZXJ0X2ZpbGVuYW1lKGZpbGVuYW1lKQ0KICAgICAgICBpZHggPSBzZWxmLmluZGV4ZXMuZ2V0KGZpbGVuYW1lKQ0KICAgICAgICBpZiBmaWxlbmFtZSAhPSAnLicgYW5kIGlzaW5zdGFuY2UoaWR4LCBsaXN0KToNCiAgICAgICAgICAgIGlmIGhhc2F0dHIocmVucHkubG9hZGVyLCAibG9hZF9mcm9tX2FyY2hpdmUiKToNCiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfZnJvbV9hcmNoaXZlKGZpbGVuYW1lKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShmaWxlbmFtZSkNCiAgICAgICAgICAgIHJldHVybiBzdWJmaWxlLnJlYWQoKQ0KICAgICAgICByZXR1cm4gTm9uZQ0KDQogICAgZGVmIGxvYWQoc2VsZiwgZmlsZW5hbWUsIGluZGV4KToNCiAgICAgICAgYmFzZSA9IG9zLnBhdGguc3BsaXRleHQob3MucGF0aC5iYXNlbmFtZShmaWxlbmFtZSkpWzBdDQoNCiAgICAgICAgaWYgYmFzZSBub3QgaW4gcmVucHkuY29uZmlnLmFyY2hpdmVzOg0KICAgICAgICAgICAgcmVucHkuY29uZmlnLmFyY2hpdmVzLmFwcGVuZChiYXNlKQ0KDQogICAgICAgIGFyY2hpdmVfZGlyID0gb3MucGF0aC5kaXJuYW1lKG9zLnBhdGgucmVhbHBhdGgoZmlsZW5hbWUpKQ0KICAgICAgICByZW5weS5jb25maWcuc2VhcmNocGF0aCA9IFthcmNoaXZlX2Rpcl0NCiAgICAgICAgcmVucHkuY29uZmlnLmJhc2VkaXIgPSBvcy5wYXRoLmRpcm5hbWUocmVucHkuY29uZmlnLnNlYXJjaHBhdGhbMF0pDQogICAgICAgIHJlbnB5LmxvYWRlci5pbmRleF9hcmNoaXZlcygpDQoNCiAgICAgICAgYXJjaGl2ZXNfb2JqID0gcmVucHkubG9hZGVyLmFyY2hpdmVzDQoNCiAgICAgICAgIyBBdXRvLWRldGVjdGlvbjogZGljdCAob2xkZXIgUmVuJ1B5IDgpIG9yIGxpc3Qgb2YgKHByZWZpeCwgaW5kZXgpIHR1cGxlcw0KICAgICAgICBlbnRyeSA9IE5vbmUNCiAgICAgICAgaWYgaXNpbnN0YW5jZShhcmNoaXZlc19vYmosIGRpY3QpOg0KICAgICAgICAgICAgZW50cnkgPSBhcmNoaXZlc19vYmouZ2V0KGJhc2UpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBmb3IgZSBpbiBhcmNoaXZlc19vYmo6DQogICAgICAgICAgICAgICAgaWYgZVswXSA9PSBiYXNlOg0KICAgICAgICAgICAgICAgICAgICBlbnRyeSA9IGUNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgIGlmIGVudHJ5IGlzIE5vbmUgYW5kIDAgPD0gaW5kZXggPCBsZW4oYXJjaGl2ZXNfb2JqKToNCiAgICAgICAgICAgICAgICBlbnRyeSA9IGFyY2hpdmVzX29ialtpbmRleF0NCg0KICAgICAgICBpZiBlbnRyeSBpcyBOb25lOg0KICAgICAgICAgICAgcmFpc2UgUnVudGltZUVycm9yKCJSZW4nUHkgZGlkIG5vdCBpbmRleCB0aGUgYXJjaGl2ZSAnJXMnIiAlIGJhc2UpDQoNCiAgICAgICAgZm9yIGYsIGlkeCBpbiBlbnRyeVsxXS5pdGVtcygpOg0KICAgICAgICAgICAgc2VsZi5pbmRleGVzW2ZdID0gaWR4DQoNCg0KZGVmIF9waWNrbGVfbG9hZHNfYnl0ZXMocmF3KToNCiAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDM6DQogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMocmF3LCBlbmNvZGluZz0iYnl0ZXMiKQ0KICAgIHJldHVybiBwaWNrbGUubG9hZHMocmF3KQ0KDQoNCmRlZiBfbm9ybV9uYW1lKG5hbWUpOg0KICAgIGlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPj0gMyBhbmQgaXNpbnN0YW5jZShuYW1lLCBieXRlcyk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHJldHVybiBuYW1lLmRlY29kZSgidXRmLTgiKQ0KICAgICAgICBleGNlcHQgVW5pY29kZURlY29kZUVycm9yOg0KICAgICAgICAgICAgcmV0dXJuIG5hbWUuZGVjb2RlKCJsYXRpbi0xIikNCiAgICByZXR1cm4gbmFtZQ0KDQoNCmRlZiBfbm9ybV9wcmVmaXgocHJlZml4KToNCiAgICBpZiBwcmVmaXggaXMgTm9uZToNCiAgICAgICAgcmV0dXJuIGInJw0KICAgIGlmIGlzaW5zdGFuY2UocHJlZml4LCBieXRlcyk6DQogICAgICAgIHJldHVybiBwcmVmaXgNCiAgICByZXR1cm4gcHJlZml4LmVuY29kZSgibGF0aW4tMSIpDQoNCg0KY2xhc3MgUlBBTG9jYWxIYW5kbGVyKG9iamVjdCk6DQogICAgIiIiDQogICAgU3RhbmRhbG9uZSBSUEEtMi4wIC8gMy4wIC8gMy4yIHJlYWRlciAod2l0aG91dCBSZW4nUHkpLg0KICAgIFVzZWQgYXMgYSBmYWxsYmFjayB3aGVuIFJlbidQeSdzIGxvYWRlciBjYW5ub3QgaW5kZXggdGhlIGFyY2hpdmUuDQogICAgIiIiDQoNCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZV9wYXRoKToNCiAgICAgICAgc2VsZi5maWxlID0gc3RyKGZpbGVfcGF0aCkNCiAgICAgICAgc2VsZi5pbmRleCA9IHt9DQogICAgICAgIHNlbGYuX2xvYWRfaW5kZXgoKQ0KDQogICAgZGVmIF9sb2FkX2luZGV4KHNlbGYpOg0KICAgICAgICB3aXRoIG9wZW4oc2VsZi5maWxlLCAicmIiKSBhcyBmOg0KICAgICAgICAgICAgcGFydHMgPSBmLnJlYWRsaW5lKDIwMCkuc3BsaXQoKQ0KICAgICAgICAgICAgaWYgbm90IHBhcnRzIG9yIG5vdCBwYXJ0c1swXS5zdGFydHN3aXRoKGIiUlBBLSIpOg0KICAgICAgICAgICAgICAgIHJhaXNlIFJ1bnRpbWVFcnJvcigiVW5yZWNvZ25pemVkIFJQQSBoZWFkZXIiKQ0KDQogICAgICAgICAgICB2ZXJzaW9uID0gcGFydHNbMF0NCiAgICAgICAgICAgIG9mZnNldCA9IGludChwYXJ0c1sxXSwgMTYpDQogICAgICAgICAgICBpZiB2ZXJzaW9uLnN0YXJ0c3dpdGgoYiJSUEEtMy4yIik6DQogICAgICAgICAgICAgICAga2V5cyA9IHBhcnRzWzM6XQ0KICAgICAgICAgICAgZWxpZiB2ZXJzaW9uLnN0YXJ0c3dpdGgoYiJSUEEtMyIpOg0KICAgICAgICAgICAgICAgIGtleXMgPSBwYXJ0c1syOl0NCiAgICAgICAgICAgIGVsc2U6ICAjIFJQQS0yLjA6IG5vIGtleQ0KICAgICAgICAgICAgICAgIGtleXMgPSBbXQ0KDQogICAgICAgICAgICBrZXkgPSAwDQogICAgICAgICAgICBmb3IgayBpbiBrZXlzOg0KICAgICAgICAgICAg"
    <nul set /p="ICAgIGtleSBePSBpbnQoaywgMTYpDQoNCiAgICAgICAgICAgIGYuc2VlayhvZmZzZXQpDQogICAgICAgICAgICByYXcgPSB6bGliLmRlY29tcHJlc3MoZi5yZWFkKCkpDQoNCiAgICAgICAgZGF0YSA9IF9waWNrbGVfbG9hZHNfYnl0ZXMocmF3KQ0KICAgICAgICBmb3IgbmFtZSwgZW50cmllcyBpbiBkYXRhLml0ZW1zKCk6DQogICAgICAgICAgICBmaXhlZCA9IFtdDQogICAgICAgICAgICBmb3IgZSBpbiBlbnRyaWVzOg0KICAgICAgICAgICAgICAgIG9mZiwgc2l6ZSA9IGVbMF0gXiBrZXksIGVbMV0gXiBrZXkNCiAgICAgICAgICAgICAgICBwcmVmaXggPSBfbm9ybV9wcmVmaXgoZVsyXSkgaWYgbGVuKGUpID4gMiBlbHNlIGInJw0KICAgICAgICAgICAgICAgIGZpeGVkLmFwcGVuZCgob2ZmLCBzaXplLCBwcmVmaXgpKQ0KICAgICAgICAgICAgc2VsZi5pbmRleFtfbm9ybV9uYW1lKG5hbWUpXSA9IGZpeGVkDQoNCiAgICBkZWYgbGlzdChzZWxmKToNCiAgICAgICAgcmV0dXJuIGxpc3Qoc2VsZi5pbmRleC5rZXlzKCkpDQoNCiAgICBkZWYgX19kZWxfXyhzZWxmKToNCiAgICAgICAgaWYgZ2V0YXR0cihzZWxmLCAiaGFuZGxlIiwgTm9uZSkgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBzZWxmLmhhbmRsZS5jbG9zZSgpDQoNCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGVudHJpZXMgPSBzZWxmLmluZGV4LmdldChmaWxlbmFtZSkNCiAgICAgICAgaWYgbm90IGVudHJpZXM6DQogICAgICAgICAgICByZXR1cm4gTm9uZQ0KICAgICAgICBvZmYsIHNpemUsIHByZWZpeCA9IGVudHJpZXNbMF0NCiAgICAgICAgaWYgZ2V0YXR0cihzZWxmLCAiaGFuZGxlIiwgTm9uZSkgaXMgTm9uZToNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlID0gb3BlbihzZWxmLmZpbGUsICJyYiIpDQogICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2ZmKQ0KICAgICAgICByZXR1cm4gcHJlZml4ICsgc2VsZi5oYW5kbGUucmVhZChzaXplIC0gbGVuKHByZWZpeCkpDQoNCg0KZGVmIHBpY2tfaGFuZGxlcihwYXRoKToNCiAgICAiIiJSZW5QeUFyY2hpdmUgYnkgZGVmYXVsdDsgSkFTIG9ubHkgZm9yIC5qYXMgZmlsZXMuIiIiDQogICAgaWYgb3MucGF0aC5zcGxpdGV4dChzdHIocGF0aCkpWzFdLmxvd2VyKCkgPT0gIi5qYXMiOg0KICAgICAgICByZXR1cm4gSkFTQXJjaGl2ZUhhbmRsZXJMb2NhbA0KICAgIHJldHVybiBSZW5QeUFyY2hpdmUNCg0KDQpkZWYgX3JlYWRfaGVhZGVyKHBhdGgsIG49NDgpOg0KICAgIHRyeToNCiAgICAgICAgd2l0aCBvcGVuKHBhdGgsICJyYiIpIGFzIGY6DQogICAgICAgICAgICByZXR1cm4gZi5yZWFkKG4pDQogICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKToNCiAgICAgICAgcmV0dXJuIGInJw0KDQoNCmRlZiBvcGVuX2FyY2hpdmUocGF0aCwgYXJjaGl2ZV9jbGFzcz1Ob25lKToNCiAgICAiIiJPcGVuIGFuIGFyY2hpdmUgd2l0aCB0aGUgY2hvc2VuIGhhbmRsZXIuDQoNCiAgICBJZiBSZW4nUHkncyBsb2FkZXIgZmFpbHMsIGZhbGwgYmFjayB0byB0aGUgYnVpbHQtaW4gUlBBIHJlYWRlciwgdGhlbiB0byBKQVMuDQogICAgIiIiDQogICAgaWYgYXJjaGl2ZV9jbGFzcyBpcyBOb25lOg0KICAgICAgICBhcmNoaXZlX2NsYXNzID0gcGlja19oYW5kbGVyKHBhdGgpDQogICAgdHJ5Og0KICAgICAgICByZXR1cm4gYXJjaGl2ZV9jbGFzcyhwYXRoKQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIGlmIGFyY2hpdmVfY2xhc3MgaXMgbm90IFJlblB5QXJjaGl2ZToNCiAgICAgICAgICAgIHJhaXNlDQoNCiAgICBpZiBfcmVhZF9oZWFkZXIocGF0aCkuc3RhcnRzd2l0aChiJ1JQQS0nKToNCiAgICAgICAgcHJpbnQoIiAgUmVuJ1B5IGxvYWRlciB1bmF2YWlsYWJsZSwgdXNpbmcgdGhlIGJ1aWx0LWluIFJQQSByZWFkZXIiKQ0KICAgICAgICByZXR1cm4gUlBBTG9jYWxIYW5kbGVyKHBhdGgpDQoNCiAgICB0cnk6DQogICAgICAgIGFyY2hpdmUgPSBKQVNBcmNoaXZlSGFuZGxlckxvY2FsKHBhdGgpDQogICAgICAgIGlmIGFyY2hpdmUuaW5kZXg6DQogICAgICAgICAgICBwcmludCgnICBKQVMgYXJjaGl2ZSBkZXRlY3RlZCcpDQogICAgICAgICAgICByZXR1cm4gYXJjaGl2ZQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIHBhc3MNCg0KICAgIHJhaXNlIFJ1bnRpbWVFcnJvcigiVW5yZWNvZ25pemVkIGFyY2hpdmUgZm9ybWF0OiAlcyIgJSBwYXRoKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIE1haW4gbG9naWMNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCmRlZiBsaXN0X2FyY2hpdmUoYXJjaF9wYXRoLCBhcmNoaXZlX2NsYXNzPU5vbmUpOg0KICAgIHByaW50KCdDb250ZW50cyBvZiAiJXMiOicgJSBhcmNoX3BhdGgpDQogICAgYXJjaGl2ZSA9IG9wZW5fYXJjaGl2ZShhcmNoX3BhdGgsIGFyY2hpdmVfY2xhc3MpDQogICAgZm9yIGZpbGVuYW1lIGluIGFyY2hpdmUubGlzdCgpOg0KICAgICAgICBwcmludCgiICAiLCBmaWxlbmFtZSkNCg0KDQpkZWYgX2NvbGxlY3RfZXh0cyhvYmopOg0KICAgICIiIkV4dGVuc2lvbnMgZGVjbGFyZWQgYnkgYSBoYW5kbGVyIChvciBieSBhbiBvYmplY3QgaG9sZGluZyBoYW5kbGVycykuIiIiDQogICAgZXh0cyA9IFtdDQogICAgZm9yIGF0dHIgaW4gKCJnZXRfc3VwcG9ydGVkX2V4dGVuc2lvbnMiLCAiZ2V0X3N1cHBvcnRlZF9leHQiKToNCiAgICAgICAgZm4gPSBnZXRhdHRyKG9iaiwgYXR0ciwgTm9uZSkNCiAgICAgICAgaWYgY2FsbGFibGUoZm4pOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGV4dHMuZXh0ZW5kKGZuKCkpDQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgICAgIHBhc3MNCiAgICByZXR1cm4gZXh0cw0KDQoNCmRlZiBkaXNjb3Zlcl9leHRlbnNpb25zKCk6DQogICAgZXh0cyA9IFtdDQogICAgaGFuZGxlcnMgPSBnZXRhdHRyKHJlbnB5LmxvYWRlciwgImFyY2hpdmVfaGFuZGxlcnMiLCBOb25lKQ0KDQogICAgaWYgaGFuZGxlcnMgaXMgbm90IE5vbmU6DQogICAgICAgICMgUmVjZW50IFJlbidQeTogYW4gQXJjaGl2ZUhhbmRsZXJzIG9iamVjdCBleHBvc2luZyB0aGUgZXh0ZW5zaW9ucyBkaXJlY3RseQ0KICAgICAgICBleHRzLmV4dGVuZChfY29sbGVjdF9leHRzKGhhbmRsZXJzKSkNCg0KICAgICAgICAjIE9sZGVyIFJlbidQeTogYSBwbGFpbiBsaXN0IG9mIGhhbmRsZXJzDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGZvciBoYW5kbGVyIGluIGhhbmRsZXJzOg0KICAgICAgICAgICAgICAgIGV4dHMuZXh0ZW5kKF9jb2xsZWN0X2V4dHMoaGFuZGxlcikpDQogICAgICAgIGV4Y2VwdCBUeXBlRXJyb3I6DQogICAgICAgICAgICAjIE5vdCBpdGVyYWJsZTogdHJ5IGl0cyBpbnRlcm5hbCBjb250YWluZXJzDQogICAgICAgICAgICBmb3IgYXR0ciBpbiAoImhhbmRsZXJzIiwgIl9oYW5kbGVycyIpOg0KICAgICAgICAgICAgICAgIHN1YiA9IGdldGF0dHIoaGFuZGxlcnMsIGF0dHIsIE5vbmUpDQogICAgICAgICAgICAgICAgaWYgc3ViIGlzIE5vbmU6DQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBmb3IgaGFuZGxlciBpbiBzdWI6DQogICAgICAgICAgICAgICAgICAgICAgICBleHRzLmV4dGVuZChfY29sbGVjdF9leHRzKGhhbmRsZXIpKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBUeXBlRXJyb3I6DQogICAgICAgICAgICAgICAgICAgIHBhc3MNCg0KICAgICMgTm9ybWFsaXplIHRvICIuZXh0Ig0KICAgIGV4dHMgPSBbZSBpZiBlLnN0YXJ0c3dpdGgoJy4nKSBlbHNlICcuJyArIGUgZm9yIGUgaW4gZXh0cyBpZiBlXQ0KDQogICAgaWYgbm90IGV4dHM6DQogICAgICAgIGV4dHMuYXBwZW5kKCcucnBhJykNCg0KICAgICMgQWRkIG1hbnVhbGx5IGlmIHRoZSBoYW5kbGVyIGlzIG5vdCBkZXRlY3RlZA0KICAgIGlmICcuamFzJyBub3QgaW4gZXh0czoNCiAgICAgICAgZXh0cy5hcHBlbmQoJy5qYXMnKQ0KDQogICAgaWYgJy5ycGMnIG5vdCBpbiBleHRzOg0KICAgICAgICBleHRzLmFwcGVuZCgnLnJwYycpDQoNCiAgICByZXR1cm4gc29ydGVkKHNldChlLmxvd2VyKCkgZm9yIGUgaW4gZXh0cykpDQoNCg0KZGVmIGRpc2NvdmVyX2FyY2hpdmVzKHNlYXJjaF9kaXIsIGV4dGVuc2lvbnMpOg0KICAgIGFyY2hpdmVzID0gW10NCiAgICBmb3Igcm9vdCwgZGlycywgZmlsZXMgaW4gb3Mud2FsayhzdHIoc2VhcmNoX2RpcikpOg0KICAgICAgICBmb3IgZmlsZSBpbiBmaWxlczoNCiAgICAgICAgICAgIGV4dCA9IG9zLnBhdGguc3BsaXRleHQoZmlsZSlbMV0ubG93ZXIoKQ0KICAgICAgICAgICAgaWYgZXh0IGFuZCBleHQgaW4gZXh0ZW5zaW9ucyBhbmQgJyUnIG5vdCBpbiBmaWxlOg0KICAgICAgICAgICAgICAgIGFyY2hpdmVzLmFwcGVuZChvcy5wYXRoLmpvaW4ocm9vdCwgZmlsZSkpDQogICAgcmV0dXJuIGFyY2hpdmVzDQoNCg0KZGVmIGV4dHJhY3RfYXJjaGl2ZShhcmNoX3BhdGgsIG91dHB1dCwgYXJjaGl2ZV9jbGFzcz1Ob25lKToNCiAgICBpZiBhcmNoaXZlX2NsYXNzIGlzIE5vbmU6DQogICAgICAgIGFyY2hpdmVfY2xhc3MgPSBwaWNrX2hhbmRsZXIoYXJjaF9wYXRoKQ0KDQogICAgcHJpbnQoJyAgVW5wYWNraW5nICIlcyIgLi4uJyAlIGFyY2hfcGF0aCkNCiAgICBhcmNoaXZlID0gb3Blbl9hcmNoaXZlKGFyY2hfcGF0aCwgYXJjaGl2ZV9jbGFzcykNCiAgICBmaWxlcyA9IGFyY2hpdmUubGlzdCgpDQogICAgaWYgaGFzYXR0cihhcmNoaXZlLCAnaW5kZXgnKSBhbmQgaXNpbnN0YW5jZShhcmNoaXZlLmluZGV4LCBkaWN0KToNCiAgICAgICAgZmlsZXMuc29ydChrZXk9bGFtYmRhIGZuOiBhcmNoaXZlLmluZGV4W2ZuXVswXVswXSBpZiBhcmNoaXZlLmluZGV4LmdldChmbikgZWxzZSAwKQ0KDQogICAgX21ha2VkaXJzKG91dHB1dCkNCg0KICAgIGlsID0gSUxTdGF0cygpDQogICAgd3JpdHRlbiA9IDANCiAgICBza2lwcGVkID0gMA0KICAgIGZvciBmaWxlbmFtZSBpbiBmaWxlczoNCiAgICAgICAgY29udGVudHMgPSBhcmNoaXZlLnJlYWQoZmlsZW5hbWUpDQogICAgICAgIGlmIGNvbnRlbnRzIGlzIE5vbmU6DQogICAgICAgICAgICBza2lwcGVkICs9IDENCiAgICAgICAgICAgIGNvbnRpbnVlDQoNCiAgICAgICAgIyBPcHRpb25hbDogb25seSB3aGVuIHRoZSBJTCBtYWdpYyBoZWFkZXIgaXMgZGV0ZWN0ZWQNCiAgICAgICAgaWYgaXNfaWxfZW5jcnlwdGVkKGNvbnRlbnRzKToNCiAgICAgICAgICAgIGNvbnRlbnRzLCBzdGF0dXMgPSBkZWNyeXB0X2lsX2NoZWNrZWQoZmlsZW5hbWUsIGNvbnRlbnRzKQ0KICAgICAgICAgICAgaWwuYWRkKGZpbGVuYW1lLCBzdGF0dXMpDQoNCiAgICAgICAgb3V0ZmlsZSA9IF9zYWZlX2pvaW4ob3V0cHV0LCBmaWxlbmFtZSkNCiAgICAgICAgaWYgb3V0ZmlsZSBpcyBOb25lOg0KICAgICAgICAgICAgcHJpbnQoJyAgWyFdIFNraXBwZWQgaW52YWxpZCBwYXRoOiAlcycgJSBmaWxlbmFtZSkNCiAgICAgICAgICAgIHNraXBwZWQgKz0gMQ0KICAgICAgICAgICAgY29udGludWUNCg0KICAgICAgICBfbWFrZWRpcnMob3MucGF0aC5kaXJuYW1lKG91dGZpbGUpKQ0KICAgICAgICB3aXRoIG9w"
    <nul set /p="ZW4ob3V0ZmlsZSwgJ3diJykgYXMgZjoNCiAgICAgICAgICAgIGYud3JpdGUoY29udGVudHMpDQogICAgICAgIHdyaXR0ZW4gKz0gMQ0KDQogICAgaWwucmVwb3J0KCkNCiAgICBwcmludCgnICAlZCBmaWxlKHMpIGV4dHJhY3RlZCcgJSB3cml0dGVuKQ0KICAgIGlmIHNraXBwZWQ6DQogICAgICAgIHByaW50KCcgIFshXSAlZCBlbnRyeShpZXMpIHNraXBwZWQnICUgc2tpcHBlZCkNCg0KDQpkZWYgZGVjcnlwdF90cmVlKHJvb3QsIHF1aWV0PUZhbHNlKToNCiAgICAiIiJEZWNyeXB0IElMLWVuY3J5cHRlZCBsb29zZSBmaWxlcyAob3V0c2lkZSBhcmNoaXZlcykgaW4gcGxhY2UuDQoNCiAgICBUaGUga2V5IG5hbWUgaXMgdGhlIHBhdGggcmVsYXRpdmUgdG8gYHJvb3RgIChpLmUuIHJlbGF0aXZlIHRvIHRoZSBnYW1lIGZvbGRlciwNCiAgICB3aGljaCBpcyB3aGF0IHRoZSBnYW1lIHJlcXVlc3RzKS4gRmlsZXMgd2hvc2Ugc2lnbmF0dXJlIGlzIG5vdCByZWNvZ25pemVkDQogICAgYWZ0ZXIgZGVjcnlwdGlvbiBhcmUgbGVmdCB1bnRvdWNoZWQuDQogICAgIiIiDQogICAgcm9vdCA9IG9zLnBhdGguYWJzcGF0aChyb290KQ0KICAgIHN0cmlwX2dhbWUgPSBvcy5wYXRoLmJhc2VuYW1lKHJvb3QpLmxvd2VyKCkgIT0gJ2dhbWUnDQogICAgaWwgPSBJTFN0YXRzKHVucmVjb2duaXplZF93cml0dGVuPUZhbHNlKQ0KICAgIGZvciBkaXJwYXRoLCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKHJvb3QpOg0KICAgICAgICBmb3IgZm4gaW4gZmlsZXM6DQogICAgICAgICAgICBmdWxsID0gb3MucGF0aC5qb2luKGRpcnBhdGgsIGZuKQ0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIHdpdGggb3BlbihmdWxsLCAncmInKSBhcyBmOg0KICAgICAgICAgICAgICAgICAgICBoZWFkID0gZi5yZWFkKF9NSEwgKyAxKQ0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgaXNfaWxfZW5jcnlwdGVkKGhlYWQpOg0KICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICAgICAgZGF0YSA9IGhlYWQgKyBmLnJlYWQoKQ0KICAgICAgICAgICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgcmVsID0gb3MucGF0aC5yZWxwYXRoKGZ1bGwsIHJvb3QpLnJlcGxhY2Uob3Muc2VwLCAnLycpDQogICAgICAgICAgICBpZiBzdHJpcF9nYW1lIGFuZCByZWwuc3RhcnRzd2l0aCgnZ2FtZS8nKToNCiAgICAgICAgICAgICAgICByZWwgPSByZWxbNTpdDQogICAgICAgICAgICBjb250ZW50cywgc3RhdHVzID0gZGVjcnlwdF9pbF9jaGVja2VkKHJlbCwgZGF0YSkNCiAgICAgICAgICAgIGlsLmFkZChyZWwsIHN0YXR1cykNCiAgICAgICAgICAgIGlmIHN0YXR1cyAhPSAndW5yZWNvZ25pemVkJzoNCiAgICAgICAgICAgICAgICB3aXRoIG9wZW4oZnVsbCwgJ3diJykgYXMgZjoNCiAgICAgICAgICAgICAgICAgICAgZi53cml0ZShjb250ZW50cykNCiAgICBpZiBub3QgaWwudG90YWwoKToNCiAgICAgICAgaWYgbm90IHF1aWV0Og0KICAgICAgICAgICAgcHJpbnQoJ05vIElMLWVuY3J5cHRlZCBmaWxlcyBmb3VuZCBpbiAiJXMiLicgJSByb290KQ0KICAgICAgICByZXR1cm4NCiAgICBwcmludCgnICBJTC1lbmNyeXB0ZWQgZmlsZXMgb3V0c2lkZSBhcmNoaXZlcyBpbiAiJXMiOicgJSByb290KQ0KICAgIGlsLnJlcG9ydCgpDQoNCg0KZGVmIG1haW4oKToNCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigNCiAgICAgICAgZGVzY3JpcHRpb249IlRvb2wgZm9yIHdvcmtpbmcgd2l0aCBSZW4nUHkgYXJjaGl2ZSBmaWxlcy4iLA0KICAgICAgICBhZGRfaGVscD1UcnVlDQogICAgKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0ic3RvcmVfdHJ1ZSIsIGRlc3Q9J2xpc3Rfb25seScsDQogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSJMaXN0IHRoZSBjb250ZW50cyBvZiB0aGUgYXJjaGl2ZSB3aXRob3V0IGV4dHJhY3RpbmcgdGhlbSIpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXInLCBhY3Rpb249InN0b3JlX3RydWUiLCBkZXN0PSdyZW1vdmUnLA0KICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nUmVtb3ZlIGFyY2hpdmVzIGFmdGVyIGV4dHJhY3Rpb24uJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCcteCcsIGRlc3Q9J2FyY2hpdmUnLCB0eXBlPXN0ciwNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J1NwZWNpZmljIGFyY2hpdmUgZmlsZSB0byBleHRyYWN0IChmdWxsIHBhdGgpLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWQnLCBkZXN0PSdkZWNyeXB0X2RpcicsIHR5cGU9c3RyLA0KICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nRGVjcnlwdCBJTC1lbmNyeXB0ZWQgbG9vc2UgZmlsZXMgaW4gcGxhY2UgaW4gdGhpcyBmb2xkZXIgJw0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAnKHBhdGhzIHJlbGF0aXZlIHRvIGl0LCBlLmcuIHRoZSBnYW1lIGZvbGRlcikuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsIGRlc3Q9J291dHB1dCcsIHR5cGU9c3RyLCBkZWZhdWx0PScuJywNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J091dHB1dCBkaXJlY3RvcnkgZm9yIGV4dHJhY3RlZCBmaWxlcy4nKQ0KICAgIGFyZ3MgPSBwYXJzZXIucGFyc2VfYXJncygpDQoNCiAgICBpZiBhcmdzLmRlY3J5cHRfZGlyOg0KICAgICAgICBkZWNyeXB0X3RyZWUoYXJncy5kZWNyeXB0X2RpcikNCiAgICAgICAgcmV0dXJuDQoNCiAgICBvdXRwdXQgPSBvcy5wYXRoLmFic3BhdGgoYXJncy5vdXRwdXQpDQogICAgYXJjaGl2ZV9maWx0ZXIgPSBhcmdzLmFyY2hpdmUNCiAgICByZW1vdmUgPSBhcmdzLnJlbW92ZQ0KDQogICAgZXh0ZW5zaW9ucyA9IGRpc2NvdmVyX2V4dGVuc2lvbnMoKQ0KDQogICAgIyAteCBtb2RlOiBleHRyYWN0IG9ubHkgdGhlIHNwZWNpZmllZCBhcmNoaXZlIChleGFjdCBwYXRoKQ0KICAgIGlmIGFyY2hpdmVfZmlsdGVyOg0KICAgICAgICB0YXJnZXQgPSBvcy5wYXRoLmFic3BhdGgoYXJjaGl2ZV9maWx0ZXIpDQoNCiAgICAgICAgaWYgbm90IG9zLnBhdGguZXhpc3RzKHRhcmdldCk6DQogICAgICAgICAgICBiYXNlbmFtZSA9IG9zLnBhdGguYmFzZW5hbWUoYXJjaGl2ZV9maWx0ZXIpDQogICAgICAgICAgICBmb3VuZCA9IE5vbmUNCiAgICAgICAgICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKCcuJyk6DQogICAgICAgICAgICAgICAgaWYgYmFzZW5hbWUgaW4gZmlsZXM6DQogICAgICAgICAgICAgICAgICAgIGZvdW5kID0gb3MucGF0aC5qb2luKHJvb3QsIGJhc2VuYW1lKQ0KICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgaWYgZm91bmQgaXMgTm9uZToNCiAgICAgICAgICAgICAgICBwcmludCgnQXJjaGl2ZSAiJXMiIG5vdCBmb3VuZC4nICUgYXJjaGl2ZV9maWx0ZXIpDQogICAgICAgICAgICAgICAgc3lzLmV4aXQoMSkNCiAgICAgICAgICAgIHRhcmdldCA9IG9zLnBhdGguYWJzcGF0aChmb3VuZCkNCg0KICAgICAgICBoYW5kbGVyID0gcGlja19oYW5kbGVyKHRhcmdldCkNCg0KICAgICAgICBpZiBhcmdzLmxpc3Rfb25seToNCiAgICAgICAgICAgIGxpc3RfYXJjaGl2ZSh0YXJnZXQsIGhhbmRsZXIpDQogICAgICAgICAgICByZXR1cm4NCg0KICAgICAgICBleHRyYWN0X2FyY2hpdmUodGFyZ2V0LCBvdXRwdXQsIGhhbmRsZXIpDQogICAgICAgIGRlY3J5cHRfdHJlZShvdXRwdXQsIHF1aWV0PVRydWUpICAjIElMLWVuY3J5cHRlZCBmaWxlcyBvdXRzaWRlIGFyY2hpdmVzLCBpZiBhbnkNCg0KICAgICAgICBpZiByZW1vdmU6DQogICAgICAgICAgICBvcy5yZW1vdmUodGFyZ2V0KQ0KICAgICAgICByZXR1cm4NCg0KICAgICMgRGVmYXVsdCBtb2RlDQogICAgYXJjaGl2ZXMgPSBkaXNjb3Zlcl9hcmNoaXZlcygnLicsIGV4dGVuc2lvbnMpDQoNCiAgICBpZiBub3QgYXJjaGl2ZXM6DQogICAgICAgIHByaW50KCJObyBhcmNoaXZlcyBmb3VuZC4iKQ0KICAgICAgICByZXR1cm4NCg0KICAgIGZvciBhcmNoIGluIGFyY2hpdmVzOg0KICAgICAgICBoYW5kbGVyID0gcGlja19oYW5kbGVyKGFyY2gpDQoNCiAgICAgICAgaWYgYXJncy5saXN0X29ubHk6DQogICAgICAgICAgICBsaXN0X2FyY2hpdmUoYXJjaCwgaGFuZGxlcikNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIGV4dHJhY3RfYXJjaGl2ZShhcmNoLCBvdXRwdXQsIGhhbmRsZXIpDQoNCiAgICBpZiBub3QgYXJncy5saXN0X29ubHk6DQogICAgICAgIGRlY3J5cHRfdHJlZShvdXRwdXQsIHF1aWV0PVRydWUpICAjIElMLWVuY3J5cHRlZCBmaWxlcyBvdXRzaWRlIGFyY2hpdmVzLCBpZiBhbnkNCg0KICAgIGlmIHJlbW92ZToNCiAgICAgICAgZm9yIGFyY2ggaW4gYXJjaGl2ZXM6DQogICAgICAgICAgICBvcy5yZW1vdmUoYXJjaCkNCg0KDQppZiBfX25hbWVfXyA9PSAiX19tYWluX18iOg0KICAgIG1haW4oKQ=="
)
call :pwsh_exp "!extm9a.%LNG%!..." "%altrpatool%"
if not exist "%altrpatool%" (
    call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%altrpatool%%RES%"
) else (
    call :elog "%OK%"
)
goto :eof


:: Decrypt all RPYC files with the WOS SHIELD
:wos_decrypt_all
set "wosmsg0.en=Creating WOS decrypt script"
set "wosmsg0.fr=Création du script de décryptage WOS"
set "wosmsg0.es=Creando el script de descifrado WOS"
set "wosmsg0.it=Creazione dello script di decriptazione WOS"
set "wosmsg0.de=Erstellung des WOS-Entschlussescripts"
set "wosmsg0.ru=Создание скрипта дешифрования WOS"
set "wosmsg0.zh=创建 WOS 解密脚本"

set "wosmsg1.en=Running wos_decrypt_all.py to decrypt RPYC files with WOS SHIELD."
set "wosmsg1.fr=Exécution de wos_decrypt_all.py pour décrypter les fichiers RPYC avec WOS SHIELD."
set "wosmsg1.es=Ejecutando wos_decrypt_all.py para descriptar los archivos RPYC con WOS SHIELD."
set "wosmsg1.it=Esecuzione di wos_decrypt_all.py per decriptare i file RPYC con WOS SHIELD."
set "wosmsg1.de=Ausführen von wos_decrypt_all.py zum Entschlüsseln von RPYC-Dateien mit WOS SHIELD."
set "wosmsg1.ru=Запуск wos_decrypt_all.py для дешифрования файлов RPYC с WOS SHIELD."
set "wosmsg1.zh=运行 wos_decrypt_all.py 以使用 WOS SHIELD 解密 RPYC 文件。"

set "wos_decrypt_all=%WORKDIR%\wos_decrypt_all.py"
>"%wos_decrypt_all%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIHdvc19kZWNyeXB0X2FsbC5weQ0KDQppbXBvcnQgb3MNCmltcG9ydCBoYXNobGliDQpmcm9tIHBhdGhsaWIgaW1wb3J0IFBhdGgNCmltcG9ydCBzdHJ1Y3QNCmltcG9ydCBzeXMNCmltcG9ydCB0cmFjZWJhY2sNCg0Kc3lzLnBhdGguYXBwZW5kKHN0cihQYXRoKF9fZmlsZV9fKS5wYXJlbnQgLyAicmVucHkiKSkNCmZyb20gcmVucHkud29zX3JweWNfbG9hZGVyIGltcG9ydCBNQUdJQ19SUFlDLCBTRUNSRVRfS0VZDQoNCiNNQUdJQ19SUFlDID0gYiJXT1NceDAwXHgwMlx4MDAiDQojU0VDUkVUX0tFWSA9IGIiUldBX1dvU19lc2o2N1h3RzRIYW91TGc4TnJLXzZvSmpDZnlnNVNmRDBvSld3TzlHcnV0dzFzYWsiDQoNCmRlZiBfd29zX2Rlcml2ZV9rZXlfc3RyZWFtKGtleV9tYXRlcmlhbCwgbGVuZ3RoKToNCiAgICBzdHJlYW0gPSBieXRlYXJyYXkoKQ0KICAgIGNvdW50ZXIgPSAwDQogICAgd2hpbGUgbGVuKHN0cmVhbSkgPCBsZW5ndGg6DQogICAgICAgIGggPSBoYXNobGliLnNoYTI1NihrZXlfbWF0ZXJpYWwgKyBzdHJ1Y3QucGFjaygiPEkiLCBjb3VudGVyKSkuZGlnZXN0KCkNCiAgICAgICAgc3RyZWFtLmV4dGVuZChoKQ0KICAgICAgICBjb3VudGVyICs9IDENCiAgICByZXR1cm4gYnl0ZXMoc3RyZWFtWzpsZW5ndGhdKQ0KDQpkZWYgX3dvc194b3JfY3J5cHQoZGF0YSwga2V5X21hdGVyaWFsKToNCiAgICBrZXlfc3RyZWFtID0gX3dvc19kZXJpdmVfa2V5X3N0cmVhbShrZXlfbWF0ZXJpYWwsIGxlbihkYXRhKSkNCiAgICByZXR1cm4gYnl0ZXMoYSBeIGIgZm9yIGEsIGIgaW4gemlwKGRhdGEsIGtleV9zdHJlYW0pKQ0KDQpkZWYgd29zX2RlY3J5cHRfcnB5YyhmaWxlcGF0aCk6DQogICAgd2l0aCBvcGVuKGZpbGVwYXRoLCAicmIiKSBhcyBmOg0KICAgICAgICBtYWdpYyA9IGYucmVhZChsZW4oTUFHSUNfUlBZQykpDQogICAgICAgIGlmIG1hZ2ljICE9IE1BR0lDX1JQWUM6DQogICAgICAgICAgICByZXR1cm4gTm9uZQ0KDQogICAgICAgIG5vbmNlX2xlbiA9IHN0cnVjdC51bnBhY2soIjxIIiwgZi5yZWFkKDIpKVswXQ0KICAgICAgICBub25jZSA9IGYucmVhZChub25jZV9sZW4pDQoNCiAgICAgICAgb3JpZ2luYWxfbGVuID0gc3RydWN0LnVucGFjaygiPEkiLCBmLnJlYWQoNCkpWzBdDQogICAgICAgIGNoZWNrc3VtID0gZi5yZWFkKDMyKQ0KDQogICAgICAgIGVuY3J5cHRlZF9kYXRhID0gZi5yZWFkKCkNCg0KICAgIHJweWNfa2V5ID0gaGFzaGxpYi5zaGEyNTYoU0VDUkVUX0tFWSArIGIiX3JweWMiKS5kaWdlc3QoKQ0KDQogICAgY2FuZGlkYXRlcyA9IFtdDQoNCiAgICAjIEhlcmUsIHdlIGFyZSBFWEFDVExZIHJlcGxpY2F0aW5nIHRoZSBnYW1lJ3MgYmVoYXZpb3I6DQogICAgIyByZW5weS5jb25maWcuZ2FtZWRpciA9PSDigJxnYW1l4oCdIGZvbGRlcg0KICAgIGdhbWVfZGlyID0gUGF0aCgiZ2FtZSIpLnJlc29sdmUoKQ0KDQogICAgdHJ5Og0KICAgICAgICByZWwgPSBvcy5wYXRoLnJlbHBhdGgoUGF0aChmaWxlcGF0aCkucmVzb2x2ZSgpLCBnYW1lX2RpcikucmVwbGFjZSgiXFwiLCAiLyIpDQogICAgICAgIGNhbmRpZGF0ZXMuYXBwZW5kKHJlbCkNCiAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICBwYXNzDQoNCiAgICAjIEZpbGUgbmFtZSBvbmx5IChhcyBpbiB0aGUgbG9hZGVyKQ0KICAgIGNhbmRpZGF0ZXMuYXBwZW5kKG9zLnBhdGguYmFzZW5hbWUoZmlsZXBhdGgpKQ0KDQogICAgc2VlbiA9IHNldCgpDQogICAgZm9yIGMgaW4gY2FuZGlkYXRlczoNCiAgICAgICAgaWYgYyBpbiBzZWVuOg0KICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgc2Vlbi5hZGQoYykNCg0KICAgICAgICBmaWxlX2tleSA9IGhhc2hsaWIuc2hhMjU2KHJweWNfa2V5ICsgYy5lbmNvZGUoKSkuZGlnZXN0KCkNCiAgICAgICAgY29tYmluZWRfa2V5ID0gZmlsZV9rZXkgKyBub25jZQ0KICAgICAgICBkZWNyeXB0ZWQgPSBfd29zX3hvcl9jcnlwdChlbmNyeXB0ZWRfZGF0YSwgY29tYmluZWRfa2V5KQ0KICAgICAgICBkZWNyeXB0ZWQgPSBkZWNyeXB0ZWRbOm9yaWdpbmFsX2xlbl0NCg0KICAgICAgICBpZiBoYXNobGliLnNoYTI1NihkZWNyeXB0ZWQpLmRpZ2VzdCgpID09IGNoZWNrc3VtOg0KICAgICAgICAgICAgcmV0dXJuIGRlY3J5cHRlZA0KDQogICAgcmV0dXJuIE5vbmUNCg0KDQpJTlBVVF9ESVIgPSBQYXRoKCJnYW1lIikNCg0KIyBUdXJucyBzaW11bGF0aW9uIG1vZGUgb24gb3Igb2ZmDQpEUllfUlVOID0gRmFsc2UNCg0KDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KIyBBTlNJIGNvbG91ciBoZWxwZXJzDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KIyBXaW5kb3dzIDEwKyBzdXBwb3J0cyBWVCBzZXF1ZW5jZXM7IG9sZGVyIFdpbmRvd3MgbmVlZHMgd29ya2Fyb3VuZA0KZGVmIF9lbmFibGVfdnRfd2luZG93cygpOg0KICAgIHRyeToNCiAgICAgICAgaW1wb3J0IGN0eXBlcw0KICAgICAgICBrZXJuZWwgPSBjdHlwZXMud2luZGxsLmtlcm5lbDMyDQogICAgICAgIGhhbmRsZSA9IGtlcm5lbC5HZXRTdGRIYW5kbGUoLTExKSAgIyBTVERfT1VUUFVUX0hBTkRMRQ0KICAgICAgICBtb2RlICAgPSBjdHlwZXMuY191bG9uZygwKQ0KICAgICAgICBrZXJuZWwuR2V0Q29uc29sZU1vZGUoaGFuZGxlLCBjdHlwZXMuYnlyZWYobW9kZSkpDQogICAgICAgIGtlcm5lbC5TZXRDb25zb2xlTW9kZShoYW5kbGUsIG1vZGUudmFsdWUgfCAweDAwMDQpDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcGFzcw0KDQpfZW5hYmxlX3Z0X3dpbmRvd3MoKQ0KDQojIE9wdGlvbmFsIGNvbG9ycyAoZGlzYWJsZSBpZiBuZWVkZWQpDQpVU0VfQ09MT1JTID0gVHJ1ZQ0KQ1lBID0gIlwwMzNbOTZtIiBpZiBVU0VfQ09MT1JTIGVsc2UgIiINCkdSRSA9ICJcMDMzWzkybSIgaWYgVVNFX0NPTE9SUyBlbHNlICIiDQpSRUQgPSAiXDAzM1s5MW0iIGlmIFVTRV9DT0xPUlMgZWxzZSAiIg0KWUVMID0gIlwwMzNbOTNtIiBpZiBVU0VfQ09MT1JTIGVsc2UgIiINClJFUyA9ICJcMDMzWzBtIiBpZiBVU0VfQ09MT1JTIGVsc2UgIiINCg0KDQpkZWYgc2FmZV9yZW5hbWUoc3JjOiBQYXRoLCBkc3Q6IFBhdGgpOg0KICAgICIiIlNlY3VyZSByZW5hbWluZyB3aXRoIGRyeS1ydW4gc3VwcG9ydC4iIiINCiAgICBpZiBEUllfUlVOOg0KICAgICAgICBkaXNwbGF5X3N0YXQoZiJSZW5hbWUge3NyY30g4oaSIHtkc3R9IiwgZiJ7WUVMfURSWS1SVU4iKQ0KICAgIGVsc2U6DQogICAgICAgIHNyYy5yZW5hbWUoZHN0KQ0KDQoNCmRlZiBzYWZlX3dyaXRlKHBhdGg6IFBhdGgsIGRhdGE6IGJ5dGVzKToNCiAgICAiIiJTZWN1cmUgd3JpdGluZyB3aXRoIGRyeS1ydW4gc3VwcG9ydC4iIiINCiAgICBpZiBEUllfUlVOOg0KICAgICAgICBkaXNwbGF5X3N0YXQoZiJXcml0ZSB7cGF0aH0iLCBmIntZRUx9RFJZLVJVTiIpDQogICAgZWxzZToNCiAgICAgICAgd2l0aCBvcGVuKHBhdGgsICJ3YiIpIGFzIGY6DQogICAgICAgICAgICBmLndyaXRlKGRhdGEpDQoNCg0KZGVmIGRpc3BsYXlfc3RhdChtZXNzYWdlLCBzdGF0PU5vbmUpOg0KICAgICIiIiBEaXNwbGF5IGEgc3RhdHVzIG1lc3NhZ2Ugd2l0aCBvcHRpb25hbCBzdGF0IHZhbHVlLCBvdmVyd3JpdGluZyB0aGUgcHJldmlvdXMgbGluZS4iIiINCiAgICBpZiBzdGF0IGlzIE5vbmU6DQogICAgICAgIHN5cy5zdGRvdXQud3JpdGUoZiJcclsgICAgICBdIHttZXNzYWdlfSIpDQogICAgZWxzZToNCiAgICAgICAgc3lzLnN0ZG91dC53cml0ZShmIlxyWyB7c3RhdH17UkVTfSBdIHttZXNzYWdlfVxuIikNCiAgICBzeXMuc3Rkb3V0LmZsdXNoKCkNCg0KDQoNCmRlZiBwcm9jZXNzX2ZpbGUocGF0aDogUGF0aCwgc3RhdHMpOg0KICAgIHJlbF9uYW1lID0gc3RyKHBhdGgucmVsYXRpdmVfdG8oSU5QVVRfRElSKSkNCiAgICBkaXNwbGF5X3N0YXQoZiJ7cmVsX25hbWV9IikNCiAgICBzdGF0c1sicnB5YyJdICs9IDENCg0KICAgICMgTUFHSUMgVmVyaWZpY2F0aW9uDQogICAgdHJ5Og0KICAgICAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgIG1hZ2ljID0gZi5yZWFkKGxlbihNQUdJQ19SUFlDKSkNCiAgICAgICAgaWYgbWFnaWMgIT0gTUFHSUNfUlBZQzoNCiAgICAgICAgICAgIGRpc3BsYXlfc3RhdChmIntyZWxfbmFtZX0iLCBmIntDWUF9U0tJUCIpDQogICAgICAgICAgICBzdGF0c1sic2tpcCJdICs9IDENCiAgICAgICAgICAgIHJldHVybg0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIGRpc3BsYXlfc3RhdChmIntyZWxfbmFtZX0iLCBmIntSRUR9Tk9LICIpDQogICAgICAgIHN0YXRzWyJub2siXSArPSAxDQogICAgICAgIHJldHVybg0KDQogICAgdHJ5Og0KICAgICAgICBkYXRhID0gd29zX2RlY3J5cHRfcnB5YyhzdHIocGF0aCkpDQoNCiAgICAgICAgaWYgbm90IGRhdGE6DQogICAgICAgICAgICBkaXNwbGF5X3N0YXQoZiJ7cmVsX25hbWV9IiwgZiJ7UkVEfU5PSyAiKQ0KICAgICAgICAgICAgc3RhdHNbIm5vayJdICs9IDENCiAgICAgICAgICAgIHJldHVybg0KDQogICAgICAgICMgVGVtcG9yYXJ5IGZpbGUgLmRlYyBpbiBJTlBVVF9ESVINCiAgICAgICAgZGVjX3BhdGggPSBwYXRoLndpdGhfc3VmZml4KHBhdGguc3VmZml4ICsgIi5kZWMiKQ0KICAgICAgICBzYWZlX3dyaXRlKGRlY19wYXRoLCBkYXRhKQ0KDQogICAgICAgICMgUmVuYW1lIG9yaWdpbmFsIGZpbGUg4oaSIC5vcmcNCiAgICAgICAgb3JnX3BhdGggPSBwYXRoLndpdGhfc3VmZml4KHBhdGguc3VmZml4ICsgIi5vcmciKQ0KICAgICAgICBpZiBub3Qgb3JnX3BhdGguZXhpc3RzKCk6DQogICAgICAgICAgICBzYWZlX3JlbmFtZShwYXRoLCBvcmdfcGF0aCkNCg0KICAgICAgICAjIFJlbmFtZSB0aGUgLmRlYyDihpIgZmluYWwgZmlsZSAob3JpZ2luYWwgbmFtZSkNCiAgICAgICAgZmluYWxfcGF0aCA9IHBhdGgNCiAgICAgICAgaWYgZmluYWxfcGF0aC5leGlzdHMoKToNCiAgICAgICAgICAgIGlmIG5vdCBEUllfUlVOOg0KICAgICAgICAgICAgICAgIGZpbmFsX3BhdGgudW5saW5rKCkNCiAgICAgICAgc2FmZV9yZW5hbWUoZGVjX3BhdGgsIGZpbmFsX3BhdGgpDQoNCiAgICAgICAgZGlzcGxheV9zdGF0KGYie3JlbF9uYW1lfSIsIGYie0dSRX0gT0sgIikNCiAgICAgICAgc3RhdHNbIm9rIl0gKz0gMQ0KDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgZGlzcGxheV9zdGF0KGYie3JlbF9uYW1lfSIsIGYie1JFRH1OT0sgIikNCiAgICAgICAgc3RhdHNbIm5vayJdICs9IDENCiAgICAgICAgdHJhY2ViYWNrLnByaW50X2V4YygpDQoNCg0KZGVmIG1haW4oKToNCiAgICBzdGF0cyA9IHsicnB5YyI6IDAsICJvayI6IDAsICJub2siOiAwLCAic2tpcCI6IDB9DQoNCiAgICBwcmV2aW91c19kaXIgPSBOb25lDQogICAgZm9yIHBhdGggaW4gSU5QVVRfRElSLnJnbG9iKCIqLnJweWMiKToNCiAgICAgICAgY3VycmVudF9kaXIgPSBwYXRoLnBhcmVudA0KICAgICAgICBpZiBjdXJyZW50X2RpciAhPSBwcmV2aW91c19kaXI6DQogICAgICAgICAgICBwcmludChmIlxuLT4gLlxce2N1cnJlbnRfZGlyfToiKQ0KICAgICAgICAgICAgcHJldmlvdXNfZGlyID0gcGF0"
    <nul set /p="aC5wYXJlbnQNCiAgICAgICAgaWYgcGF0aC5pc19maWxlKCk6DQogICAgICAgICAgICBwcm9jZXNzX2ZpbGUocGF0aCwgc3RhdHMpDQoNCiAgICBwcmludCgNCiAgICAgICAgZiJcblxuUlBZQyA9ICd7c3RhdHNbJ3JweWMnXX0nLCBPSyA9IHtHUkV9J3tzdGF0c1snb2snXX0ne1JFU30sIE5PSyA9IHtSRUR9J3tzdGF0c1snbm9rJ119J3tSRVN9LCBTS0lQID0ge0NZQX0ne3N0YXRzWydza2lwJ119J3tSRVN9XG4iDQogICAgKQ0KDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgbWFpbigpDQo="
)

call :pwsh_exp "!wosmsg0.%LNG%!" "%wos_decrypt_all%"
if not exist "%wos_decrypt_all%" (
    call :elog "%NOK%"
    call :elog .
    call :elog "    !FCREATE.%LNG%! %YEL%%wos_decrypt_all%%RES%. !UNACONT.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    call :elog "%OK%"
)

call :elog -n "%EMPTY%" "!wosmsg1.%LNG%!"
echo "!PYTHONGAME!" !PYNOASSERT! "%wos_decrypt_all%" >> "%UNRENLOG%"
"!PYTHONGAME!" !PYNOASSERT! "%wos_decrypt_all%" 2>> "%UNRENLOG%"
if %errorlevel% NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
) else (
    call :elog "%OK%"
)

echo del /f /q "%wos_decrypt_all%" >> "%UNRENLOG%"
del /f /q "%wos_decrypt_all%" %DEBUGREDIR%
goto :eof

:decompile
set "decm1.en=Creating decompilation tool"
set "decm1.fr=Création de l'outil de décompilation"
set "decm1.es=Creando la herramienta de descompilación"
set "decm1.it=Creazione dello strumento di decompilazione"
set "decm1.de=Erstellen des Dekompilierungstools"
set "decm1.ru=Создание инструмента декомпиляции"
set "decm1.zh=正在创建反编译工具"

set "decm2.en=Check for RPYC version"
set "decm2.fr=Vérification de la version de RPYC"
set "decm2.es=Comprobación de la versión de RPYC"
set "decm2.it=Controllo della versione di RPYC"
set "decm2.de=Überprüfung der RPYC-Version"
set "decm2.ru=Проверка версии RPYC"
set "decm2.zh=正在检查 RPYC 版本"

set "decm2a.en=while you are with the version of Ren'Py"
set "decm2a.fr=alors que vous êtes avec la version de Ren'Py"
set "decm2a.es=mientras estás con la versión de Ren'Py"
set "decm2a.it=mentre sei con la versione di Ren'Py"
set "decm2a.de=während Sie mit der Version von Ren'Py sind"
set "decm2a.ru=пока вы с версией Ren'Py"
set "decm2a.zh=当你使用 Ren'Py 版本时"

set "decm2b.en=, proceeding with warnings"
set "decm2b.fr=, en continuant avec des avertissements"
set "decm2b.es=, procediendo con advertencias"
set "decm2b.it=, procedendo con avvertimenti"
set "decm2b.de=, mit Warnungen fortfahren"
set "decm2b.ru=, продолжая с предупреждениями"
set "decm2b.zh=，继续进行警告"

set "decm3.en=Overwrite RPY files after decompilation?"
set "decm3.fr=Écraser les fichiers RPY après la décompilation ?"
set "decm3.es=¿Sobrescribir archivos RPY después de la descompilación?"
set "decm3.it=Sovrascrivere i file RPY dopo la decompilazione?"
set "decm3.de=RPY-Dateien nach der Dekompilierung überschreiben?"
set "decm3.ru=Перезаписать файлы RPY после декомпиляции?"
set "decm3.zh=反编译后是否覆盖 RPY 文件？"

set "decm4.en=Existing RPY files won't be overwritten."
set "decm4.fr=Les fichiers RPY existants ne seront pas écrasés."
set "decm4.es=Los archivos RPY existentes no se sobrescribirán."
set "decm4.it=I file RPY esistenti non verranno sovrascritti."
set "decm4.de=Vorhandene RPY-Dateien werden nicht überschrieben."
set "decm4.ru=Существующие файлы RPY не будут перезаписаны."
set "decm4.zh=现有的 RPY 文件不会被覆盖。"

set "decm5.en=Existing RPY files will be overwritten after decompilation."
set "decm5.fr=Les fichiers RPY existants seront écrasés après la décompilation."
set "decm5.es=Los archivos RPY existentes se sobrescribirán después de la descompilación."
set "decm5.it=I file RPY esistenti verranno sovrascritti dopo la decompilazione."
set "decm5.de=Vorhandene RPY-Dateien werden nach der Dekompilierung überschrieben."
set "decm5.ru=Существующие файлы RPY будут перезаписаны после декомпиляции."
set "decm5.zh=反编译后将覆盖现有的 RPY 文件。"

set "decm6.en=Extracting decomp.cab"
set "decm6.fr=Extraction de decomp.cab"
set "decm6.es=Extrayendo decomp.cab"
set "decm6.it=Estrazione di decomp.cab"
set "decm6.de=Extrahieren von decomp.cab"
set "decm6.ru=Извлечение decomp.cab"
set "decm6.zh=正在提取 decomp.cab"

set "decm7.en=Unable to find:"
set "decm7.fr=Impossible de trouver :"
set "decm7.es=No se puede encontrar:"
set "decm7.it=Impossibile trovare:"
set "decm7.de=Nicht gefunden:"
set "decm7.ru=Не удалось найти:"
set "decm7.zh=找不到："

set "decm8.en=Searching for RPYC files in the game directory"
set "decm8.fr=Recherche de fichiers RPYC dans le répertoire du jeu"
set "decm8.es=Buscando archivos RPYC en el directorio del juego"
set "decm8.it=Cercando file RPYC nella directory di gioco"
set "decm8.de=Suche nach RPYC-Dateien im Spieledirectory"
set "decm8.ru=Поиск файлов RPYC в каталоге игры"
set "decm8.zh=在游戏目录中搜索 RPYC 文件"

set "decm9.en=Decompiling file:"
set "decm9.fr=Décompilation du fichier :"
set "decm9.es=Descompilando archivo:"
set "decm9.it=Decompilazione del file:"
set "decm9.de=Dekompilierung der Datei:"
set "decm9.ru=Декомпиляция файла:"
set "decm9.zh=正在反编译文件："

set "decm10.en=Copy from"
set "decm10.fr=Copie de"
set "decm10.es=Copiar de"
set "decm10.it=Copia da"
set "decm10.de=Kopieren von"
set "decm10.ru=Копировать из"
set "decm10.zh=从复制"

set "decm10a.en=to"
set "decm10a.fr=vers"
set "decm10a.es=a"
set "decm10a.it=a"
set "decm10a.de=nach"
set "decm10a.ru=в"
set "decm10a.zh=到"

set "decm11.en=Overwriting existing RPY file:"
set "decm11.fr=Écrasement du fichier RPY existant :"
set "decm11.es=Sobrescribiendo el archivo RPY existente:"
set "decm11.it=Sovrascrittura del file RPY esistente:"
set "decm11.de=Überschreiben der vorhandenen RPY-Datei:"
set "decm11.ru=Перезапись существующего файла RPY:"
set "decm11.zh=正在覆盖现有的 RPY 文件："

set "decm12.en=WOS SHIELD DETECTED, decrypting before decompilation."
set "decm12.fr=BOUCLIER WOS DÉTECTÉ, décryptage avant la décompilation."
set "decm12.es=ESCUDO WOS DETECTADO, desencriptando antes de la decompilación."
set "decm12.it=SCUDO WOS RILEVATO, decriptazione prima della decompilazione."
set "decm12.de=WOS-SCHILD ERKANNT, Entschlüsselung vor der Dekompilierung."
set "decm12.ru=ОБНАРУЖЕН ЩИТ WOS, расшифровка перед декомпиляцией."
set "decm12.zh=检测到 WOS 盾牌，正在解密后 进行反编译。"

set "decm13.en=Decompiling all RPYC files in the game directory."
set "decm13.fr=Décompilation de tous les fichiers RPYC dans le répertoire du jeu."
set "decm13.es=Descompilando todos los archivos RPYC en el directorio del juego."
set "decm13.it=Decompilazione di tutti i file RPYC nella directory di gioco."
set "decm13.de=Dekompilierung aller RPYC-Dateien im Spieledirectory."
set "decm13.ru=Декомпиляция всех файлов RPYC в каталоге игры."
set "decm13.zh=正在反编译游戏目录中的所有 RPYC 文件。"

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)

:: Write to temporary file first, then convert. Needed due to binary file and avoid antivirus false positive.
set "decompcab=%WORKDIR%\decomp.cab"
set "decompilerdir=%WORKDIR%\decompiler"
set "unrpycpy=%WORKDIR%\unrpyc.py"
set "deobfuscate=%WORKDIR%\deobfuscate.py"

:: Check if game use WOS shield, if so use wos_decrypt_all before decompilation.
if exist ".\renpy\wos_rpyc_loader.py" (
    call :elog .
    call :elog "%YEL%!decm12.%LNG%!%RES%"
    call :wos_decrypt_all
)

:: Check if rpyc files are compiled with Ren'Py 7 or 8, and set the appropriate unrpyc.py version.
set "detect_rpyc_version=%TEMP%\detect_rpyc_version.py"
>"%detect_rpyc_version%.b64" (
    <nul set /p="ZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCBwcmludF9mdW5jdGlvbg0KaW1wb3J0IG9zDQppbXBvcnQgcGlja2xldG9vbHMNCmltcG9ydCBzdHJ1Y3QNCmltcG9ydCBzeXMNCmltcG9ydCB6bGliDQoNCkdBTUVfRElSID0gImdhbWUiDQpDQU5ESURBVEVTID0gWyJzY3JpcHQucnB5YyIsICJzY3JlZW5zLnJweWMiLCAib3B0aW9ucy5ycHljIiwgImd1aS5ycHljIl0NCg0KDQpkZWYgZmluZF9ycHljKCk6DQogICAgZmFsbGJhY2sgPSBOb25lDQogICAgZm91bmQgPSB7fQ0KICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKEdBTUVfRElSKToNCiAgICAgICAgZm9yIGZuIGluIGZpbGVzOg0KICAgICAgICAgICAgbG93ID0gZm4ubG93ZXIoKQ0KICAgICAgICAgICAgaWYgbG93IGluIENBTkRJREFURVMgYW5kIGxvdyBub3QgaW4gZm91bmQ6DQogICAgICAgICAgICAgICAgZm91bmRbbG93XSA9IG9zLnBhdGguam9pbihyb290LCBmbikNCiAgICAgICAgICAgIGVsaWYgZmFsbGJhY2sgaXMgTm9uZSBhbmQgKGxvdy5lbmRzd2l0aCgiLnJweWMiKSBvciBsb3cuZW5kc3dpdGgoIi5ycHltYyIpKToNCiAgICAgICAgICAgICAgICBmYWxsYmFjayA9IG9zLnBhdGguam9pbihyb290LCBmbikNCiAgICBmb3IgbmFtZSBpbiBDQU5ESURBVEVTOg0KICAgICAgICBpZiBuYW1lIGluIGZvdW5kOg0KICAgICAgICAgICAgcmV0dXJuIGZvdW5kW25hbWVdDQogICAgcmV0dXJuIGZhbGxiYWNrDQoNCg0KZGVmIF9leHRyYWN0X3Nsb3QxKHJhdyk6DQogICAgaWYgbm90IHJhdy5zdGFydHN3aXRoKGIiUkVOUFkgUlBDMiIpOg0KICAgICAgICByZXR1cm4gcmF3LCBUcnVlDQogICAgcG9zID0gMTANCiAgICB3aGlsZSBwb3MgKyAxMiA8PSBsZW4ocmF3KToNCiAgICAgICAgc2xvdCwgc3RhcnQsIGxlbmd0aCA9IHN0cnVjdC51bnBhY2soIjxJSUkiLCByYXdbcG9zOnBvcyArIDEyXSkNCiAgICAgICAgaWYgc2xvdCA9PSAwOg0KICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgaWYgc2xvdCA9PSAxOg0KICAgICAgICAgICAgcmV0dXJuIHJhd1tzdGFydDpzdGFydCArIGxlbmd0aF0sIEZhbHNlDQogICAgICAgIHBvcyArPSAxMg0KICAgIHJldHVybiBOb25lLCBGYWxzZQ0KDQoNCmRlZiBfcGlja2xlX2lzX3B5MihidWYpOg0KICAgIGlmIGxlbihidWYpID49IDI6DQogICAgICAgIGIwID0gb3JkKGJ1ZlswXSkgaWYgaXNpbnN0YW5jZShidWZbMF0sIHN0cikgZWxzZSBidWZbMF0NCiAgICAgICAgYjEgPSBvcmQoYnVmWzFdKSBpZiBpc2luc3RhbmNlKGJ1ZlsxXSwgc3RyKSBlbHNlIGJ1ZlsxXQ0KICAgICAgICBpZiBiMCA9PSAweDgwOg0KICAgICAgICAgICAgaWYgYjEgPCAyOg0KICAgICAgICAgICAgICAgIHJldHVybiAwDQogICAgICAgICAgICBpZiBiMSA+IDI6DQogICAgICAgICAgICAgICAgcmV0dXJuIDENCiAgICBzYXdfb3BzID0gMA0KICAgIHRyeToNCiAgICAgICAgZm9yIG9wY29kZSwgYXJnLCBwb3MgaW4gcGlja2xldG9vbHMuZ2Vub3BzKGJ1Zik6DQogICAgICAgICAgICBzYXdfb3BzICs9IDENCiAgICAgICAgICAgIGlmIG9wY29kZS5jb2RlID09ICJceDgwIjoNCiAgICAgICAgICAgICAgICBpZiBhcmcgPCAyOg0KICAgICAgICAgICAgICAgICAgICByZXR1cm4gMA0KICAgICAgICAgICAgICAgIGlmIGFyZyA+IDI6DQogICAgICAgICAgICAgICAgICAgIHJldHVybiAxDQogICAgICAgICAgICBpZiBvcGNvZGUuY29kZSBpbiAoIlQiLCAiVSIsICJTIik6DQogICAgICAgICAgICAgICAgcmV0dXJuIDANCiAgICAgICAgICAgIGlmIHBvcyBpcyBub3QgTm9uZSBhbmQgcG9zID4gNDA5NjoNCiAgICAgICAgICAgICAgICBicmVhaw0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIGlmIHNhd19vcHMgPT0gMDoNCiAgICAgICAgICAgIHJldHVybiAyDQogICAgcmV0dXJuIDEgaWYgc2F3X29wcyA+IDAgZWxzZSAyDQoNCg0KZGVmIGNoZWNrX3JweWNfdmVyc2lvbihwYXRoKToNCiAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgcmF3ID0gZi5yZWFkKCkNCiAgICBjaHVuaywgaXNfdjEgPSBfZXh0cmFjdF9zbG90MShyYXcpDQogICAgaWYgaXNfdjE6DQogICAgICAgIHJldHVybiAwDQogICAgaWYgY2h1bmsgaXMgTm9uZToNCiAgICAgICAgcmV0dXJuIDANCiAgICB0cnk6DQogICAgICAgIGRhdGEgPSB6bGliLmRlY29tcHJlc3MoY2h1bmspDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcmV0dXJuIDINCiAgICByZXR1cm4gX3BpY2tsZV9pc19weTIoZGF0YSkNCg0KDQpwYXRoID0gZmluZF9ycHljKCkNCmlmIHBhdGggaXMgTm9uZToNCiAgICBwcmludCgiTm8gcnB5YyBmaWxlIGZvdW5kIGluICd7MH0nIi5mb3JtYXQoR0FNRV9ESVIpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgc3lzLmV4aXQoMikNCg0KdmVyc2lvbl9jb2RlID0gY2hlY2tfcnB5Y192ZXJzaW9uKHBhdGgpDQpsYWJlbCA9ICJQeTIvUmVuJ1B5IDw9NyIgaWYgdmVyc2lvbl9jb2RlID09IDAgZWxzZSAoIlB5My9SZW4nUHkgOCsiIGlmIHZlcnNpb25fY29kZSA9PSAxIGVsc2UgInVua25vd24vb2JmdXNjYXRlZCIpDQpwcmludCgiRGV0ZWN0ZWQ6IHswfSAoezF9KSIuZm9ybWF0KGxhYmVsLCBvcy5wYXRoLmJhc2VuYW1lKHBhdGgpKSwgZmlsZT1zeXMuc3RkZXJyKQ0Kc3lzLmV4aXQodmVyc2lvbl9jb2RlKQ0K"
)

call :elog .
call :pwsh_exp "!decm2.%LNG%!" "%detect_rpyc_version%"
if not exist "%detect_rpyc_version%" (
    call :elog "%NOK%"
    call :elog .
    call :elog "!FCREATE.%LNG%! %YEL%%detect_rpyc_version%%RES%. !UNACONT.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."
    call :exitn 3
)

echo "!PYTHONSYST!" !PYOPTS! "%detect_rpyc_version%" >> "%UNRENLOG%"
"!PYTHONSYST!" !PYOPTS! "%detect_rpyc_version%" %DEBUGREDIR%
set "_rpyc_rc=!errorlevel!"
if !_rpyc_rc! EQU 2 (
    call :elog "%SKIP%"
) else if !_rpyc_rc! EQU 0 (
    if %RENPYVERSION% GEQ 8 (
        call :elog "%WARN%" "%RED%v2%RES%,"
        call :elog "%INFO% !decm2a.%LNG%! %YEL%v8+%RES%!decm2b.%LNG%!."
    ) else (
        call :elog "%OK%" "%YEL%v2%RES%."
    )
) else (
    if %RENPYVERSION% LEQ 7 (
        call :elog "%WARN%" "%RED%v3%RES%,"
        call :elog "%INFO% !decm2a.%LNG%! %YEL%v7-%RES%!decm2b.%LNG%!."
    ) else (
        call :elog "%OK%" "%YEL%v3%RES%."
    )
)
echo del /f /q "%detect_rpyc_version%" >> "%UNRENLOG%"
del /f /q "%detect_rpyc_version%" %DEBUGREDIR%

:: Display all the variables in the log for debugging purpose
call :DisplayVars "RPYC after detect phase"

REM unrpyc by CensoredUsername
REM https://github.com/CensoredUsername/unrpyc
REM __title__ = "Unrpyc for Ren'Py v8 and higher"
REM __version__ = 'v2.0.4'
>"%decompcab%.b64" (
    <nul set /p="TVNDRgAAAACXoQAAAAAAACwAAAAAAAAAAwEBAAsAAACqNwAAcQEAAAcAAxW0KgAAAAAAAAAAb1eqASAAZGVvYmZ1c2NhdGUucHkAFHoAALQqAAAAAG9XqgEgAHVucnB5Yy5weQDBkAAAyKQAAAAAb1eqASAAX19pbml0X18ucHkAGi8AAIk1AQAAAG9XqgEgAGFzdGR1bXAucHkAviIAAKNkAQAAAG9XqgEgAGF0bGRlY29tcGlsZXIucHkA+nQAAGGHAQAAAG9XqgEgAG1hZ2ljLnB5APQyAABb/AEAAABvV6oBIAByZW5weWNvbXBhdC5weQBEZgAATy8CAAAAb1eqASAAc2wyZGVjb21waWxlci5weQBkFQAAk5UCAAAAb1eqASAAdGVzdGNhc2VkZWNvbXBpbGVyLnB5AJwVAAD3qgIAAABvV6oBIAB0cmFuc2xhdGUucHkASFcAAJPAAgAAAG9XqgEgAHV0aWwucHkAc54DKHglAIBbgICNMRC0fUUAMkQAMwAAb2SOlj0FLouCpEOEJWk7qW5NQggz3YJEltC3b37CbYQTxs0PjeM0goXDzlfpq/JVAGlUGYnMABQhAPLi90l3UpWz772SeWbe72R+Lwz+fi/MzL1tmPvJUhQilYArgOpaXQlXVNLKqjrlG3wAL6AIkKj7+9qk5Yo39zVIyyru2FddI/rPVe64a28qFrCQu31DWpBw7rsZhZznri4hPvu2+5kbycnfX//9wu0DAEQzVUUAVm5Q+33nvb57nGu9/fPerZnq3bKys7LLJcy7u7yVulQlJHWcjimpMg5KSQANE9uASYbYIjQoCWjTFGMCEMkPAjQPASHKACSCvEIACfEBA0V4F+3XkM1gc5PQdJ+6Z86ZXTaMZpnIaDO0PORov4/4IDl1c908IOHqPHXk9sSwO4zyjdniNAJ97gNMbkvPdTYe7NBsZ7NOHTu5WT9mprL3mXm9zbeZdTo41+15OTs+s+JHfnQblHMTdmx9OsrLHmfy+95GMBrtHIedB1rbrQZBtsfdIiClLXvOp9HDuZl36+SM9Dd13M8bHrjjfmgQRf0/syzu1mdxS67j8hD8PgHw7K8D2mXv3s3NUYEyUtrYZhqEdn8H1+l2oCLAhaL8sf5DoiC9GoIbMUF3VCgPnotDG5z5t+2x7svtjnSQOoO+9Y8IQ7ZRK33Q2Xaah3BrZXcNL57ukXAgduTHlQgT0AaSlSOaMGlEqJUzNSBBiOuBSiX53ZvI5uRGJPSiS3uYY+uP+UFKkKjehhnnPUesBLdxAYzD/RpIMHgXfDrw59g9n5OtHJ7fnLeN83s5hEHQXZcgYxp2zWymh0Ze6/V+h8un6zA0JJm4o9CG768YOmo+4fYG/cOjLMvcvvfUD3jJXg8yV5jNMvDL/++VnTLd5JZ8UGdKi/UlrzKXzbzwZxbw9F0yg/9Z9cGg6pl+elee77+DH/4pxKzmHS9zwH9+h75XZcy5smhNuXy3PN6FHz2bRdi7f+fSl8+yGZr5UHLw1fF+iw9WI2Jl3ww80p8c1HeXfpXCqIcaem939frwQ9IybgwSi0Fk9yz807N8pgMvlzHlzEUkIe/f9xvG8L1VI4aUMCzGTVHrFqRf/pQ/GmJsmXO04eHwkqieyWXNUMuTPuYarB99/KRzbykto1559xhJOyPKlj9H7nIxThhyEcpk3uy7N5QjIQ4vWantH9IkvYJPzbaO/Es5OeQIlRA0Pp9xNfDUBNKtIhzLl5DJ7t0Gyu/0yAyXb7fvzBTZW142OyGULCXazlsp4h/vXtGvFHWxlGZSBnhYdma7PxSu72Yz+afMe9CcNfo3NB9cHB2KAjoNyuS8tenlCnYHAXKZHc6zek4xCnsjbeDR/JtnrnP/R92dJ/9hZ4H2xs3OGl8nGQR1ns/QUHdwbJzY02LepHV7WH87cNA7zpo96c4uZND7gKSL5oJB6Nlee3jrwTvZPRACBRk8IDogo7k7Rjo9E3tAC0jQdNC2OihixrAb8PzkJtrkoh8/SRwrBIoQqIfYbZdSfMjb7lYo4WxMGvclRonG9HLGt9dxdYmtGYMjsps8A2lJTobVr0QmT3CTeCUKSAIGRFdRgmiMEqKanwzkjDcEMUZR8zxgiNcL1XBuN8+0E70HjJqV5F+HGb6fbV7c0DSYzhsX71P15Q+cZLZjGzAHBrXF/I8OO/M36Y7BJOiHxI6ZUxBT1OR2VRQIZ8Dv0D7fbMHT54C2KoBzjhIsxcdERUnetIfvLSrl55Efq44xjYTDcDN0k0ncDr1Bk8zeB4c8aV4vxtF2/WTImkjp7kixozu2S/4eA9cYuu1t2BJRdts+NbQTwHmt0wMurFeUaoiaeMppSkNJcNSgtheUJreZF3ke6sl+CdhpDrIjJvxITbc5B2krBNdrm+vgn9CK/cqOw+M+C0eL25Csp37atP98uvSKxpozI7G8Sz/cJLk71vGDi7YYq0pqu77l5FDuuiqg42FOqIwPVKYuZd2dG9S6dQlckOT4fCIQp28d5dId32uXV0IWlBNGB7oxvzEdXIrSyJjfc2/0/2u4yXvMyTbLukPCleOBC4UjQ/nxf4B1ytzBUfbW1WEZT4DDjf8dVz0vGQdHZmo1zaTjbyVSFHBDTsubOQj+G0Q4m7/praOuj+aC25nZDHsr4Mmd99ykNDVKZk7wuOj09yAGNKVNXIJQPk8qP7xkXm9C79ZdHYWdA+wO5WbiB85iUI1EK+wN7c0y7z+Z6gMC5mc73vAKTnQeYaNGNzkLuVIQZCs/hWxvkzcj7TpGN/VpDwseZT8Nfzb+OCn0G5zZECKYG4pFso008X8iiRkinPMnDt8oEdK/cMJu5C3W+VFnE0TgKOiyPumFtMb6/CXlXQzegHQtEdDmPR4xnt6R4oa1cT1qxhTeXEurfYCmOXyWW4vON+18/IWnDP9/PTwvFtAmRV66b+IsFkzQyulupIrpV8JD4VxpaANCmqO0CjVG1XDK1E5M6KBwtEUplGEIKceuaMXuZqhaZteNJBmZhwuo24fLXV17jdhNcXZNMcnxBpI59yRfrbFR0Wl5gkbda7tfwMw0HBtm3HBal3/27fnxxyabZxrAsaEZGzYWyYLuIZjv5nq7zzNJ3XqvnahPU5ID1uwp2lKyAin9ssrAVAMvrPOkYoT84/qO8M7MWqbKpCJRFhK48nLgxwB52xpywhaqryKkIURSIJuGiaW0wh/pZ0jzRWsurU/HnM9a070UlGd7JUs2aUKnbdl/1sKw7EoGxWx1NrsDH6UE+e0dMgsuBRDPvyse8yTo0fblpqgv+pMQ6ioPaYtH5xNoJD09gDd1mE3Q4E2s7c5WESRVQsQeIL3ehHMsFX0wqZ/otsY9S/9H01CrqWqOolqpUYpcfil56Yubnyg7u2M25Vs3ZzhkP6lGs7e87bRUOq1caiavoofpI0sqWOlLakxufPYcarw/nWrWo7LyzjdusW5zrdNjH/U5P/KzYe1ikrpseKkP9Wt4jlPzHGycG7uLEFN/a5zJn7MZxrnxnue8Obp9ADPB3nwjsqab4pGsGL03RGgdZmDBMrOz6fTaiqUK3xE6Z/uAf9vRWnwTs6l/Splo/nhVy49thw96vGQGlxMm+3xWh+zerdPqd51+l4qCVH04cUZoRe1mTT45gxRZkf7sxKtB4KN1mIabn9OpmVlW5myO+sFbtuIj/nxV3KO8Q+hvHqloYvJxFc3srx02bSjOLLRx7f+Dm8lnszzamA3/C6VZ3R8yPXR7sqxfkNgqDBMTfNQzMQkPNpShSl1NIUhINVYMGgcphOidrB1Io4F1Kf9PsV9Rs6RSnqcO08z55O9lUuqoEb+Bb659DrQIrm284lDuGrF3EKFCbxtqizL+uCoBzHCQg57cFbxpFq1MI9bEiLv1Y2GNrRm7d8k+eSnz5N7aWT47/NP/2nvOLLi2LEKiPG9De/kgIJNg1H6xub8fpqJIYeHCgrKIc540OmwXYDYviEmCB7ub/+A8+eI/ncGeuxz05yYe64e4bj/6K0uf/C1Pd998+f7HBp7BZ7/w6perf//qMKyxM5rsN7zJIvse/KE3yJsi0mxguEBa8f4z63Nyh+y9dBrVo0FakI49z+d8+1+IF2Kgvaj2at52b2j5n2V786BEyVjOs6xPgbsO2nJ2duEseXtErTaPQ9RqBym7k1oPcP2WbLP3ZQT5Xx3tP6vQatvPtLObeXE/Dv7pzftot12dirMAHo7u8J/Yzpr7Zmu2nSrcAh9iABtn0Ntd7Nv9E1sSCd4i6JjA0Ywyewhkz44AzELHe1RTPyP8ZjA0snjmon3Ps5r640gBdK/Nk+G9QauG1LGniC/T25GgGZUVEUwa8ZsdMTsKmtNXp8OA55qc7MXgQ7Z50Gbfw0D4ynFdtbRwIzjHsXKSn3wW86qeByrlIhzOZi+lgdfCVXoubel2TlZCW+Wc10VmN9yyzfTVC+Shm63ozp9tWm31Ylq2c9/vlJqaQbrUmFta1+MmDuOsXdXvAbrwcM957K3CQUvSbJFqhphzwhv6seO08jnSmw9RZHdvNXA9MgIEfNgFJWOyFP9eK0DRd1pnOcek+Amg8I974RBnQqj3lMFcLRhcUR5XdVrYmvfO791DuCWx2c6SOzITDzkG7hBnBh13KOZIsBuPPeu9O275qyfqIjH9KikO6KMoCmgPalRkvDUjPOGRdB97VGgZOFD7JszBDNOZVck/Z8bPR9/YERkubsIclInZU3Y2tJJKYsHHCSKu3lfhI6NYbZhm2qHadjj/b04Tf3xisbNqfucjqnHw8/ISerj6qd4d/PTD9xKd7FUa2fbUjv+0N/coBICs/O2Epz3xJ9IUqNtFMGsmIVO95bnkUETuOm3hXM26i9976XlE467bBzyL0EVNwvAHgp/NMV4m6owS8m25ToZSSQtw+jsL7Zcnolu6HSnedsgGS9BtESsDeZwmHbfqa0hEMfVZGTagS2rDBlxhRUeRD31og989nh+dfZ2x4hvPeddWpVj+klKIrNydGdxFquAKDm4yytkXbv0w34Yfua6MNw+vvt8SjwvgBzlAXe/fWiGGoXNgG0KjOXfD4qxWLSJ2kq588Tbwdm6PyXMI7pKm7t41I2RDI+hfL06hKLVPIHUMsSTpE3opqOzJhc5M1SRHBtkohkfMmbL9kYMho8bIE2zaAdijhrfZWtaMjmEDegvUpIeYaqGDzey0s7EaT5nbgvK62F8Zz7ZmIL/pNzTJCNdTzqUZO//suHZ6JbxqHplKIiz//n7TEN10UsPZSJf0ZP1oA6znS8WNCDW/ybDmxiMbD6HlAwo/OipzVxp/5N5hK+B0FeGzS4d3c1q5IKcI8YAkwyOyhetSIMi5vAx/E95hlbdhg0t2oly4efwWLDL4HDlEylKG4tv+surAZMajEDekpdvdwJwpWzJRz25v1tOSi96DNuW++gLs6pyb5B9QLT8kV+5PCiSYrnBIG700VsZJpjH+qAjwvHLkh8E9xQXy7TQKgZqIPiQv+S3q/xVu6QZmROr9JRzCTMoA3XcuVV/8gQLZjFk+deQ50teD1AjSd5UzmggPlL+61NxjmU2dk2DFKED3VVW/wbczF9AFygIaGiCPhOypf2yle9BNViYFJ88K2RKtbmMIuWV6tQa7mZARUE6CSCdmaif953Z42jDKUAMXo/0qIcB2miT59io+XYviUEIU6i148+KjAkJtXXqSatZzrsVj3aNWKXoGYXUqGS2PTUZiwRCwJWflY5OZ/b6zMlpOE8rsXtrO0OfDTnYd6Ct7KwdG2T8Hqkyk5ZebGWci8pmzPtrVz3x33wzbTGU2O7djU9rUiIbhep97U8k4o7a2ex1zJNeub47eHLw54Vwdz5nactwNi03vFhtbduxRVF6T6C/paJ+RN9o3/xe7a4SrZw6dXRCd9jSWXYJy3UnfsMYkhuwzmneygYqEEiNKpiv8lLU65Jw/sXOC+EFYB7EidZsZP4UVGmRSFKo689gTZYjgKIfIyFpD6/ljnmRQqBDX/+iFXRvRTzRx5MVdwKXeSJ2fzzuGG5UFQQrFWObfi+mq1SxxXZ9hSamS6pwYr9Bbtgrn5Jqs9aEhyVlJs0xV9k/kb3MW7HALpW1yxs7/pD3WKUO1RDGMyOutImOGFX9HenLt2zrjpBxm86baTT3L9ZzZEuvE8aNibBGIYmM7dO2t9iCA8ARO7QlqBPRc9ImnU3NH357P6/dmcNU9h+NTpIs5JznMjDiQxQ3ggc1zZL256MYgdZTI39pncfrKlHsvT0Hs3NQfHpmRjP6bU6eaYUbsiCjduCf6XWBiFbU3IL4BI9gQxfk/5dJAtjR5do+DuVZMs/TqpENNVZa+V2Pae5lxMIlJRUE34ANSL8hn+dP3px0ohewE4K4NL1WukXL6D3PqApEKE/5gxbMRenw900YjqHlIxM47Qt3pRAvDurPK2sFkcAQ/8Wus4X2zMv3n4cWzQXDlae6+u0o6djLhIK8n8VwZC2pPokSceqIEbKHHhKTI4Tt+Bj2zKQHWKNZVPqqqe4bfWslONp3WdaIUQDmRmZ/joUbdkSfSd7cOIZ0ahndrIMzf/NBnapMBzUyXclYhM9xmdi+3OzaUnyF/8jFGIktUnerzqbY+JoY19aAhKhk7vCuSuh3tEDtDkkaZnLMG/BZvo2YYSm5p41Dg2NoAJUnIxkQ5d7dJhzRO0q+qfEM4nLR6eopEYRwcovSPJ0IQQaVxhELbe+gW7/MfVvFwwKAGQaJ2cSeucCryiSmN7cSBEEzfo5rNInCcwoDnNwmzFN6dNHgi6ooR7O+kOv6nws6Pwx7AlUUrT25uxNfJEnzS4VCov3G3sBSStiwvAJzPVY+UUhiQ4CexiXcFRitcvx4A/qtfPVJqXCF921uwCHA7i2gPwF3IMeMNitbYc4i0Bi1Nl+NNDy4qRe0HUE5HRFmcPd4xVPJp04yhuyCJpPOowoJjjidyDdzmJQM8z6vTM3Sj1Jxqsw5SFgMchYZ7E9xkZE60xm3/Puka1yE27Wp4Puvb/9PjofmzRCoBe4OkfTwi0S0vHyoupqqVuQNT7k8LoP1BI/rtmSme7gJU4MT2fSH9623CQq4Q3iu2fuOG4/+gsYx+bPV9boG/BbAOfFTOcp8wnVLivdu5s0rKtmivUeDKALQjncmx4jnony1RFRbpvPUSCJz+2X3pVSDOB4W8qd579bTQ1oGdV5Mldve7dd/AUdDGI/BjUsiONFeyhdiKqpNsasMTqiaeFlZaIZWr/kSzkUJaMuZUqhwDPuDAOWD6l/spnRaYrub/k9ogPodUz+dgJ9rgy+8FBWqrZKxtSC6SQtQwm4g1choc4v/r2tbZ6Rr1uAYdLS9lHx1IRtd+glVa5yfZLyhhvja4VSCr4zrttbHI1Bi+W50U1OuXo2aSidQ0B9rTWuQS+QvyPLApOfrzp/cPbIlKAfO+RZfRtSezSIblBEupHdkoHRra/YbORoGttHPgRtz1dpnYl7/hfTdZ+12pRqBdkJDYmAoSeGb1MikP56UF7CINGEBXKByBkBCi3erR6vXxC6YshtbtsA1jLi6k7hLIztyWax2W3e/bTAzopyNt"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="Ri6yh69IZUxiC9N1uUyES10x+f8k45Nv0onx+H8P+qQUlI3DHKAR8IDNpvKCO0wD/UMf3DHunT2LLy3PZP7Q/oIZZyEdeJNt/VruX7Ob7NZEUWeQ6jjziP0dNWcypGN4qkDa8SRS4lAF2xeTR9L0kT9LggD76gM7VwKcOkCXqm3aHoeDjbPTpxxFey6j3YDUYiZFPIoQmC2OJuWW79bRufI4rfXXfcwvc2eAUGCZ6XEbbMtGN/CspUTUcgoBlwF0RgOekdLApOYkWptoyUcAKjSQiqDmom3QFFZgaR3N00pGPJyvJkGoG/ORUdg3hx1Hh+tTGHgX14NFy6TNKg7uWnTbS/H5Lsz3SfsTHQ+izpbkxc54zE90h1wp/nx1fzPoQb3HfpPDfc37yh7mNR2yW4t74MhPuEEOdx24gB56FHJgwMtWK0/OCz2Ogvw/Yz7H68P07ceTv0Y/9RNP6ivl9eEDNECSPdPMX90SV0OX9mP79/B7QvV4agwOJ25/j6Z9Ll8vMV/DqjCdSge2OLVLkEbL7q8rSy0RipmM7j205EonXOJ/U91eGgxYV6tDFU8LmUZMPbnta3od/QkXT2PGdhdh6OGaVhheA1d+Va5mRKUfj1bZDHJysF66RmQY3ubP/FgmMljhyjFhOAcbx+tmMaZ5sBubWmVfaMrzgLBG0Utp+0mtVMf8lG8wzNGbZLzORHWwP9IMRMNOzawvjfTyU6EN6FkH0c5PN31mxiu9QINt8TtL1+pX/a3BBEVxEE9M8epc37ld94xiBfXK8EaA1ztkFz7JQru2YpnxDatSyuHYSFZ/ZWAlg3G5I/Ucbim4ByQUmPLDbXtcei2CD0MxGJSYgFD1g/K5QIHJlYMWu5QWA/+2ReSuJAO20baYMZFY770m1smAlDuT7psGWOS42I8JMYljEHc6rHt/qbMUi5rlHv9jiIskyQIHBJFYePfXz/prPvodg4hRqYMHmdiPtuEF9sTRPavVMnM9WpM7pC4CJz9XeYFC0cii/ujvHztm6Kbym/r/s+QDgaqkCULnq73F2KFBbHFwcwgdozk+nGVhjmu3F6yRvXmNcHJllT82lOq0DdmoRo3t/LMe/NL6QaEcTSuGOsRC1FZ102CQjNCYGQlDnDoezSAyiQwyi69biWY3mb0/QTJGVOZHWRrjgRm5rhMx07BgV7NU5NkiwSTAAGkhO0ZZ0kIoI10O4tyEUrDqDHjLsRQkwGSSdaii41hlW7Dmizl6ciWxossJI6HAAMzOiS9Te/GMLQTPxr4i1WYYxvofMgf9zKmSjGp/nI+A8ZRu8FLL1WvWZD7+ytks397KkeTPqCQJW5/4X+hLNhAvGTITZObeujBEbxAepIB0EoUMl0nbv0MMNeq7QtXePt276+4YJtvT0LpgQ1oy7DS2T8GMnvoPif5JY+NrXJsK8vcJxGdUtue9FWaKvzz+YjrVfBSvsDr5UVCr4pKc/XlWXyIZgx/3Vi+mEldbp4QrlfAHLgQPHCaoLqYQxev3vEx/xI/FU6DyDXJCKafTo2FMvw63jDdCMiyWlmbIKRS/tYapW9h03k+a8zAoIxN42ZdDci1hEhQFzwPJ9XeR6So2mtlVbc7DVPNWCsRfnQeacKBXYr6Ta6+OZrd91nqLltUYPq7WsyaV9SJrITxznep8wGKq60e4j0hIMiaCWlklIMXOYEaqpVAiU0doskhsKOJRUHffxzj8+GhQFpCjirFV67q7LRbPJq/GUXMydPdnCkWmSXxwmindg41Heg4XzuryVwu9T4AKw5IFwj5cmOTWknfzWYABxSphw3DXGBjaMgCHhAc7HUXlerKKISCQwBWvEza0/89BRSux1k+d67ioOGK5CR2fiW0od6/HB98y0wUVVG2xzAyOT4TOk7kB3ABKOKYgH9BSuC9bIypl1F7t/BbceH6GprFoMwEXKL1IFZGFfJlBzOAL"
)
set "OFFSET="

call :pwsh_exp "!decm1.%LNG%!..." "%decompcab%"
if not exist "%decompcab%" (
	call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%decomp.cab.%RES%. !UNACONT.%LNG%!"
    call :elog .
	pause>nul|set/p=.			!ANYKEY.%LNG%!...
	call :exitn 3
) else (
	call :elog "%OK%"
)

if %OVERWRITE% EQU 0 (
    call :elog .
    call :elog "!decm3.%LNG%!"
    call :choiceEx "!ENTERYN.%LNG%! " "OSJYN" "N" "%CTIME%" "-rawMsg"
    if errorlevel 5 (
    	set "owrpy=n"
    	call :elog "%INFO% %YEL%!decm4.%LNG%!%RES%"
    ) else (
    	set "owrpy=y"
    	call :elog "%INFO% %YEL%!decm5.%LNG%!%RES%"
    )
) else (
    set "owrpy=y"
    call :elog .
    call :elog "%INFO% %YEL%!decm5.%LNG%!%RES%"
)

call :DisplayVars "RPYC extract phase"

:: Once converted, extract the cab file. Needs to be a cab file due to expand.exe
call :elog -n "%EMPTY%" "!decm6.%LNG%!..."
mkdir "%decompilerdir%" %DEBUGREDIR%
expand -F:* "%decompcab%" "%decompilerdir%" %DEBUGREDIR%
move /y "%decompilerdir%\unrpyc.py" "%unrpycpy%" %DEBUGREDIR%
move /y "%decompilerdir%\deobfuscate.py" "%deobfuscate%" %DEBUGREDIR%
if not exist "%unrpycpy%" (
    call :elog "%NOK%" "!decm7.%LNG%! %YEL%%unrpycpy%%RES%. !UNACONT.%LNG%!%RES%"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."
    call :exitn 3
)
if not exist "%deobfuscate%" (
    call :elog "%NOK%" "!decm7.%LNG%! %YEL%%deobfuscate%%RES%. !UNACONT.%LNG%!%RES%"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."
    call :exitn 3
)
call :elog "%OK%"

:: Decompile rpyc files
call :elog .
call :elog .
call :elog "!decm8.%LNG%!..."

set "_dec_opt=%OPTION%"
if "!_dec_opt!" == "6" set "_dec_opt=4"
set "clobber="
if "%owrpy%" == "y" set "clobber=--clobber"
if %PROCESSALL% EQU 0 (
    if "!_dec_opt!" == "4" (
        echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% --try-harder "game" >>"%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% --try-harder "game"
    ) else (
        echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% "game" >>"%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% "game"
    )
) else (
    if %NOBACKUP% EQU 0 if "%owrpy%" == "y" (
        for /R "game" %%f in (*.rpy *.rpym) do (
            set "rpyfile=%%~f"
            set "rpycname=%%~nxf"
            if exist "!rpyfile!" if not exist "!rpyfile!.org" (
                call :elog -n "%EMPTY%" "!decm10.%LNG%! %YEL%!rpycname!%RES% !decm10a.%LNG%! %YEL%!rpycname!.org%RES%"
                copy /y "!rpyfile!" "!rpyfile!.org" %DEBUGREDIR%
                if !errorlevel! NEQ 0 (
                    call :elog "%NOK%" "!LOGCHK.%LNG%!"
                ) else (
                    call :elog "%OK%"
                )
            )
        )
    )

    call :elog -n "%EMPTY%" "!decm13.%LNG%!..."
    if "!_dec_opt!" == "4" (
        echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" !clobber! %OFFSET% --try-harder "game" >>"%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" !clobber! %OFFSET% --try-harder "game" >>"%UNRENLOG%" 2>&1
        set "error=!errorlevel!"
    ) else (
        echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" !clobber! %OFFSET% "game" >>"%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" !clobber! %OFFSET% "game" >>"%UNRENLOG%" 2>&1
        set "error=!errorlevel!"
    )
    if !error! NEQ 0 (
        call :elog "%NOK%" "!LOGCHK.%LNG%!"
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul

:: Clean up
call :elog .
call :elog -n "%EMPTY%" "!CLEANUP.%LNG%!..."

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)
set "error=0"
if not "%unrpycpy%" == "" if exist "%unrpycpy%" (
    del /f /q "%unrpycpy%" %DEBUGREDIR%
    set /a error=!errorlevel!
    if exist "%unrpycpy%c" del /f /q "%unrpycpy%c" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
    if exist "%unrpycpy%o" del /f /q "%unrpycpy%o" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if not "%decompcab%" == "" if exist "%decompcab%" (
    del /f /q "%decompcab%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if not "%deobfuscate%" == "" if exist "%deobfuscate%" (
    del /f /q "%deobfuscate%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
    if exist "%deobfuscate%c" del /f /q "%deobfuscate%c" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
    if exist "%deobfuscate%o" del /f /q "%deobfuscate%o" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)
if exist "__pycache__" rmdir /q /s "__pycache__" %DEBUGREDIR%
set /a error=!error!+!errorlevel!
if not "%decompilerdir%" == "" if exist "%decompilerdir%" (
    rmdir /q /s "%decompilerdir%" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)

if !error! NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
) else (
    call :elog "%OK%"
)
timeout /T 2 >nul
goto :eof

:: Drop our console/dev mode enabler into the game folder
:console
set "unren-console=%WORKDIR%\game\unren-console.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-console%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!"
call :elog "%YEL%%unren-console%%RES%"
call :elog "%YEL%%unren-console%c%RES%"

if exist "%unren-console%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!"
    call :elog .
) else (
    >"%unren-console%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KZGVmaW5lIDk5OSBjb25maWcuY29uc29sZSA9IFRydWUNCmRlZmluZSA5OTkgY29uZmlnLmRldmVsb3BlciA9IFRydWUNCg=="
    )
    call :elog .
    call :pwsh_exp "!choicea.%LNG%!.." "%unren-console%"
    if not exist "!unren-console!" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-console%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our debug mode enabler into the game folder
:debug
set "unren-debug=%WORKDIR%\game\unren-debug.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-debug%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unren-debug%%RES%"
call :elog "%YEL%%unren-debug%c%RES%"

if exist "%unren-debug%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!%RES%"
    call :elog .
) else (
    >"%unren-debug%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KZGVmaW5lIDk5OSBjb25maWcuZGVidWcgPSBUcnVlDQo="
    )
    call :elog .
    call :pwsh_exp "!choiceb.%LNG%!.." "%unren-debug%"
    if not exist "%unren-debug%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-debug%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our skip file into the game folder
:skip
set "unren-skip=%WORKDIR%\game\unren-skip.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-skip%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unren-skip%%RES%"
call :elog "%YEL%%unren-skip%c%RES%"

if exist "%unren-skip%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!%RES%"
    call :elog .
) else (
    >"%unren-skip%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KDQogICAgIyBNYW5kYXRvcnkNCiAgICBfcHJlZmVyZW5jZXMuYWxsb3dfc2tpcHBpbmcgPSBUcnVlDQogICAgcmVucHkuY29uZmlnLmFsbG93X3NraXBwaW5nID0gVHJ1ZQ0KDQogICAgdHJ5Og0KICAgICAgICBjb25maWcua2V5bWFwWydza2lwJ10gPSBbICdLX0xDVFJMJywgJ0tfUkNUUkwnIF0NCiAgICBleGNlcHQ6DQogICAgICAgIHBhc3MNCg0KICAgICMgVW5zZWVuIFRleHQNCiAgICBfcHJlZmVyZW5jZXMuc2tpcF91bnNlZW4gPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX3Vuc2VlbiA9IFRydWUNCg0KICAgICMgQWZ0ZXIgQ2hvaWNlcw0KICAgIF9wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQoNCiAgICAjIEFsbG93IEZhc3Qgc2tpcHBpbmcNCiAgICByZW5weS5jb25maWcuZmFzdF9za2lwcGluZyA9IFRydWUNCg0KICAgICMgRnJvbSBKYXNvbjogQ29taW5nIG9mIGFnZQ0KICAgIHBlcnNpc3RlbnQuZ2FtZV9jb21wbGV0ZWQgPSBUcnVlDQo="
    )
    call :elog .
    call :pwsh_exp "!choicec.%LNG%!.."  "%unren-skip%"
    if not exist "%unren-skip%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-skip%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our skip file into the game folder
:skipall
set "unren-skipall=%WORKDIR%\game\unren-skipall.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-skipall%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unren-skipall%%RES%"
call :elog "%YEL%%unren-skipall%c%RES%"

if exist "%unren-skipall%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!%RES%"
    call :elog .
) else (
    >"%unren-skipall%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KDQogICAgIyBNYW5kYXRvcnkNCiAgICBfcHJlZmVyZW5jZXMuYWxsb3dfc2tpcHBpbmcgPSBUcnVlDQogICAgcmVucHkuY29uZmlnLmFsbG93X3NraXBwaW5nID0gVHJ1ZQ0KDQogICAgdHJ5Og0KICAgICAgICBjb25maWcua2V5bWFwWydza2lwJ10gPSBbICdLX0xDVFJMJywgJ0tfUkNUUkwnIF0NCiAgICBleGNlcHQ6DQogICAgICAgIHBhc3MNCg0KICAgICMgVW5zZWVuIFRleHQNCiAgICBfcHJlZmVyZW5jZXMuc2tpcF91bnNlZW4gPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX3Vuc2VlbiA9IFRydWUNCg0KICAgICMgQWZ0ZXIgQ2hvaWNlcw0KICAgIF9wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQoNCiAgICAjIFRyYW5zaXRpb25zDQogICAgX3ByZWZlcmVuY2VzLnRyYW5zaXRpb25zID0gMA0KDQogICAgIyBBbGxvdyBGYXN0IHNraXBwaW5nDQogICAgcmVucHkuY29uZmlnLmZhc3Rfc2tpcHBpbmcgPSBUcnVlDQoNCiAgICAjIEZyb20gSmFzb246IENvbWluZyBvZiBhZ2UNCiAgICBwZXJzaXN0ZW50LmdhbWVfY29tcGxldGVkID0gVHJ1ZQ0K"
    )
    call :elog .
    call :pwsh_exp "!choiced.%LNG%!.." "%unren-skipall%"
    if not exist "%unren-skipall%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-skipall%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our rollback file into the game folder
:rollback
set "unren-rollback=%WORKDIR%\game\unren-rollback.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-rollback%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unren-rollback%%RES%"
call :elog "%YEL%%unren-rollback%c%RES%"

if exist "%unren-rollback%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!%RES%"
    call :elog .
) else (
    >"%unren-rollback%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIHJlbnB5LmNvbmZpZy5yb2xsYmFja19lbmFibGVkID0gVHJ1ZQ0KICAgIHJlbnB5LmNvbmZpZy5oYXJkX3JvbGxiYWNrX2xpbWl0ID0gMjU2DQogICAgcmVucHkuY29uZmlnLnJvbGxiYWNrX2xlbmd0aCA9IDI1Ng0KICAgIGRlZiB1bnJlbl9ub2Jsb2NrKCphcmdzLCAqKmt3YXJncyk6DQogICAgICAgIHJldHVybg0KICAgIHJlbnB5LmJsb2NrX3JvbGxiYWNrID0gdW5yZW5fbm9ibG9jaw0KICAgIHRyeToNCiAgICAgICAgY29uZmlnLmtleW1hcFsncm9sbGJhY2snXSA9IFsgJ0tfUEFHRVVQJywgJ3JlcGVhdF9LX1BBR0VVUCcsICdLX0FDX0JBQ0snLCAnbW91c2Vkb3duXzQnIF0NCiAgICBleGNlcHQ6DQogICAgICAgIHBhc3MNCg=="
    )
    call :elog .
    call :pwsh_exp "!choicee.%LNG%!.." "%unren-rollback%"
    if not exist "%unren-rollback%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-rollback%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our Quick Save/Load file into the game folder
:quick
set "unren-quick=%WORKDIR%\game\unren-quick.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-quick%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unren-quick%%RES%"
call :elog "%YEL%%unren-quick%c%RES%"

if exist "%unren-quick%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!%RES%"
    call :elog .
) else (
    >"%unren-quick%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIHRyeToNCiAgICAgICAgY29uZmlnLnVuZGVybGF5WzBdLmtleW1hcFsncXVpY2tTYXZlJ10gPSBRdWlja1NhdmUoKQ0KICAgICAgICBjb25maWcua2V5bWFwWydxdWlja1NhdmUnXSA9ICdLX0Y1Jw0KICAgICAgICBjb25maWcudW5kZXJsYXlbMF0ua2V5bWFwWydxdWlja0xvYWQnXSA9IFF1aWNrTG9hZCgpDQogICAgICAgIGNvbmZpZy5rZXltYXBbJ3F1aWNrTG9hZCddID0gJ0tfRjknDQogICAgZXhjZXB0Og0KICAgICAgICBwYXNzDQo="
    )
    call :elog .
    call :pwsh_exp "!choicef.%LNG%!.." "%unren-quick%"
    if not exist "%unren-quick%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-quick%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our Quick Menu file into the game folder
:qmenu
set "unren-qmenu=%WORKDIR%\game\unren-qmenu.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-qmenu%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unren-qmenu%%RES%"
call :elog "%YEL%%unren-qmenu%c%RES%"

if exist "%unren-qmenu%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!%RES%"
    call :elog .
) else (
    >"%unren-qmenu%.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCBweXRob246DQogICAgZGVmIGFsd2F5c19lbmFibGVfcXVpY2tfbWVudSgpOg0KICAgICAgICBzdG9yZS5xdWlja19tZW51ID0gVHJ1ZQ0KICAgICAgICByZW5weS5zaG93X3NjcmVlbigicXVpY2tfbWVudSIpDQogICAgY29uZmlnLm92ZXJsYXlfZnVuY3Rpb25zLmFwcGVuZChhbHdheXNfZW5hYmxlX3F1aWNrX21lbnUpDQoNCiAgICBkZWYgZm9yY2VfcXVpY2tfbWVudV9vbl9pbnRlcmFjdCgpOg0KICAgICAgICBzdG9yZS5xdWlja19tZW51ID0gVHJ1ZQ0KICAgIGNvbmZpZy5pbnRlcmFjdF9jYWxsYmFja3MuYXBwZW5kKGZvcmNlX3F1aWNrX21lbnVfb25faW50ZXJhY3Qp"
    )
    call :elog .
    call :pwsh_exp "!choiceg.%LNG%!.." "%unren-qmenu%"
    if not exist "%unren-qmenu%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-qmenu%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Add the Universal Gallery Unlocker to the game folder
:add_ugu
set "ugu_name=Universal_Gallery_Unlocker ZLZK"
set "url=https://attachments.f95zone.to/2024/01/3314515_Universal_Gallery_Unlocker_2024-01-24_ZLZK.zip"
set "uguzip=%TEMP%\Universal_Gallery_Unlocker.zip"
set "uguhardzip=%TEMP%\hard.zip"
set "ugusoftzip=%TEMP%\soft.zip"
set "ugudir=%WORKDIR%\game\_mods"

call :elog .
call :elog "!INCASEOF.%LNG%! %RES%"
call :elog "%MAG%https://f95zone.to/threads/universal-gallery-unlocker-2024-01-24-zlzk.136812/%RES%"
call :elog .
call :elog "!TWADD.%LNG%! %YEL%%ugudir%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%ugudir%\ZLZK_UGU_soft%RES%"
call :elog .
call :elog -n "%EMPTY%" "!choiceh.%LNG%!.."

echo "%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%uguzip%')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%uguzip%')" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
    call :elog "%NOK%" "!UNDWNLD.%LNG%! %MAG%%url%%RES%"
    call :elog .
    goto :skip_ugu

) else (
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%uguzip%' '%TEMP%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%uguzip%' '%TEMP%'" %DEBUGREDIR%
    if not exist "%uguhardzip%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%uguhardzip%%RES%"
        call :elog .
        goto :skip_ugu
    )
    if not exist "%ugusoftzip%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%ugusoftzip%%RES%"
        call :elog .
        goto :skip_ugu
    )
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%ugusoftzip%' '%WORKDIR%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%ugusoftzip%' '%WORKDIR%'" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%ugusoftzip%%RES%"
        call :elog .
        goto :skip_ugu
    ) else (
        call :elog "%OK%"
    )
)
:skip_ugu
del /f /q "%ugusoftzip%" %DEBUGREDIR%
del /f /q "%uguhardzip%" %DEBUGREDIR%
del /f /q "%uguzip%" %DEBUGREDIR%
del /f /q "%TEMP%\readme.txt" %DEBUGREDIR%
timeout /T 2 >nul
goto :eof


:: Add the Universal Choice Descriptor to the game folder
:add_ucd
set "ucd_name=Universal_Choice_Descriptor ZLZK"
set "url=https://attachments.f95zone.to/2024/01/3314453_Universal_Choice_Descriptor.zip"
set "ucdzip=%TEMP%\Universal_Choice_Descriptor.zip"
set "ucdzip_part1=%TEMP%\Universal_Choice_Descriptor_[2024-01-24]_[ZLZK].zip"
set "ucdzip_part2=%TEMP%\ZLZK_[2024-01-24]_[ZLZK].zip"
set "ucddir=%WORKDIR%\game\_mods\"

call :elog .
call :elog "!INCASEOF.%LNG%! %RES%"
call :elog "%MAG%%URL_REF%%RES%"
call :elog .
call :elog "!TWADD.%LNG%! %YEL%%ucddir%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%ucddir%%RES%"
call :elog .
call :elog -n "%EMPTY%" "!choicei.%LNG%!.."

echo "%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%ucdzip%')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%ucdzip%')" %DEBUGREDIR%
if not exist "%ucdzip%" (
	call :elog "%NOK%" "!UNDWNLD.%LNG%! %MAG%%url%%RES%"
    call :elog .
	goto :skip_ucd
) else (
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%ucdzip%' '%TEMP%'" >> "%UNRENLOG%"
	"%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%ucdzip%' '%TEMP%'" %DEBUGREDIR%
    if not exist "%ucdzip_part1%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%ucdzip_part1%%RES%"
        call :elog .
        goto :skip_ucd
    ) else (
        move /y "%ucdzip_part1%" "%TEMP%\part1.zip" %DEBUGREDIR%
    )
    if not exist "%ucdzip_part2%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%ucdzip_part2%%RES%"
        call :elog .
        goto :skip_ucd
    ) else (
        move /y "%ucdzip_part2%" "%TEMP%\part2.zip" %DEBUGREDIR%
    )
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part1.zip' '%WORKDIR%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part1.zip' '%WORKDIR%'" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%ucdzip_part1%%RES%"
        call :elog .
        goto :skip_ucd
    )
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part2.zip' '%WORKDIR%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part2.zip' '%WORKDIR%'" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%ucdzip_part2%%RES%"
        call :elog .
        goto :skip_ucd
    )
    call :elog "%OK%"
)
:skip_ucd
del /f /q "%ucdzip%" %DEBUGREDIR%
del /f /q "%ucdzip_part1%" %DEBUGREDIR%
del /f /q "%TEMP%\part1.zip" %DEBUGREDIR%
del /f /q "%ucdzip_part2%" %DEBUGREDIR%
del /f /q "%TEMP%\part2.zip" %DEBUGREDIR%
del /f /q "%TEMP%\readme.txt" %DEBUGREDIR%
timeout /T 2 >nul
goto :eof


:: Download and install Universal Transparent Text Box Mod by Penfold Mole
:add_utbox
set "utboxmsg.en=Checking for 7zip.exe availability."
set "utboxmsg.fr=Vérification de la disponibilité de 7zip.exe."
set "utboxmsg.es=Verificación de la disponibilidad de 7zip.exe."
set "utboxmsg.it=Verifica la disponibilità di 7zip.exe."
set "utboxmsg.de=Überprüfung der Verfügbarkeit von 7zip.exe."
set "utboxmsg.ru=Проверка доступности 7zip.exe."
set "utboxmsg.zh=检查7zip.exe的可用性。"

set "utbox_name=Universal Transparent Text Box Mod"
set "url=https://attachments.f95zone.to/2023/12/3214690_RenPy_universal_transparent_textbox_mod_v2.6.4_by_Penfold_Mole.7z"
set "utboxzip=%TEMP%\RenPy_Transparent_Text_Box_Mod.7z"
set "utbox_file=%WORKDIR%\game\y_outline.rpy"
set "utbox_tdir=%TEMP%\utbox"

call :elog -n "%EMPTY%" "!utboxmsg.%LNG%!.."
:: Need 7z.exe for extraction
if not exist "%_7ZIPLOC%" (
    call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%_7ZIPLOC%%RES%"
    call :elog .
    timeout /T 2 >nul
    goto :skip_utbox
) else (
    call :elog "%OK%"
)

call :elog .
call :elog "!INCASEOF.%LNG%! %RES%"
call :elog "%MAG%https://f95zone.to/threads/renpy-transparent-text-box-mod-v2-6-4.11925/%RES%"
call :elog .
call :elog "!TWADD.%LNG%! %YEL%%utbox_file%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%utbox_file%%RES%"
call :elog .
call :elog -n "%EMPTY%" "!choicej.%LNG%!.."
echo "%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%utboxzip%')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%utboxzip%')" %DEBUGREDIR%
if not exist "%utboxzip%" (
    call :elog "%NOK%" "!UNDWNLD.%LNG%! %MAG%%url%%RES%"
    call :elog .
    goto :skip_utbox
) else (
    echo "%_7ZIPLOC%" x -y -o"%utbox_tdir%" "%utboxzip%" >> "%UNRENLOG%"
    "%_7ZIPLOC%" x -y -o"%utbox_tdir%" "%utboxzip%" %DEBUGREDIR%
    if not exist "%utbox_tdir%\game\y_outline.rpy" (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%utboxzip%%RES%"
        call :elog .
        goto :skip_utbox
    ) else (
        move /y "%utbox_tdir%\game\y_outline.rpy" "%WORKDIR%\game" %DEBUGREDIR%
        if exist "%utbox_file%" (
            call :elog "%OK%"
        ) else (
            call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%utbox_file%%RES%"
            call :elog .
        )
    )
)
:skip_utbox
if exist "%utboxzip%" if not "%utboxzip%" == "" (del /f /q "%utboxzip%" %DEBUGREDIR%)
if exist "%utbox_tdir%" if not "%utbox_tdir%" == "" (rd /s /q "%utbox_tdir%" %DEBUGREDIR%)

timeout /T 2 >nul
goto :eof


:: Download 0x52_URM and add to the game
:add_urm
set "urm_name=0x52_URM"
set "url=https://attachments.f95zone.to/2025/07/5028578_0x52_URM.zip"
set "urm_zip=%TEMP%\0x52_URM.zip"
set "urm_rpa=%WORKDIR%\game\0x52_URM.rpa"

call :elog .
call :elog "!INCASEOF.%LNG%! %RES%"
call :elog "%MAG%https://f95zone.to/threads/universal-renpy-mod-urm-2-6-2-mod-any-renpy-game-yourself.48025/%RES%"
call :elog .
call :elog "!TWADD.%LNG%! %YEL%%urm_rpa%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%urm_rpa%%RES%"
call :elog .
call :elog -n "%EMPTY%" "!choicek.%LNG%!.."

echo "%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%urm_zip%.tmp')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile('%url%','%urm_zip%.tmp')" %DEBUGREDIR%
if not exist "%urm_zip%.tmp" (
	call :elog "%NOK%" "!UNDWNLD.%LNG%! %YEL%!urm_name!.zip.%RES%"
    call :elog .
    goto :skip_urm
) else (
    move /y "%urm_zip%.tmp" "%urm_zip%" %DEBUGREDIR%
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%urm_zip%' '%WORKDIR%\game'" >> "%UNRENLOG%"
	"%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%urm_zip%' '%WORKDIR%\game'" %DEBUGREDIR%
	if !errorlevel! NEQ 0 (
		call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%!urm_name!%RES%"
        call :elog .
	) else (
		call :elog "%OK%"
	)
)
:skip_urm
del /f /q "%urm_zip%.tmp" %DEBUGREDIR%
del /f /q "%urm_zip%" %DEBUGREDIR%
timeout /T 2 >nul
goto :eof


:: Add a custom add-on
:add_custom_addon
set "download.en=Download and install a custom add-on from a URL or local path."
set "download.fr=Téléchargez et installez un add-on personnalisé à partir d'une URL ou d'un chemin local."
set "download.es=Descarga e instala un complemento personalizado desde una URL o ruta local."
set "download.it=Scarica e installa un add-on personalizzato dall'URL o dal percorso locale."
set "download.de=Laden und installieren Sie ein benutzerdefiniertes Add-on aus einer URL oder einem lokalen Pfad."
set "download.ru=Загрузите и установите пользовательский аддон по URL или локальному пути."
set "download.zh=从 URL 或本地路径下载并安装自定义插件。"

set "custom_name.en=Custom Add-on"
set "custom_name.fr=Add-on personnalisé"
set "custom_name.es=Add-on personalizado"
set "custom_name.it=Add-on personalizzato"
set "custom_name.de=Benutzerdefiniertes Add-on"
set "custom_name.ru=Пользовательский аддон"
set "custom_name.zh=自定义插件"

set "enter_url.en=Enter the URL or local path to the add-on (zip or folder): "
set "enter_url.fr=Entrez l'URL ou le chemin local vers l'add-on (zip ou dossier) : "
set "enter_url.es=Ingrese la URL o ruta local al add-on (zip o carpeta): "
set "enter_url.it=Inserisci l'URL o il percorso locale all'add-on (zip o cartella): "
set "enter_url.de=Geben Sie die URL oder den lokalen Pfad zum Add-on ein (zip oder Ordner): "
set "enter_url.ru=Введите URL или локальный путь к аддону (zip или папка): "
set "enter_url.zh=输入插件的 URL 或本地路径（zip 或文件夹）："

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%WORKDIR%\game\!custom_name.%LNG%!...%RES%"
call :elog .
call :elog "!choicep.%LNG%!.."

set "addon_path="
set "temp_zip="
set /p "addon_path=!enter_url.%LNG%!"
if not defined addon_path (
    call :elog "%NOK%" "No path provided."
    goto :eof
)

set "addon_path=!addon_path:"=!"

:: Check if it's a URL or local path (pure batch case-insensitive prefix check)
set "_is_url=0"
if /i "!addon_path:~0,7!" == "http://" set "_is_url=1"
if /i "!addon_path:~0,8!" == "https://" set "_is_url=1"
if "!_is_url!" == "1" (
    :: It's a URL
    set "temp_zip=%TEMP%\custom_addon.zip"
    call :elog -n "%EMPTY%" "!download.%LNG%!.."
    set "UNREN_DL_URL=!addon_path!"
    set "UNREN_DL_DST=!temp_zip!"
    echo "%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile($env:UNREN_DL_URL,$env:UNREN_DL_DST)" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072; (New-Object System.Net.WebClient).DownloadFile($env:UNREN_DL_URL,$env:UNREN_DL_DST)" %DEBUGREDIR%
    set "_dl_err=!errorlevel!"
    set "UNREN_DL_URL="
    set "UNREN_DL_DST="
    if !_dl_err! NEQ 0 (
        call :elog "%NOK%" "!UNDWNLD.%LNG%! %MAG%!addon_path!%RES%"
        goto :skip_custom
    )
    set "source=!temp_zip!"
) else (
    :: Local path
    if not exist "!addon_path!" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%!addon_path!%RES%"
        goto :skip_custom
    )
    set "source=!addon_path!"
)

:: Check if it's a zip or folder
if exist "%source%\*" (
    :: It's a folder, copy it
    call :elog "Copying folder..."
    xcopy "%source%" "%WORKDIR%\game\" /E /I /H /Y %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "Failed to copy folder."
    ) else (
        call :elog "%OK%"
    )
) else (
    :: Assume it's an archive
    call :elog -n "%EMPTY%" "Extracting archive..."
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%source%' '%WORKDIR%\game'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%source%' '%WORKDIR%\game'" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%source%%RES%"
    ) else (
        call :elog "%OK%"
    )
    if defined temp_zip del /f /q "%temp_zip%" %DEBUGREDIR%
)

:skip_custom
timeout /T 2 >nul
goto :eof


:: Replace any character name in game files
:replace_anyname
set "renaname.en=Please input the new name (without quotes): "
set "renaname.fr=Veuillez saisir le nouveau nom (sans guillemets) : "
set "renaname.es=Por favor ingrese el nuevo nombre (sin comillas): "
set "renaname.it=Si prega di inserire il nuovo nome (senza virgolette): "
set "renaname.de=Bitte geben Sie den neuen Namen (ohne Anführungszeichen) ein: "
set "renaname.ru=Пожалуйста, введите новое имя (без кавычек): "
set "renaname.zh=请输入新名称（不带引号）："

set "renaname2.en=No name provided."
set "renaname2.fr=Aucun nom fourni."
set "renaname2.es=No se proporcionó ningún nombre."
set "renaname2.it=Nome non fornito."
set "renaname2.de=Kein Name angegeben."
set "renaname2.ru=Имя не указано."
set "renaname2.zh=未提供名称。"

set "renaname3.en=Please input the old name (without quotes): "
set "renaname3.fr=Veuillez saisir l'ancien nom (sans guillemets) : "
set "renaname3.es=Por favor ingrese el nombre antiguo (sin comillas): "
set "renaname3.it=Si prega di inserire il vecchio nome (senza virgolette): "
set "renaname3.de=Bitte geben Sie den alten Namen (ohne Anführungszeichen) ein: "
set "renaname3.ru=Пожалуйста, введите старое имя (без кавычек): "
set "renaname3.zh=请输入旧名称（不带引号）："

set "unr-unkonwn=%WORKDIR%\game\unr-unkonwn.rpy"

call :elog .
:oldname
call :elog .
set "oldname="
echo oldname=!renaname3.%LNG%! >> "%UNRENLOG%"
set /p "oldname=!renaname3.%LNG%!"

if "%oldname%" == "" (
    call :elog .
    call :elog "%NOK%" "!renaname2.%LNG%!%RES%"
    call :elog .
    goto :oldname
) else (
    echo oldname=!oldname! >> "%UNRENLOG%"
)
set "unr-unkonwn=%WORKDIR%\game\unr-%oldname%.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unr-unkonwn%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%unr-unkonwn%%RES%"
call :elog "%YEL%%unr-unkonwn%c%RES%"

:newname
call :elog .
set "newname="
echo newname=!renaname.%LNG%! >> "%UNRENLOG%"
set /p "newname=!renaname.%LNG%!"

if "%newname%" == "" (
    call :elog .
    call :elog "%NOK%" "!renaname2.%LNG%!%RES%"
    call :elog .
    goto :newname
) else (
    echo newname=!newname! >> "%UNRENLOG%"
)

>"%unr-unkonwn%.b64" (
    <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIGltcG9ydCByZQ0KDQogICAgIyBQbGFjZWhvbGRlcnMgcmVwbGFjZWQgYmVmb3JlIGV4ZWN1dGlvbg0KICAgIE9MRCA9ICJvbGRuYW1lIg0KICAgIE5FVyA9ICJuZXduYW1lIg0KDQogICAgZGVmIF9jYXNlX2xpa2UocywgbW9kZWwpOg0KICAgICAgICAjIEFsaWduIHRoZSBjYXNlIG9mIHMgd2l0aCB0aGF0IG9mIG1vZGVsICh1cHBlciwgVGl0bGUsIGxvd2VyKQ0KICAgICAgICBpZiBtb2RlbC5pc3VwcGVyKCk6DQogICAgICAgICAgICByZXR1cm4gcy51cHBlcigpDQogICAgICAgIGVsaWYgbW9kZWxbOjFdLmlzdXBwZXIoKSBhbmQgbW9kZWxbMTpdLmlzbG93ZXIoKToNCiAgICAgICAgICAgIHJldHVybiBzLmNhcGl0YWxpemUoKSBpZiBzLmlzdXBwZXIoKSBlbHNlIChzWzoxXS51cHBlcigpICsgc1sxOl0pDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByZXR1cm4gcy5sb3dlcigpDQoNCiAgICBkZWYgX2J1aWxkX3JlcGxhY2VyKG9sZCwgbmV3KToNCiAgICAgICAgaWYgbm90IG9sZDoNCiAgICAgICAgICAgIHJldHVybiBOb25lDQogICAgICAgIG9fZXNjID0gcmUuZXNjYXBlKG9sZCkNCiAgICAgICAgZl9vbGQgPSBvbGRbOjFdDQogICAgICAgIGZfbmV3ID0gbmV3WzoxXQ0KICAgICAgICBpZiBsZW4ob2xkKSA+PSAyIGFuZCBsZW4obmV3KSA+PSAyOg0KICAgICAgICAgICAgc19vbGQgPSBvbGRbMToyXQ0KICAgICAgICAgICAgc19uZXcgPSBuZXdbMToyXQ0KICAgICAgICAgICAgcGF0ID0gcmUuY29tcGlsZSgNCiAgICAgICAgICAgICAgICByIlxiKD86KCIgKyByZS5lc2NhcGUoZl9vbGQpICsgciIpKCIgKyByZS5lc2NhcGUoc19vbGQpICsgciIpLSgiICsgb19lc2MgKyByIil8Ig0KICAgICAgICAgICAgICAgICsgciIoIiArIHJlLmVzY2FwZShmX29sZCkgKyByIiktKCIgKyBvX2VzYyArIHIiKXwiDQogICAgICAgICAgICAgICAgKyByIigiICsgb19lc2MgKyByIikpXGIiLA0KICAgICAgICAgICAgICAgIHJlLklHTk9SRUNBU0UsDQogICAgICAgICAgICApDQogICAgICAgICAgICBkZWYgcmVwbChtKToNCiAgICAgICAgICAgICAgICBpZiBtLmdyb3VwKDEpIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgICAgICAgICBuMSA9IGZfbmV3LnVwcGVyKCkgaWYgbS5ncm91cCgxKS5pc3VwcGVyKCkgZWxzZSBmX25ldy5sb3dlcigpDQogICAgICAgICAgICAgICAgICAgIG4yID0gc19uZXcudXBwZXIoKSBpZiBtLmdyb3VwKDIpLmlzdXBwZXIoKSBlbHNlIHNfbmV3Lmxvd2VyKCkNCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuICJ7MH17MX0tezJ9Ii5mb3JtYXQobjEsIG4yLCBfY2FzZV9saWtlKG5ldywgbS5ncm91cCgzKSkpDQogICAgICAgICAgICAgICAgZWxpZiBtLmdyb3VwKDQpIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgICAgICAgICBuMSA9IGZfbmV3LnVwcGVyKCkgaWYgbS5ncm91cCg0KS5pc3VwcGVyKCkgZWxzZSBmX25ldy5sb3dlcigpDQogICAgICAgICAgICAgICAgICAgIHJldHVybiAiezB9LXsxfSIuZm9ybWF0KG4xLCBfY2FzZV9saWtlKG5ldywgbS5ncm91cCg1KSkpDQogICAgICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuIF9jYXNlX2xpa2UobmV3LCBtLmdyb3VwKDYpKQ0KICAgICAgICBlbGlmIGxlbihuZXcpID49IDE6DQogICAgICAgICAgICBwYXQgPSByZS5jb21waWxlKA0KICAgICAgICAgICAgICAgIHIiXGIoPzooIiArIHJlLmVzY2FwZShmX29sZCkgKyByIiktKCIgKyBvX2VzYyArIHIiKXwoIiArIG9fZXNjICsgciIpKVxiIiwNCiAgICAgICAgICAgICAgICByZS5JR05PUkVDQVNFLA0KICAgICAgICAgICAgKQ0KICAgICAgICAgICAgZGVmIHJlcGwobSk6DQogICAgICAgICAgICAgICAgaWYgbS5ncm91cCgxKSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgICAgICAgICAgbjEgPSBmX25ldy51cHBlcigpIGlmIG0uZ3JvdXAoMSkuaXN1cHBlcigpIGVsc2UgZl9uZXcubG93ZXIoKQ0KICAgICAgICAgICAgICAgICAgICByZXR1cm4gInswfS17MX0iLmZvcm1hdChuMSwgX2Nhc2VfbGlrZShuZXcsIG0uZ3JvdXAoMikpKQ0KICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgIHJldHVybiBfY2FzZV9saWtlKG5ldywgbS5ncm91cCgzKSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHBhdCA9IHJlLmNvbXBpbGUociJcYigiICsgb19lc2MgKyByIilcYiIsIHJlLklHTk9SRUNBU0UpDQogICAgICAgICAgICBkZWYgcmVwbChtKToNCiAgICAgICAgICAgICAgICByZXR1cm4gIiINCiAgICAgICAgcmV0dXJuIChwYXQsIHJlcGwpDQoNCiAgICBfdW5yZW5fcmVwbGFjZXIgPSBfYnVpbGRfcmVwbGFjZXIoT0xELCBORVcpDQogICAgX3VucmVuX3ByZXZfcmVwbGFjZV90ZXh0ID0gY29uZmlnLnJlcGxhY2VfdGV4dA0KDQogICAgZGVmIHJlcGxhY2VfdGV4dCh0KToNCiAgICAgICAgaWYgX3VucmVuX3ByZXZfcmVwbGFjZV90ZXh0IGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgdCA9IF91bnJlbl9wcmV2X3JlcGxhY2VfdGV4dCh0KQ0KICAgICAgICBpZiBfdW5yZW5fcmVwbGFjZXIgaXMgbm90IE5vbmU6DQogICAgICAgICAgICB0ID0gX3VucmVuX3JlcGxhY2VyWzBdLnN1YihfdW5yZW5fcmVwbGFjZXJbMV0sIHQpDQogICAgICAgIHJldHVybiB0DQoNCiAgICBjb25maWcucmVwbGFjZV90ZXh0ID0gcmVwbGFjZV90ZXh0DQogICAgZGVsIF9idWlsZF9yZXBsYWNlciwgcmVwbGFjZV90ZXh0DQo="
)
call :elog .
call :pwsh_exp "!choicel.%LNG%!.." "%unr-unkonwn%"
if not exist "%unr-unkonwn%" (
    call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%!unr-unkonwn!%RES%"
    call :elog .
    goto :anynameend
) else (
    set "UNREN_RENAME_FILE=!unr-unkonwn!"
    set "UNREN_OLDNAME=!oldname!"
    set "UNREN_NEWNAME=!newname!"
    echo "%PWRSHELL%" -NoProfile -Command "$ErrorActionPreference='Stop'; $p=$env:UNREN_RENAME_FILE; $q=[string][char]34; $bs=[string][char]92; $c=[IO.File]::ReadAllText($p,[Text.Encoding]::UTF8); $o=$env:UNREN_OLDNAME.Replace($bs,$bs+$bs).Replace($q,$bs+$q); $n=$env:UNREN_NEWNAME.Replace($bs,$bs+$bs).Replace($q,$bs+$q); $c=$c.Replace('OLD = '+$q+'oldname'+$q,'OLD = '+$q+$o+$q).Replace('NEW = '+$q+'newname'+$q,'NEW = '+$q+$n+$q); [IO.File]::WriteAllText($p,$c,(New-Object Text.UTF8Encoding($false)))" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "$ErrorActionPreference='Stop'; $p=$env:UNREN_RENAME_FILE; $q=[string][char]34; $bs=[string][char]92; $c=[IO.File]::ReadAllText($p,[Text.Encoding]::UTF8); $o=$env:UNREN_OLDNAME.Replace($bs,$bs+$bs).Replace($q,$bs+$q); $n=$env:UNREN_NEWNAME.Replace($bs,$bs+$bs).Replace($q,$bs+$q); $c=$c.Replace('OLD = '+$q+'oldname'+$q,'OLD = '+$q+$o+$q).Replace('NEW = '+$q+'newname'+$q,'NEW = '+$q+$n+$q); [IO.File]::WriteAllText($p,$c,(New-Object Text.UTF8Encoding($false)))" %DEBUGREDIR%
    set "_rn_err=!errorlevel!"
    set "UNREN_RENAME_FILE="
    set "UNREN_OLDNAME="
    set "UNREN_NEWNAME="
    if !_rn_err! NEQ 0 (
        call :elog "%NOK%" "!LOGCHK.%LNG%!"
        call :elog .
        goto :anynameend
    ) else (
        set "rename4.en=Renamed character from %YEL%!oldname!%RES% to %YEL%!newname!%RES%"
        set "rename4.fr=Personnage renommé de %YEL%!oldname!%RES% à %YEL%!newname!%RES%"
        set "rename4.es=Personaje renombrado de %YEL%!oldname!%RES% a %YEL%!newname!%RES%"
        set "rename4.it=Personaggio rinominato da %YEL%!oldname!%RES% a %YEL%!newname!%RES%"
        set "rename4.de=Charakter umbenannt von %YEL%!oldname!%RES% zu %YEL%!newname!%RES%"
        set "rename4.ru=Персонаж переименован с %YEL%!oldname!%RES% на %YEL%!newname!%RES%"
        set "rename4.zh=角色已从 %YEL%!oldname!%RES% 重命名为 %YEL%!newname!%RES%"

        call :elog "%OK%" "!rename4.%LNG%!"
    )
)

:anynameend
del /f /q "%unr-unkonwn%.b64" %DEBUGREDIR%
del /f /q "%unr-unkonwn%.tmp" %DEBUGREDIR%
timeout /T 2 >nul
goto :eof


:: Remove nasty sync folder
:nasty_sync
set "unren-nsync=%WORKDIR%\game\unren-nsync.rpy"

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%unren-nsync%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!"
call :elog "%YEL%%unren-nsync%%RES%"
call :elog "%YEL%%unren-nsync%c%RES%"

if exist "%unren-nsync%" (
    call :elog .
    call :elog "%SKIP%" "!APRESENT.%LNG%!"
    call :elog .
) else (
    >"%unren-nsync%" (
        echo # Made by ^(SM^) aka JoeLurmel @ f95zone.to
        echo.
        echo init 9999 python:
        echo     renpy.config.has_sync = False
        echo     renpy.config.extra_savedirs = []
        echo.
    )
    call :elog .
    call :elog -n "%EMPTY%" "!choicen.%LNG%!.."
    if not exist "%unren-nsync%" (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%unren-nsync%%RES%"
        call :elog .
    ) else (
        call :elog "%OK%"
    )
)
timeout /T 2 >nul
goto :eof


:: Restore .org files into their original name
:restore_files
setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)

call :elog .
call :elog "!choicer.%LNG%!"

set "file_found=0"
set "prevDir="
for /R ".\game" %%f in (*.*.org) do (
    set "currDir=%%~dpf"
    set "orgfile=%%f"
    set "filename=%%~nxf"
    set "dstfilename=%%~nf"
    set "dstfile=%%~dpnf"

    set "rmsg.en=Moving %YEL%!filename!%RES% to %YEL%!dstfilename!%RES%"
    set "rmsg.fr=Renommage de %YEL%!filename!%RES% en %YEL%!dstfilename!%RES%"
    set "rmsg.es=Cambio de nombre de %YEL%!filename!%RES% a %YEL%!dstfilename!%RES%"
    set "rmsg.it=Rinominare %YEL%!filename!%RES% in %YEL%!dstfilename!%RES%"
    set "rmsg.de=Umbenennung von %YEL%!filename!%RES% in %YEL%!dstfilename!%RES%"
    set "rmsg.ru=Переименование %YEL%!filename!%RES% в %YEL%!dstfilename!%RES%"
    set "rmsg.zh=將 %YEL%!filename!%RES% 重新命名為 %YEL%!dstfilename!%RES%"

    if not "!prevDir!" == "!currDir!" (
        call :elog .
        call :elog "!MTITLE1.%LNG%! %YEL%!currDir!%RES%"
        set "prevDir=!currDir!"
    )

    if exist "!orgfile!" (
        set "file_found=1"
    )

    call :elog -n "%EMPTY%" "!rmsg.%LNG%!"
    move /y "!orgfile!" "!dstfile!" %DEBUGREDIR%
    if not exist "!dstfile!" (
        call :elog "%NOK%" "!FMOVE.%LNG%! %YEL%!filename!%RES% -> %YEL%!dstfilename!%RES%"
    ) else (
        call :elog "%OK%"
    )
)

if %file_found% EQU 0 (
    call :elog .
    call :elog "%SKIP%" "!NOTFOUND.%LNG%!."
    call :elog .
)
timeout /T 2 >nul
goto :eof


:: Delete .org files made by the script
:delete_backups
setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)

call :elog .
call :elog "!choices.%LNG%!"

set "file_found=0"
set "prevDir="
for /R ".\game" %%f in (*.*.org) do (
    set "currDir=%%~dpf"
    set "orgfile=%%f"
    set "filename=%%~nxf"

    set "dmsg.en=Deleting %YEL%!filename!%RES%"
    set "dmsg.fr=Suppression de %YEL%!filename!%RES%"
    set "dmsg.es=Eliminación de %YEL%!filename!%RES%"
    set "dmsg.it=Eliminazione de %YEL%!filename!%RES%"
    set "dmsg.de=Löschen von %YEL%!filename!%RES%"
    set "dmsg.ru=Удаление %YEL%!filename!%RES%"
    set "dmsg.zh=刪除 %YEL%!filename!%RES%"

    if not "!prevDir!" == "!currDir!" (
        call :elog .
        call :elog "!MTITLE1.%LNG%! %YEL%!currDir!%RES%"
        set "prevDir=!currDir!"
    )

    if exist "!orgfile!" (
        set "file_found=1"
    )

    call :elog -n "%EMPTY%" "!dmsg.%LNG%!"
    del /f /q "!orgfile!" %DEBUGREDIR%
    if exist "!orgfile!" (
        call :elog "%NOK%" "!FDELETE.%LNG%! %YEL%!orgfile!%RES%"
    ) else (
        call :elog "%OK%"
    )
)

call :elog .
if !file_found! EQU 0 (
    call :elog .
    call :elog "%SKIP%" "!NOTFOUND.%LNG%!."
    call :elog .
    exit /b 1
)
timeout /T 2 >nul
goto :eof

:: Extract text for translation purpose
:extract_text
if "%LNG%" == "en"  set translation_lang=english
if "%LNG%" == "fr"  set translation_lang=french
if "%LNG%" == "es"  set translation_lang=spanish
if "%LNG%" == "it"  set translation_lang=italian
if "%LNG%" == "de"  set translation_lang=german
if "%LNG%" == "ru"  set translation_lang=russian
if "%LNG%" == "zh"  set translation_lang=chinese

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)

set "etext1.en=Searching for game name"
set "etext1.fr=Recherche du nom du jeu"
set "etext1.es=Buscando el nombre del juego"
set "etext1.it=Cercando il nome del gioco"
set "etext1.de=Suche nach dem Spieletitel"
set "etext1.ru=Поиск названия игры"
set "etext1.zh=正在搜索游戏名称"

set "etext2.en=No game files found with .exe or .py extensions."
set "etext2.fr=Aucun fichier de jeu trouvé avec les extensions .exe ou .py."
set "etext2.es=No se encontraron archivos de juego con las extensiones .exe o .py."
set "etext2.it=Nessun file di gioco trovato con le estensioni .exe o .py."
set "etext2.de=Keine Spieldateien mit den Erweiterungen .exe oder .py gefunden."
set "etext2.ru=Не найдено игровых файлов с расширениями .exe или .py."
set "etext2.zh=未找到带有 .exe 或 .py 扩展名的游戏文件。"

set "etext3.en=Enter the target translation language (%YEL%%translation_lang%%RES% by default): "
set "etext3.fr=Entrez la langue de traduction cible (%YEL%%translation_lang%%RES% par défaut) : "
set "etext3.es=Ingrese el idioma de traducción objetivo (%YEL%%translation_lang%%RES% por defecto): "
set "etext3.it=Inserisci la lingua di traduzione di destinazione (%YEL%%translation_lang%%RES% per impostazione predefinita): "
set "etext3.de=Geben Sie die Zielsprache für die Übersetzung ein (%YEL%%translation_lang%%RES% standardmäßig): "
set "etext3.ru=Введите целевой язык перевода (%YEL%%translation_lang%%RES% по умолчанию): "
set "etext3.zh=输入目标翻译语言（默认 %YEL%%translation_lang%%RES%）："

set "etext4.en=Unable to extract text for translation."
set "etext4.fr=Impossible d'extraire le texte pour la traduction."
set "etext4.es=No se pudo extraer el texto para la traducción."
set "etext4.it=Impossibile estrarre il testo per la traduzione."
set "etext4.de=Fehler beim Extrahieren des Textes für die Übersetzung."
set "etext4.ru=Не удалось извлечь текст для перевода."
set "etext4.zh=无法提取文本用于翻译。"

set "etext5.en=Please input the game name (without extension): "
set "etext5.fr=Veuillez saisir le nom du jeu (sans extension) : "
set "etext5.es=Por favor, ingrese el nombre del juego (sin extensión): "
set "etext5.it=Si prega di inserire il nome del gioco (senza estensione): "
set "etext5.de=Bitte geben Sie den Namen des Spiels ein (ohne Erweiterung): "
set "etext5.ru=Пожалуйста, введите название игры (без расширения): "
set "etext5.zh=请输入游戏名称（不带扩展名）："

set "etext6.en=No *.rpy files found in the game directory."
set "etext6.fr=Aucun fichier *.rpy trouvé dans le répertoire du jeu."
set "etext6.es=No se encontraron archivos *.rpy en el directorio del juego."
set "etext6.it=Nessun file *.rpy trovato nella directory del gioco."
set "etext6.de=Keine *.rpy-Dateien im Spielverzeichnis gefunden."
set "etext6.ru=Не удалось найти *.rpy-файлы в каталоге игры."
set "etext6.zh=未找到游戏目录中的 *.rpy 文件。"

set "etext7.en=Please use option 2 to decompile the game first."
set "etext7.fr=Veuillez utiliser l'option 2 pour décompiler le jeu d'abord."
set "etext7.es=Por favor, use la opción 2 para descompilar el juego primero."
set "etext7.it=Si prega di utilizzare l'opzione 2 per decompilare il gioco prima."
set "etext7.de=Bitte verwenden Sie zuerst Option 2, um das Spiel zu dekompilieren."
set "etext7.ru=Пожалуйста, сначала используйте опцию 2, чтобы декомпилировать игру."
set "etext7.zh=请先使用选项 2 来反编译游戏。"

set "etext8.en=Please use option 1 to unpack the game first."
set "etext8.fr=Veuillez utiliser l'option 1 pour désarchiver le jeu d'abord."
set "etext8.es=Por favor, use la opcion 1 para descomprimir el juego primero."
set "etext8.it=Si prega di utilizzare l'opzione 1 per disarchivare il gioco prima."
set "etext8.de=Bitte verwenden Sie zuerst Option 1, um das Spiel zu entpacken."
set "etext8.ru=Пожалуйста, сначала используйте опцию 1, чтобы распаковать игру."
set "etext8.zh=请先使用选项 1 来解压游戏。"

:: Check if needed files for extraction are present (pure batch \tl\ exclusion)
set "RpysFound=0"
for /r ".\game" %%F in (*.rpy) do (
    set "_fp=%%F"
    if /i "!_fp:\tl\=!" == "!_fp!" set /a RpysFound+=1
)
if %RpysFound% LEQ 3 (
    call :elog .
    call :elog "%NOK%" "!etext6.%LNG%!"
    set "RpycFound=0"
    for /r ".\game" %%F in (*.rpyc) do (
        set "_fp=%%F"
        if /i "!_fp:\tl\=!" == "!_fp!" set /a RpycFound+=1
    )
    if !RpycFound! GTR 0 (
        call :elog "%NOK%" "!etext7.%LNG%!"
    ) else (
        call :elog "%NOK%" "!etext8.%LNG%!"
    )
    timeout /T 2 >nul
    exit /b 1
)

call :elog .
if /i not "%OPTION%" == "m" echo.
call :elog -n "%EMPTY%" "!etext1.%LNG%!..."

:: Find the current game name by checking matching .exe and .py files
set "fname="
for %%f in (*.exe) do (
    if exist "%%~dpnf.py" (
        set "fname=%%~nf"
        call :elog "%OK%" "%YEL%!fname!%RES%"
        goto :found_name
    )
)

:: If no name found, ask user to input the name
if not defined fname (
    call :elog "%NOK%" "!etext2.%LNG%!"
    goto :input_name
)

:input_name
call :elog .
set "fname="
set /p "fname=!etext5.%LNG%!"
if not defined fname (
    call :elog "%NOK%" "!etext2.%LNG%!"
    goto :input_name
) else (
    if not exist "%WORKDIR%\!fname!.py" (
        call :elog "%NOK%" "!etext2.%LNG%!"
        goto :input_name
    )
)

:found_name
call :elog .
set /p "translation_lang=!etext3.%LNG%!"

if not defined translation_lang (
	set "translation_lang=english"
)

if not exist "%WORKDIR%\game\tl\" (
	mkdir "%WORKDIR%\game\tl"
)

call :elog .
call :elog -n "%EMPTY%" "!choicet.%LNG%!..."

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)
echo "!PYTHONGAME!" !PYNOASSERT! "%fname%.py" "!EXTRACTDIR!" translate "%translation_lang%" >> "%UNRENLOG%"
"!PYTHONGAME!" !PYNOASSERT! "%fname%.py" "!EXTRACTDIR!" translate "%translation_lang%" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
	call :elog "%NOK%" "!etext4.%LNG%!"
) else (
    call :elog "%OK%"
)
timeout /T 2 >nul
goto :eof




:: Add entry to registry
:add_reg
set "areg1.en=This will add an entry to the right-click menu for folders."
set "areg1.fr=Cela ajoutera une entrée au menu contextuel pour les dossiers."
set "areg1.es=Esto añadirá una entrada al menú contextual para las carpetas."
set "areg1.it=Questo aggiungerà una voce al menu contestuale per le cartelle."
set "areg1.de=Dies wird einen Eintrag zum Rechtsklick-Menü für Ordner hinzufügen."
set "areg1.ru=Это добавит элемент в контекстное меню для папок."
set "areg1.zh=这将为文件夹添加右键菜单项。"

set "areg2.en=When you select this option,"
set "areg2.fr=Lorsque vous sélectionnez cette option,"
set "areg2.es=Cuando seleccione esta opción,"
set "areg2.it=Quando selezioni questa opzione,"
set "areg2.de=Wenn Sie diese Option auswählen,"
set "areg2.ru=Когда вы выберете эту опцию,"
set "areg2.zh=当您选择此选项时，"

set "areg2a.en=the script %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES% will be executed."
set "areg2a.fr=le script %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES% sera exécuté."
set "areg2a.es=se ejecutará el script %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES%."
set "areg2a.it=verrà eseguito lo script %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES%."
set "areg2a.de=wird das Skript %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES% ausgeführt."
set "areg2a.ru=будет выполнен скрипт %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES%."
set "areg2a.zh=脚本 %YEL%%SCRIPTDIR%%SCRIPTNAME%%RES% 将被执行。"

set "areg3.en=Adding the right-click menu entry to the registry"
set "areg3.fr=Ajout de l'entrée de menu contextuel au registre"
set "areg3.es=Agregando la entrada del menú contextual al registro"
set "areg3.it=Aggiunta della voce del menu contestuale al registro"
set "areg3.de=Hinzufügen des Rechtsklick-Menüeintrags zur Registrierung"
set "areg3.ru=Добавление элемента контекстного меню в реестр"
set "areg3.zh=正在向注册表添加右键菜单项"

set "areg4.en=Run %SCRIPTNAME% Script"
set "areg4.fr=Exécuter le script %SCRIPTNAME%"
set "areg4.es=Ejecutar el script %SCRIPTNAME%"
set "areg4.it=Esegui lo script %SCRIPTNAME%"
set "areg4.de=Führen Sie das Skript %SCRIPTNAME% aus"
set "areg4.ru=Запустить скрипт %SCRIPTNAME%"
set "areg4.zh=运行 %SCRIPTNAME% 脚本"

set "areg5.en=You need to first remove the old registry key with the - option."
set "areg5.fr=Vous devez d'abord supprimer l'ancienne clé du registre avec l'option -."
set "areg5.es=Primero debe eliminar la clave de registro antigua con la opción -."
set "areg5.it=Devi prima rimuovere la vecchia chiave di registro con l'opzione -."
set "areg5.de=Sie müssen zuerst den alten Registrierungsschlüssel mit der - Option entfernen."
set "areg5.ru=Сначала вам нужно удалить старый ключ реестра с помощью опции -. "
set "areg5.zh=您需要先使用 - 选项删除旧的注册表键。"

call :check_old_reg
if %OLDREG% EQU 1 (
    call :elog .
    call :elog "%YEL%!areg5.%LNG%!%RES%"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."
    exit /b
)

call :elog .
call :elog "!areg1.%LNG%!"
call :elog "!areg2.%LNG%!"
call :elog "!areg2a.%LNG%!%RES%"
call :elog .
call :elog -n "%EMPTY%" "!areg3.%LNG%!..."

%REGEXE% add "HKCU\Software\Classes\Directory\shell\Run%SCRIPTNAME%" /ve /d "!areg4.%LNG%!" /f %DEBUGREDIR%
set error=%errorlevel%
%REGEXE% add "HKCU\Software\Classes\Directory\shell\Run%SCRIPTNAME%" /v "Icon" /d "%SystemRoot%\System32\shell32.dll,-154" /f %DEBUGREDIR%
set /a error=%error%+%errorlevel%
%REGEXE% add "HKCU\Software\Classes\Directory\shell\Run%SCRIPTNAME%\command" /ve /d "%SystemRoot%\System32\cmd.exe /c cd /d \"%%V\" && \"%SCRIPTDIR%%SCRIPTNAME%\" \"%%V\"" /f %DEBUGREDIR%
set /a error=%error%+%errorlevel%
%REGEXE% add "HKCU\Software\Classes\Directory\Background\shell\Run%SCRIPTNAME%" /ve /d "!areg4.%LNG%!" /f %DEBUGREDIR%
set /a error=%error%+%errorlevel%
%REGEXE% add "HKCU\Software\Classes\Directory\Background\shell\Run%SCRIPTNAME%" /v "Icon" /d "%SystemRoot%\System32\shell32.dll,-154" /f %DEBUGREDIR%
set /a error=%error%+%errorlevel%
%REGEXE% add "HKCU\Software\Classes\Directory\Background\shell\Run%SCRIPTNAME%\command" /ve /d "%SystemRoot%\System32\cmd.exe /c cd /d \"%%V\" && \"%SCRIPTDIR%%SCRIPTNAME%\" \"%%V\"" /f %DEBUGREDIR%
set /a error=%error%+%errorlevel%
if %error% EQU 0 (
	call :elog "%OK%"
) else (
	call :elog "%NOK%" "!LOGCHK.%LNG%!"
)
call :elog .

timeout /T 2 >nul
goto :eof


:: Remove entry from registry
:remove_reg
set "rreg1.en=This will remove the previously added entry from the right-click menu for folders."
set "rreg1.fr=Cela supprimera l'entrée précédemment ajoutée du menu contextuel pour les dossiers."
set "rreg1.es=Esto eliminará la entrada previamente añadida del menú contextual para las carpetas."
set "rreg1.it=Questo rimuoverà la voce precedentemente aggiunta dal menu contestuale per le cartelle."
set "rreg1.de=Dies wird den zuvor hinzugefügten Eintrag aus dem Rechtsklick-Menü für Ordner entfernen."
set "rreg1.ru=Это удалит ранее добавленный элемент из контекстного меню для папок."
set "rreg1.zh=这将移除先前为文件夹添加的右键菜单项。"

set "rreg2.en=Removing the right-click menu entry from the registry"
set "rreg2.fr=Suppression de l'entrée de menu contextuel du registre"
set "rreg2.es=Eliminando la entrada del menú contextual del registro"
set "rreg2.it=Rimozione della voce del menu contestuale dal registro"
set "rreg2.de=Entfernen des Rechtsklick-Menüeintrags aus der Registrierung"
set "rreg2.ru=Удаление элемента контекстного меню из реестра"
set "rreg2.zh=正在从注册表中移除右键菜单项"

:: Remove registry key with Administrator rights if old registry key is present,
:: otherwise remove registry key with current user rights
set OLDREG=0
call :check_old_reg
if %OLDREG% EQU 1 (
    call :check_admin
)

call :elog .
call :elog .
call :elog "!rreg1.%LNG%!"
call :elog .
call :elog -n "%EMPTY%" "!rreg2.%LNG%!..."

set error=0
if %OLDREG% EQU 1 (
    "!REGEXE!" query "HKLM\SOFTWARE\Classes\Directory\shell\RunUnrenForAll" %DEBUGREDIR%
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKLM\SOFTWARE\Classes\Directory\shell\RunUnrenForAll" /f %DEBUGREDIR%
        set error=!errorlevel!
    )
    "!REGEXE!" query "HKLM\SOFTWARE\Classes\Directory\shell\Run%SCRIPTNAME%" %DEBUGREDIR%
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKLM\SOFTWARE\Classes\Directory\shell\Run%SCRIPTNAME%" /f %DEBUGREDIR%
        set /a error=!error!+!errorlevel!
    )
    "!REGEXE!" query "HKLM\SOFTWARE\Classes\Directory\Background\shell\Run%SCRIPTNAME%" %DEBUGREDIR%
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKLM\SOFTWARE\Classes\Directory\Background\shell\Run%SCRIPTNAME%" /f %DEBUGREDIR%
        set /a error=!error!+!errorlevel!
    )
    if !error! NEQ 0 (
        call :elog "%NOK%" "!ARIGHT.%LNG%!"
        call :elog .
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    )
) else (
    "!REGEXE!" query "HKCU\Software\Classes\Directory\shell\Run%SCRIPTNAME%" %DEBUGREDIR%
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKCU\Software\Classes\Directory\shell\Run%SCRIPTNAME%" /f %DEBUGREDIR%
        set error=!errorlevel!
    )
    "!REGEXE!" query "HKCU\Software\Classes\Directory\Background\shell\Run%SCRIPTNAME%" %DEBUGREDIR%
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKCU\Software\Classes\Directory\Background\shell\Run%SCRIPTNAME%" /f %DEBUGREDIR%
        set /a error=!error!+!errorlevel!
    )
    if !error! NEQ 0 (
        call :elog "%NOK%"
    )
)
if !error! EQU 0 (
    call :elog "%OK%"
    set OLDREG=0
)

timeout /T 2 >nul
goto :eof


:: Check for administrative privileges
:check_admin
setlocal
set "admright.en=Check Admin right"
set "admright.fr=Vérification des droits administrateur"
set "admright.es=Comprobando derechos de administrador"
set "admright.it=Controllo dei diritti di amministratore"
set "admright.de=Überprüfung der Administratorrechte"
set "admright.ru=Проверка прав администратора"
set "admright.zh=检查管理员权限"

set "admright2.en=You did not run this script with administrator privileges."
set "admright2.fr=Vous n'avez pas lancé ce script avec des droits administrateur."
set "admright2.es=No ha iniciado este script con derechos de administrador."
set "admright2.it=Non hai avviato questo script con diritti di amministratore."
set "admright2.de=Sie haben dieses Skript nicht mit Administratorrechten gestartet."
set "admright2.ru=Вы не запустили этот скрипт с правами администратора."
set "admright2.zh=您没有以管理员权限运行此脚本。"

set "admright3.en=Restart the script with administrator rights."
set "admright3.fr=Relance du script avec des droits administrateur."
set "admright3.es=Reinicie el script con derechos de administrador."
set "admright3.it=Riavvia lo script con diritti di amministratore."
set "admright3.de=Starten Sie das Skript mit Administratorrechten neu."
set "admright3.ru=Перезапустите скрипт с правами администратора."
set "admright3.zh=请以管理员权限重新启动脚本。"

call :elog .
call :elog .
call :elog -n "%EMPTY%" "!admright.%LNG%!..."

net session %DEBUGREDIR%
if %errorlevel% EQU 0 (
    call :elog "%OK%"
) else (
	call :elog "%NOK%"
    call :elog .
    call :elog "!admright2.%LNG%!"
    call :elog "!admright3.%LNG%!"
    call :elog .
    timeout /T 2 >nul
    echo "%PWRSHELL%" -NoProfile -Command "Start-Process '%~f0' -ArgumentList ([char]34 + '%WORKDIR%' + [char]34) -Verb RunAs" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Start-Process '%~f0' -ArgumentList ([char]34 + '%WORKDIR%' + [char]34) -Verb RunAs" %DEBUGREDIR%

    goto :exitn
)
endlocal
goto :eof
:: Change game directory (WORKDIR) or extract directory (EXTRACTDIR)
:change_dirs
set "cdir1.en=Current game directory:"
set "cdir1.fr=Répertoire du jeu actuel :"
set "cdir1.es=Directorio actual del juego:"
set "cdir1.it=Directory corrente del gioco:"
set "cdir1.de=Aktuelles Spielverzeichnis:"
set "cdir1.ru=Текущий каталог игры:"
set "cdir1.zh=当前游戏目录："

set "cdir2.en=Current extract directory:"
set "cdir2.fr=Répertoire d'extraction actuel :"
set "cdir2.es=Directorio de extracción actual:"
set "cdir2.it=Directory di estrazione corrente:"
set "cdir2.de=Aktuelles Extraktionsverzeichnis:"
set "cdir2.ru=Текущий каталог извлечения:"
set "cdir2.zh=当前提取目录："

set "cdir3.en=Change game directory"
set "cdir3.fr=Changer le répertoire du jeu"
set "cdir3.es=Cambiar el directorio del juego"
set "cdir3.it=Cambia la directory del gioco"
set "cdir3.de=Spielverzeichnis ändern"
set "cdir3.ru=Изменить каталог игры"
set "cdir3.zh=更改游戏目录"

set "cdir4.en=Change extract directory"
set "cdir4.fr=Changer le répertoire d'extraction"
set "cdir4.es=Cambiar el directorio de extracción"
set "cdir4.it=Cambia la directory di estrazione"
set "cdir4.de=Extraktionsverzeichnis ändern"
set "cdir4.ru=Изменить каталог извлечения"
set "cdir4.zh=更改提取目录"

set "cdir5.en=Cancel"
set "cdir5.fr=Annuler"
set "cdir5.es=Cancelar"
set "cdir5.it=Annulla"
set "cdir5.de=Abbrechen"
set "cdir5.ru=Отмена"
set "cdir5.zh=取消"

set "cdir6.en=Your choice (1, 2, 0 by default [0]): "
set "cdir6.fr=Votre choix (1, 2, 0 par défaut [0]) : "
set "cdir6.es=Su elección (1, 2, 0 por defecto [0]): "
set "cdir6.it=La tua scelta (1, 2, 0 predefinito [0]): "
set "cdir6.de=Ihre Wahl (1, 2, 0 Standard [0]): "
set "cdir6.ru=Ваш выбор (1, 2, 0 по умолчанию [0]): "
set "cdir6.zh=您的选择（1, 2, 0 默认 [0]）："

set "cdir7.en=Enter the new game directory path (or press Enter to cancel): "
set "cdir7.fr=Entrez le nouveau chemin du répertoire du jeu (ou Entrée pour annuler) : "
set "cdir7.es=Ingrese la nueva ruta del directorio del juego (o Entrar para cancelar): "
set "cdir7.it=Inserisci il nuovo percorso della directory del gioco (o Invio per annullare): "
set "cdir7.de=Geben Sie den neuen Spielverzeichnispfad ein (oder Enter zum Abbrechen): "
set "cdir7.ru=Введите новый путь к каталогу игры (или Enter для отмены): "
set "cdir7.zh=输入新的游戏目录路径（或按 Enter 取消）："

set "cdir8.en=Enter the new extract directory path (or press Enter to reset to default): "
set "cdir8.fr=Entrez le nouveau chemin d'extraction (ou Entrée pour réinitialiser par défaut) : "
set "cdir8.es=Ingrese la nueva ruta de extracción (o Entrar para restablecer por defecto): "
set "cdir8.it=Inserisci il nuovo percorso di estrazione (o Invio per ripristinare il predefinito): "
set "cdir8.de=Geben Sie den neuen Extraktionspfad ein (oder Enter für Standard): "
set "cdir8.ru=Введите новый путь извлечения (или Enter для сброса по умолчанию): "
set "cdir8.zh=输入新的提取目录路径（或按 Enter 重置为默认）："

set "cdir9.en=Game directory updated to:"
set "cdir9.fr=Répertoire du jeu mis à jour vers :"
set "cdir9.es=Directorio del juego actualizado a:"
set "cdir9.it=Directory del gioco aggiornata a:"
set "cdir9.de=Spielverzeichnis aktualisiert auf:"
set "cdir9.ru=Каталог игры обновлен на:"
set "cdir9.zh=游戏目录已更新为："

set "cdir10.en=Extract directory updated to:"
set "cdir10.fr=Répertoire d'extraction mis à jour vers :"
set "cdir10.es=Directorio de extracción actualizado a:"
set "cdir10.it=Directory di estrazione aggiornata a:"
set "cdir10.de=Extraktionsverzeichnis aktualisiert auf:"
set "cdir10.ru=Каталог извлечения обновлен на:"
set "cdir10.zh=提取目录已更新为："

set "cdir11.en=Invalid character detected in the path"
set "cdir11.fr=Caractère invalide détecté dans le chemin"
set "cdir11.es=Se ha detectado un carácter no válido en la ruta de acceso"
set "cdir11.it=Carattere non valido rilevato nel percorso di accesso"
set "cdir11.de=Ungültiges Zeichen im Pfad gefunden"
set "cdir11.ru=Обнаружен недействительный символ в пути доступа"
set "cdir11.zh=路径中检测到无效字符"

call :elog .
call :elog "    !cdir1.%LNG%! %YEL%!WORKDIR!%RES%"
call :elog "    !cdir2.%LNG%! %YEL%!EXTRACTDIR!%RES%"
call :elog .
echo        1) %CYA%!cdir3.%LNG%!%RES%
echo        2) %CYA%!cdir4.%LNG%!%RES%
echo        0) %YEL%!cdir5.%LNG%!%RES%
echo.
set "_cdir_opt="
set /p "_cdir_opt=!cdir6.%LNG%!"
if not defined _cdir_opt goto :eof
set "_cdir_opt=!_cdir_opt: =!"
if "!_cdir_opt!" == "0" goto :eof
if "!_cdir_opt!" == "1" goto :_cdir_game
if "!_cdir_opt!" == "2" goto :_cdir_extract
echo %RED%!uchoice.%LNG%! %YEL%!_cdir_opt!%RES%
goto :eof

:_cdir_game
set "_cdir_prompt=!cdir7.%LNG%!"
set "_new_wdir="
setlocal enabledelayedexpansion
for /f "delims=" %%A in ("!_cdir_prompt!") do (
    endlocal
    set /p "_new_wdir=%%A"
)
if not defined _new_wdir goto :eof

setlocal disabledelayedexpansion
set "_new_wdir=%_new_wdir:"=%"
for %%A in ("%_new_wdir%") do set "_new_wdir=%%~fA"

:: Auto-detect 1-2 subfolder levels if game/lib/renpy missing
if not exist "%_new_wdir%\game" goto :_cdir_sub
if not exist "%_new_wdir%\lib" goto :_cdir_sub
if not exist "%_new_wdir%\renpy" goto :_cdir_sub
goto :_cdir_sub_done
:_cdir_sub
for /d %%D in ("%_new_wdir%\*") do (
    if exist "%%~fD\game" if exist "%%~fD\lib" if exist "%%~fD\renpy" (
        set "_new_wdir=%%~fD"
        goto :_cdir_sub_done
    )
)
for /d %%D in ("%_new_wdir%\*") do (
    for /d %%E in ("%%~fD\*") do (
        if exist "%%~fE\game" if exist "%%~fE\lib" if exist "%%~fE\renpy" (
            set "_new_wdir=%%~fE"
            goto :_cdir_sub_done
        )
    )
)
:_cdir_sub_done

set "_cdir_bad="
for /f "tokens=1* delims=!&=;'`[]{}+~" %%A in ("_%_new_wdir%_") do if not "%%B" == "" set "_cdir_bad=1"
if defined _cdir_bad (
    endlocal
    call :elog "%NOK%" "!cdir11.%LNG%!."
    goto :eof
)
for /f "delims=" %%A in ("%_new_wdir%") do (
    endlocal
    set "_new_wdir=%%A"
)

if not exist "!_new_wdir!\game" (
    call :elog "%NOK%" "!wdir1.%LNG%! !wdir2.%LNG%!"
    goto :eof
)
if not exist "!_new_wdir!\lib" (
    call :elog "%NOK%" "!wdir1.%LNG%! !wdir2.%LNG%!"
    goto :eof
)
if not exist "!_new_wdir!\renpy" (
    call :elog "%NOK%" "!wdir1.%LNG%! !wdir2.%LNG%!"
    goto :eof
)
copy /y nul "!_new_wdir!\game\test.txt" %DEBUGREDIR%
if !errorlevel! NEQ 0 (
    call :elog "%NOK%" "!wdir2.%LNG%!"
    goto :eof
)
del /f /q "!_new_wdir!\game\test.txt" %DEBUGREDIR%

:: Save previous state in case Python or Ren'Py version check rejects the new directory
set "_old_wdir=!WORKDIR!"
set "_old_pyhome=!PYTHONHOME!"
set "_old_pypath=!PYTHONPATH!"
set "_old_pygame=!PYTHONGAME!"
set "_old_pyvers=!PYTHONVERS!"
set "_old_pymaj=!PYTHONMAJOR!"
set "_old_pymin=!PYTHONMINOR!"
set "_old_pyna=!PYNOASSERT!"
set "_old_rver=!RENPYVERSION!"
set "_old_pysyst=!PYTHONSYST!"
set "_old_pyopts=!PYOPTS!"

set "WORKDIR=!_new_wdir!"
setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)
call :CheckPythonGame --noexit
if errorlevel 1 goto :_cdir_rollback
set "PYTHONSYST="
set "PYOPTS="
if "!PYTHONMAJOR!" == "3" if defined PYTHONV3 (
    set "PYTHONSYST=!PYTHONV3!"
    set "PYOPTS=!PYTHONV3OPTS!"
)
if "!PYTHONMAJOR!" == "2" if defined PYTHONV2 (
    set "PYTHONSYST=!PYTHONV2!"
    set "PYOPTS=!PYTHONV2OPTS!"
)
if not defined PYTHONSYST (
    set "PYTHONSYST=!PYTHONGAME!"
    set "PYOPTS=!PYNOASSERT!"
)
call :CheckRenPyVersion --noexit
if errorlevel 1 goto :_cdir_rollback
set "PYTHONSYST="
set "PYOPTS="
if !RENPYVERSION! GEQ 8 if defined PYTHONV3 (
    set "PYTHONSYST=!PYTHONV3!"
    set "PYOPTS=!PYTHONV3OPTS!"
)
if !RENPYVERSION! LEQ 7 if defined PYTHONV2 (
    set "PYTHONSYST=!PYTHONV2!"
    set "PYOPTS=!PYTHONV2OPTS!"
)
if not defined PYTHONSYST (
    set "PYTHONSYST=!PYTHONGAME!"
    set "PYOPTS=!PYNOASSERT!"
)
set "EXTRACTDIR=!WORKDIR!\game"
set "UNRENLOG=!WORKDIR!\%BASENAME%.log"
if %DEBUGLEVEL% GEQ 1 set "DEBUGREDIR=>>"!UNRENLOG!" 2>&1"
if %DEBUGLEVEL% EQU 0 set "DEBUGREDIR=1>nul 2>>"!UNRENLOG!""
set "LOGCHK.en=Please check the '!UNRENLOG!' for details."
set "LOGCHK.fr=Veuillez consulter le '!UNRENLOG!' pour plus de détails."
set "LOGCHK.es=Por favor, consulte el '!UNRENLOG!' para más detalles."
set "LOGCHK.it=Controlla il '!UNRENLOG!' per ulteriori dettagli."
set "LOGCHK.de=Bitte überprüfen Sie das '!UNRENLOG!' auf Einzelheiten."
set "LOGCHK.ru=Пожалуйста, проверьте '!UNRENLOG!' для получения дополнительных сведений."
set "LOGCHK.zh=请查看 '!UNRENLOG!' 以了解详情。"
>> "!UNRENLOG!" echo UnRen-%NAME%.bat %VERSION% switched game directory to !WORKDIR!
call :elog "%OK%" "!cdir9.%LNG%! %YEL%!WORKDIR!%RES%"
goto :eof

:_cdir_rollback
set "WORKDIR=!_old_wdir!"
set "PYTHONHOME=!_old_pyhome!"
set "PYTHONPATH=!_old_pypath!"
set "PYTHONGAME=!_old_pygame!"
set "PYTHONVERS=!_old_pyvers!"
set "PYTHONMAJOR=!_old_pymaj!"
set "PYTHONMINOR=!_old_pymin!"
set "PYNOASSERT=!_old_pyna!"
set "RENPYVERSION=!_old_rver!"
set "PYTHONSYST=!_old_pysyst!"
set "PYOPTS=!_old_pyopts!"
setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)
goto :eof

:_cdir_extract
set "_cdir_prompt=!cdir8.%LNG%!"
set "_new_edir="
setlocal enabledelayedexpansion
for /f "delims=" %%A in ("!_cdir_prompt!") do (
    endlocal
    set /p "_new_edir=%%A"
)
if not defined _new_edir (
    set "EXTRACTDIR=!WORKDIR!\game"
    call :elog "%OK%" "!cdir10.%LNG%! %YEL%!EXTRACTDIR!%RES%"
    goto :eof
)
setlocal disabledelayedexpansion
set "_new_edir=%_new_edir:"=%"
for %%A in ("%_new_edir%") do set "_new_edir=%%~fA"
set "_cdir_bad="
for /f "tokens=1* delims=!&=;'`[]{}+~" %%A in ("_%_new_edir%_") do if not "%%B" == "" set "_cdir_bad=1"
if defined _cdir_bad (
    endlocal
    call :elog "%NOK%" "!cdir11.%LNG%!."
    goto :eof
)
for /f "delims=" %%A in ("%_new_edir%") do (
    endlocal
    set "_new_edir=%%A"
)
if not exist "!_new_edir!" (
    mkdir "!_new_edir!" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%!_new_edir!%RES%"
        goto :eof
    )
)
copy /y nul "!_new_edir!\unren_write_test.tmp" %DEBUGREDIR%
if !errorlevel! NEQ 0 (
    call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%!_new_edir!%RES%"
    goto :eof
)
del /f /q "!_new_edir!\unren_write_test.tmp" %DEBUGREDIR%
set "EXTRACTDIR=!_new_edir!"
call :elog "%OK%" "!cdir10.%LNG%! %YEL%!EXTRACTDIR!%RES%"
goto :eof
