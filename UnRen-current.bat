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
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="DsSQp5mBE/p6FeD5SyRRk/9S5PFvf0n6+BgPjaQclBHDgKAm8ILNjPL9Ox8jLUud3QvvLT1kL9LPYv5v/h0ZkxndeO5ls9rsP0SbZ9bqT/NQ3Tg1gDId+2UMeIDZPq+59VIF5Bd4I2m3f2QEI/aXBwCu1Dh3gARVdbQPDtsbPacDOWb2TkSHAV21uoqoFE0veRzhy1vfTaIt5aw6c69hmOwm+wBfwM7ToTcyywE3bKxGRPBwpQHUAQpGl5100vukkSTAW+bJWgBoNEeKKuaQbaAUomDQHVbTiUbNnEoGPKiv80FRFzeRHdiHh1NHd+vX+EUXpIMqy+7NdA5LWvnLDPJJLg/3D/vOIeSezpbMxZR4XE/+d3UpQ3xJf8bok72FfvvBnsw1yXHmm93gW097Qch3uLgGHh0UgGB6y3IrwE5WPU+CKz+O/vsrZvSHx8N/xn4mJ4yU68qfw1co6iQHpoG/eiWahrrsq/3v7kNC93h7DPUnWn8OomYujy99X2eqMZ3DBzA4Sku2RrXukCvHLa+KS4wRPZnk7ie04kozXGZ/DN1XGkNYT6uZFUwLuUZrPR3tiXpN/cUXF2PodpphGOADVn5esFdEVR9mVqUQj3LZXnJGsBi65mT83ibvOFjJMuHgBzHHOGYbpuuwMZt5ZRtoWvNfsMrRgGlGR0sp8vlb386YKTdheKOJyGCdZOuIfp0YWYcWm+dfQgnSpw4anbNuosyeV/qBjMt6dwaw46+WW9YJ6uKCnoriIbmYa9Xvv8U66hnRCwCVd4wusJLJdn3FhONtVjOUG7GlrMHKkEr+48BHBjl2UuoP3Chw5UnbMLiEWvYf9GIEKIcBMeox5aGBBpNzAwN2Ky0M/imLBh1tBsijSTFtIm3eY02wc3vprCYBN3ew3HENH8liuMcS8BKrEH86s3OLqeUE/5mEDiRj4ooEyWgH8pGf8deydPYGXaM6BxExUx/PwbXsbaOLVYll+jqqJudItQR2flzyLoWuiQP9o99F9s/Mf+XN9c1nd+f9VMkT4s5Je4WRV4OK4kDm2DrgcxA4R8I818ovGEYu5rHC9Y01/shQNtPaZK0aNbijzzZw9Os7hUo0BRhyEK9R69UJg1kqTmNCJEBzZrHHCU4gHszIvjIlLt1s9pIEZRj9mctlUYofZmi7BsQEw05dTVKBZ8sEkwCLo5HsAGWFCxmMRjmgc3dKiaoT3MHHMpAsk1HWAYoqY51tiyqY5rDJLcTqLpeMiAInMIcnAkw5wb+27Twz+xJUG2GI25vHGPR/px4yMv1JPqLGg7oBS1FVwxkv+awrk7P3eWdHfv8qkpBsoeInof/ZfLwsyFCIZXtPopi96XgQAkJJkDLQJhUHXzFsqA8K1XvvdUeuO+PsartDm4JNaemwD9jKBdN6Pj8w/fnGEteSNsfkuRMUz+5siXupzM5vK/wVVDj5xF7rdSijYNbzJaH7xKw4RPIGv+4r3kIlLLZECa8qTw9WCOA4XFAfTE2KXe8hedaIeYv/QA8bpoTkTuVHU5ioHaIVf4RuGG4tZZAtKMxrU1N/sA2+tzTpaX7G5u5QLyfktsKGKFqeJZIL7wbTa2wisxXaNHer550UKL+sD4jhOo80fEXXxB0nbm+szRb7q+18LK0xTVyqZ9bqeEQ4Q/nmxdTWgXDVkY5kHgSRskxAtI1LjIpLwURUjqBkp9jQxJGgUL6jMe7wj8D4INEVLatGdWFb1p53Xi2jTGSK7ucU6EzP+Io0k7rhG1P0BibO1R2vfHrm4BaGnwsUfSQwhay57siz5APnVQCGi67DMOBlMA61DgA66MqXZItD9CAVK0AngGxfn22K/mGDn9bXrFEbxHATcD5x+zruEo8RvmOoDypk2gqZKRxjCBknnwOcAXJwuEGUoE1oP7akVF6oR9rLLazx+Ix4Yv1mzC3QesMqcAuRMiOY+ReCAMA="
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
