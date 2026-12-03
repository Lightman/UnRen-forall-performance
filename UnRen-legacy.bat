@echo off

:: Original Author:
:: UnRen.bat by Sam - https://f95zone.com/members/sam.7899/ ^& Gideon - https://f95zone.to/members/gideon.21585/
:: https://f95zone.to/threads/unren-bat-v1-0-11d-rpa-extractor-rpyc-decompiler-console-developer-menu-enabler.3083/

:: Modified by VepsrP - https://f95zone.to/members/vepsrp.329951/
:: https://f95zone.to/threads/unrengui-unren-forall-v9-4-unren-powershell-forall-v9-4-unren-old.92717/

:: UnRen-legacy.bat - UnRen Script for Ren'Py <= 7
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
set "NAME=legacy"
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

if not defined pythonv2 if exist "%SystemRoot%\py.exe" (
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
if not defined pythonv2 (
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
if !renpyversion! GEQ 8 (
    call :elog .
    call :elog .
    call :elog "!renpyvers6.%LNG%!"
    call :elog .
    if /i "!_noexit!" == "--noexit" endlocal & exit /b 1
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
)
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
:: rpatool (fast multi-threaded) & rpatool2 (renpy.loader) for Ren'Py <= 7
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
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCg0KaW1wb3J0IHN5cw0KaW1wb3J0IG9zDQppbXBvcnQgemxpYg0KaW1wb3J0IHBpY2tsZQ0KaW1wb3J0IGVycm5vDQppbXBvcnQgdGhyZWFkaW5nDQpmcm9tIGNvbGxlY3Rpb25zIGltcG9ydCBkZXF1ZQ0KDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDM6DQogICAgZGVmIF91bmljb2RlKHRleHQpOg0KICAgICAgICByZXR1cm4gdGV4dA0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0DQoNCiAgICBkZWYgX3VubWFuZ2xlKGRhdGEpOg0KICAgICAgICBpZiB0eXBlKGRhdGEpID09IGJ5dGVzOg0KICAgICAgICAgICAgcmV0dXJuIGRhdGENCiAgICAgICAgcmV0dXJuIGRhdGEuZW5jb2RlKCdsYXRpbjEnKQ0KDQogICAgZGVmIF91bnBpY2tsZShkYXRhKToNCiAgICAgICAgIyBTcGVjaWZ5IGxhdGluMSBlbmNvZGluZyB0byBwcmV2ZW50IHJhdyBieXRlIHZhbHVlcyBmcm9tIGNhdXNpbmcgYW4gQVNDSUkgZGVjb2RlIGVycm9yLg0KICAgICAgICByZXR1cm4gcGlja2xlLmxvYWRzKGRhdGEsIGVuY29kaW5nPSdsYXRpbjEnKQ0KZWxpZiBzeXMudmVyc2lvbl9pbmZvWzBdID09IDI6DQogICAgZGVmIF91bmljb2RlKHRleHQpOg0KICAgICAgICBpZiBpc2luc3RhbmNlKHRleHQsIHVuaWNvZGUpOg0KICAgICAgICAgICAgcmV0dXJuIHRleHQNCiAgICAgICAgcmV0dXJuIHRleHQuZGVjb2RlKCd1dGYtOCcpDQoNCiAgICBkZWYgX3ByaW50YWJsZSh0ZXh0KToNCiAgICAgICAgcmV0dXJuIHRleHQuZW5jb2RlKCd1dGYtOCcpDQoNCiAgICBkZWYgX3VubWFuZ2xlKGRhdGEpOg0KICAgICAgICByZXR1cm4gZGF0YQ0KDQogICAgZGVmIF91bnBpY2tsZShkYXRhKToNCiAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhkYXRhKQ0KDQpjbGFzcyBSZW5QeUFyY2hpdmU6DQogICAgZmlsZSA9IE5vbmUNCiAgICBoYW5kbGUgPSBOb25lDQoNCiAgICBmaWxlcyA9IHt9DQogICAgaW5kZXhlcyA9IHt9DQoNCiAgICB2ZXJzaW9uID0gTm9uZQ0KICAgIHBhZGxlbmd0aCA9IDANCiAgICBrZXkgPSBOb25lDQogICAgdmVyYm9zZSA9IEZhbHNlDQoNCiAgICBSUEEyX01BR0lDID0gJ1JQQS0yLjAgJw0KICAgIFJQQTNfTUFHSUMgPSAnUlBBLTMuMCAnDQogICAgUlBBM18yX01BR0lDID0gJ1JQQS0zLjIgJw0KDQogICAgIyBGb3IgYmFja3dhcmQgY29tcGF0aWJpbGl0eSwgb3RoZXJ3aXNlIFB5dGhvbjMtcGFja2VkIGFyY2hpdmVzIHdvbid0IGJlIHJlYWQgYnkgUHl0aG9uMg0KICAgIFBJQ0tMRV9QUk9UT0NPTCA9IDINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlID0gTm9uZSwgdmVyc2lvbiA9IDMsIHBhZGxlbmd0aCA9IDAsIGtleSA9IDB4REVBREJFRUYsIHZlcmJvc2UgPSBGYWxzZSk6DQogICAgICAgIHNlbGYucGFkbGVuZ3RoID0gcGFkbGVuZ3RoDQogICAgICAgIHNlbGYua2V5ID0ga2V5DQogICAgICAgIHNlbGYudmVyYm9zZSA9IHZlcmJvc2UNCg0KICAgICAgICBpZiBmaWxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5sb2FkKGZpbGUpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBzZWxmLnZlcnNpb24gPSB2ZXJzaW9uDQoNCiAgICBkZWYgX19kZWxfXyhzZWxmKToNCiAgICAgICAgaWYgc2VsZi5oYW5kbGUgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBzZWxmLmhhbmRsZS5jbG9zZSgpDQoNCiAgICAjIERldGVybWluZSBhcmNoaXZlIHZlcnNpb24uDQogICAgZGVmIGdldF92ZXJzaW9uKHNlbGYpOg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIG1hZ2ljID0gc2VsZi5oYW5kbGUucmVhZGxpbmUoMjU2KS5kZWNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQ0KDQogICAgICAgIGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SUEEzXzJfTUFHSUMpOg0KICAgICAgICAgICAgcmV0dXJuIDMuMg0KICAgICAgICBlbGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SUEEzX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzDQogICAgICAgIGVsaWYgbWFnaWMuc3RhcnRzd2l0aChzZWxmLlJQQTJfTUFHSUMpOg0KICAgICAgICAgICAgcmV0dXJuIDINCiAgICAgICAgZWxpZiBzZWxmLmZpbGUuZW5kc3dpdGgoJy5ycGknKToNCiAgICAgICAgICAgIHJldHVybiAxDQoNCiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigndGhlIGdpdmVuIGZpbGUgaXMgbm90IGEgdmFsaWQgUmVuXCdQeSBhcmNoaXZlLCBvciBhbiB1bnN1cHBvcnRlZCB2ZXJzaW9uJykNCg0KICAgICMgRXh0cmFjdCBmaWxlIGluZGV4ZXMgZnJvbSBvcGVuZWQgYXJjaGl2ZS4NCiAgICBkZWYgZXh0cmFjdF9pbmRleGVzKHNlbGYpOg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIGluZGV4ZXMgPSBOb25lDQoNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFsyLCAzLCAzLjJdOg0KICAgICAgICAgICAgIyBGZXRjaCBtZXRhZGF0YS4NCiAgICAgICAgICAgIG1ldGFkYXRhID0gc2VsZi5oYW5kbGUucmVhZGxpbmUoKQ0KICAgICAgICAgICAgdmFscyA9IG1ldGFkYXRhLnNwbGl0KCkNCiAgICAgICAgICAgIG9mZnNldCA9IGludCh2YWxzWzFdLCAxNikNCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1syOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KICAgICAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMy4yOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1szOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KDQogICAgICAgICAgICAjIExvYWQgaW4gaW5kZXhlcy4NCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgY29udGVudHMgPSB6bGliLmRlY29tcHJlc3Moc2VsZi5oYW5kbGUucmVhZCgpKQ0KICAgICAgICAgICAgaW5kZXhlcyA9IF91bnBpY2tsZShjb250ZW50cykNCg0KICAgICAgICAgICAgIyBEZW9iZnVzY2F0ZSBpbmRleGVzLg0KICAgICAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFszLCAzLjJdOg0KICAgICAgICAgICAgICAgIG9iZnVzY2F0ZWRfaW5kZXhlcyA9IGluZGV4ZXMNCiAgICAgICAgICAgICAgICBpbmRleGVzID0ge30NCiAgICAgICAgICAgICAgICBmb3IgaSBpbiBvYmZ1c2NhdGVkX2luZGV4ZXMua2V5cygpOg0KICAgICAgICAgICAgICAgICAgICBpZiBsZW4ob2JmdXNjYXRlZF9pbmRleGVzW2ldWzBdKSA9PSAyOg0KICAgICAgICAgICAgICAgICAgICAgICAgaW5kZXhlc1tpXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW5ndGggXiBzZWxmLmtleSkgZm9yIG9mZnNldCwgbGVuZ3RoIGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgICAgICBpbmRleGVzW2ldID0gWyAob2Zmc2V0IF4gc2VsZi5rZXksIGxlbmd0aCBeIHNlbGYua2V5LCBwcmVmaXgpIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4IGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBpbmRleGVzID0gcGlja2xlLmxvYWRzKHpsaWIuZGVjb21wcmVzcyhzZWxmLmhhbmRsZS5yZWFkKCkpKQ0KDQogICAgICAgIHJldHVybiBpbmRleGVzDQoNCiAgICAjIEdlbmVyYXRlIHBzZXVkb3JhbmRvbSBwYWRkaW5nIChmb3Igd2hhdGV2ZXIgcmVhc29uKS4NCiAgICBkZWYgZ2VuZXJhdGVfcGFkZGluZyhzZWxmKToNCiAgICAgICAgaW1wb3J0IHJhbmRvbQ0KICAgICAgICBsZW5ndGggPSByYW5kb20ucmFuZGludCgxLCBzZWxmLnBhZGxlbmd0aCkNCg0KICAgICAgICBwYWRkaW5nID0gJycNCiAgICAgICAgd2hpbGUgbGVuZ3RoID4gMDoNCiAgICAgICAgICAgIHBhZGRpbmcgKz0gY2hyKHJhbmRvbS5yYW5kaW50KDEsIDI1NSkpDQogICAgICAgICAgICBsZW5ndGggLT0gMQ0KDQogICAgICAgIHJldHVybiBwYWRkaW5nDQoNCiAgICAjIENvbnZlcnRzIGEgZmlsZW5hbWUgdG8gYXJjaGl2ZSBmb3JtYXQuDQogICAgZGVmIGNvbnZlcnRfZmlsZW5hbWUoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICAoZHJpdmUsIGZpbGVuYW1lKSA9IG9zLnBhdGguc3BsaXRkcml2ZShvcy5wYXRoLm5vcm1wYXRoKGZpbGVuYW1lKS5yZXBsYWNlKG9zLnNlcCwgJy8nKSkNCiAgICAgICAgcmV0dXJuIGZpbGVuYW1lDQoNCiAgICAjIERlYnVnICh2ZXJib3NlKSBtZXNzYWdlcy4NCiAgICBkZWYgdmVyYm9zZV9wcmludChzZWxmLCBtZXNzYWdlKToNCiAgICAgICAgaWYgc2VsZi52ZXJib3NlOg0KICAgICAgICAgICAgcHJpbnQobWVzc2FnZSkNCg0KDQogICAgIyBMaXN0IGZpbGVzIGluIGFyY2hpdmUgYW5kIGN1cnJlbnQgaW50ZXJuYWwgc3RvcmFnZS4NCiAgICBkZWYgbGlzdChzZWxmKToNCiAgICAgICAgcmV0dXJuIGxpc3Qoc2VsZi5pbmRleGVzLmtleXMoKSkgKyBsaXN0KHNlbGYuZmlsZXMua2V5cygpKQ0KDQogICAgIyBDaGVjayBpZiBhIGZpbGUgZXhpc3RzIGluIHRoZSBhcmNoaXZlLg0KICAgIGRlZiBoYXNfZmlsZShzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gX3VuaWNvZGUoZmlsZW5hbWUpDQogICAgICAgIHJldHVybiBmaWxlbmFtZSBpbiBzZWxmLmluZGV4ZXMua2V5cygpIG9yIGZpbGVuYW1lIGluIHNlbGYuZmlsZXMua2V5cygpDQoNCiAgICAjIFJlYWQgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4NCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gc2VsZi5jb252ZXJ0X2ZpbGVuYW1lKF91bmljb2RlKGZpbGVuYW1lKSkNCg0KICAgICAgICAjIENoZWNrIGlmIHRoZSBmaWxlIGV4aXN0cyBpbiBvdXIgaW5kZXhlcy4NCiAgICAgICAgaWYgZmlsZW5hbWUgbm90IGluIHNlbGYuZmlsZXMgYW5kIGZpbGVuYW1lIG5vdCBpbiBzZWxmLmluZGV4ZXM6DQogICAgICAgICAgICByYWlzZSBJT0Vycm9yKGVycm5vLkVOT0VOVCwgJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhlIGdpdmVuIFJlblwnUHkgYXJjaGl2ZScuZm9ybWF0KA0KICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICAgICAjIElmIGl0J3MgaW4gb3VyIG9wZW5lZCBhcmNoaXZlIGluZGV4LCBhbmQgb3VyIGFyY2hpdmUgaGFuZGxlIGlzbid0IHZhbGlkLCBzb21ldGhpbmcgaXMgb2J2aW91c2x5IHdyb25nLg0KICAgICAgICBpZiBmaWxlbmFtZSBub3QgaW4gc2VsZi5maWxlcyBhbmQgZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzIGFuZCBzZWxmLmhhbmRsZSBpcyBOb25lOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoZSBnaXZlbiBSZW5cJ1B5IGFyY2hpdmUnLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgIyBDaGVjayBvdXIgc2ltcGxpZmllZCBpbnRlcm5hbCBpbmRleGVzIGZpcnN0LCBpbiBjYXNlIHNvbWVvbmUgd2FudHMgdG8gcmVhZCBhIGZpbGUgdGhleSBh"
        <nul set /p="ZGRlZCBiZWZvcmUgd2l0aG91dCBzYXZpbmcsIGZvciBzb21lIHVuaG9seSByZWFzb24uDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXM6DQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBpbnRlcm5hbCBzdG9yYWdlLi4uJy5mb3JtYXQoX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KICAgICAgICAgICAgcmV0dXJuIHNlbGYuZmlsZXNbZmlsZW5hbWVdDQogICAgICAgICMgV2UgbmVlZCB0byByZWFkIHRoZSBmaWxlIGZyb20gb3VyIG9wZW4gYXJjaGl2ZS4NCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgICMgUmVhZCBvZmZzZXQgYW5kIGxlbmd0aCwgc2VlayB0byB0aGUgb2Zmc2V0IGFuZCByZWFkIHRoZSBmaWxlIGNvbnRlbnRzLg0KICAgICAgICAgICAgaWYgbGVuKHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0pID09IDM6DQogICAgICAgICAgICAgICAgKG9mZnNldCwgbGVuZ3RoLCBwcmVmaXgpID0gc2VsZi5pbmRleGVzW2ZpbGVuYW1lXVswXQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICAob2Zmc2V0LCBsZW5ndGgpID0gc2VsZi5pbmRleGVzW2ZpbGVuYW1lXVswXQ0KICAgICAgICAgICAgICAgIHByZWZpeCA9ICcnDQoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVhZGluZyBmaWxlIHswfSBmcm9tIGRhdGEgZmlsZSB7MX0uLi4gKG9mZnNldCA9IHsyfSwgbGVuZ3RoID0gezN9IGJ5dGVzKScuZm9ybWF0KA0KICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpLCBzZWxmLmZpbGUsIG9mZnNldCwgbGVuZ3RoKSkNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgcmV0dXJuIF91bm1hbmdsZShwcmVmaXgpICsgc2VsZi5oYW5kbGUucmVhZChsZW5ndGggLSBsZW4ocHJlZml4KSkNCg0KICAgICMgTW9kaWZ5IGEgZmlsZSBpbiBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGNoYW5nZShzZWxmLCBmaWxlbmFtZSwgY29udGVudHMpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KDQogICAgICAgICMgT3VyICdjaGFuZ2UnIGlzIGJhc2ljYWxseSByZW1vdmluZyB0aGUgZmlsZSBmcm9tIG91ciBpbmRleGVzIGZpcnN0LCBhbmQgdGhlbiByZS1hZGRpbmcgaXQuDQogICAgICAgIHNlbGYucmVtb3ZlKGZpbGVuYW1lKQ0KICAgICAgICBzZWxmLmFkZChmaWxlbmFtZSwgY29udGVudHMpDQoNCiAgICAjIEFkZCBhIGZpbGUgdG8gdGhlIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGFkZChzZWxmLCBmaWxlbmFtZSwgY29udGVudHMpOg0KICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShfdW5pY29kZShmaWxlbmFtZSkpDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXMgb3IgZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignZmlsZSB7MH0gYWxyZWFkeSBleGlzdHMgaW4gYXJjaGl2ZScuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ0FkZGluZyBmaWxlIHswfSB0byBhcmNoaXZlLi4uIChsZW5ndGggPSB7MX0gYnl0ZXMpJy5mb3JtYXQoDQogICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgbGVuKGNvbnRlbnRzKSkpDQogICAgICAgIHNlbGYuZmlsZXNbZmlsZW5hbWVdID0gY29udGVudHMNCg0KICAgICMgUmVtb3ZlIGEgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4NCiAgICBkZWYgcmVtb3ZlKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCiAgICAgICAgaWYgZmlsZW5hbWUgaW4gc2VsZi5maWxlczoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVtb3ZpbmcgZmlsZSB7MH0gZnJvbSBpbnRlcm5hbCBzdG9yYWdlLi4uJy5mb3JtYXQoX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KICAgICAgICAgICAgZGVsIHNlbGYuZmlsZXNbZmlsZW5hbWVdDQogICAgICAgIGVsaWYgZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZW1vdmluZyBmaWxlIHswfSBmcm9tIGFyY2hpdmUgaW5kZXhlcy4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIGRlbCBzZWxmLmluZGV4ZXNbZmlsZW5hbWVdDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByYWlzZSBJT0Vycm9yKGVycm5vLkVOT0VOVCwgJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhpcyBhcmNoaXZlJy5mb3JtYXQoX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KDQogICAgIyBMb2FkIGFyY2hpdmUuDQogICAgZGVmIGxvYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KDQogICAgICAgIGlmIHNlbGYuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KICAgICAgICBzZWxmLmZpbGUgPSBmaWxlbmFtZQ0KICAgICAgICBzZWxmLmZpbGVzID0ge30NCiAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgJ3JiJykNCiAgICAgICAgc2VsZi52ZXJzaW9uID0gc2VsZi5nZXRfdmVyc2lvbigpDQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHNlbGYuZXh0cmFjdF9pbmRleGVzKCkNCg0KICAgICMgU2F2ZSBjdXJyZW50IHN0YXRlIGludG8gYSBuZXcgZmlsZSwgbWVyZ2luZyBhcmNoaXZlIGFuZCBpbnRlcm5hbCBzdG9yYWdlLCByZWJ1aWxkaW5nIGluZGV4ZXMsIGFuZCBvcHRpb25hbGx5IHNhdmluZyBpbiBhbm90aGVyIGZvcm1hdCB2ZXJzaW9uLg0KICAgIGRlZiBzYXZlKHNlbGYsIGZpbGVuYW1lID0gTm9uZSk6DQogICAgICAgIGltcG9ydCBjb2RlY3MNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICBpZiBmaWxlbmFtZSBpcyBOb25lOg0KICAgICAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmZpbGUNCiAgICAgICAgaWYgZmlsZW5hbWUgaXMgTm9uZToNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ25vIHRhcmdldCBmaWxlIGZvdW5kIGZvciBzYXZpbmcgYXJjaGl2ZScpDQogICAgICAgIGlmIHNlbGYudmVyc2lvbiAhPSAyIGFuZCBzZWxmLnZlcnNpb24gIT0gMzoNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ3NhdmluZyBpcyBvbmx5IHN1cHBvcnRlZCBmb3IgdmVyc2lvbiAyIGFuZCAzIGFyY2hpdmVzJykNCg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYnVpbGRpbmcgYXJjaGl2ZSBpbmRleC4uLicpDQogICAgICAgICMgRmlsbCBvdXIgb3duIGZpbGVzIHN0cnVjdHVyZSB3aXRoIHRoZSBmaWxlcyBhZGRlZCBvciBjaGFuZ2VkIGluIHRoaXMgc2Vzc2lvbi4NCiAgICAgICAgZmlsZXMgPSBzZWxmLmZpbGVzDQogICAgICAgICMgRmlyc3QsIHJlYWQgZmlsZXMgZnJvbSB0aGUgY3VycmVudCBhcmNoaXZlIGludG8gb3VyIGZpbGVzIHN0cnVjdHVyZS4NCiAgICAgICAgZm9yIGZpbGUgaW4gbGlzdChzZWxmLmluZGV4ZXMua2V5cygpKToNCiAgICAgICAgICAgIGNvbnRlbnQgPSBzZWxmLnJlYWQoZmlsZSkNCiAgICAgICAgICAgICMgUmVtb3ZlIGZyb20gaW5kZXhlcyBhcnJheSBvbmNlIHJlYWQsIGFkZCB0byBvdXIgb3duIGFycmF5Lg0KICAgICAgICAgICAgZGVsIHNlbGYuaW5kZXhlc1tmaWxlXQ0KICAgICAgICAgICAgZmlsZXNbZmlsZV0gPSBjb250ZW50DQoNCiAgICAgICAgIyBQcmVkaWN0IGhlYWRlciBsZW5ndGgsIHdlJ2xsIHdyaXRlIHRoYXQgb25lIGxhc3QuDQogICAgICAgIG9mZnNldCA9IDANCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uID09IDM6DQogICAgICAgICAgICBvZmZzZXQgPSAzNA0KICAgICAgICBlbGlmIHNlbGYudmVyc2lvbiA9PSAyOg0KICAgICAgICAgICAgb2Zmc2V0ID0gMjUNCiAgICAgICAgYXJjaGl2ZSA9IG9wZW4oZmlsZW5hbWUsICd3YicpDQogICAgICAgIGFyY2hpdmUuc2VlayhvZmZzZXQpDQoNCiAgICAgICAgIyBCdWlsZCBvdXIgb3duIGluZGV4ZXMgd2hpbGUgd3JpdGluZyBmaWxlcyB0byB0aGUgYXJjaGl2ZS4NCiAgICAgICAgaW5kZXhlcyA9IHt9DQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnV3JpdGluZyBmaWxlcyB0byBhcmNoaXZlIGZpbGUuLi4nKQ0KICAgICAgICBmb3IgZmlsZSwgY29udGVudCBpbiBmaWxlcy5pdGVtcygpOg0KICAgICAgICAgICAgIyBHZW5lcmF0ZSByYW5kb20gcGFkZGluZywgZm9yIHdoYXRldmVyIHJlYXNvbi4NCiAgICAgICAgICAgIGlmIHNlbGYucGFkbGVuZ3RoID4gMDoNCiAgICAgICAgICAgICAgICBwYWRkaW5nID0gc2VsZi5nZW5lcmF0ZV9wYWRkaW5nKCkNCiAgICAgICAgICAgICAgICBhcmNoaXZlLndyaXRlKHBhZGRpbmcpDQogICAgICAgICAgICAgICAgb2Zmc2V0ICs9IGxlbihwYWRkaW5nKQ0KDQogICAgICAgICAgICBhcmNoaXZlLndyaXRlKGNvbnRlbnQpDQogICAgICAgICAgICAjIFVwZGF0ZSBpbmRleC4NCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgICAgIGluZGV4ZXNbZmlsZV0gPSBbIChvZmZzZXQgXiBzZWxmLmtleSwgbGVuKGNvbnRlbnQpIF4gc2VsZi5rZXkpIF0NCiAgICAgICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDI6DQogICAgICAgICAgICAgICAgaW5kZXhlc1tmaWxlXSA9IFsgKG9mZnNldCwgbGVuKGNvbnRlbnQpKSBdDQogICAgICAgICAgICBvZmZzZXQgKz0gbGVuKGNvbnRlbnQpDQoNCiAgICAgICAgIyBXcml0ZSB0aGUgaW5kZXhlcy4NCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdXcml0aW5nIGFyY2hpdmUgaW5kZXggdG8gYXJjaGl2ZSBmaWxlLi4uJykNCiAgICAgICAgYXJjaGl2ZS53cml0ZShjb2RlY3MuZW5jb2RlKHBpY2tsZS5kdW1wcyhpbmRleGVzLCBzZWxmLlBJQ0tMRV9QUk9UT0NPTCksICd6bGliJykpDQogICAgICAgICMgTm93IHdyaXRlIHRoZSBoZWFkZXIuDQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnV3JpdGluZyBoZWFkZXIgdG8gYXJjaGl2ZSBmaWxlLi4uICh2ZXJzaW9uID0gUlBBdnswfSknLmZvcm1hdChzZWxmLnZlcnNpb24pKQ0KICAgICAgICBhcmNoaXZlLnNlZWsoMCkNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uID09IDM6DQogICAgICAgICAgICBhcmNoaXZlLndyaXRlKGNvZGVjcy5lbmNvZGUoJ3t9ezowMTZ4fSB7OjA4eH1cbicuZm9ybWF0KHNlbGYuUlBBM19NQUdJQywgb2Zmc2V0LCBzZWxmLmtleSkpKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgYXJjaGl2ZS53cml0ZShjb2RlY3MuZW5jb2RlKCd7fXs6MDE2eH1cbicuZm9ybWF0KHNlbGYuUlBBMl9NQUdJQywgb2Zmc2V0KSkpDQogICAgICAgICMgV2UncmUgZG9uZSwgY2xvc2UgaXQuDQogICAgICAgIGFyY2hpdmUuY2xvc2UoKQ0KDQogICAgICAgICMgUmVsb2FkIHRoZSBmaWxlIGluIG91ciBpbm5lciBkYXRhYmFzZS4NCiAgICAgICAgc2VsZi5sb2FkKGZpbGVuYW1lKQ0KDQogICAgZGVmIGV4dHJhY3RfZmFzdChzZWxmLCBvdXRwdXQsIGZpbGVzPU5vbmUpOg0KICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihvdXRwdXQpOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKG91dHB1dCkNCiAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9y"
        <nul set /p="Og0KICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKG91dHB1dCk6DQogICAgICAgICAgICAgICAgICAgIHJhaXNlDQoNCiAgICAgICAgaWYgZmlsZXM6DQogICAgICAgICAgICBmb3IgZmlsZW5hbWUgaW4gZmlsZXM6DQogICAgICAgICAgICAgICAgaWYgZmlsZW5hbWUuZmluZCgnPScpICE9IC0xOg0KICAgICAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQ0KICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgIG91dGZpbGUgPSBmaWxlbmFtZQ0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgY29udGVudHMgPSBzZWxmLnJlYWQoZmlsZW5hbWUpDQogICAgICAgICAgICAgICAgICAgIG91dF9wYXRoID0gb3MucGF0aC5qb2luKG91dHB1dCwgb3V0ZmlsZSkNCiAgICAgICAgICAgICAgICAgICAgb3V0X2RpciA9IG9zLnBhdGguZGlybmFtZShvdXRfcGF0aCkNCiAgICAgICAgICAgICAgICAgICAgaWYgb3V0X2RpciBhbmQgbm90IG9zLnBhdGguaXNkaXIob3V0X2Rpcik6DQogICAgICAgICAgICAgICAgICAgICAgICBvcy5tYWtlZGlycyhvdXRfZGlyKQ0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIGZpbGU6DQogICAgICAgICAgICAgICAgICAgICAgICBmaWxlLndyaXRlKGNvbnRlbnRzKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICByZXR1cm4NCg0KICAgICAgICBpdGVtcyA9IFtdDQogICAgICAgIGRpcnMgPSBzZXQoKQ0KICAgICAgICBmb3IgZmlsZW5hbWUsIGVudHJpZXMgaW4gc2VsZi5pbmRleGVzLml0ZW1zKCk6DQogICAgICAgICAgICBvdXRfcGF0aCA9IG9zLnBhdGguam9pbihvdXRwdXQsIGZpbGVuYW1lKQ0KICAgICAgICAgICAgZGlycy5hZGQob3MucGF0aC5kaXJuYW1lKG91dF9wYXRoKSkNCiAgICAgICAgICAgIGVudHJ5ID0gZW50cmllc1swXQ0KICAgICAgICAgICAgaWYgbGVuKGVudHJ5KSA9PSAzOg0KICAgICAgICAgICAgICAgIG9mZnNldCwgbGVuZ3RoLCBwcmVmaXggPSBlbnRyeQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvZmZzZXQsIGxlbmd0aCA9IGVudHJ5DQogICAgICAgICAgICAgICAgcHJlZml4ID0gYicnDQogICAgICAgICAgICBpdGVtcy5hcHBlbmQoKG9mZnNldCwgbGVuZ3RoLCBwcmVmaXgsIG91dF9wYXRoLCBmaWxlbmFtZSkpDQoNCiAgICAgICAgZm9yIGQgaW4gc29ydGVkKGRpcnMpOg0KICAgICAgICAgICAgaWYgZCBhbmQgbm90IG9zLnBhdGguaXNkaXIoZCk6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBvcy5tYWtlZGlycyhkKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihkKToNCiAgICAgICAgICAgICAgICAgICAgICAgIHJhaXNlDQoNCiAgICAgICAgaXRlbXMuc29ydChrZXk9bGFtYmRhIHg6IHhbMF0pDQogICAgICAgIGggPSBzZWxmLmhhbmRsZQ0KDQogICAgICAgIGlmIGxlbihpdGVtcykgPD0gNDoNCiAgICAgICAgICAgIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUgaW4gaXRlbXM6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBoLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgICAgICAgICBwZnggPSBfdW5tYW5nbGUocHJlZml4KSBpZiBwcmVmaXggZWxzZSBiJycNCiAgICAgICAgICAgICAgICAgICAgZGF0YSA9IHBmeCArIGgucmVhZChsZW5ndGggLSBsZW4ocGZ4KSkNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKG91dF9wYXRoLCAnd2InKSBhcyB3ZjoNCiAgICAgICAgICAgICAgICAgICAgICAgIHdmLndyaXRlKGRhdGEpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHJldHVybg0KDQogICAgICAgIHEgPSBkZXF1ZSgpDQogICAgICAgIGNvbmQgPSB0aHJlYWRpbmcuQ29uZGl0aW9uKCkNCiAgICAgICAgc3RhdGUgPSBbRmFsc2UsIDBdDQogICAgICAgIE1BWF9JVEVNUyA9IDMyDQogICAgICAgIE1BWF9CWVRFUyA9IDY3MTA4ODY0DQoNCiAgICAgICAgZGVmIHdyaXRlcigpOg0KICAgICAgICAgICAgd2hpbGUgVHJ1ZToNCiAgICAgICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgICAgIHdoaWxlIG5vdCBxIGFuZCBub3Qgc3RhdGVbMF06DQogICAgICAgICAgICAgICAgICAgICAgICBjb25kLndhaXQoKQ0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgcToNCiAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybg0KICAgICAgICAgICAgICAgICAgICBvdXRfcGF0aCwgZGF0YSwgZmlsZW5hbWUgPSBxLnBvcGxlZnQoKQ0KICAgICAgICAgICAgICAgICAgICBzdGF0ZVsxXSAtPSBsZW4oZGF0YSkNCiAgICAgICAgICAgICAgICAgICAgY29uZC5ub3RpZnkoKQ0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKG91dF9wYXRoLCAnd2InKSBhcyB3ZjoNCiAgICAgICAgICAgICAgICAgICAgICAgIHdmLndyaXRlKGRhdGEpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCg0KICAgICAgICB0aHJlYWRzID0gW3RocmVhZGluZy5UaHJlYWQodGFyZ2V0PXdyaXRlcikgZm9yIF8gaW4gcmFuZ2UoNildDQogICAgICAgIGZvciB0IGluIHRocmVhZHM6DQogICAgICAgICAgICB0LnN0YXJ0KCkNCg0KICAgICAgICBmb3Igb2Zmc2V0LCBsZW5ndGgsIHByZWZpeCwgb3V0X3BhdGgsIGZpbGVuYW1lIGluIGl0ZW1zOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGlmIHNlbGYudmVyYm9zZToNCiAgICAgICAgICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZWFkaW5nIGZpbGUgezB9IGZyb20gZGF0YSBmaWxlIHsxfS4uLiAob2Zmc2V0ID0gezJ9LCBsZW5ndGggPSB7M30gYnl0ZXMpJy5mb3JtYXQoDQogICAgICAgICAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgc2VsZi5maWxlLCBvZmZzZXQsIGxlbmd0aCkpDQogICAgICAgICAgICAgICAgaC5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgICAgICBwZnggPSBfdW5tYW5nbGUocHJlZml4KSBpZiBwcmVmaXggZWxzZSBiJycNCiAgICAgICAgICAgICAgICBkYXRhID0gcGZ4ICsgaC5yZWFkKGxlbmd0aCAtIGxlbihwZngpKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICBkbGVuID0gbGVuKGRhdGEpDQogICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgd2hpbGUgbGVuKHEpID49IE1BWF9JVEVNUyBvciAocSBhbmQgc3RhdGVbMV0gPj0gTUFYX0JZVEVTKToNCiAgICAgICAgICAgICAgICAgICAgY29uZC53YWl0KCkNCiAgICAgICAgICAgICAgICBxLmFwcGVuZCgob3V0X3BhdGgsIGRhdGEsIGZpbGVuYW1lKSkNCiAgICAgICAgICAgICAgICBzdGF0ZVsxXSArPSBkbGVuDQogICAgICAgICAgICAgICAgY29uZC5ub3RpZnkoKQ0KDQogICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgIHN0YXRlWzBdID0gVHJ1ZQ0KICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgZm9yIHQgaW4gdGhyZWFkczoNCiAgICAgICAgICAgIHQuam9pbigpDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgaWYgbGVuKHN5cy5hcmd2KSA9PSA1IGFuZCBzeXMuYXJndlsxXSA9PSAnLW8nIGFuZCBzeXMuYXJndlszXSA9PSAnLXgnOg0KICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShzeXMuYXJndlsyXSkNCiAgICAgICAgYXJjaGl2ZV9wYXRoID0gX3VuaWNvZGUoc3lzLmFyZ3ZbNF0pDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQ0KICAgICAgICBleGNlcHQgKFZhbHVlRXJyb3IsIHpsaWIuZXJyb3IsIEluZGV4RXJyb3IsIEVPRkVycm9yLCBwaWNrbGUuVW5waWNrbGluZ0Vycm9yKSBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmVfcGF0aCwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHN5cy5leGl0KDIpDQogICAgICAgIGV4Y2VwdCBJT0Vycm9yIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgc3lzLmV4aXQoMSkNCiAgICAgICAgYXJjaGl2ZS5leHRyYWN0X2Zhc3Qob3V0cHV0KQ0KICAgICAgICBpZiBhcmNoaXZlLmhhbmRsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIGFyY2hpdmUuaGFuZGxlLmNsb3NlKCkNCiAgICAgICAgICAgIGFyY2hpdmUuaGFuZGxlID0gTm9uZQ0KICAgICAgICBzeXMuZXhpdCgwKQ0KDQogICAgaW1wb3J0IGFyZ3BhcnNlDQoNCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigNCiAgICAgICAgZGVzY3JpcHRpb249J0EgdG9vbCBmb3Igd29ya2luZyB3aXRoIFJlblwnUHkgYXJjaGl2ZSBmaWxlcy4nLA0KICAgICAgICBlcGlsb2c9J1RoZSBGSUxFIGFyZ3VtZW50IGNhbiBvcHRpb25hbGx5IGJlIGluIEFSQ0hJVkU9UkVBTCBmb3JtYXQsIG1hcHBpbmcgYSBmaWxlIGluIHRoZSBhcmNoaXZlIGZpbGUgc3lzdGVtIHRvIGEgZmlsZSBvbiB5b3VyIHJlYWwgZmlsZSBzeXN0ZW0uIEFuIGV4YW1wbGUgb2YgdGhpczogcnBhdG9vbCAteCB0ZXN0LnJwYSBzY3JpcHQucnB5Yz0vaG9tZS9mb28vdGVzdC5ycHljJywNCiAgICAgICAgYWRkX2hlbHA9RmFsc2UpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdhcmNoaXZlJywgbWV0YXZhcj0nQVJDSElWRScsIGhlbHA9J1RoZSBSZW5cJ3B5IGFyY2hpdmUgZmlsZSB0byBvcGVyYXRlIG9uLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnZmlsZXMnLCBtZXRhdmFyPSdGSUxFJywgbmFyZ3M9JyonLCBhY3Rpb249J2FwcGVuZCcsIGhlbHA9J1plcm8gb3IgbW9yZSBmaWxlcyB0byBvcGVyYXRlIG9uLicpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbCcsICctLWxpc3QnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdMaXN0IGZpbGVzIGluIGFy"
        <nul set /p="Y2hpdmUgQVJDSElWRS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy14JywgJy0tZXh0cmFjdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0V4dHJhY3QgRklMRXMgZnJvbSBBUkNISVZFLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWMnLCAnLS1jcmVhdGUnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdDcmVhdGl2ZSBBUkNISVZFIGZyb20gRklMRXMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctZCcsICctLWRlbGV0ZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0RlbGV0ZSBGSUxFcyBmcm9tIEFSQ0hJVkUuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctYScsICctLWFwcGVuZCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0FwcGVuZCBGSUxFcyB0byBBUkNISVZFLicpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctMicsICctLXR3bycsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J1VzZSB0aGUgUlBBdjIgZm9ybWF0IGZvciBjcmVhdGluZy9hcHBlbmRpbmcgdG8gYXJjaGl2ZXMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctMycsICctLXRocmVlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nVXNlIHRoZSBSUEF2MyBmb3JtYXQgZm9yIGNyZWF0aW5nL2FwcGVuZGluZyB0byBhcmNoaXZlcyAoZGVmYXVsdCkuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1rJywgJy0ta2V5JywgbWV0YXZhcj0nS0VZJywgaGVscD0nVGhlIG9iZnVzY2F0aW9uIGtleSB1c2VkIGZvciBjcmVhdGluZyBSUEF2MyBhcmNoaXZlcywgaW4gaGV4YWRlY2ltYWwgKGRlZmF1bHQ6IDB4REVBREJFRUYpLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXAnLCAnLS1wYWRkaW5nJywgbWV0YXZhcj0nQ09VTlQnLCBoZWxwPSdUaGUgbWF4aW11bSBudW1iZXIgb2YgYnl0ZXMgb2YgcGFkZGluZyB0byBhZGQgYmV0d2VlbiBmaWxlcyAoZGVmYXVsdDogMCkuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsICctLW91dGZpbGUnLCBoZWxwPSdBbiBhbHRlcm5hdGl2ZSBvdXRwdXQgYXJjaGl2ZSBmaWxlIHdoZW4gYXBwZW5kaW5nIHRvIG9yIGRlbGV0aW5nIGZyb20gYXJjaGl2ZXMsIG9yIG91dHB1dCBkaXJlY3Rvcnkgd2hlbiBleHRyYWN0aW5nLicpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctaCcsICctLWhlbHAnLCBhY3Rpb249J2hlbHAnLCBoZWxwPSdQcmludCB0aGlzIGhlbHAgYW5kIGV4aXQuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctdicsICctLXZlcmJvc2UnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdCZSBhIGJpdCBtb3JlIHZlcmJvc2Ugd2hpbGUgcGVyZm9ybWluZyBvcGVyYXRpb25zLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLVYnLCAnLS12ZXJzaW9uJywgYWN0aW9uPSd2ZXJzaW9uJywgdmVyc2lvbj0ncnBhdG9vbCB2MC44JywgaGVscD0nU2hvdyB2ZXJzaW9uIGluZm9ybWF0aW9uLicpDQogICAgYXJndW1lbnRzID0gcGFyc2VyLnBhcnNlX2FyZ3MoKQ0KDQogICAgIyBEZXRlcm1pbmUgUlBBIHZlcnNpb24uDQogICAgaWYgYXJndW1lbnRzLnR3bzoNCiAgICAgICAgdmVyc2lvbiA9IDINCiAgICBlbHNlOg0KICAgICAgICB2ZXJzaW9uID0gMw0KDQogICAgIyBEZXRlcm1pbmUgUlBBdjMga2V5Lg0KICAgIGlmICdrZXknIGluIGFyZ3VtZW50cyBhbmQgYXJndW1lbnRzLmtleSBpcyBub3QgTm9uZToNCiAgICAgICAga2V5ID0gaW50KGFyZ3VtZW50cy5rZXksIDE2KQ0KICAgIGVsc2U6DQogICAgICAgIGtleSA9IDB4REVBREJFRUYNCg0KICAgICMgRGV0ZXJtaW5lIHBhZGRpbmcgYnl0ZXMuDQogICAgaWYgJ3BhZGRpbmcnIGluIGFyZ3VtZW50cyBhbmQgYXJndW1lbnRzLnBhZGRpbmcgaXMgbm90IE5vbmU6DQogICAgICAgIHBhZGRpbmcgPSBpbnQoYXJndW1lbnRzLnBhZGRpbmcpDQogICAgZWxzZToNCiAgICAgICAgcGFkZGluZyA9IDANCg0KICAgICMgRGV0ZXJtaW5lIG91dHB1dCBmaWxlL2RpcmVjdG9yeSBhbmQgaW5wdXQgYXJjaGl2ZQ0KICAgIGlmIGFyZ3VtZW50cy5jcmVhdGU6DQogICAgICAgIGFyY2hpdmUgPSBOb25lDQogICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KICAgIGVsc2U6DQogICAgICAgIGFyY2hpdmUgPSBfdW5pY29kZShhcmd1bWVudHMuYXJjaGl2ZSkNCiAgICAgICAgaWYgJ291dGZpbGUnIGluIGFyZ3VtZW50cyBhbmQgYXJndW1lbnRzLm91dGZpbGUgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShhcmd1bWVudHMub3V0ZmlsZSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgICMgRGVmYXVsdCBvdXRwdXQgZGlyZWN0b3J5IGZvciBleHRyYWN0aW9uIGlzIHRoZSBjdXJyZW50IGRpcmVjdG9yeS4NCiAgICAgICAgICAgIGlmIGFyZ3VtZW50cy5leHRyYWN0Og0KICAgICAgICAgICAgICAgIG91dHB1dCA9ICcuJw0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShhcmd1bWVudHMuYXJjaGl2ZSkNCg0KICAgICMgTm9ybWFsaXplIGZpbGVzLg0KICAgIGlmIGxlbihhcmd1bWVudHMuZmlsZXMpID4gMCBhbmQgaXNpbnN0YW5jZShhcmd1bWVudHMuZmlsZXNbMF0sIGxpc3QpOg0KICAgICAgICBhcmd1bWVudHMuZmlsZXMgPSBhcmd1bWVudHMuZmlsZXNbMF0NCg0KICAgIHRyeToNCiAgICAgICAgYXJjaGl2ZSA9IFJlblB5QXJjaGl2ZShhcmNoaXZlLCBwYWRsZW5ndGg9cGFkZGluZywga2V5PWtleSwgdmVyc2lvbj12ZXJzaW9uLCB2ZXJib3NlPWFyZ3VtZW50cy52ZXJib3NlKQ0KICAgIGV4Y2VwdCAoVmFsdWVFcnJvciwgemxpYi5lcnJvciwgSW5kZXhFcnJvciwgRU9GRXJyb3IsIHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IpIGFzIGU6DQogICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBzeXMuZXhpdCgyKQ0KICAgIGV4Y2VwdCBJT0Vycm9yIGFzIGU6DQogICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBzeXMuZXhpdCgxKQ0KDQogICAgaWYgYXJndW1lbnRzLmNyZWF0ZSBvciBhcmd1bWVudHMuYXBwZW5kOg0KICAgICAgICAjIFdlIG5lZWQgdGhpcyBzZXBlcmF0ZSBmdW5jdGlvbiB0byByZWN1cnNpdmVseSBwcm9jZXNzIGRpcmVjdG9yaWVzLg0KICAgICAgICBkZWYgYWRkX2ZpbGUoZmlsZW5hbWUpOg0KICAgICAgICAgICAgIyBJZiB0aGUgYXJjaGl2ZSBwYXRoIGRpZmZlcnMgZnJvbSB0aGUgYWN0dWFsIGZpbGUgcGF0aCwgYXMgZ2l2ZW4gaW4gdGhlIGFyZ3VtZW50LA0KICAgICAgICAgICAgIyBleHRyYWN0IHRoZSBhcmNoaXZlIHBhdGggYW5kIGFjdHVhbCBmaWxlIHBhdGguDQogICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6DQogICAgICAgICAgICAgICAgKG91dGZpbGUsIGZpbGVuYW1lKSA9IGZpbGVuYW1lLnNwbGl0KCc9JywgMikNCiAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lDQoNCiAgICAgICAgICAgIGlmIG9zLnBhdGguaXNkaXIoZmlsZW5hbWUpOg0KICAgICAgICAgICAgICAgIGZvciBmaWxlIGluIG9zLmxpc3RkaXIoZmlsZW5hbWUpOg0KICAgICAgICAgICAgICAgICAgICAjIFdlIG5lZWQgdG8gZG8gdGhpcyBpbiBvcmRlciB0byBtYWludGFpbiBhIHBvc3NpYmxlIEFSQ0hJVkU9UkVBTCBtYXBwaW5nIGJldHdlZW4gZGlyZWN0b3JpZXMuDQogICAgICAgICAgICAgICAgICAgIGFkZF9maWxlKG91dGZpbGUgKyBvcy5zZXAgKyBmaWxlICsgJz0nICsgZmlsZW5hbWUgKyBvcy5zZXAgKyBmaWxlKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIHdpdGggb3BlbihmaWxlbmFtZSwgJ3JiJykgYXMgZmlsZToNCiAgICAgICAgICAgICAgICAgICAgICAgIGFyY2hpdmUuYWRkKG91dGZpbGUsIGZpbGUucmVhZCgpKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBhZGQgZmlsZSB7MH0gdG8gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQoNCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgdGhlIGdpdmVuIGZpbGVzIHRvIGFkZCB0byBhcmNoaXZlLg0KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gYXJndW1lbnRzLmZpbGVzOg0KICAgICAgICAgICAgYWRkX2ZpbGUoX3VuaWNvZGUoZmlsZW5hbWUpKQ0KDQogICAgICAgICMgU2V0IHZlcnNpb24gZm9yIHNhdmluZywgYW5kIHNhdmUuDQogICAgICAgIGFyY2hpdmUudmVyc2lvbiA9IHZlcnNpb24NCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgYXJjaGl2ZS5zYXZlKG91dHB1dCkNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBzYXZlIGFyY2hpdmUgZmlsZTogezB9Jy5mb3JtYXQoZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICBlbGlmIGFyZ3VtZW50cy5kZWxldGU6DQogICAgICAgICMgSXRlcmF0ZSBvdmVyIHRoZSBnaXZlbiBmaWxlcyB0byBkZWxldGUgZnJvbSB0aGUgYXJjaGl2ZS4NCiAgICAgICAgZm9yIGZpbGVuYW1lIGluIGFyZ3VtZW50cy5maWxlczoNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICBhcmNoaXZlLnJlbW92ZShmaWxlbmFtZSkNCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGRlbGV0ZSBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KDQogICAgICAgICMgU2V0IHZlcnNpb24gZm9yIHNhdmluZywgYW5kIHNhdmUuDQogICAgICAgIGFyY2hpdmUudmVyc2lvbiA9IHZlcnNpb24NCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgYXJjaGl2ZS5zYXZlKG91dHB1dCkNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBzYXZlIGFyY2hpdmUgZmlsZTogezB9Jy5mb3JtYXQoZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICBlbGlmIGFyZ3VtZW50cy5leHRyYWN0Og0KICAgICAgICBhcmNoaXZlLmV4dHJhY3RfZmFzdChvdXRwdXQsIGFyZ3VtZW50cy5maWxlcyBpZiBsZW4oYXJndW1lbnRzLmZpbGVzKSA+IDAgZWxzZSBOb25lKQ0KICAgIGVsaWYgYXJndW1lbnRzLmxpc3Q6DQogICAgICAgICMgUHJpbnQgdGhlIHNvcnRlZCBmaWxlIGxpc3QuDQogICAgICAgIGxpc3QgPSBhcmNoaXZlLmxpc3QoKQ0KICAgICAgICBsaXN0LnNvcnQoKQ0KICAgICAgICBmb3IgZmlsZSBpbiBsaXN0Og0KICAgICAgICAgICAgcHJpbnQoZmlsZSkNCiAgICBlbHNlOg0KICAgICAgICBwcmludCgnTm8gb3BlcmF0aW9uIGdpdmVuIDooJykNCiAgICAgICAgcHJpbnQoJ1VzZSB7MH0gLS1oZWxwIGZvciB1c2FnZSBkZXRhaWxzLicuZm9ybWF0KHN5cy5hcmd2WzBdKSkNCg0K"
    )
) else (
    >"%rpatool%.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24KaW1wb3J0IHN5cwppbXBvcnQgb3MKCnN5cy5wYXRoLmFwcGVuZCgnLi4nKQp0cnk6CiAgICBpbXBvcnQgbWFpbgpleGNlcHQ6CiAgICBwYXNzCmltcG9ydCByZW5weS5vYmplY3QKaW1wb3J0IHJlbnB5LmNvbmZpZwppbXBvcnQgcmVucHkubG9hZGVyCnRyeToKICAgIGltcG9ydCByZW5weS51dGlsCmV4Y2VwdDoKICAgIHBhc3MKCgpjbGFzcyBSZW5QeUFyY2hpdmU6CiAgICBmaWxlID0gTm9uZQogICAgaGFuZGxlID0gTm9uZQoKICAgIGZpbGVzID0ge30KICAgIGluZGV4ZXMgPSB7fQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlKToKICAgICAgICBzZWxmLmxvYWQoZmlsZSkKCiAgICAjIENvbnZlcnRzIGEgZmlsZW5hbWUgdG8gYXJjaGl2ZSBmb3JtYXQuCiAgICBkZWYgY29udmVydF9maWxlbmFtZShzZWxmLCBmaWxlbmFtZSk6CiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpCiAgICAgICAgcmV0dXJuIGZpbGVuYW1lCgogICAgIyBMaXN0IGZpbGVzIGluIGFyY2hpdmUgYW5kIGN1cnJlbnQgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiBsaXN0KHNlbGYpOgogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcykKCiAgICAjIFJlYWQgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiByZWFkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShmaWxlbmFtZSkKICAgICAgICBpZiBmaWxlbmFtZSAhPSAnLicgYW5kIGlzaW5zdGFuY2Uoc2VsZi5pbmRleGVzW2ZpbGVuYW1lXSwgbGlzdCk6CiAgICAgICAgICAgIGlmIGhhc2F0dHIocmVucHkubG9hZGVyLCAibG9hZF9mcm9tX2FyY2hpdmUiKToKICAgICAgICAgICAgICAgIHN1YmZpbGUgPSByZW5weS5sb2FkZXIubG9hZF9mcm9tX2FyY2hpdmUoZmlsZW5hbWUpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShmaWxlbmFtZSkKICAgICAgICAgICAgcmV0dXJuIHN1YmZpbGUucmVhZCgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAjIExvYWQgYXJjaGl2ZS4KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBzZWxmLmZpbGUgPSBmaWxlbmFtZQogICAgICAgIHNlbGYuZmlsZXMgPSB7fQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHt9CgogICAgICAgIGFic19wYXRoID0gb3MucGF0aC5yZWFscGF0aChmaWxlbmFtZSkKICAgICAgICBhcmNoaXZlX2RpciA9IG9zLnBhdGguZGlybmFtZShhYnNfcGF0aCkKICAgICAgICBhcmNoaXZlX2Jhc2VuYW1lID0gb3MucGF0aC5iYXNlbmFtZShhYnNfcGF0aCkKICAgICAgICBiYXNlLCBleHQgPSBhcmNoaXZlX2Jhc2VuYW1lLnJzcGxpdCgiLiIsIDEpCgogICAgICAgICMgUmVuJ1B5IGV4cGVjdHMgYXJjaGl2ZSBuYW1lcyByZWdpc3RlcmVkIGluIGNvbmZpZy5hcmNoaXZlcyB0byBiZQogICAgICAgICMgcGxhaW4gYmFzZW5hbWVzIChubyBkaXJlY3RvcnkgY29tcG9uZW50KSwgbWF0Y2hlZCBhZ2FpbnN0IGZpbGVzCiAgICAgICAgIyBmb3VuZCBvbiBjb25maWcuc2VhcmNocGF0aC4KICAgICAgICByZW5weS5jb25maWcuYXJjaGl2ZXMuYXBwZW5kKGJhc2UpCiAgICAgICAgcmVucHkuY29uZmlnLnNlYXJjaHBhdGggPSBbYXJjaGl2ZV9kaXJdCiAgICAgICAgcmVucHkuY29uZmlnLmJhc2VkaXIgPSBvcy5wYXRoLmRpcm5hbWUoYXJjaGl2ZV9kaXIpCiAgICAgICAgcmVucHkubG9hZGVyLmluZGV4X2FyY2hpdmVzKCkKCiAgICAgICAgIyBMb29rIHVwIHRoZSBtYXRjaGluZyBhcmNoaXZlIGFtb25nIHRoZSBvbmVzIGluZGV4ZWQgYnkgUmVuJ1B5LAogICAgICAgICMgaW5zdGVhZCBvZiBhc3N1bWluZyBhIGZpeGVkIGluZGV4ICh0aGUgb3JpZ2luYWwgc2NyaXB0IHBpY2tlZAogICAgICAgICMgdGhlIGFyY2hpdmUgYmFzZWQgb24gaXRzIHBvc2l0aW9uIGluIGEgbGlzdCBvZiBzY2FubmVkIGZpbGVzKS4KICAgICAgICBhcmNoaXZlX2luZGV4ID0gTm9uZQogICAgICAgIGZvciBpLCAoYXJjaGl2ZV9iYXNlLCBfKSBpbiBlbnVtZXJhdGUocmVucHkubG9hZGVyLmFyY2hpdmVzKToKICAgICAgICAgICAgaWYgb3MucGF0aC5iYXNlbmFtZShhcmNoaXZlX2Jhc2UpID09IGJhc2U6CiAgICAgICAgICAgICAgICBhcmNoaXZlX2luZGV4ID0gaQogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBpZiBhcmNoaXZlX2luZGV4IGlzIE5vbmU6CiAgICAgICAgICAgICMgRmFsbGJhY2s6IGlmIG9ubHkgb25lIGFyY2hpdmUgd2FzIGluZGV4ZWQsIHVzZSB0aGF0IG9uZS4KICAgICAgICAgICAgaWYgbGVuKHJlbnB5LmxvYWRlci5hcmNoaXZlcykgPT0gMToKICAgICAgICAgICAgICAgIGFyY2hpdmVfaW5kZXggPSAwCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpbmRleGVkID0gW2FbMF0gZm9yIGEgaW4gcmVucHkubG9hZGVyLmFyY2hpdmVzXQogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigKICAgICAgICAgICAgICAgICAgICAnY291bGQgbm90IGZpbmQgYXJjaGl2ZSAiezB9IiBhbW9uZyB0aGUgYXJjaGl2ZXMgaW5kZXhlZCBieSAnCiAgICAgICAgICAgICAgICAgICAgJ1JlblwnUHkuIExvb2tlZCBmb3IgYmFzZW5hbWUgInsxfSIgaW4gc2VhcmNocGF0aCAiezJ9Ii4gJwogICAgICAgICAgICAgICAgICAgICdBcmNoaXZlcyBSZW5cJ1B5IGFjdHVhbGx5IGluZGV4ZWQ6IHszfScuZm9ybWF0KAogICAgICAgICAgICAgICAgICAgICAgICBmaWxlbmFtZSwgYmFzZSwgYXJjaGl2ZV9kaXIsIGluZGV4ZWQpKQoKICAgICAgICBpdGVtcyA9IHJlbnB5LmxvYWRlci5hcmNoaXZlc1thcmNoaXZlX2luZGV4XVsxXS5pdGVtcygpCiAgICAgICAgZm9yIGZpbGUsIGluZGV4IGluIGl0ZW1zOgogICAgICAgICAgICBzZWxmLmluZGV4ZXNbZmlsZV0gPSBpbmRleAoKCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6CiAgICBpbXBvcnQgYXJncGFyc2UKCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigKICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzICh1c2VzIFJlblwnUHlcJ3MgaW50ZXJuYWwgbG9hZGVyLCBzdXBwb3J0cyBlbmNyeXB0ZWQvY3VzdG9tIGFyY2hpdmVzKS4nLAogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sX3JlbnB5LnB5IC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLAogICAgICAgIGFkZF9oZWxwPUZhbHNlKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2ZpbGVzJywgbWV0YXZhcj0nRklMRScsIG5hcmdzPScqJywgYWN0aW9uPSdhcHBlbmQnLCBoZWxwPSdaZXJvIG9yIG1vcmUgZmlsZXMgdG8gb3BlcmF0ZSBvbi4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgRklMRShTKSBpbiBhcmNoaXZlIEFSQ0hJVkUuJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy14JywgJy0tZXh0cmFjdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0V4dHJhY3QgRklMRShTKSBmcm9tIEFSQ0hJVkUuJykKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsICctLW91dGZpbGUnLCBoZWxwPSdBbiBhbHRlcm5hdGl2ZSBvdXRwdXQgZGlyZWN0b3J5IHdoZW4gZXh0cmFjdGluZy4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXYnLCAnLS12ZXJib3NlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQmUgYSBiaXQgbW9yZSB2ZXJib3NlIHdoaWxlIHBlcmZvcm1pbmcgb3BlcmF0aW9ucy4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLVYnLCAnLS12ZXJzaW9uJywgYWN0aW9uPSd2ZXJzaW9uJywgdmVyc2lvbj0ncnBhdG9vbHYyLnB5IHYwLjEgKHJlbnB5LmxvYWRlciBiYWNrZW5kKScsIGhlbHA9J1Nob3cgdmVyc2lvbiBpbmZvcm1hdGlvbi4nKQoKICAgIGFyZ3VtZW50cyA9IHBhcnNlci5wYXJzZV9hcmdzKCkKCiAgICBhcmNoaXZlX3BhdGggPSBhcmd1bWVudHMuYXJjaGl2ZQoKICAgIGlmICdvdXRmaWxlJyBpbiBhcmd1bWVudHMgYW5kIGFyZ3VtZW50cy5vdXRmaWxlIGlzIG5vdCBOb25lOgogICAgICAgIG91dHB1dCA9IGFyZ3VtZW50cy5vdXRmaWxlCiAgICBlbHNlOgogICAgICAgIG91dHB1dCA9ICcuJwoKICAgICMgTm9ybWFsaXplIGZpbGVzLgogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6CiAgICAgICAgYXJndW1lbnRzLmZpbGVzID0gYXJndW1lbnRzLmZpbGVzWzBdCgogICAgdHJ5OgogICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQogICAgZXhjZXB0IFZhbHVlRXJyb3IgYXMgZToKICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQogICAgICAgIHN5cy5leGl0KDIpCiAgICBleGNlcHQgSU9FcnJvciBhcyBlOgogICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlX3BhdGgsIGUpLCBmaWxlPXN5cy5zdGRlcnIpCiAgICAgICAgc3lzLmV4aXQoMSkKCiAgICBpZiBhcmd1bWVudHMuZXh0cmFjdDoKICAgICAgICAjIEVpdGhlciBleHRyYWN0IHRoZSBnaXZlbiBmaWxlcywgb3IgYWxsIGZpbGVzIGlmIG5vIGZpbGVzIGFyZSBnaXZlbi4KICAgICAgICBpZiBsZW4oYXJndW1lbnRzLmZpbGVzKSA+IDA6CiAgICAgICAgICAgIGZpbGVzID0gYXJndW1lbnRzLmZpbGVzCiAgICAgICAgZWxzZToKICAgICAgICAgICAgZmlsZXMgPSBhcmNoaXZlLmxpc3QoKQoKICAgICAgICAjIENyZWF0ZSBvdXRwdXQgZGlyZWN0b3J5IGlmIG5vdCBwcmVzZW50LgogICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhvdXRwdXQpOgogICAgICAgICAgICBvcy5tYWtlZGlycyhvdXRwdXQpCiAgICAgICAgY3JlYXRlZF9kaXJzID0ge291dHB1dH0KCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgZmlsZXMgdG8gZXh0cmFjdC4KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gZmlsZXM6CiAgICAgICAgICAgIGlmIGZpbGVuYW1lLmZpbmQoJz0nKSAhPSAtMToKICAgICAgICAgICAgICAgIChvdXRmaWxlLCBmaWxlbmFtZSkgPSBmaWxlbmFtZS5zcGxpdCgn"
        <nul set /p="PScsIDIpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBvdXRmaWxlID0gZmlsZW5hbWUKCiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIGlmIGFyZ3VtZW50cy52ZXJib3NlOgogICAgICAgICAgICAgICAgICAgIHByaW50KCdFeHRyYWN0aW5nIHswfS4uLicuZm9ybWF0KGZpbGVuYW1lKSkKCiAgICAgICAgICAgICAgICBjb250ZW50cyA9IGFyY2hpdmUucmVhZChmaWxlbmFtZSkKICAgICAgICAgICAgICAgIGlmIGNvbnRlbnRzIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgcmFpc2UgSU9FcnJvcigndGhlIHJlcXVlc3RlZCBmaWxlIHswfSBkb2VzIG5vdCBleGlzdCBpbiB0aGUgZ2l2ZW4gUmVuXCdQeSBhcmNoaXZlJy5mb3JtYXQoZmlsZW5hbWUpKQoKICAgICAgICAgICAgICAgICMgQ3JlYXRlIG91dHB1dCBkaXJlY3RvcnkgZm9yIGZpbGUgaWYgbm90IHByZXNlbnQuCiAgICAgICAgICAgICAgICBkZXN0X2RpciA9IG9zLnBhdGguZGlybmFtZShvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKSkKICAgICAgICAgICAgICAgIGlmIGRlc3RfZGlyIGFuZCBkZXN0X2RpciBub3QgaW4gY3JlYXRlZF9kaXJzOgogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhkZXN0X2Rpcik6CiAgICAgICAgICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKGRlc3RfZGlyKQogICAgICAgICAgICAgICAgICAgIGNyZWF0ZWRfZGlycy5hZGQoZGVzdF9kaXIpCgogICAgICAgICAgICAgICAgd2l0aCBvcGVuKG9zLnBhdGguam9pbihvdXRwdXQsIG91dGZpbGUpLCAnd2InKSBhcyBmaWxlOgogICAgICAgICAgICAgICAgICAgIGZpbGUud3JpdGUoY29udGVudHMpCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQogICAgZWxpZiBhcmd1bWVudHMubGlzdDoKICAgICAgICAjIFByaW50IHRoZSBzb3J0ZWQgZmlsZSBsaXN0LgogICAgICAgIGZpbGVfbGlzdCA9IGFyY2hpdmUubGlzdCgpCiAgICAgICAgZmlsZV9saXN0LnNvcnQoKQogICAgICAgIGZvciBmaWxlIGluIGZpbGVfbGlzdDoKICAgICAgICAgICAgcHJpbnQoZmlsZSkKICAgIGVsc2U6CiAgICAgICAgcHJpbnQoJ05vIG9wZXJhdGlvbiBnaXZlbiA6KCcpCiAgICAgICAgcHJpbnQoJ1VzZSB7MH0gLS1oZWxwIGZvciB1c2FnZSBkZXRhaWxzLicuZm9ybWF0KHN5cy5hcmd2WzBdKSkK"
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
REM __title__ = "Unrpyc Legacy for Ren'Py v7 and lower"
REM __version__ = 'v1.3.2'
>"%decompcab%.b64" (
    <nul set /p="TVNDRgAAAADMxQAAAAAAACwAAAAAAAAAAwEBAA0AAABRQwAAsAEAAAgAAxXrJwAAAAAAAAAAb1eqASAAZGVvYmZ1c2NhdGUucHkAGXYAAOsnAAAAAG9XqgEgAHVucnB5Yy5weQBriAAABJ4AAAAAb1eqASAAX19pbml0X18ucHkAoiwAAG8mAQAAAG9XqgEgAGFzdGR1bXAucHkA0SEAABFTAQAAAG9XqgEgAGF0bGRlY29tcGlsZXIucHkAq5MAAOJ0AQAAAG9XqgEgAGNvZGVnZW4ucHkAXXUAAI0IAgAAAG9XqgEgAG1hZ2ljLnB5ABISAADqfQIAAABvV6oBIAByZW5weWNvbXBhdC5weQC4dgAA/I8CAAAAb1eqASAAc2NyZWVuZGVjb21waWxlci5weQDhZwAAtAYDAAAAb1eqASAAc2wyZGVjb21waWxlci5weQD5FAAAlW4DAAAAb1eqASAAdGVzdGNhc2VkZWNvbXBpbGVyLnB5AIoVAACOgwMAAABvV6oBIAB0cmFuc2xhdGUucHkAxVUAABiZAwAAAG9XqgEgAHV0aWwucHkASYvY1MAkAIBbgICNPhDV7VUHI0MAMwAAb3TJ6+SgZsq2frqywTgpCRaEbDDyE74BMYx5ebWTJNnUbZN8kSWlsbuL/v2Im8wMZIiASAEAGQ9m9uldeXm/cStvJ8lXtfbkv19Ewdr7pqq6ZCS6cpf43xIIiwKijm64zaoD5VUdlAfyCDyAIQGA1vA9HQ7G6uI9GwaRSkHq0I56rLiiCu3qzWPBFLWrN44FwtfaTQb2VC12wOSq1Y5LXqs6fM8/vPd/lv8AjM0IFRFcVV0B+7nvvd53XPc513OuvXnd57JqVmZJ5vJOLvPu8urq/qpU1VSO1JS5kY0jBrUYRyEJmqgTgjAYJmoEkoAoARQEHj8hECokhBB6Go80BPsjupa+5t3dLOOL8pMla3riOK91hg+2w3xhZJ+c/pHdvLu5ueh33tyQXbm6dbVB3huvnZkjUYlG2d31rclrB78MN16z5UmzCwXUa56/yDYXfLdbi02OzgvNST35tTvIv3gClIBzenB3QnrbiWTIvJ9HAjxd3HST9VqJ3Tcq6ziF4jSY5X4jKC7EkK3R98mNe3/ifeYyTZ0o4BzkOEAqrFH1dzsaS6qak0gXIpl9gGkwXjsTVXfxlXsyc3qjmZUpxqAHxV3t0UjKQahFdL4q0ajZgUYQMZ57WypHnlSjD7yr5CsUf6/n4X3C7ZEW3+Txd/cV6gR0zXF/Q8ZoSDuWmLDXhl2ZXSQyigIptCXkBIiDbOVIU7SNj1oyNw6yhLoiqFuS9yIgtb/7aJhFmfcyj1XnrgYrQ2pFnjbe+Y5oWa/jBBrmWraRIO7Q94Ug38H6KIk4Di/wzuMG+bMcuCTw6bJsLKcQW5ueg+TRX3eXePzmD7tDMglMCpv+RJVTavkTbn/gP1jF00w/cWd930dc+3rx4njN9978Gbx4K07WEhFrzY5SI32pXFxjA/47rvk7BUfc33lmfVC4fWtfn4upMe8BMP+KNp7xFufY3u+/xN0Xe+NerEIr7x/db/h305drubTt3vkzY+kOJ/9OVOx7pmYfqoWLqNh49/eu+rejee2IcLEaFdFD7i1uHyfydFmN+4OEoxDdAX+/Pt2Xue+/uHF2zEQqTFz7TtPIHXdy7EmxnMrjJ5q1C9Iff8qZnrDXnal1THwdMez7cp01VPj2b8yF1udOwOn0G6XuzWvbfiMVbwSse61WzvLx9pCrVMZOjLsjJ8Q85CJjLVUNJE3KKyrN9E39H7Ht3SPkQpD4WMbhvf8TzdfScEhfmiYxd0Mq6+sbM7G+IbszU9duM7EZSZHJhqJdstUi7v6e4rzT70WhSV9lUIllOob2G+oVawfGf7LdR6KswD/d/O/w0Tdye/rN4t72bEp+2765ye6Raa/pdsHKd4nPLzLH4UXzuLnd5H+R3CNNDs3OuvSjpxeqCu1vLmk56NmFBdPNqhPlhD72YN4kXk8P83u9WdUn6+mcLJ1oJF4/FwW/Zn5v4q8LDMXyUOS7UnhHeEA+dnuNeIM3Pb4FoGW8d5wPyrox2E93nlm7vj0CHpMkOvJvlKCSTsNNHv3F70trIaTbManX0xppWZfL5ZHr443tzG7U7rLvjs5Iy86yTIB5MqkhNfBzVKaFSiKtJwuzqwnBT1YGT0ZRTfNRDn+s2NPED7XOLWo73cbPY24CLyWjYiUPGLdOwg84bt3JLjKoOkugOuxwIrjCjsZqZbE9/o3Xj8t7w+zKIYnJMxOgnjl3u+k5krPqp6ZP8DYU579A3JZ3JVsJt2I/IpekZ9mq05/a4Xl7j+pqw+tqcERG9SRLteW1ifHUHTTI+IZwwoPF+/64sfEkOntN03gtpKXPHNyx/w7RPlnS4obgPlWyz7c9oRNXeLY5iRfC63h6mVlD2hBO8CQLaiaGmZVjx+oXwLncZIcEETSO2UMbDlJaa7hH4grv+9ENBW6lZd2+IkefdeuFz0V0h3l+qyLV3nh+jEm41ePQwT0qTx8K+6OJeeQbmBeZIiU5+W7kkcz706i5dDChE17cX6+BAvU5NMYcSmGEGQkcUIwcsryb/HP0welEo4BWyyJz4e7P9a9sOztrnfbCzrKZb0U9admksNdSGv9HFzy3y1N1yi6Ebn9fjWX9ZL37HLnNHq/V3jYhUUSfIFuHmlr2/yBKF/qNh92z0Qz1vRMtO2WtZO7Evj0mZ+nhMqOCVyh3eY8dvikF2J4EZ3kiKbImY+8j8inexuZ33Wj597sxHpXGdhts5yg3FrXjibN2xe/9xtZ2hFfOHL4+JNZfOVeLRkYlYa+8USQniIVjnDZ3tcU0pX772JuDR/bN8qcvUDi/WNyZTymSu6HMBM+RIf5EJD5Db4MExar7L0L3UxGmG6+xy6rZmSDxPkeY4UEloC7TIrAw93PwAJrIiUaf5+ac4GzDToO357xmdvTeYEx30QB7nGZrvRn3r/ufvoEV93/ec/W7nvj2cnN/K69ocBIv1pN9KZkfEJ6mZhuTphzKHR7S0bGfT8vcXLqgj+b72UlQTT0plq4o7b/a4Ub79enJOXYjNYOJGHzKhZDo5a73icnuZP4p4iDeQBfTGuOwPQkotWWRSmG/p4/AqfA1fur0p/fC/+Nax4ZPMuHB2wBqEY39qccoE2odBvbep88BgxnU2texefg0MDnrx28iuJYr4CUsUARLN6NDbi6rkfKOWp7uye0bUSblDJUFDG68nSiSRj5FB/e7UWohGjTkkVCgGYZBjvFwR2fXtC0pPI239JnkAzazblgOtHwBDUOpMjd+bcB0gd1hZADEomNRvVFwvGiAbuGzLMZA8sl2DePeCN00nPmJ+Ft9sZTiyhPiovDmBvVybgNIU9knksUtZCoMnSlaqUlEHEFi6+d0eI2OD3bUT3Raw36YX2nmDv+STp5ae5NNExMZ9JTkDBnqHlPp3/rxQ9oLwj0MPQ5nj8b2ep3OE5wHZU/P3LlKPZI8k3mIPJv2caMc+Mo0sq7N7Wvzcj9cyd3Mfd0303COu7lsqI/881Mjqd0qJ3stk6O3sSKqHweZ50PBHbDDc87z5qTlky+f4o/II+/KMTCtyk8TA4QVcsKlPGM9K05A42Q8znWFNApuX7iCUO/sGThWEGYXLRooN+Dr8ZxoZz85OE6Q/GNZmTJEuR4qe03GYu45Cu3pyiGW6UQfY0gJQsTAanwj2jzpvH2ZN2H4yck92q1BaLODtNFms1K8JgsP/edCAwSuRf92OkW800+gkRuQWvLhevAaO//bs9A6vw9/dPNvGvgW+63IgOHBynRBytqFLUpT8LXBy/IJgNPVwVPBAMAVkwpOjzlom+pFFK0NCoNSQQoA57nKiuvo4N3ovwve9PHytGv3Fcg8kvf+ySpV5lrOd+20t/XB8YDaw8eJzh3U9X4OVOcVQ1BKRkcuYIA1rNgAfmoVqGkWtUxD1eZ0DO8X0h0HYjxuOxPf7orNMH6YssdG//T/+qiFJrEcP2C54KTlOh4ddIVipGf+gcCcqeGNFI0EvOJsti5Mq9awAI5daO36Igv+q6N4/Uf+cZTKoXxltyzY2NxjPP38X6e+3XWY92/MXf477u++j///6uvP0H8XMOyvvBtgBzH+zVq4Txtm8jGHf47wM6w+qHnwhZX/zV+bPGvwMfywz2J7PdRMGPq9YN/aVraKgvYiESW66AUAFCAzam1p5dkpqHuGKCUueXlWiXgHGk1q0yHs2WAVxM8/O/TPcxUl4RIV3pUvJFjGSgefyd5R1zsNg++SPWffdp9bF6z5TmWXo8bj00iL1XIjxx2H3H1eKwmSzfY5GcwgPXIzp65YcA/52UTb8tykMdTTuG5EscR1hZOJBUdsoUAF+i4+B3r0IaMAvcgeuhLaqkfWliWJ4ygW/UoSSqGHoFklVRtSCZWofv6hamwt1/bUkVa4/OUTH0y01fVOtd2hNz1XM2qtI5SOrEDE1JZ2mCvfrtsKx0iAHY/I6rLvV/cpnpqB2ZQGUaiymQkJVlVUoGd5az5UwuMnqxmhONpGlQyh2kSVDtvPGWineh2dB0syGWhfdUdab3fgI9AAMvsnt1J3I/gRDXVnW53FZ5f7pHuQ9Vu+k3NwgK8yaujXfOeE46nDgMyvsau4rmN98zcZUeOrw2F3RwavDrWL+zj7II5s560zRS1HSPWfpLFTL/kPbA7PvRBXuodPb2PdHn2hEmCoulTYpD80obM1yopwF5H7Vq8Z0ZTMHooSRUC14RWrGWvcOlZaL7sNcNJpoFTXRk4u53FF489yc206OWdrSCgz01Y6cCA2Iy4ITBJVbBT2b0Fc3/rdIs27zdVOimzue2/JJL+h3cQ2yAmbW9pQxVFw9ZNfxbpcH3fVgHg+XvvA8o1J77buiL/b7UF6udJ2cy36YKPAh4L2JdbT5JeINX96ta5+6P/Dw9g9t5bAXtPJyT414xmfTlUH7YN+WJ2TCWF2pWoGBFbkwmymlBFHhtgnkmMkIJseNf4o+lmW+K/6EUbuMd9ONRyMJVNAn8iCn2DJQ3/kT4Rzoo8dA91OveKJtVhTRlEFlZElbk5uw15B5KkySEGmBMT+OjorLGLzWlL4+7jZ0npC2Vg2yua7RR1lf5jT6wfuyBRk5xqSXzVt1QZDY8wKgSc8lPtrwXAin07Sbg3AGZlQT/vRmnH2vdRXeneuV1GlEZxvpRWnAuVWm48NZQukWuvE0xr30zIdpiB4xoDKcUFtfYOiedFtHv2LIfdPUCyD23/iSoxQDDhbvaYIixtA4G8xEs66eJZPykPzyFAxbBBBcnAp/7OjtIgNBjiGn7ukq+slpQC7X89OSKM+soCgLdWNh10dL47iEUMJrIUCCVe2fIQWqzHZhVD9yKRjTQFbRA7nTNLeBf3GQvh+4WrUYYkKDytgotVqkD2Aq+LZUhMdvpECSgHBjPkoH8+aR2FCq85XWqqA1nFJg0AuQO8wJjeoDGqohjb1VW8aUH7yNUr30amo7QbrDnu/e7DzRjjYnj80wkY5irdWd/5hNx5E5bYC/mHW9397fw37UDleJ8cdR8nRigcYeJ9+o/LdrlxcvxC5EiLBaU6kOZPmAqWkB1RP9E7YE21/VQ1jKa9Zm5Sb19EReZPDRon9Ofz6v7y9QbpN5unpG+Fhb2TY0rduL+kHrsN2wPZFfg8KlL2SGU8zHgEIqs+gp4/iMj7oVJ9XoiLTbs727YiNFW/eD42eCQuUSa7qzfUF7waICRrhDp5131DleLojPpnKHG3chmmniyqP8gwspJQcwifcBaoKIxG1AyFLVVpIlMwungr7HFCwbMgTh4cctFU6rwVM7PdqXQDYq7EQ4XCpiimSvgve7XI2fzfaIyQriO/1KuyiHKadjkO2o5RraV1IbVAwUphwba2QkKcKpAWBMR6vVZsMmm5Q9PzhIJkypsRTiI7IeU/2lKvGN7IcSIsrHJ7YIcSzPSNcFfz9SWe4MUu6RQWlRRvHlkIQSNFlPj0nhxW8v7bSZy2IPlf0qDJ/1+Rb3/LAOInJ0prhZ5OsrQrkQWFT+DqHQmi3slVtvThT2QgYwIo1awNgOiKXJh0PtJXoq5tQssE9lefECzX6gvyTJyIry5YEHHaT9lLNmxmQKuJ95ojgnBGV48HOFWBAf5e3Bfg+DWG269P6UYqtqLDqpsM2WeAey4Ug3N/2Z7/8XTJgl5Ovr5KZF3zjSFRVxIpI8EDiJGEKfoknX0RcFxAcUrxvD3RuBaYxlstKvSqPWAujPF4XjKKIezbm8k22CA24QpklR0p3BlObrIx4BIs0LJLfjgpoPfjV3HOcsuNh2mqFrZdbtFOp0EwAml1OBOn+nPyTQ+llRS5/vUyzr7z6LusGHXf5tYrMG+xH5cmnwly+nzRk+10u2u65ggckzj/AQjRKuxJa2C4HbFZpnW5Nisn0G+9ScCWhTNpX7k0WN6tKG2TId/82Ik7ydlnicmMSuZEHw+pslK5reP3CeRH46s0SW9Y7KYDtWijJQGurgTp505BoZhLgIqMa9jmXOvjhjPH+zyE8V1L0rPJmNLK3Boab1umbGlldF2tfCFuj5vj0Ylg2D1qQsw1kcnsczm83w8mSUTgOQdS+WIWBAdKhC5OfREQDcY9lFkg8x/crPN7GuN42tHh//Nc8excFraJ17lSKCCUNByBW8V0GBcThKPjqKaUwhQDrqbb913gBO4dXhPvQMbtWDWXMZji5h+ZohQ04vYcHuvvz7Y8K8TEkcivXkVGHNBVFp5RCQKkLreJ244B1lSkXnGNHJXt3HDYJGqgBpxue75FWO0FmFT+Va47M6t8RSp6Kvx5UlYone4JAH5UzmR7ResSvOrj1T/EptnigJSAdOgRLbo5jYtgiP4UVW6pKldw/BSnuzEC4rVPIMan7Lx9bpHXaErdOOMCb5CtUzuaArDsUw96mjV6rCWWnItlAf9+MNYrX4vo95qzTIg0CGh4+2jWE+2vDsHoj4dAz8Wi+mt7YsVCxpCAradtWKdABsfqlB4nlFVWnQCKI0lql9Obc+cFrB2j1QOVADKU0Vk/RNCBb1qOI5Pd+BHR+3nOGfInEidO4dbGT6GaLu6uU/B2hTUXicrHtZ5QxaoJVpWFrQ1vFRc6j6SmL55aOEY/vCa31qM1wsf714AWrKNhK3qwsjiDPqQoVD1fD3NXVqG1izrynNbx7kojJykakoLt/6ggs72DQt1EDl2FnO7sfFgQDGf9hfXtGrHRT1cb0EImTY5JpJKFDcDsE0TBX6hlWQru13zg5q3u6jH2P+d2vIPMqyU9wN6Kj/Cfj/B+1D+XaPMqQBcqdqE4Q5amOaoHtrsDd+BVHT8p+d3uUmuLpBUkOOAXLD+RD3QmuTz/qB5Hkuzty7O9O/RbkeceQV8URbt7Y8/FtApXQbAx7oO/hSPeZR4Fb5te1OpuOopdEwbr+Kue22Hw3+kSHGVvhQdyKtuBET50WktKRxChFZou9jzknYa/TERLXytWjPmCWakQnSRNXcUAfbCEa1BWY3AnRzh9VDX3K/IVZhsAZMw3IN0KYHW91x8Bo5dn/mcklO5fJrLGK"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="HqX7LB+6zQ9dq4UxJePfWL+MpReL5nUPgRQwoL26VRq2OGeh3qaVeg1MgEwz5WUSI5OLzgxJPY8lXZswcMMoF2cyOuwglypXzYA5vnghXnpWcV0/XfmQvUNR/x5O/EAHFKRHObzSZTFkm5gyqSoavLs62FjifohxIogs0kYl/zCE+3TuGelAmulqD6boq0qh2kfpLoTPb1OC92msQa6UekKosE5MLSKMK1yUIo+1IlA+MrS3+Khp0AYwZjV5izORIHeQYHvCeXrqiVMWBm2tUTMrrRxfbm3hf/NoWVqk38TfpeTW1ZX9v+J57ibX32HPExGMMhAo1eHnyxhMD6HNn44G8g/sGoNukEsxj2GS/eAuhHRgQlYGy1C2gw+NKqb4ReL9Srv19o40evU+lpFGJpapzi+W9lhtve2yGk3M1oFkcadVMsB9sSz5YDSwq/c1DXgGTge8AJ+zxJ3ulXYfEm7yFn4cdY87+m1LC2ZQ3VAPm1lC1PE9lJ9ecfCgK2IJoX0A2sVdCKHdoBVgu6DdQIbo0mWQoqTxQdL4pHnlZV8SShuumGHTIkn9zJt1W/sYHMpKp6wEzUfJTqwPBA0NjX47IVZTyzvdJ7pIceZhJhWQ3joZcPXQWLFA0+91W20ohV7MklOKBYmHTV8gsvUWsfg7Qd22KPKFYm4Ec47RnUWHgQlBVZgZCM99re4BoXWTzWwsc6Hlx36w0lY2sQ9k1qnw6u9kfzQJoazoK8bDUKW2KoGaR+uRF6cGv7DjWNnQ1fZJaVH3SUgyXoc4GzcRGNuZQEbOMi0NAGM4e8/RUGXU33Y6yaplxg6vQRrqkxLTxYjdwH9E082oap/40mZp/nQZJNCfWhqL7u5Uo4AGBF3FcOBI7GiZxUrVBScl5jonELREQsDVjxHJhavjvX6xSbT+l8newcti2V7G8z0PYqGHpIM2QLknvGSPCq1rir6v3oDnLDnFJaHEE5dVHKxMhAlaR4YYuy3wTZq3ftIWxemQrTT7+D55oNiIzt8JnYdSgIEki4w1qGLN3dBJCx8lezLyRPQQeoA/elAODgEJwopBRuy/6X9OB56B11cDTt22Y0Vm2wDoNUbmMjKTaU6kOZPmJPAl7dls+pdnBEnIbT0wyVp8UX//nWYXN3hE6H6F4vxTm/BoWd1ktmd7awOzDGGG7o0Wy6xDqJxiuNEwOoE+ytUDP844n+aZk3C55Dczf/y6Z0J4OAjVU1tQkLpBxRlKEl+U4fpEE2NzKFxaJYs+e6YGfwwsl0J1SHm2CYpi1nZvxkD4PoQQz/juMGAnQJ61+iZ+Te6MlB9LBdEwcbOZJYo1fbelnt+gwAhfJupj/FdBbijThKAjpISsCFIQWXpYMam5CNN0ka2LPmAOlhWrYcR6Xjqi45xOvTNXLqT7o65sIQbIH3lECvnqlmlSnRogRsQB0xGL0fkA4+O6kHjC40BKEQmh+zDuABWddBB73uJmBZg3lQENWJlaLB5TRgvDhlW+fxkq55n6UmS6SR1GrlRqyDODSOaQw27TAd59PQvQ/DZTQAyZk6Rcz+KC/X3AEJ08zaDfbk/Kl9lbYFh8tqNFzLOBRbZN3xCU+/qvbKPSoXKNgzp+pu/AHiC/sGXOVAQ/qNUCHZuNgNhq5xXicPeBEfKQGxjrKEyDBnU/eE2Ufpw54lRCw3xLaPvOY8WGpO9NxiXkBGIVM2tSL80unt9pk/bhQRluEDftjKis0gRfxjHaC2rXZgB0zXafwdxmU/93pmIbxC6rVcXBQ+T0ofm6W44EhwtHrLPRddFeVZHpUU7lPDG2ujyUTnmmmaG7oIfPTMpBoeHePngcTrmWrstGkOMSfSfBBnC15+cZFdZlI88c2kHbDEt0MLssMwku+gvmxDOxkfKnXEzOojQBHBTZ2aTyi+XQSXGLLpwx2cfXdBD0+IR1QuPkfDAfwnEjM3nhY/ffSOXqAOTbAk6NWo2IWArGyAg5MbZz+R/kNel5Qcu7TKIZ/iSSez5XS1vNVjGMx+O/MPj8rP3SxG0u6KpRMAsPLTuYKg6VCVND/KaNWcIgPtbuB/XTbFanaTVm31LI3gih/Q2ALjW/jPdpjArMo0kHVu4SJWFUv7eW9l+v3Rei4wXW6f3M09jSAeDHfD2AXxCTDrYTriYr1d+qi7+zNkPGS7LaLWDGenXSUvpHXTSwhBkLy9ptMNwZ6iAwwpk+NB4e7NGrmH6bLmHULJ4eqIrANk8aLQilFg7Y+uG6VGdgk/bwFvf6S8fBQ42REZVlslJGwiP0nCja0/i/Cpmc2mXiEbt4J10jMpmKgrD4y4Iz9O0NDBH7ZGUG0J/00QZ+5mPoTDUyI8Qf1tWEelG5TJhyqBlukncvUHGeWNo9Me3vpN5Cf9epY0YiCxYh6KBovJI4Fo145pr4fI9gp1Zsb6qUlvNRYH1Q8Ni1ADuZLCTaHsbX/oWKHL1+Oxg8+3mIlmKpX0E4W8oSHdcqVQ4nMWETW/8/doWNqGcgJyVFuPVlaJEl3572bzfvjKz7X03Eu7PidzfFjVj39q+2FnztJmsGeFwmCJv6ZbIwYr09Fy6AlmYmPtY64JI6xQwd9MpcCUxkJloJUQ1BdRIQhRxL25dnSpIv6nCu7lrhNPW+gpgtR39y08YaXuWRYmOMbIW3Q61AxTq47qKWsIiwWuS6sf3vEZXA3d1R4dhn9bUUfamtX5vTfCcm/OQQFSwXf3JiORfQUgoauOGtlOow/5Kb3u5YAx7KPtwMSYT6NfLxOuM0aLlBAw/Ir9uVKCWdYlMBdUBJ8fkOkQgdep4OZa1C+EuzzgiPfHgQhbh80yurPvI+c57yBpLKf/SJnCQ8z+zj0pHktOA80CQCjuZvGi1qu9mrZZfHHLMYoiKFIJBawAVBnVB/Wh4GZxywxAt7dpgJfKCfDX/LhR62t+OVbv3SwdCdmC7UN4unncpebhw0esNISQxBrq82f9RpiWzfeaTiRx/aAPzjwOHg0Gl1Lwq2HAdyLwvI0FtummqlNJkd6GQw2FM+sW+xgimU8yiMnRYS7oIz6z+L1qel7bY7YyeABoDN/alUPmoKlIZB6Av9IxWfzQOozw/wwy+E/rS0yty8oJqgGsLs0mCqLIWNwiICpXglkjXzZj9+At6WVA4oLwsTXrzkEQ+SyHDzejc3r0eHFsolkykHzUYni0rCYJqVeEHuHoc/gckr9tSvjcVAvqU+ZuhNoEDRIU2uSpQnEiixdLqClF7GdnvxKRSUZ8fJ+0YxvgHqpaI1Icn4JZVzA+RB94gJQvJlKYgk9WpInSeeyNHrfrwAP+XXIU4ao4zzYL2kfyh9jmFj9/OMYF9Ae+aZaPyEp+c9etD8/AtmBM00bpLte/5kJ2bMMypP3UvpkT2VATnS8sIg1PVeo1MOd/T7OpnzpxJ146WEKZR7k+Ad67YiUEcZ5g73Ngx/Z3phZh4zH56AAduXFtWD8l8j0XQ4QV7FIvsJtdPKukBmqiVsGWyfUDNL3BaZQFkf2ezO1BuganXlHGMBuWnAVaEvoBh5xcXwPbYgqIjJHbTD5AptobBvWR1fwiQEngnAVgirp9Thgmw84wlOcB78QKb1tUmHCLPsEJVM0uGhbYangYWP7Emx0FEGOdeiSAAtwjDxeJ+AxEM2BkHc3lCoE3p8Vb1ggvjd/7LDbEnQIBy47F3cRS3c0ptfnahBm0ljHvJpFPjMQammKplzgp9MA52okj0aGvrkj1yJr4K5bSejBGIPIL8nSWplv33ZgA5VYNVHtnIj8x0R+II/vhYmypvZrlb044hfxpRGLGROd1Qg0hAHiXaANNIAul2IjPdsDEivYy+JHCpD7vzY7ozYR2AnHBrnqhYAhv4KoHR6BmGWPx/ir3TgcH9aOsuuR3wA8NZ1G0sei9NH466y8bYE3/6W2xij2V1VnpGEajkrn/vG5/E8GeXXVB4sddTImhhASx3wA79Ksn29r+et5tLiMrKhBCexe6dtlMAf40fUV33Fq2/vjDhxa+/jDv7NU/yj0Mjy/L2m2Wk++1WYzZS+9TbC+moCYm5KB4s8EvFw1oqizb0/gOsUsDz/+xnwBJ461abNe31xfjjHpm/ysQTY/crtygQScs2WS7pqkBXvh5eXbPU0bilZZmcbRof/1LYDHhvehwyFDXJ9Mz5/k1PClybCW90bM6gtsgv6Ad68KkkBhHQG5qYfIVNua3CTI94PhKh70dHUQ+y7lhInALGbRNsJaIgPW8d0Q4jsO8iIUISFOh7jWiE7lEUL6rLjXJk+r6gA4K4AqpmIB/hAVVYOrq6uhqQN0uxm2OtwDEQRMeHaCFn1mxhTmJTj51liYrZw5gMHLI671brMsXKfo5zA8/XVB86Ui2BOC6mySx2xPtCW+HAx1tOx9kUCTHdwfQN9ToYXruYzV5ImrMRb0tzakKvOpHcEdHKKg9NPWcOXaL5A+1jclUbN3dQ8afnsVFmVxf64wWOsLFWXY50PIQtqo1dKGUeNA9Q+roZRSPK0wzcorec/OEiRasI6oqGEJTeVkqJwPdJdYn9l1pd7WB+szvCz/kGh8izm8cEx4M5OuRI8xAX2KXGLIaobvWJrMEccxjsoo7tvOOeQ5QGFBqVb0hZ+GS99PbGAJiwyAk+8spTMczRHwP/XEy3YfV7vFmggmGpnIdwEjK9fWxxwksE9oWzy2z4A3lQzdycDQxyJYXsMCmkBqDQA63oVtO+9zbDWdJlzuDfMNj/OT47CXtjpmTxbIz4mndvZEEY5tt2WygIjAIyxLlBIMB8VtctQfRGFrcf5bzyIxvCvrX8Y/tGtH4b6SMg8DtGGOZbhwl8j3+MfexxH+pY+tDfaQ32aX1vfifyl/KY3rnN58Kcbmjfa/2Pa82+imjuI9NzJnCaQGzud0qeA7B5RnyqCgf1LAPhn5Nw7KIF1EZX3VXSvC5whnv3/6V/xM6LL9FOhWINc8vC6kNff2vY18bg/lhvN4f64z/x17A7+DdGZDvhTXHr0BE9WStgnoBDoFpPua7mUwgSYe5x5i+Js5uhBhQ5lBm4lugZdMgVi/tTFQ5UOL67hCI0ZPvDR1FzMDc2/W0RMPOsWVwgb3gDmkofJYo5oTDGhe8v7/lvc4buGs7EEntfz/wsZ/sDn9D9Mn/Ej5j+vW3u8KZ4fv+uF39vyw0aAWYd1ww1cgt44FYLgQM6qlfcqls7GIf8iB42SmlAl8PHK36Of+g8nRcTysMUBQrTJOUoTr21Dz1C7+AL+/DVF4Wi3yBoqsG/y6B0eNRqRRdUPVj7CsFluHsq0tYpm2R/t7P3jfxD26W1TLVQ0onmxG6pjv7MhS0VG86lwQMbEB8GvGkONdk8tdMstVoMVl77dC51HK0LJPMLJqlgGQ9ykZlwPjJOo96FUk/f9nO9X2VEyInhdzQdll4QzpWslVueUVe67GKay7i7ezd1FbOPl3aJRuQPzsap+jYj+wJ7RgWcrjG9Qw/00G1BR9LA9f7PQH6DViWRU1DFGaE+GM6QIa0Y7XV2RX3qf9g3w2Ax54O8iP8PbJ2wlNM438Gym2QjNs1WHPsA2AfQJGdWBwHsVno+0JEnEOMjlx2+wUlDrABvEcbRr+iB+SdoIKi6tfmPioW8EZmOcqoNZkQBcnte+WV1d43uq9NPaQT8Y4PHlBm2dUa2/MpzWcmJVvcwtmtVvpDqhkR0UCzlgbvThf5D3LX9Mv/0jZEf8Jtk8IFMijqfG/Zb/Nf4/RBAfDHqkwp39J9K7XLtldNkfHeysW9+A8si9Bs6mW3IgfzT2p165+b/8WvmJXZT8d60N/VArj7E6Wvn/u77JhASmKu6NBbmjlb1Qbbz17AKuv6vGP85j/J2LzeezzN5n+7rPZd9oCdEUctjEppishVOKHxFf0hXHBtv9zNhjVebEYVLxllGJ60crGYU0X2JFHoz1kIFV90nyeQpelWb/csqINEQCAABKdqSyl4VQUr4gAiEUXGCPGes0e9q95gNeGxUcEhJPvKr1DguKodfoNhuMmPkWfJHMqPksGsDkMawLfP5AJoTtTsNO2xeOkf8uFJKUapH70zXJ6QZeBWH2cjOsIyj3wKPpWw9SlYQDiXK/x8wqWPiisF8cIv6XZBCsaj9ByUMgi0GqbyAy+OsogjVyvFEmFcL13zdmTDzw6/4bnIbGRSfilmFxBvoAF3xb8WhuFxSWXI9myakrwGH6Sinu8uUCfxF5xc8pG92//4TZzY+UYgKXm926S/xcCGFElZbfFIiikVDt0hqES8T0+SxrtLlApUWmrujCJiWaDe6IhywhY0Y7eUCTBEXN6wLWJIvNoUGYp0lbFu2SCnTIvSazt/KXKo+XOjtZ5321ZF4TTZAqJJs/Xm0ZibhUzlrYtT9Ao8SzWCjOujzMQuU8F//0svSeT+jtr8mem6lwNi2Yspzji2ESzMPdZAHgW2RGf8TIicKp8NiTfSL9M7qjj8YNBTJlmoLFnK6pEVPCSi2n5tjib2D7IM0VKyv5wKrqa4O6FogY6wMzMtq6mHxFpV39NIdnnQcxCZt3G8xBkQprdQBqAPZRrJJZhnt3fpE/2pfrKxtkW8PHuNca0GiMtTGgLlwH+xwF9nqqh2G8dbiCdQJH9g/bWPztYNG2jw1iCv4gbJp3aQjHxX71LnN2jSCaoq2oslg65ioYXNUD3QFycLhBlKBNSD+upsq3HzFeHIO2hgi8N1pI0casQDxEgo+s/RuiABA="
)
set "OFFSET=--init-offset"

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
