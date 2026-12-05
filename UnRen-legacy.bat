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
        if defined _enospc_abort (
            set "_enospc_abort="
            goto :menu
        )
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
if not defined ALREADYCREATED (
    >"%choiceEx%.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQppbXBvcnQgb3MNCmltcG9ydCBzeXMNCmltcG9ydCB0aW1lDQppbXBvcnQgbXN2Y3J0DQppbXBvcnQgY29kZWNzDQoNCmlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPCAzOg0KICAgIGltcG9ydCBjdHlwZXMNCiAgICAjIEZvcmNlIGxhIGNvbnNvbGUgV2luZG93cyBlbiBVVEYtOA0KICAgIGN0eXBlcy53aW5kbGwua2VybmVsMzIuU2V0Q29uc29sZUNQKDY1MDAxKQ0KICAgIGN0eXBlcy53aW5kbGwua2VybmVsMzIuU2V0Q29uc29sZU91dHB1dENQKDY1MDAxKQ0KDQogICAgIyBDUlVDSUFMOiBFbnZlbG9wcGUgc3Rkb3V0IGF2ZWMgdW4gd3JpdGVyIFVURi04DQogICAgc3lzLnN0ZG91dCA9IGNvZGVjcy5nZXR3cml0ZXIoJ3V0Zi04Jykoc3lzLnN0ZG91dCkNCiAgICBzeXMuc3RkZXJyID0gY29kZWNzLmdldHdyaXRlcigndXRmLTgnKShzeXMuc3RkZXJyKQ0KDQojIEfDqHJlIGxlcyBkZXV4IFB5dGhvbiAyIGV0IDMNCmlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPCAzOg0KICAgIHJhd19tc2cgPSBzeXMuYXJndlsxXQ0KICAgIGlmIGlzaW5zdGFuY2UocmF3X21zZywgc3RyKToNCiAgICAgICAgZm9yIF9lbmMgaW4gKCd1dGYtOCcsICdtYmNzJywgJ2xhdGluLTEnKToNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICBtc2cgPSByYXdfbXNnLmRlY29kZShfZW5jKQ0KICAgICAgICAgICAgICAgIGJyZWFrDQogICAgICAgICAgICBleGNlcHQgVW5pY29kZURlY29kZUVycm9yOg0KICAgICAgICAgICAgICAgIHBhc3MNCiAgICBlbHNlOg0KICAgICAgICBtc2cgPSByYXdfbXNnDQplbHNlOg0KICAgIG1zZyA9IHN5cy5hcmd2WzFdDQoNCmNob2ljZXMgICAgID0gc3lzLmFyZ3ZbMl0udXBwZXIoKQ0KZGVmYXVsdCAgICAgPSBzeXMuYXJndlszXS51cHBlcigpDQp0aW1lb3V0ICAgICA9IGludChzeXMuYXJndls0XSkNCnJhdyAgICAgICAgID0gKGxlbihzeXMuYXJndikgPiA1IGFuZCBzeXMuYXJndls1XSA9PSAiLXJhd01zZyIpDQoNCmlmIHJhdzoNCiAgICBkaXNwbGF5ID0gbXNnDQplbHNlOg0KICAgIGRpc3AgPSBbIlslc10iICUgYyBpZiBjID09IGRlZmF1bHQgZWxzZSBjIGZvciBjIGluIGNob2ljZXNdDQogICAgZGlzcGxheSA9ICIlcyAoJXMsIHRpbWVvdXQgJXNzKSA6ICIgJSAobXNnLCAnLycuam9pbihkaXNwKSwgdGltZW91dCkNCg0Kc3lzLnN0ZG91dC53cml0ZShkaXNwbGF5KQ0Kc3lzLnN0ZG91dC5mbHVzaCgpDQoNCnJlc3VsdCA9IGRlZmF1bHQNCg0KaWYgdGltZW91dCA8IDA6DQogICAgaWYgc3lzLnN0ZGluIGlzIG5vdCBOb25lIGFuZCBzeXMuc3RkaW4uaXNhdHR5KCk6DQogICAgICAgIHdoaWxlIG1zdmNydC5rYmhpdCgpOg0KICAgICAgICAgICAgayA9IG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICAgICAgaWYgayBpbiAodSdceDAwJywgdSdceGUwJykgYW5kIG1zdmNydC5rYmhpdCgpOg0KICAgICAgICAgICAgICAgIG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICB3aGlsZSBUcnVlOg0KICAgICAgICAgICAga2V5ID0gbXN2Y3J0LmdldHdjaCgpDQogICAgICAgICAgICBpZiBrZXkgaW4gKHUnXHgwMCcsIHUnXHhlMCcpOg0KICAgICAgICAgICAgICAgIG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICBpZiBrZXkgaW4gKHUnXHInLCB1J1x4MDMnKToNCiAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAga2V5ID0ga2V5LnVwcGVyKCkNCiAgICAgICAgICAgIGlmIGtleSBpbiBjaG9pY2VzOg0KICAgICAgICAgICAgICAgIHJlc3VsdCA9IGtleQ0KICAgICAgICAgICAgICAgIGJyZWFrDQogICAgZWxzZToNCiAgICAgICAgYnVmID0gYnl0ZWFycmF5KCkNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgZmQgPSBzeXMuc3RkaW4uZmlsZW5vKCkNCiAgICAgICAgICAgIHdoaWxlIFRydWU6DQogICAgICAgICAgICAgICAgYiA9IG9zLnJlYWQoZmQsIDEpDQogICAgICAgICAgICAgICAgaWYgbm90IGIgb3IgYiA9PSBiJ1xuJzoNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICBidWYuZXh0ZW5kKGIpDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgcmF3ID0gc3lzLnN0ZGluLnJlYWRsaW5lKCkgaWYgc3lzLnN0ZGluIGlzIG5vdCBOb25lIGVsc2UgJycNCiAgICAgICAgICAgICAgICBpZiByYXc6DQogICAgICAgICAgICAgICAgICAgIGJ1Zi5leHRlbmQocmF3IGlmIGlzaW5zdGFuY2UocmF3LCBieXRlcykgZWxzZSByYXcuZW5jb2RlKCd1dGYtOCcpKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgICAgICBwYXNzDQogICAgICAgIGlmIGJ1ZjoNCiAgICAgICAgICAgIGFucyA9IGJ5dGVzKGJ1ZikuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykuc3RyaXAoKS51cHBlcigpDQogICAgICAgICAgICBpZiBhbnMgYW5kIGFuc1swXSBpbiBjaG9pY2VzOg0KICAgICAgICAgICAgICAgIHJlc3VsdCA9IGFuc1swXQ0KZWxzZToNCiAgICBlbmQgPSB0aW1lLnRpbWUoKSArIHRpbWVvdXQNCiAgICB3aGlsZSB0aW1lLnRpbWUoKSA8IGVuZDoNCiAgICAgICAgaWYgbXN2Y3J0LmtiaGl0KCk6DQogICAgICAgICAgICBrZXkgPSBtc3ZjcnQuZ2V0d2NoKCkNCiAgICAgICAgICAgIGlmIGtleSBpbiAodSdceDAwJywgdSdceGUwJyk6DQogICAgICAgICAgICAgICAgaWYgbXN2Y3J0LmtiaGl0KCk6DQogICAgICAgICAgICAgICAgICAgIG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICBpZiBrZXkgPT0gdSJcciI6ICAjIEVudGVyDQogICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgIGtleSA9IGtleS51cHBlcigpDQogICAgICAgICAgICBpZiBrZXkgaW4gY2hvaWNlczoNCiAgICAgICAgICAgICAgICByZXN1bHQgPSBrZXkNCiAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICB0aW1lLnNsZWVwKDAuMDUpDQoNCnN5cy5zdGRvdXQud3JpdGUocmVzdWx0KQ0Kc3lzLnN0ZG91dC53cml0ZSgiXG4iKQ0Kc3lzLmV4aXQoY2hvaWNlcy5pbmRleChyZXN1bHQpICsgMSkNCg=="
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
    set "extm28.en=Extraction cancelled (not enough disk space)."
    set "extm29.en=Press any key to return to the menu"
    set "extm30.en=Checking available disk space"
    set "extm31.en=Not enough free disk space on drive"
    set "extm32.en=Free:"
    set "extm33.en=Needed:"
    set "extm34.en=Deleting RPA archives after extraction requires only"
    set "extm35.en=which fits in available disk space."
    set "extm36.en=Switch to deleting RPA archives after extraction and continue?"
    set "extm37.en=Do you still want to continue?"
    set "extm38.en=all archives"
    set "extm39.en=biggest archive:"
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
    set "extm28.fr=Extraction annulée (espace disque insuffisant)."
    set "extm29.fr=Appuyez sur une touche pour revenir au menu"
    set "extm30.fr=Vérification de l'espace disque disponible"
    set "extm31.fr=Espace disque insuffisant sur le lecteur"
    set "extm32.fr=Libre :"
    set "extm33.fr=Requis :"
    set "extm34.fr=La suppression des archives RPA après extraction ne nécessite que"
    set "extm35.fr=ce qui suffit pour l'espace disque disponible."
    set "extm36.fr=Activer la suppression des archives RPA après extraction et continuer ?"
    set "extm37.fr=Voulez-vous quand même continuer ?"
    set "extm38.fr=toutes les archives"
    set "extm39.fr=plus grosse archive :"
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
    set "extm28.es=Extracción cancelada (no hay suficiente espacio en disco)."
    set "extm29.es=Presione cualquier tecla para volver al menú"
    set "extm30.es=Comprobando el espacio libre en disco"
    set "extm31.es=No hay suficiente espacio libre en la unidad"
    set "extm32.es=Libre:"
    set "extm33.es=Necesario:"
    set "extm34.es=Eliminar los archivos RPA después de la extracción requiere solo"
    set "extm35.es=lo cual cabe en el espacio disponible."
    set "extm36.es=¿Cambiar a eliminar los archivos RPA después de la extracción y continuar?"
    set "extm37.es=¿Aún desea continuar?"
    set "extm38.es=todos los archivos"
    set "extm39.es=archivo más grande:"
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
    set "extm28.it=Estrazione annullata (spazio su disco insufficiente)."
    set "extm29.it=Premere un tasto per tornare al menu"
    set "extm30.it=Controllo dello spazio disponibile su disco"
    set "extm31.it=Spazio libero insufficiente sull'unità"
    set "extm32.it=Libero:"
    set "extm33.it=Necessario:"
    set "extm34.it=Eliminare gli archivi RPA dopo l'estrazione richiede solo"
    set "extm35.it=che rientra nello spazio disponibile."
    set "extm36.it=Passare all'eliminazione degli archivi RPA dopo l'estrazione e continuare?"
    set "extm37.it=Vuoi continuare comunque?"
    set "extm38.it=tutti gli archivi"
    set "extm39.it=archivio più grande:"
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
    set "extm28.de=Extraktion abgebrochen (nicht genügend Speicherplatz)."
    set "extm29.de=Drücken Sie eine beliebige Taste, um zum Menü zurückzukehren"
    set "extm30.de=Überprüfung des verfügbaren Speicherplatzes"
    set "extm31.de=Nicht genügend freier Speicherplatz auf Laufwerk"
    set "extm32.de=Frei:"
    set "extm33.de=Benötigt:"
    set "extm34.de=Das Löschen der RPA-Archive nach der Extraktion benötigt nur"
    set "extm35.de=was für den verfügbaren Speicherplatz ausreicht."
    set "extm36.de=Zum Löschen der RPA-Archive nach der Extraktion wechseln und fortfahren?"
    set "extm37.de=Möchten Sie trotzdem fortfahren?"
    set "extm38.de=alle Archive"
    set "extm39.de=größtes Archiv:"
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
    set "extm28.ru=Извлечение отменено (недостаточно места на диске)."
    set "extm29.ru=Нажмите любую клавишу для возврата в меню"
    set "extm30.ru=Проверка свободного места на диске"
    set "extm31.ru=Недостаточно свободного места на диске"
    set "extm32.ru=Свободно:"
    set "extm33.ru=Требуется:"
    set "extm34.ru=Удаление архивов RPA после извлечения потребует лишь"
    set "extm35.ru=этого достаточно для свободного места на диске."
    set "extm36.ru=Включить удаление архивов RPA после извлечения и продолжить?"
    set "extm37.ru=Вы всё равно хотите продолжить?"
    set "extm38.ru=все архивы"
    set "extm39.ru=самый большой архив:"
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
    set "extm28.zh=提取已取消（磁盘空间不足）。"
    set "extm29.zh=按任意键返回菜单"
    set "extm30.zh=正在检查可用磁盘空间"
    set "extm31.zh=驱动器可用磁盘空间不足："
    set "extm32.zh=可用："
    set "extm33.zh=约需："
    set "extm34.zh=提取后删除 RPA 存档仅需约"
    set "extm35.zh=可用磁盘空间足够。"
    set "extm36.zh=是否切换为提取后删除 RPA 存档并继续？"
    set "extm37.zh=是否仍要继续？"
    set "extm38.zh=所有存档"
    set "extm39.zh=最大存档："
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
set "_enospc_abort="
set "_enospc_pause="
set "check_rpa_space="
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

:: Pre-unpack disk space check
set "check_rpa_space=%WORKDIR%\check_rpa_space.py"
>"%check_rpa_space%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCiMgLSotIGNvZGluZzogdXRmLTggLSotCiIiIlByZS1mbGlnaHQgZGlzayBzcGFjZSBlc3RpbWF0b3IgZm9yIFVuUmVuIFJQQSBleHRyYWN0aW9uIChQeXRob24gMi43ICYgMy54KS4iIiIKCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24KCmltcG9ydCBvcwppbXBvcnQgc3lzCmltcG9ydCB6bGliCmltcG9ydCBqc29uCgppZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDMgYW5kIHN5cy52ZXJzaW9uX2luZm8gPCAoMywgOCk6CiAgICB0cnk6CiAgICAgICAgaW1wb3J0IHBpY2tsZTUgYXMgcGlja2xlCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIGltcG9ydCBwaWNrbGUKZWxzZToKICAgIGltcG9ydCBwaWNrbGUKCgpkZWYgX3VucGlja2xlKGRhdGEpOgogICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzOgogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMoZGF0YSwgZW5jb2Rpbmc9J2xhdGluMScpCiAgICByZXR1cm4gcGlja2xlLmxvYWRzKGRhdGEpCgoKZGVmIF90b191bmljb2RlX3BhdGgocCk6CiAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMyBhbmQgbm90IGlzaW5zdGFuY2UocCwgdW5pY29kZSk6CiAgICAgICAgZm9yIGVuYyBpbiAoJ3V0Zi04Jywgc3lzLmdldGZpbGVzeXN0ZW1lbmNvZGluZygpIG9yICdtYmNzJywgJ2xhdGluLTEnKToKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgcmV0dXJuIHAuZGVjb2RlKGVuYykKICAgICAgICAgICAgZXhjZXB0IFVuaWNvZGVEZWNvZGVFcnJvcjoKICAgICAgICAgICAgICAgIHBhc3MKICAgIHJldHVybiBwCgoKZGVmIF9nZXRfZnJlZV9zcGFjZShwYXRoKToKICAgIHRyeToKICAgICAgICB0YXJnZXQgPSBvcy5wYXRoLmFic3BhdGgocGF0aCkKICAgICAgICB3aGlsZSB0YXJnZXQgYW5kIG5vdCBvcy5wYXRoLmV4aXN0cyh0YXJnZXQpOgogICAgICAgICAgICBwYXJlbnQgPSBvcy5wYXRoLmRpcm5hbWUodGFyZ2V0KQogICAgICAgICAgICBpZiBwYXJlbnQgPT0gdGFyZ2V0OgogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICAgICAgdGFyZ2V0ID0gcGFyZW50CiAgICAgICAgaWYgb3MubmFtZSA9PSAnbnQnOgogICAgICAgICAgICBpbXBvcnQgY3R5cGVzCiAgICAgICAgICAgIGZyZWVfYnl0ZXMgPSBjdHlwZXMuY191bG9uZ2xvbmcoMCkKICAgICAgICAgICAgdXRhcmdldCA9IF90b191bmljb2RlX3BhdGgodGFyZ2V0KQogICAgICAgICAgICByZXMgPSBjdHlwZXMud2luZGxsLmtlcm5lbDMyLkdldERpc2tGcmVlU3BhY2VFeFcoCiAgICAgICAgICAgICAgICBjdHlwZXMuY193Y2hhcl9wKHV0YXJnZXQpLCBjdHlwZXMuYnlyZWYoZnJlZV9ieXRlcyksIE5vbmUsIE5vbmUKICAgICAgICAgICAgKQogICAgICAgICAgICBpZiByZXM6CiAgICAgICAgICAgICAgICByZXR1cm4gaW50KGZyZWVfYnl0ZXMudmFsdWUpCiAgICAgICAgZWxpZiBoYXNhdHRyKG9zLCAnc3RhdHZmcycpOgogICAgICAgICAgICBzdCA9IG9zLnN0YXR2ZnModGFyZ2V0KQogICAgICAgICAgICByZXR1cm4gaW50KHN0LmZfYmF2YWlsICogc3QuZl9mcnNpemUpCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIHBhc3MKICAgIHJldHVybiBOb25lCgoKZGVmIF9nZXRfdm9sdW1lX2lkKHBhdGgpOgogICAgdGFyZ2V0ID0gb3MucGF0aC5hYnNwYXRoKHBhdGgpCiAgICB3aGlsZSB0YXJnZXQgYW5kIG5vdCBvcy5wYXRoLmV4aXN0cyh0YXJnZXQpOgogICAgICAgIHBhcmVudCA9IG9zLnBhdGguZGlybmFtZSh0YXJnZXQpCiAgICAgICAgaWYgcGFyZW50ID09IHRhcmdldDoKICAgICAgICAgICAgYnJlYWsKICAgICAgICB0YXJnZXQgPSBwYXJlbnQKICAgIGlmIG9zLm5hbWUgPT0gJ250JzoKICAgICAgICB0cnk6CiAgICAgICAgICAgIGltcG9ydCBjdHlwZXMKICAgICAgICAgICAgdXRhcmdldCA9IF90b191bmljb2RlX3BhdGgodGFyZ2V0KQogICAgICAgICAgICBidWYgPSBjdHlwZXMuY3JlYXRlX3VuaWNvZGVfYnVmZmVyKDEwMjQpCiAgICAgICAgICAgIGlmIGN0eXBlcy53aW5kbGwua2VybmVsMzIuR2V0Vm9sdW1lUGF0aE5hbWVXKGN0eXBlcy5jX3djaGFyX3AodXRhcmdldCksIGJ1ZiwgMTAyNCk6CiAgICAgICAgICAgICAgICByZXR1cm4gYnVmLnZhbHVlLnJzdHJpcCgnXFwvJykudXBwZXIoKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHBhc3MKICAgIGRyaXZlID0gb3MucGF0aC5zcGxpdGRyaXZlKHRhcmdldClbMF0KICAgIHJldHVybiBkcml2ZS51cHBlcigpIGlmIGRyaXZlIGVsc2UgdGFyZ2V0CgoKZGVmIF9mbXRfYnl0ZXMobik6CiAgICBpZiBuIGlzIE5vbmU6CiAgICAgICAgcmV0dXJuICc/JwogICAgdmFsID0gZmxvYXQobikKICAgIGZvciB1bml0IGluICgnQicsICdLQicsICdNQicsICdHQicsICdUQicpOgogICAgICAgIGlmIHZhbCA8IDEwMjQuMCBvciB1bml0ID09ICdUQic6CiAgICAgICAgICAgIGlmIHVuaXQgPT0gJ0InOgogICAgICAgICAgICAgICAgcmV0dXJuICclZCBCJyAlIGludCh2YWwpCiAgICAgICAgICAgIHJldHVybiAnJS4yZiAlcycgJSAodmFsLCB1bml0KSBpZiB1bml0IGluICgnR0InLCAnVEInKSBlbHNlICclLjFmICVzJyAlICh2YWwsIHVuaXQpCiAgICAgICAgdmFsIC89IDEwMjQuMAogICAgcmV0dXJuICclZCBCJyAlIGludCh2YWwpCgoKZGVmIF9jbHVzdGVyX2FsaWduKGxlbmd0aCk6CiAgICBpZiBsZW5ndGggPD0gMDoKICAgICAgICByZXR1cm4gMAogICAgaWYgbGVuZ3RoIDw9IDcwMDoKICAgICAgICByZXR1cm4gbGVuZ3RoCiAgICByZXR1cm4gKChsZW5ndGggKyA0MDk1KSAvLyA0MDk2KSAqIDQwOTYKCgpkZWYgX2RlY29kZV9zdmFjMV9vZ2coZGF0YSk6CiAgICBtYXJrZXIgPSBiJ1x4MDN2b3JiaXMnCiAgICBwb3MgPSBkYXRhLmZpbmQobWFya2VyKQogICAgaWYgcG9zID09IC0xOgogICAgICAgIHJldHVybiBOb25lCiAgICBpbXBvcnQgc3RydWN0CiAgICB2ZW5kb3JfbGVuID0gc3RydWN0LnVucGFjaygnPEknLCBkYXRhW3BvcyArIDc6cG9zICsgMTFdKVswXQogICAgY29tbWVudF9zdGFydCA9IHBvcyArIDExICsgdmVuZG9yX2xlbgogICAgY29tbWVudF9jb3VudCA9IHN0cnVjdC51bnBhY2soJzxJJywgZGF0YVtjb21tZW50X3N0YXJ0OmNvbW1lbnRfc3RhcnQgKyA0XSlbMF0KICAgIHAgPSBjb21tZW50X3N0YXJ0ICsgNAogICAgZm9yIF8gaW4gcmFuZ2UoY29tbWVudF9jb3VudCk6CiAgICAgICAgbGVuZ3RoID0gc3RydWN0LnVucGFjaygnPEknLCBkYXRhW3A6cCArIDRdKVswXQogICAgICAgIHAgKz0gNAogICAgICAgIGNvbW1lbnQgPSBkYXRhW3A6cCArIGxlbmd0aF0KICAgICAgICBwICs9IGxlbmd0aAogICAgICAgIGlmIGNvbW1lbnQuc3RhcnRzd2l0aChiJ0pTT049Jyk6CiAgICAgICAgICAgIHJldHVybiBjb21tZW50WzU6XS5kZWNvZGUoJ3V0Zi04JykKICAgIHJldHVybiBOb25lCgoKZGVmIF9lc3RpbWF0ZV91bnBhY2tlZF9zaXplKHBhdGgsIHJhd19zaXplKToKICAgICIiIkVzdGltYXRlIHVucGFja2VkIG9uLWRpc2sgc2l6ZSBieSByZWFkaW5nIG9ubHkgdGhlIGFyY2hpdmUncyBpbmRleCBmb290ZXIuCiAgICBGYWxscyBiYWNrIHRvIHJhd19zaXplIGZvciBlbmNyeXB0ZWQvY3VzdG9tL3VucmVjb2duaXplZCBhcmNoaXZlIGZvcm1hdHMuCiAgICAiIiIKICAgIHRyeToKICAgICAgICB3aXRoIG9wZW4ocGF0aCwgJ3JiJykgYXMgZjoKICAgICAgICAgICAgaGVhZGVyID0gZi5yZWFkbGluZSgyNTYpCiAgICAgICAgICAgIGlmIG5vdCBoZWFkZXI6CiAgICAgICAgICAgICAgICByZXR1cm4gcmF3X3NpemUKICAgICAgICAgICAgbWFnaWMgPSBoZWFkZXIuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykKICAgICAgICAgICAgcGFydHMgPSBtYWdpYy5zcGxpdCgpCiAgICAgICAgICAgIGlmIG5vdCBwYXJ0czoKICAgICAgICAgICAgICAgIHJldHVybiByYXdfc2l6ZQoKICAgICAgICAgICAgIyBUcnVlIFNWQUMtMS4wICg0IGhlYWRlciB0b2tlbnMpCiAgICAgICAgICAgIGlmIG1hZ2ljLnN0YXJ0c3dpdGgoJ1NWQUMtMS4wICcpIGFuZCBsZW4ocGFydHMpID09IDQ6CiAgICAgICAgICAgICAgICBvZmZzZXQgPSBpbnQocGFydHNbMV0sIDE2KQogICAgICAgICAgICAgICAgZi5zZWVrKG9mZnNldCkKICAgICAgICAgICAgICAgIGNvbXByZXNzZWQgPSBmLnJlYWQoKQogICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgIGp0eHQgPSB6bGliLmRlY29tcHJlc3MoY29tcHJlc3NlZCkuZGVjb2RlKCd1dGYtOCcpCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgICAgIGp0eHQgPSBfZGVjb2RlX3N2YWMxX29nZyhjb21wcmVzc2VkKQogICAgICAgICAgICAgICAgaWYganR4dDoKICAgICAgICAgICAgICAgICAgICByYXcgPSBqc29uLmxvYWRzKGp0eHQpCiAgICAgICAgICAgICAgICAgICAgdG90YWwgPSAwCiAgICAgICAgICAgICAgICAgICAgZm9yIGluZm8gaW4gcmF3LmdldCgnZmlsZXMnLCB7fSkudmFsdWVzKCk6CiAgICAgICAgICAgICAgICAgICAgICAgIHRvdGFsICs9IF9jbHVzdGVyX2FsaWduKGludChpbmZvWzFdKSkKICAgICAgICAgICAgICAgICAgICBpZiB0b3RhbCA+IDA6CiAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiB0b3RhbAogICAgICAgICAgICAgICAgcmV0dXJuIHJhd19zaXplCgogICAgICAgICAgICAjIFN0YW5kYXJkIFJQQS0yLjAgLyBSUEEtMy4wIC8gUldBLTMuMCAvIFJQQS0zLjIgLyBmYWxzZSBTVkFDCiAgICAgICAgICAgIGtleSA9IDAKICAgICAgICAgICAgaWYgbWFnaWMuc3RhcnRzd2l0aCgnUlBBLTMuMiAnKToKICAgICAgICAgICAgICAgIG9mZnNldCA9IGludChwYXJ0c1sxXSwgMTYpCiAgICAgICAgICAgICAgICBmb3Igc3Via2V5IGluIHBhcnRzWzM6XToKICAgICAgICAgICAgICAgICAgICBrZXkgXj0gaW50KHN1YmtleSwgMTYpCiAgICAgICAgICAgIGVsaWYgbWFnaWMuc3RhcnRzd2l0aCgnUlBBLTMuMCAnKSBvciBtYWdpYy5zdGFydHN3aXRoKCdSV0EtMy4wICcpIG9yIG1hZ2ljLnN0YXJ0c3dpdGgoJ1NWQUMtMS4wICcpOgogICAgICAgICAgICAgICAgb2Zmc2V0ID0gaW50KHBhcnRzWzFdLCAxNikKICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gcGFydHNbMjpdOgogICAgICAgICAgICAgICAgICAgIGtleSBePSBpbnQoc3Via2V5LCAxNikKICAgICAgICAgICAgZWxpZiBtYWdpYy5zdGFydHN3aXRoKCdSUEEtMi4wICcpOgogICAgICAgICAgICAgICAgb2Zmc2V0ID0gaW50KHBhcnRzWzFdLCAxNikKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHJldHVybiByYXdfc2l6ZQoKICAgICAgICAgICAgZi5zZWVrKG9mZnNldCkKICAgICAgICAgICAgaW5kZXhlcyA9IF91bnBpY2tsZSh6bGliLmRlY29tcHJlc3MoZi5yZWFkKCkpKQogICAgICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShpbmRleGVzLCBkaWN0KSBvciBub3QgaW5kZXhlczoKICAgICAgICAgICAgICAgIHJldHVybiByYXdfc2l6ZQoKICAgICAgICAgICAgdG90YWwgPSAwCiAgICAgICAgICAgIGZvciBlbnRyaWVzIGluIGluZGV4ZXMudmFsdWVzKCk6CiAgICAgICAgICAgICAgICBpZiBub3QgZW50cmllczoKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgZm9yIGVudHJ5IGluIGVudHJpZXM6CiAgICAgICAgICAgICAgICAgICAgbGVu"
    <nul set /p="Z3RoID0gaW50KGVudHJ5WzFdKSBeIGtleQogICAgICAgICAgICAgICAgICAgIGlmIGxlbmd0aCA8IDA6CiAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiByYXdfc2l6ZQogICAgICAgICAgICAgICAgICAgIHRvdGFsICs9IF9jbHVzdGVyX2FsaWduKGxlbmd0aCkKICAgICAgICAgICAgcmV0dXJuIHRvdGFsIGlmIHRvdGFsID4gMCBlbHNlIHJhd19zaXplCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIHJldHVybiByYXdfc2l6ZQoKCmRlZiBfY29sbGVjdF9hcmNoaXZlcyhnYW1lX2RpciwgZXh0cyk6CiAgICBleHRfc2V0ID0gc2V0KGUubG93ZXIoKS5sc3RyaXAoJy4nKSBmb3IgZSBpbiBleHRzIGlmIGUuc3RyaXAoKSkKICAgIGFyY2hpdmVzID0gW10KICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGdhbWVfZGlyKSBvciBub3QgZXh0X3NldDoKICAgICAgICByZXR1cm4gYXJjaGl2ZXMKICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKGdhbWVfZGlyKToKICAgICAgICBkaXJzLnNvcnQoKQogICAgICAgIGZvciBmbiBpbiBzb3J0ZWQoZmlsZXMpOgogICAgICAgICAgICBpZiBmbi5sb3dlcigpID09ICcweDUyX3VybS5ycGEnOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgZXh0ID0gb3MucGF0aC5zcGxpdGV4dChmbilbMV0ubG93ZXIoKS5sc3RyaXAoJy4nKQogICAgICAgICAgICBpZiBleHQgaW4gZXh0X3NldDoKICAgICAgICAgICAgICAgIGZ1bGwgPSBvcy5wYXRoLmpvaW4ocm9vdCwgZm4pCiAgICAgICAgICAgICAgICByZWwgPSBvcy5wYXRoLnJlbHBhdGgoZnVsbCwgZ2FtZV9kaXIpCiAgICAgICAgICAgICAgICBpZiByZWwubG93ZXIoKSA9PSBvcy5wYXRoLmpvaW4oJ3NhdmVzJywgJ3BlcnNpc3RlbnQnKToKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgYXJjaGl2ZXMuYXBwZW5kKChmdWxsLCByZWwpKQogICAgcmV0dXJuIGFyY2hpdmVzCgoKZGVmIF9lbWl0KGtleSwgdmFsKToKICAgIHRleHQgPSAnJXM9JXMnICUgKGtleSwgdmFsKQogICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA8IDM6CiAgICAgICAgaWYgaXNpbnN0YW5jZSh0ZXh0LCB1bmljb2RlKToKICAgICAgICAgICAgdGV4dCA9IHRleHQuZW5jb2RlKCd1dGYtOCcsICdyZXBsYWNlJykKICAgIHByaW50KHRleHQpCgoKZGVmIG1haW4oKToKICAgIGlmIGxlbihzeXMuYXJndikgPCA0OgogICAgICAgIHN5cy5leGl0KDApCgogICAgd29ya2RpciA9IHN5cy5hcmd2WzFdCiAgICBleHRyYWN0ZGlyID0gc3lzLmFyZ3ZbMl0KICAgIGdhbWVfZGlyID0gb3MucGF0aC5qb2luKHdvcmtkaXIsICdnYW1lJykKCiAgICBmcmVlX2J5dGVzID0gX2dldF9mcmVlX3NwYWNlKGV4dHJhY3RkaXIpCiAgICBpZiBmcmVlX2J5dGVzIGlzIE5vbmU6CiAgICAgICAgX2VtaXQoJ1NQX1NUQVRVUycsICdPSycpCiAgICAgICAgcmV0dXJuCgogICAgYWJzX2V4dHJhY3QgPSBvcy5wYXRoLmFic3BhdGgoZXh0cmFjdGRpcikKICAgIGRyaXZlID0gb3MucGF0aC5zcGxpdGRyaXZlKGFic19leHRyYWN0KVswXSBvciBhYnNfZXh0cmFjdAogICAgc2FtZV9kcml2ZSA9IChfZ2V0X3ZvbHVtZV9pZChnYW1lX2RpcikgPT0gX2dldF92b2x1bWVfaWQoZXh0cmFjdGRpcikpCgogICAgIyBTaW5nbGUtZmlsZSBtb2RlICh1c2VkIHdoZW4gdXNlciBzZWxlY3RzIGluZGl2aWR1YWwgYXJjaGl2ZXMpCiAgICBpZiBzeXMuYXJndlszXSA9PSAnLS1maWxlJyBhbmQgbGVuKHN5cy5hcmd2KSA+PSA1OgogICAgICAgIGFyY2hfcGF0aCA9IHN5cy5hcmd2WzRdCiAgICAgICAgdHJ5OgogICAgICAgICAgICByYXdfc2l6ZSA9IGludChvcy5wYXRoLmdldHNpemUoYXJjaF9wYXRoKSkKICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgX2VtaXQoJ1NQX1NUQVRVUycsICdPSycpCiAgICAgICAgICAgIHJldHVybgogICAgICAgIHVucGFja2VkID0gX2VzdGltYXRlX3VucGFja2VkX3NpemUoYXJjaF9wYXRoLCByYXdfc2l6ZSkKICAgICAgICB0cnk6CiAgICAgICAgICAgIHJlbCA9IG9zLnBhdGgucmVscGF0aChhcmNoX3BhdGgsIGdhbWVfZGlyKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHJlbCA9IG9zLnBhdGguYmFzZW5hbWUoYXJjaF9wYXRoKQogICAgICAgIF9lbWl0KCdTUF9EUklWRScsIGRyaXZlKQogICAgICAgIF9lbWl0KCdTUF9GUkVFJywgX2ZtdF9ieXRlcyhmcmVlX2J5dGVzKSkKICAgICAgICBfZW1pdCgnU1BfTkVFRCcsIF9mbXRfYnl0ZXModW5wYWNrZWQpKQogICAgICAgIF9lbWl0KCdTUF9NQVhOQU1FJywgcmVsKQogICAgICAgIF9lbWl0KCdTUF9TVEFUVVMnLCAnTE9XX1NQQUNFJyBpZiB1bnBhY2tlZCA+IGZyZWVfYnl0ZXMgZWxzZSAnT0snKQogICAgICAgIHJldHVybgoKICAgICMgRnVsbC1zY2FuIG1vZGUgKGFsbCBhcmNoaXZlcyBtYXRjaGluZyBkZXRlY3RlZCBleHRlbnNpb25zKQogICAgZXh0cyA9IHN5cy5hcmd2WzNdLnNwbGl0KCkKICAgIGFyY2hpdmVzID0gX2NvbGxlY3RfYXJjaGl2ZXMoZ2FtZV9kaXIsIGV4dHMpCiAgICBpZiBub3QgYXJjaGl2ZXM6CiAgICAgICAgX2VtaXQoJ1NQX1NUQVRVUycsICdPSycpCiAgICAgICAgcmV0dXJuCgogICAgdG90YWxfbmVlZCA9IDAKICAgIG1heF9uZWVkID0gMAogICAgbWF4X25hbWUgPSAnJwogICAgc2xhY2tfc3VtID0gMAogICAgc2l6ZXMgPSBbXQogICAgZm9yIGZ1bGwsIHJlbCBpbiBhcmNoaXZlczoKICAgICAgICB0cnk6CiAgICAgICAgICAgIHJhd19zaXplID0gaW50KG9zLnBhdGguZ2V0c2l6ZShmdWxsKSkKICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgY29udGludWUKICAgICAgICB1bnBhY2tlZCA9IF9lc3RpbWF0ZV91bnBhY2tlZF9zaXplKGZ1bGwsIHJhd19zaXplKQogICAgICAgIHNpemVzLmFwcGVuZCgocmF3X3NpemUsIHVucGFja2VkKSkKICAgICAgICB0b3RhbF9uZWVkICs9IHVucGFja2VkCiAgICAgICAgaWYgdW5wYWNrZWQgPj0gbWF4X25lZWQ6CiAgICAgICAgICAgIG1heF9uZWVkID0gdW5wYWNrZWQKICAgICAgICAgICAgbWF4X25hbWUgPSByZWwKICAgICAgICBpZiB1bnBhY2tlZCA+IHJhd19zaXplOgogICAgICAgICAgICBzbGFja19zdW0gKz0gKHVucGFja2VkIC0gcmF3X3NpemUpCgogICAgaWYgc2FtZV9kcml2ZToKICAgICAgICBkZWxfbmVlZCA9IDAKICAgICAgICBmb3IgcmF3X3NpemUsIHVucGFja2VkIGluIHNpemVzOgogICAgICAgICAgICBvd25fc2xhY2sgPSBtYXgoMCwgdW5wYWNrZWQgLSByYXdfc2l6ZSkKICAgICAgICAgICAgcGVhayA9IHVucGFja2VkICsgKHNsYWNrX3N1bSAtIG93bl9zbGFjaykKICAgICAgICAgICAgaWYgcGVhayA+IGRlbF9uZWVkOgogICAgICAgICAgICAgICAgZGVsX25lZWQgPSBwZWFrCiAgICBlbHNlOgogICAgICAgIGRlbF9uZWVkID0gdG90YWxfbmVlZAoKICAgIF9lbWl0KCdTUF9EUklWRScsIGRyaXZlKQogICAgX2VtaXQoJ1NQX0ZSRUUnLCBfZm10X2J5dGVzKGZyZWVfYnl0ZXMpKQogICAgX2VtaXQoJ1NQX1RPVEFMJywgX2ZtdF9ieXRlcyh0b3RhbF9uZWVkKSkKICAgIF9lbWl0KCdTUF9ERUwnLCBfZm10X2J5dGVzKGRlbF9uZWVkKSkKICAgIF9lbWl0KCdTUF9NQVgnLCBfZm10X2J5dGVzKG1heF9uZWVkKSkKICAgIF9lbWl0KCdTUF9NQVhOQU1FJywgbWF4X25hbWUpCiAgICBfZW1pdCgnU1BfQ09VTlQnLCBzdHIobGVuKGFyY2hpdmVzKSkpCiAgICBfZW1pdCgnU1BfU0FNRURSSVZFJywgJzEnIGlmIHNhbWVfZHJpdmUgZWxzZSAnMCcpCiAgICBfZW1pdCgnU1BfRklUU19LRUVQJywgJzEnIGlmIHRvdGFsX25lZWQgPD0gZnJlZV9ieXRlcyBlbHNlICcwJykKICAgIF9lbWl0KCdTUF9GSVRTX0RFTCcsICcxJyBpZiBkZWxfbmVlZCA8PSBmcmVlX2J5dGVzIGVsc2UgJzAnKQoKICAgIGlmIHRvdGFsX25lZWQgPD0gZnJlZV9ieXRlczoKICAgICAgICBfZW1pdCgnU1BfU1RBVFVTJywgJ09LJykKICAgIGVsaWYgc2FtZV9kcml2ZSBhbmQgZGVsX25lZWQgPD0gZnJlZV9ieXRlczoKICAgICAgICBfZW1pdCgnU1BfU1RBVFVTJywgJ0ZJVF9JRl9ERUwnKQogICAgZWxzZToKICAgICAgICBfZW1pdCgnU1BfU1RBVFVTJywgJ0xPV19TUEFDRScpCgoKaWYgX19uYW1lX18gPT0gJ19fbWFpbl9fJzoKICAgIG1haW4oKQo="
)
call :elog .
call :pwsh_exp "!extm30.%LNG%!..." "%check_rpa_space%"
if not exist "!check_rpa_space!" goto :_space_check_failed
if /i "!extract_all_rpa!" == "n" (
    call :elog "%OK%"
    goto :_space_check_done
)
echo "!PYTHONSYST!" !PYOPTS! "!check_rpa_space!" "!WORKDIR!" "!EXTRACTDIR!" "!foundExts!" >> "%UNRENLOG%"
"!PYTHONSYST!" !PYOPTS! "!check_rpa_space!" "!WORKDIR!" "!EXTRACTDIR!" "!foundExts!" > "%TEMP%\rpaspace.tmp" 2>> "%UNRENLOG%"
set "SP_STATUS="
set "SP_DRIVE="
set "SP_FREE="
set "SP_TOTAL="
set "SP_DEL="
set "SP_MAX="
set "SP_MAXNAME="
set "SP_COUNT="
set "SP_SAMEDRIVE="
set "SP_FITS_KEEP="
set "SP_FITS_DEL="
if exist "%TEMP%\rpaspace.tmp" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%TEMP%\rpaspace.tmp") do set "%%A=%%B"
    del /f /q "%TEMP%\rpaspace.tmp" %DEBUGREDIR%
)
if not defined SP_STATUS goto :_space_check_ok
if /i "!delrpa!" == "y" goto :_space_check_del_mode
:: Delete archives is NOT enabled
if "!SP_FITS_KEEP!" == "1" goto :_space_check_ok
if "!SP_STATUS!" == "FIT_IF_DEL" goto :_space_fit_if_del
call :elog "%WARN%"
call :elog .
set "_sp_multi="
if "!SP_SAMEDRIVE!" == "1" if not "!SP_COUNT!" == "1" set "_sp_multi=1"
if defined _sp_multi (
    call :elog "%WARN% !extm31.%LNG%! %YEL%!SP_DRIVE!%RES% (!extm32.%LNG%! %YEL%!SP_FREE!%RES%, !extm33.%LNG%! ~%YEL%!SP_TOTAL!%RES% - !extm38.%LNG%! / ~%YEL%!SP_DEL!%RES% - !extm39.%LNG%! %YEL%!SP_MAXNAME!%RES%)."
) else (
    call :elog "%WARN% !extm31.%LNG%! %YEL%!SP_DRIVE!%RES% (!extm32.%LNG%! %YEL%!SP_FREE!%RES%, !extm33.%LNG%! ~%YEL%!SP_TOTAL!%RES% - %YEL%!SP_MAXNAME!%RES%)."
)
call :choiceEx "         !extm37.%LNG%! !ENTERYN.%LNG%! " "OSJYN" "N" "-1" "-rawMsg"
set "_sp_ans=n"
if errorlevel 5 (
    set "_sp_ans=n"
) else if errorlevel 1 (
    set "_sp_ans=y"
)
if /i not "!_sp_ans!" == "y" goto :_space_abort
goto :_space_check_done

:_space_fit_if_del
call :elog "%WARN%"
call :elog .
call :elog "%WARN% !extm31.%LNG%! %YEL%!SP_DRIVE!%RES% (!extm32.%LNG%! %YEL%!SP_FREE!%RES%, !extm33.%LNG%! ~%YEL%!SP_TOTAL!%RES% - !extm38.%LNG%!)."
call :elog "%INFO% !extm34.%LNG%! ~%YEL%!SP_DEL!%RES% (!extm39.%LNG%! %YEL%!SP_MAXNAME!%RES%), !extm35.%LNG%!"
call :choiceEx "         !extm36.%LNG%! !ENTERYN.%LNG%! " "OSJYN" "N" "-1" "-rawMsg"
set "_sp_ans=n"
if errorlevel 5 (
    set "_sp_ans=n"
) else if errorlevel 1 (
    set "_sp_ans=y"
)
if /i "!_sp_ans!" == "y" (
    set "delrpa=y"
    call :elog "    %YEL%!extm3.%LNG%!%RES%"
    goto :_space_check_done
)
call :choiceEx "         !extm37.%LNG%! !ENTERYN.%LNG%! " "OSJYN" "N" "-1" "-rawMsg"
set "_sp_ans=n"
if errorlevel 5 (
    set "_sp_ans=n"
) else if errorlevel 1 (
    set "_sp_ans=y"
)
if /i not "!_sp_ans!" == "y" goto :_space_abort
goto :_space_check_done

:_space_check_del_mode
:: Delete archives IS enabled
if "!SP_FITS_DEL!" == "1" goto :_space_check_ok
call :elog "%WARN%"
call :elog .
if "!SP_SAMEDRIVE!" == "1" (
    call :elog "%WARN% !extm31.%LNG%! %YEL%!SP_DRIVE!%RES% (!extm32.%LNG%! %YEL%!SP_FREE!%RES%, !extm33.%LNG%! ~%YEL%!SP_DEL!%RES% - !extm39.%LNG%! %YEL%!SP_MAXNAME!%RES%)."
) else (
    call :elog "%WARN% !extm31.%LNG%! %YEL%!SP_DRIVE!%RES% (!extm32.%LNG%! %YEL%!SP_FREE!%RES%, !extm33.%LNG%! ~%YEL%!SP_TOTAL!%RES% - !extm38.%LNG%!)."
)
call :choiceEx "         !extm37.%LNG%! !ENTERYN.%LNG%! " "OSJYN" "N" "-1" "-rawMsg"
set "_sp_ans=n"
if errorlevel 5 (
    set "_sp_ans=n"
) else if errorlevel 1 (
    set "_sp_ans=y"
)
if /i not "!_sp_ans!" == "y" goto :_space_abort
goto :_space_check_done

:_space_abort
set "_enospc_abort=1"
call :elog "%NOK%" "%RED%!extm28.%LNG%!%RES%"
goto :rpa_cleanup

:_space_check_failed
call :elog "%SKIP%"
goto :_space_check_done

:_space_check_ok
call :elog "%OK%"
:_space_check_done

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
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHByaW50X2Z1bmN0aW9uDQoNCmltcG9ydCBzeXMNCmltcG9ydCBvcw0KaW1wb3J0IHpsaWINCmltcG9ydCBwaWNrbGUNCmltcG9ydCBlcnJubw0KaW1wb3J0IHRocmVhZGluZw0KZnJvbSBjb2xsZWN0aW9ucyBpbXBvcnQgZGVxdWUNCg0KaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzOg0KICAgIGRlZiBfdW5pY29kZSh0ZXh0KToNCiAgICAgICAgcmV0dXJuIHRleHQNCg0KICAgIGRlZiBfcHJpbnRhYmxlKHRleHQpOg0KICAgICAgICByZXR1cm4gdGV4dA0KDQogICAgZGVmIF91bm1hbmdsZShkYXRhKToNCiAgICAgICAgaWYgdHlwZShkYXRhKSA9PSBieXRlczoNCiAgICAgICAgICAgIHJldHVybiBkYXRhDQogICAgICAgIHJldHVybiBkYXRhLmVuY29kZSgnbGF0aW4xJykNCg0KICAgIGRlZiBfdW5waWNrbGUoZGF0YSk6DQogICAgICAgICMgU3BlY2lmeSBsYXRpbjEgZW5jb2RpbmcgdG8gcHJldmVudCByYXcgYnl0ZSB2YWx1ZXMgZnJvbSBjYXVzaW5nIGFuIEFTQ0lJIGRlY29kZSBlcnJvci4NCiAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhkYXRhLCBlbmNvZGluZz0nbGF0aW4xJykNCmVsaWYgc3lzLnZlcnNpb25faW5mb1swXSA9PSAyOg0KICAgIGRlZiBfdW5pY29kZSh0ZXh0KToNCiAgICAgICAgaWYgaXNpbnN0YW5jZSh0ZXh0LCB1bmljb2RlKToNCiAgICAgICAgICAgIHJldHVybiB0ZXh0DQogICAgICAgIHJldHVybiB0ZXh0LmRlY29kZSgndXRmLTgnKQ0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0LmVuY29kZSgndXRmLTgnKQ0KDQogICAgZGVmIF91bm1hbmdsZShkYXRhKToNCiAgICAgICAgcmV0dXJuIGRhdGENCg0KICAgIGRlZiBfdW5waWNrbGUoZGF0YSk6DQogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMoZGF0YSkNCg0KDQpFWElUX0VOT1NQQyA9IDI4DQoNCl9BTlNJX1dBUk4gPSB1J1sgXHgxYlszODs1OzIwOG1XQVJOXHgxYlswbSBdJw0KX0FOU0lfSU5GTyA9IHUnWyBceDFiWzk2bUlORk9ceDFiWzBtIF0nDQpfQU5TSV9ZRUwgPSB1J1x4MWJbOTNtJw0KX0FOU0lfUkVTID0gdSdceDFiWzBtJw0KDQpfRU5PU1BDX01TR1MgPSB7DQogICAgJ2VuJzogew0KICAgICAgICAnaGRyJzogdSdObyBzcGFjZSBsZWZ0IG9uIGRyaXZlIHtkcml2ZX0gKHtmcmVlfSBmcmVlKSB3aGlsZSB1bnBhY2tpbmc6IHtuYW1lfScsDQogICAgICAgICdhc2snOiB1J0ZyZWUgdXAgZGlzayBzcGFjZSBhbmQgcHJlc3MgW1ldIHRvIGNvbnRpbnVlLCBvciBbTl0gdG8gY2FuY2VsIGFuZCByZW1vdmUgZXh0cmFjdGVkIGZpbGVzOiAnLA0KICAgICAgICAnY2xlYW5lZCc6IHUnUmVtb3ZlZCB7ZmlsZXN9IGV4dHJhY3RlZCBmaWxlKHMpICh7ZnJlZWR9IGZyZWVkKSBhbmQge2RpcnN9IGZvbGRlcihzKS4nLA0KICAgICAgICAnY2xlYW5lZF9ub25lJzogdSdObyBuZXdseSBleHRyYWN0ZWQgZmlsZXMgY291bGQgYmUgcmVtb3ZlZCBhdXRvbWF0aWNhbGx5LicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0NvdWxkIG5vdCByZW1vdmUgYWxsIGV4dHJhY3RlZCBmaWxlcyBhdXRvbWF0aWNhbGx5LicsDQogICAgICAgICdtYW51YWxfZGlycyc6IHUnQ3JlYXRlZCBmb2xkZXJzICh5b3UgY2FuIGRlbGV0ZSB0aGVtIG1hbnVhbGx5IHRvIGZyZWUgc3BhY2UpOicsDQogICAgICAgICdtYW51YWxfZmlsZXMnOiB1J0ZpbGVzIHRoYXQgY291bGQgbm90IGJlIHJlbW92ZWQ6JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBhbmQge259IG1vcmUnLA0KICAgIH0sDQogICAgJ2ZyJzogew0KICAgICAgICAnaGRyJzogdSdFc3BhY2UgZGlzcXVlIGluc3VmZmlzYW50IHN1ciBsZSBsZWN0ZXVyIHtkcml2ZX0gKHtmcmVlfSBsaWJyZSkgbG9ycyBkZSBsYSBkXHUwMGU5Y29tcHJlc3Npb24gZGUgOiB7bmFtZX0nLA0KICAgICAgICAnYXNrJzogdSdMaWJcdTAwZTlyZXogZGUgbFwnZXNwYWNlIGRpc3F1ZSBldCBhcHB1eWV6IHN1ciBbT10gcG91ciBjb250aW51ZXIsIG91IFtOXSBwb3VyIGFubnVsZXIgZXQgc3VwcHJpbWVyIGxlcyBmaWNoaWVycyBleHRyYWl0cyA6ICcsDQogICAgICAgICdjbGVhbmVkJzogdSd7ZmlsZXN9IGZpY2hpZXIocykgZXh0cmFpdChzKSAoe2ZyZWVkfSBsaWJcdTAwZTlyXHUwMGU5cykgZXQge2RpcnN9IGRvc3NpZXIocykgc3VwcHJpbVx1MDBlOShzKS4nLA0KICAgICAgICAnY2xlYW5lZF9ub25lJzogdSdBdWN1biBmaWNoaWVyIG5vdXZlbGxlbWVudCBleHRyYWl0IG5cJ2EgcHUgXHUwMGVhdHJlIHN1cHByaW1cdTAwZTkgYXV0b21hdGlxdWVtZW50LicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0ltcG9zc2libGUgZGUgc3VwcHJpbWVyIGF1dG9tYXRpcXVlbWVudCB0b3VzIGxlcyBmaWNoaWVycyBleHRyYWl0cy4nLA0KICAgICAgICAnbWFudWFsX2RpcnMnOiB1J0Rvc3NpZXJzIGNyXHUwMGU5XHUwMGU5cyAodm91cyBwb3V2ZXogbGVzIHN1cHByaW1lciBtYW51ZWxsZW1lbnQgcG91ciBsaWJcdTAwZTlyZXIgZGUgbFwnZXNwYWNlKSA6JywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnRmljaGllcnMgcXVpIG5cJ29udCBwYXMgcHUgXHUwMGVhdHJlIHN1cHByaW1cdTAwZTlzIDonLA0KICAgICAgICAnbW9yZSc6IHUnLi4uIGV0IHtufSBkZSBwbHVzJywNCiAgICB9LA0KICAgICdlcyc6IHsNCiAgICAgICAgJ2hkcic6IHUnTm8gcXVlZGEgZXNwYWNpbyBlbiBsYSB1bmlkYWQge2RyaXZlfSAoe2ZyZWV9IGxpYnJlcykgYWwgZGVzY29tcHJpbWlyOiB7bmFtZX0nLA0KICAgICAgICAnYXNrJzogdSdMaWJlcmUgZXNwYWNpbyBlbiBkaXNjbyB5IHByZXNpb25lIFtTXSBwYXJhIGNvbnRpbnVhciwgbyBbTl0gcGFyYSBjYW5jZWxhciB5IGVsaW1pbmFyIGxvcyBhcmNoaXZvcyBleHRyYVx1MDBlZGRvczogJywNCiAgICAgICAgJ2NsZWFuZWQnOiB1J1NlIGVsaW1pbmFyb24ge2ZpbGVzfSBhcmNoaXZvKHMpIGV4dHJhXHUwMGVkZG8ocykgKHtmcmVlZH0gbGliZXJhZG9zKSB5IHtkaXJzfSBjYXJwZXRhKHMpLicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J05vIHNlIHB1ZGllcm9uIGVsaW1pbmFyIGF1dG9tXHUwMGUxdGljYW1lbnRlIGFyY2hpdm9zIHJlY2lcdTAwZTluIGV4dHJhXHUwMGVkZG9zLicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J05vIHNlIHB1ZGllcm9uIGVsaW1pbmFyIGF1dG9tXHUwMGUxdGljYW1lbnRlIHRvZG9zIGxvcyBhcmNoaXZvcyBleHRyYVx1MDBlZGRvcy4nLA0KICAgICAgICAnbWFudWFsX2RpcnMnOiB1J0NhcnBldGFzIGNyZWFkYXMgKHB1ZWRlIGVsaW1pbmFybGFzIG1hbnVhbG1lbnRlIHBhcmEgbGliZXJhciBlc3BhY2lvKTonLA0KICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdBcmNoaXZvcyBxdWUgbm8gc2UgcHVkaWVyb24gZWxpbWluYXI6JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiB5IHtufSBtXHUwMGUxcycsDQogICAgfSwNCiAgICAnaXQnOiB7DQogICAgICAgICdoZHInOiB1J1NwYXppbyBpbnN1ZmZpY2llbnRlIHN1bGxcJ3VuaXRcdTAwZTAge2RyaXZlfSAoe2ZyZWV9IGxpYmVyaSkgZHVyYW50ZSBsXCdlc3RyYXppb25lIGRpOiB7bmFtZX0nLA0KICAgICAgICAnYXNrJzogdSdMaWJlcmEgc3BhemlvIHN1IGRpc2NvIGUgcHJlbWkgW1NdIHBlciBjb250aW51YXJlLCBvcHB1cmUgW05dIHBlciBhbm51bGxhcmUgZSByaW11b3ZlcmUgaSBmaWxlIGVzdHJhdHRpOiAnLA0KICAgICAgICAnY2xlYW5lZCc6IHUnUmltb3NzaSB7ZmlsZXN9IGZpbGUgZXN0cmF0dGkgKHtmcmVlZH0gbGliZXJhdGkpIGUge2RpcnN9IGNhcnRlbGxhL2UuJywNCiAgICAgICAgJ2NsZWFuZWRfbm9uZSc6IHUnSW1wb3NzaWJpbGUgcmltdW92ZXJlIGF1dG9tYXRpY2FtZW50ZSBpIGZpbGUgYXBwZW5hIGVzdHJhdHRpLicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0ltcG9zc2liaWxlIHJpbXVvdmVyZSBhdXRvbWF0aWNhbWVudGUgdHV0dGkgaSBmaWxlIGVzdHJhdHRpLicsDQogICAgICAgICdtYW51YWxfZGlycyc6IHUnQ2FydGVsbGUgY3JlYXRlIChwdW9pIGVsaW1pbmFybGUgbWFudWFsbWVudGUgcGVyIGxpYmVyYXJlIHNwYXppbyk6JywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnRmlsZSBjaGUgbm9uIFx1MDBlOCBzdGF0byBwb3NzaWJpbGUgcmltdW92ZXJlOicsDQogICAgICAgICdtb3JlJzogdScuLi4gZSBhbHRyaSB7bn0nLA0KICAgIH0sDQogICAgJ2RlJzogew0KICAgICAgICAnaGRyJzogdSdLZWluIFNwZWljaGVycGxhdHogbWVociBhdWYgTGF1Zndlcmsge2RyaXZlfSAoe2ZyZWV9IGZyZWkpIGJlaW0gRW50cGFja2VuIHZvbjoge25hbWV9JywNCiAgICAgICAgJ2Fzayc6IHUnR2ViZW4gU2llIFNwZWljaGVycGxhdHogZnJlaSB1bmQgZHJcdTAwZmNja2VuIFNpZSBbSl0genVtIEZvcnRmYWhyZW4gb2RlciBbTl0genVtIEFiYnJlY2hlbiB1bmQgTFx1MDBmNnNjaGVuIGRlciBlbnRwYWNrdGVuIERhdGVpZW46ICcsDQogICAgICAgICdjbGVhbmVkJzogdSd7ZmlsZXN9IGVudHBhY2t0ZSBEYXRlaShlbikgKHtmcmVlZH0gZnJlaWdlZ2ViZW4pIHVuZCB7ZGlyc30gT3JkbmVyIGVudGZlcm50LicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J0VzIGtvbm50ZW4ga2VpbmUgbmV1IGVudHBhY2t0ZW4gRGF0ZWllbiBhdXRvbWF0aXNjaCBlbnRmZXJudCB3ZXJkZW4uJywNCiAgICAgICAgJ3BhcnRpYWxfd2Fybic6IHUnRXMga29ubnRlbiBuaWNodCBhbGxlIGVudHBhY2t0ZW4gRGF0ZWllbiBhdXRvbWF0aXNjaCBlbnRmZXJudCB3ZXJkZW4uJywNCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdFcnN0ZWxsdGUgT3JkbmVyIChTaWUga1x1MDBmNm5uZW4gc2llIG1hbnVlbGwgbFx1MDBmNnNjaGVuLCB1bSBTcGVpY2hlcnBsYXR6IGZyZWl6dWdlYmVuKTonLA0KICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdEYXRlaWVuLCBkaWUgbmljaHQgZW50ZmVybnQgd2VyZGVuIGtvbm50ZW46JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiB1bmQge259IHdlaXRlcmUnLA0KICAgIH0sDQogICAgJ3J1Jzogew0KICAgICAgICAnaGRyJzogdSdcdTA0MWRcdTA0MzVcdTA0MzRcdTA0M2VcdTA0NDFcdTA0NDJcdTA0MzBcdTA0NDJcdTA0M2VcdTA0NDdcdTA0M2RcdTA0M2UgXHUwNDNjXHUwNDM1XHUwNDQxXHUwNDQyXHUwNDMwIFx1MDQzZFx1MDQzMCBcdTA0MzRcdTA0MzhcdTA0NDFcdTA0M2FcdTA0MzUge2RyaXZlfSAoXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDNkXHUwNDNlIHtmcmVlfSkgXHUwNDNmXHUwNDQwXHUwNDM4IFx1MDQ0MFx1MDQzMFx1MDQ0MVx1MDQzZlx1MDQzMFx1MDQzYVx1MDQzZVx1MDQzMlx1MDQzYVx1MDQzNToge25hbWV9JywNCiAgICAgICAgJ2Fzayc6IHUnXHUwNDFlXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDM4XHUwNDQyXHUwNDM1IFx1MDQzY1x1MDQzNVx1MDQ0MVx1MDQ0Mlx1MDQzZSBcdTA0M2RcdTA0MzAgXHUwNDM0XHUwNDM4XHUwNDQxXHUwNDNhXHUwNDM1IFx1MDQzOCBcdTA0M2RcdTA0MzBcdTA0MzZcdTA0M2NcdTA0MzhcdTA0NDJcdTA0MzUgW1ldIFx1MDQzNFx1MDQzYlx1MDQ0ZiBcdTA0M2ZcdTA0NDBcdTA0M2VcdTA0MzRcdTA0M2VcdTA0M2JcdTA0MzZcdTA0MzVcdTA0M2RcdTA0MzhcdTA0NGYgXHUwNDM4XHUwNDNiXHUw"
        <nul set /p="NDM4IFtOXSBcdTA0MzRcdTA0M2JcdTA0NGYgXHUwNDNlXHUwNDQyXHUwNDNjXHUwNDM1XHUwNDNkXHUwNDRiIFx1MDQzOCBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0MzVcdTA0M2RcdTA0MzhcdTA0NGYgXHUwNDM4XHUwNDM3XHUwNDMyXHUwNDNiXHUwNDM1XHUwNDQ3XHUwNDUxXHUwNDNkXHUwNDNkXHUwNDRiXHUwNDQ1IFx1MDQ0NFx1MDQzMFx1MDQzOVx1MDQzYlx1MDQzZVx1MDQzMjogJywNCiAgICAgICAgJ2NsZWFuZWQnOiB1J1x1MDQyM1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzNVx1MDQzZFx1MDQzZSBcdTA0MzhcdTA0MzdcdTA0MzJcdTA0M2JcdTA0MzVcdTA0NDdcdTA0NTFcdTA0M2RcdTA0M2RcdTA0NGJcdTA0NDUgXHUwNDQ0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDNlXHUwNDMyOiB7ZmlsZXN9IChcdTA0M2VcdTA0NDFcdTA0MzJcdTA0M2VcdTA0MzFcdTA0M2VcdTA0MzZcdTA0MzRcdTA0MzVcdTA0M2RcdTA0M2Uge2ZyZWVkfSkgXHUwNDM4IFx1MDQzZlx1MDQzMFx1MDQzZlx1MDQzZVx1MDQzYToge2RpcnN9LicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J1x1MDQxZFx1MDQzNSBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0M2VcdTA0NDFcdTA0NGMgXHUwNDMwXHUwNDMyXHUwNDQyXHUwNDNlXHUwNDNjXHUwNDMwXHUwNDQyXHUwNDM4XHUwNDQ3XHUwNDM1XHUwNDQxXHUwNDNhXHUwNDM4IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzOFx1MDQ0Mlx1MDQ0YyBcdTA0MzJcdTA0M2RcdTA0M2VcdTA0MzJcdTA0NGMgXHUwNDM4XHUwNDM3XHUwNDMyXHUwNDNiXHUwNDM1XHUwNDQ3XHUwNDUxXHUwNDNkXHUwNDNkXHUwNDRiXHUwNDM1IFx1MDQ0NFx1MDQzMFx1MDQzOVx1MDQzYlx1MDQ0Yi4nLA0KICAgICAgICAncGFydGlhbF93YXJuJzogdSdcdTA0MWRcdTA0MzUgXHUwNDQzXHUwNDM0XHUwNDMwXHUwNDNiXHUwNDNlXHUwNDQxXHUwNDRjIFx1MDQzMFx1MDQzMlx1MDQ0Mlx1MDQzZVx1MDQzY1x1MDQzMFx1MDQ0Mlx1MDQzOFx1MDQ0N1x1MDQzNVx1MDQ0MVx1MDQzYVx1MDQzOCBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0MzhcdTA0NDJcdTA0NGMgXHUwNDMyXHUwNDQxXHUwNDM1IFx1MDQzOFx1MDQzN1x1MDQzMlx1MDQzYlx1MDQzNVx1MDQ0N1x1MDQ1MVx1MDQzZFx1MDQzZFx1MDQ0Ylx1MDQzNSBcdTA0NDRcdTA0MzBcdTA0MzlcdTA0M2JcdTA0NGIuJywNCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdcdTA0MjFcdTA0M2VcdTA0MzdcdTA0MzRcdTA0MzBcdTA0M2RcdTA0M2RcdTA0NGJcdTA0MzUgXHUwNDNmXHUwNDMwXHUwNDNmXHUwNDNhXHUwNDM4IChcdTA0MzJcdTA0NGIgXHUwNDNjXHUwNDNlXHUwNDM2XHUwNDM1XHUwNDQyXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzOFx1MDQ0Mlx1MDQ0YyBcdTA0MzhcdTA0NDUgXHUwNDMyXHUwNDQwXHUwNDQzXHUwNDQ3XHUwNDNkXHUwNDQzXHUwNDRlLCBcdTA0NDdcdTA0NDJcdTA0M2VcdTA0MzFcdTA0NGIgXHUwNDNlXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDM4XHUwNDQyXHUwNDRjIFx1MDQzY1x1MDQzNVx1MDQ0MVx1MDQ0Mlx1MDQzZSk6JywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnXHUwNDI0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDRiLCBcdTA0M2FcdTA0M2VcdTA0NDJcdTA0M2VcdTA0NDBcdTA0NGJcdTA0MzUgXHUwNDNkXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzZVx1MDQ0MVx1MDQ0YyBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0MzhcdTA0NDJcdTA0NGM6JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBcdTA0MzggXHUwNDM1XHUwNDQ5XHUwNDUxIHtufScsDQogICAgfSwNCiAgICAnemgnOiB7DQogICAgICAgICdoZHInOiB1J1x1ODllM1x1NTMwNSB7bmFtZX0gXHU2NWY2XHU5YTcxXHU1MmE4XHU1NjY4IHtkcml2ZX0gXHU3YTdhXHU5NWY0XHU0ZTBkXHU4ZGIzXHVmZjA4XHU1MjY5XHU0ZjU5IHtmcmVlfVx1ZmYwOScsDQogICAgICAgICdhc2snOiB1J1x1OGJmN1x1OTFjYVx1NjUzZVx1NzhjMVx1NzZkOFx1N2E3YVx1OTVmNFx1NTQwZVx1NjMwOSBbWV0gXHU3ZWU3XHU3ZWVkXHVmZjBjXHU2MjE2XHU2MzA5IFtOXSBcdTUzZDZcdTZkODhcdTVlNzZcdTUyMjBcdTk2NjRcdTVkZjJcdTYzZDBcdTUzZDZcdTc2ODRcdTY1ODdcdTRlZjZcdWZmMWEnLA0KICAgICAgICAnY2xlYW5lZCc6IHUnXHU1ZGYyXHU1MjIwXHU5NjY0IHtmaWxlc30gXHU0ZTJhXHU1ZGYyXHU2M2QwXHU1M2Q2XHU3Njg0XHU2NTg3XHU0ZWY2XHVmZjA4XHU5MWNhXHU2NTNlIHtmcmVlZH1cdWZmMDlcdTU0OGMge2RpcnN9IFx1NGUyYVx1NjU4N1x1NGVmNlx1NTkzOVx1MzAwMicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J1x1NjVlMFx1NmNkNVx1ODFlYVx1NTJhOFx1NTIyMFx1OTY2NFx1NjViMFx1NjNkMFx1NTNkNlx1NzY4NFx1NjU4N1x1NGVmNlx1MzAwMicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J1x1NjVlMFx1NmNkNVx1ODFlYVx1NTJhOFx1NTIyMFx1OTY2NFx1NjI0MFx1NjcwOVx1NWRmMlx1NjNkMFx1NTNkNlx1NzY4NFx1NjU4N1x1NGVmNlx1MzAwMicsDQogICAgICAgICdtYW51YWxfZGlycyc6IHUnXHU1ZGYyXHU1MjFiXHU1ZWZhXHU3Njg0XHU2NTg3XHU0ZWY2XHU1OTM5XHVmZjA4XHU2MGE4XHU1M2VmXHU0ZWU1XHU2MjRiXHU1MmE4XHU1MjIwXHU5NjY0XHU0ZWU1XHU5MWNhXHU2NTNlXHU3YTdhXHU5NWY0XHVmZjA5XHVmZjFhJywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnXHU2NWUwXHU2Y2Q1XHU1MjIwXHU5NjY0XHU3Njg0XHU2NTg3XHU0ZWY2XHVmZjFhJywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBcdTRlZTVcdTUzY2FcdTUzZTZcdTU5MTYge259IFx1OTg3OScsDQogICAgfSwNCn0NCg0KDQpkZWYgX3RvX3RleHQocyk6DQogICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzOg0KICAgICAgICBpZiBpc2luc3RhbmNlKHMsIGJ5dGVzKToNCiAgICAgICAgICAgIHJldHVybiBzLmRlY29kZSgndXRmLTgnLCAncmVwbGFjZScpDQogICAgICAgIHJldHVybiBzDQogICAgaWYgaXNpbnN0YW5jZShzLCB1bmljb2RlKToNCiAgICAgICAgcmV0dXJuIHMNCiAgICByZXR1cm4gcy5kZWNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQ0KDQoNCmRlZiBfZ2V0X2xhbmcoKToNCiAgICBsbmcgPSAob3MuZW52aXJvbi5nZXQoJ0xORycpIG9yICdlbicpLnN0cmlwKCkubG93ZXIoKVs6Ml0NCiAgICByZXR1cm4gbG5nIGlmIGxuZyBpbiBfRU5PU1BDX01TR1MgZWxzZSAnZW4nDQoNCg0KZGVmIF9pc19lbm9zcGMoZXhjKToNCiAgICBpZiBnZXRhdHRyKGV4YywgJ2Vycm5vJywgTm9uZSkgPT0gZXJybm8uRU5PU1BDOg0KICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgIGlmIGdldGF0dHIoZXhjLCAnd2luZXJyb3InLCBOb25lKSBpbiAoMzksIDExMik6DQogICAgICAgIHJldHVybiBUcnVlDQogICAgcmV0dXJuIEZhbHNlDQoNCg0KZGVmIF9zYWZlX3N0ZGVycihtc2cpOg0KICAgIHRyeToNCiAgICAgICAgcHJpbnQobXNnLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKToNCiAgICAgICAgcGFzcw0KDQoNCmRlZiBfZ2V0X2ZyZWVfc3BhY2UocGF0aCk6DQogICAgdHJ5Og0KICAgICAgICB0YXJnZXQgPSBvcy5wYXRoLmFic3BhdGgocGF0aCkNCiAgICAgICAgd2hpbGUgdGFyZ2V0IGFuZCBub3Qgb3MucGF0aC5leGlzdHModGFyZ2V0KToNCiAgICAgICAgICAgIHBhcmVudCA9IG9zLnBhdGguZGlybmFtZSh0YXJnZXQpDQogICAgICAgICAgICBpZiBwYXJlbnQgPT0gdGFyZ2V0Og0KICAgICAgICAgICAgICAgIGJyZWFrDQogICAgICAgICAgICB0YXJnZXQgPSBwYXJlbnQNCiAgICAgICAgaWYgb3MubmFtZSA9PSAnbnQnOg0KICAgICAgICAgICAgaW1wb3J0IGN0eXBlcw0KICAgICAgICAgICAgZnJlZV9ieXRlcyA9IGN0eXBlcy5jX3Vsb25nbG9uZygwKQ0KICAgICAgICAgICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA8IDMgYW5kIG5vdCBpc2luc3RhbmNlKHRhcmdldCwgdW5pY29kZSk6DQogICAgICAgICAgICAgICAgdGFyZ2V0ID0gdGFyZ2V0LmRlY29kZShzeXMuZ2V0ZmlsZXN5c3RlbWVuY29kaW5nKCkgb3IgJ21iY3MnLCAncmVwbGFjZScpDQogICAgICAgICAgICByZXMgPSBjdHlwZXMud2luZGxsLmtlcm5lbDMyLkdldERpc2tGcmVlU3BhY2VFeFcoDQogICAgICAgICAgICAgICAgY3R5cGVzLmNfd2NoYXJfcCh0YXJnZXQpLCBjdHlwZXMuYnlyZWYoZnJlZV9ieXRlcyksIE5vbmUsIE5vbmUNCiAgICAgICAgICAgICkNCiAgICAgICAgICAgIGlmIHJlczoNCiAgICAgICAgICAgICAgICByZXR1cm4gZnJlZV9ieXRlcy52YWx1ZQ0KICAgICAgICBlbGlmIGhhc2F0dHIob3MsICdzdGF0dmZzJyk6DQogICAgICAgICAgICBzdCA9IG9zLnN0YXR2ZnModGFyZ2V0KQ0KICAgICAgICAgICAgcmV0dXJuIHN0LmZfYmF2YWlsICogc3QuZl9mcnNpemUNCiAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICBwYXNzDQogICAgcmV0dXJuIE5vbmUNCg0KDQpkZWYgX2ZtdF9ieXRlcyhuKToNCiAgICBpZiBuIGlzIE5vbmU6DQogICAgICAgIHJldHVybiAnPycNCiAgICBuID0gZmxvYXQobikNCiAgICBmb3IgdW5pdCBpbiAoJ0InLCAnS0InLCAnTUInLCAnR0InLCAnVEInKToNCiAgICAgICAgaWYgbiA8IDEwMjQuMCBvciB1bml0ID09ICdUQic6DQogICAgICAgICAgICBpZiB1bml0ID09ICdCJzoNCiAgICAgICAgICAgICAgICByZXR1cm4gJyVkIEInICUgaW50KG4pDQogICAgICAgICAgICByZXR1cm4gJyUuMWYgJXMnICUgKG4sIHVuaXQpDQogICAgICAgIG4gLz0gMTAyNC4wDQogICAgcmV0dXJuICclZCBCJyAlIGludChuKQ0KDQoNCmRlZiBfY29uc29sZV93cml0ZSh0ZXh0KToNCiAgICB0ZXh0ID0gX3RvX3RleHQodGV4dCkNCiAgICBpbnRlcmFjdGl2ZSA9IChvcy5uYW1lID09ICdudCcgYW5kIHN5cy5zdGRpbiBpcyBub3QgTm9uZSBhbmQgc3lzLnN0ZGluLmlzYXR0eSgpKQ0KICAgIGlmIGludGVyYWN0aXZlOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBpbXBvcnQgY3R5cGVzDQogICAgICAgICAgICBpbXBvcnQgbXN2Y3J0DQogICAgICAgICAgICB3aXRoIG9wZW4oJ0NPTk9VVCQnLCAnd2InLCAwKSBhcyBjb246DQogICAgICAgICAgICAgICAgaGFuZGxlID0gbXN2Y3J0LmdldF9vc2ZoYW5kbGUoY29uLmZpbGVubygpKQ0KICAgICAgICAgICAgICAgIGtlcm5lbDMyID0gY3R5cGVzLndpbmRsbC5rZXJuZWwzMg0KICAgICAgICAgICAgICAgIHdyaXRlX2NvbnNvbGUgPSBrZXJuZWwzMi5Xcml0ZUNvbnNvbGVXDQogICAgICAgICAgICAgICAgd3JpdGVfY29uc29sZS5hcmd0eXBlcyA9IFsNCiAgICAgICAgICAgICAgICAgICAgY3R5cGVzLmNfdm9pZF9wLCBjdHlwZXMuY193Y2hhcl9wLCBjdHlwZXMuY191bG9uZywNCiAgICAgICAgICAgICAgICAgICAgY3R5cGVzLlBPSU5URVIoY3R5cGVzLmNfdWxvbmcpLCBjdHlwZXMuY192b2lkX3ANCiAgICAgICAgICAgICAgICBdDQogICAgICAgICAgICAgICAgd3JpdGVfY29uc29sZS5yZXN0eXBlID0gY3R5cGVzLmNfaW50DQogICAgICAgICAgICAgICAgd3JpdHRlbiA9IGN0eXBlcy5jX3Vsb25nKDApDQogICAgICAgICAgICAgICAgaWYgd3JpdGVfY29uc29sZShjdHlwZXMuY192b2lkX3AoaGFuZGxlKSwgdGV4dCwgbGVuKHRleHQpLCBjdHlwZXMuYnlyZWYod3JpdHRlbiks"
        <nul set /p="IE5vbmUpOg0KICAgICAgICAgICAgICAgICAgICByZXR1cm4NCiAgICAgICAgICAgICAgICBjcCA9IGtlcm5lbDMyLkdldENvbnNvbGVPdXRwdXRDUCgpIG9yIDY1MDAxDQogICAgICAgICAgICAgICAgZW5jID0gJ3V0Zi04JyBpZiBjcCA9PSA2NTAwMSBlbHNlICgnY3AlZCcgJSBjcCkNCiAgICAgICAgICAgICAgICBjb24ud3JpdGUodGV4dC5lbmNvZGUoZW5jLCAncmVwbGFjZScpKQ0KICAgICAgICAgICAgICAgIHJldHVybg0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgcGFzcw0KICAgIHRyeToNCiAgICAgICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA8IDM6DQogICAgICAgICAgICBzeXMuc3RkZXJyLndyaXRlKHRleHQuZW5jb2RlKCd1dGYtOCcsICdyZXBsYWNlJykpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBzeXMuc3RkZXJyLndyaXRlKHRleHQpDQogICAgICAgIHN5cy5zdGRlcnIuZmx1c2goKQ0KICAgIGV4Y2VwdCAoSU9FcnJvciwgT1NFcnJvcik6DQogICAgICAgIHBhc3MNCg0KDQpkZWYgX2NvbnNvbGVfcmVhZF95bigpOg0KICAgIHllc19jaGFycyA9IHUnWU9TSicNCiAgICBpZiBvcy5uYW1lID09ICdudCcgYW5kIHN5cy5zdGRpbiBpcyBub3QgTm9uZSBhbmQgc3lzLnN0ZGluLmlzYXR0eSgpOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBpbXBvcnQgbXN2Y3J0DQogICAgICAgICAgICB3aGlsZSBtc3ZjcnQua2JoaXQoKToNCiAgICAgICAgICAgICAgICBjaCA9IG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICAgICAgICAgIGlmIGNoIGluICh1J1x4MDAnLCB1J1x4ZTAnKSBhbmQgbXN2Y3J0LmtiaGl0KCk6DQogICAgICAgICAgICAgICAgICAgIG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICAgICAgd2hpbGUgVHJ1ZToNCiAgICAgICAgICAgICAgICBjaCA9IG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICAgICAgICAgIGlmIGNoIGluICh1J1x4MDAnLCB1J1x4ZTAnKToNCiAgICAgICAgICAgICAgICAgICAgbXN2Y3J0LmdldHdjaCgpDQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgaWYgY2ggPT0gdSdceDAzJzoNCiAgICAgICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodSdOXHJcbicpDQogICAgICAgICAgICAgICAgICAgIHJldHVybiBGYWxzZQ0KICAgICAgICAgICAgICAgIHVwID0gY2gudXBwZXIoKQ0KICAgICAgICAgICAgICAgIGlmIHVwIGluIHllc19jaGFyczoNCiAgICAgICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodXAgKyB1J1xyXG4nKQ0KICAgICAgICAgICAgICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgICAgICAgICAgICAgIGlmIHVwID09IHUnTic6DQogICAgICAgICAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHUnTlxyXG4nKQ0KICAgICAgICAgICAgICAgICAgICByZXR1cm4gRmFsc2UNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHBhc3MNCiAgICB0cnk6DQogICAgICAgIGxpbmUgPSBzeXMuc3RkaW4ucmVhZGxpbmUoKSBpZiBzeXMuc3RkaW4gaXMgbm90IE5vbmUgZWxzZSAnJw0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIGxpbmUgPSAnJw0KICAgIGlmIG5vdCBsaW5lOg0KICAgICAgICBfY29uc29sZV93cml0ZSh1J05cclxuJykNCiAgICAgICAgcmV0dXJuIEZhbHNlDQogICAgYW5zID0gX3RvX3RleHQobGluZSkuc3RyaXAoKS51cHBlcigpDQogICAgaWYgYW5zIGFuZCBhbnNbMF0gaW4geWVzX2NoYXJzOg0KICAgICAgICBfY29uc29sZV93cml0ZShhbnNbMF0gKyB1J1xyXG4nKQ0KICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgIF9jb25zb2xlX3dyaXRlKHUnTlxyXG4nKQ0KICAgIHJldHVybiBGYWxzZQ0KDQoNCmRlZiBfcHJvbXB0X2Vub3NwYyhhcmNoaXZlX3BhdGgsIG91dHB1dCk6DQogICAgbXNncyA9IF9FTk9TUENfTVNHU1tfZ2V0X2xhbmcoKV0NCiAgICBhYnNfb3V0ID0gb3MucGF0aC5hYnNwYXRoKG91dHB1dCkNCiAgICBkcml2ZSA9IG9zLnBhdGguc3BsaXRkcml2ZShhYnNfb3V0KVswXSBvciBhYnNfb3V0DQogICAgZnJlZV9zdHIgPSBfZm10X2J5dGVzKF9nZXRfZnJlZV9zcGFjZShhYnNfb3V0KSkNCiAgICBhcmNoX25hbWUgPSBvcy5wYXRoLmJhc2VuYW1lKF90b190ZXh0KGFyY2hpdmVfcGF0aCkpIGlmIGFyY2hpdmVfcGF0aCBlbHNlIHUnJw0KICAgIF9jb25zb2xlX3dyaXRlKHUnXHJcbicpDQogICAgX2NvbnNvbGVfd3JpdGUodSclcyAlc1xyXG4nICUgKA0KICAgICAgICBfQU5TSV9XQVJOLA0KICAgICAgICBtc2dzWydoZHInXS5mb3JtYXQoDQogICAgICAgICAgICBkcml2ZT1fQU5TSV9ZRUwgKyBfdG9fdGV4dChkcml2ZSkgKyBfQU5TSV9SRVMsDQogICAgICAgICAgICBmcmVlPV9BTlNJX1lFTCArIF90b190ZXh0KGZyZWVfc3RyKSArIF9BTlNJX1JFUywNCiAgICAgICAgICAgIG5hbWU9X0FOU0lfWUVMICsgYXJjaF9uYW1lICsgX0FOU0lfUkVTLA0KICAgICAgICApLA0KICAgICkpDQogICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAlcycgJSBtc2dzWydhc2snXSkNCiAgICByZXR1cm4gX2NvbnNvbGVfcmVhZF95bigpDQoNCg0KZGVmIF9tYWtlZGlyc190cmFja2VkKHBhdGgsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCk6DQogICAgaWYgbm90IHBhdGg6DQogICAgICAgIHJldHVybg0KICAgIG5vcm0gPSBvcy5wYXRoLm5vcm1wYXRoKG9zLnBhdGguYWJzcGF0aChwYXRoKSkNCiAgICBpZiBub3JtIGluIGNyZWF0ZWRfZGlyc19zZXQgb3Igb3MucGF0aC5pc2Rpcihub3JtKToNCiAgICAgICAgcmV0dXJuDQogICAgbWlzc2luZyA9IFtdDQogICAgY3VyID0gbm9ybQ0KICAgIHdoaWxlIGN1ciBhbmQgbm90IG9zLnBhdGguaXNkaXIoY3VyKToNCiAgICAgICAgbWlzc2luZy5hcHBlbmQoY3VyKQ0KICAgICAgICBwYXJlbnQgPSBvcy5wYXRoLmRpcm5hbWUoY3VyKQ0KICAgICAgICBpZiBwYXJlbnQgPT0gY3VyOg0KICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgY3VyID0gcGFyZW50DQogICAgZm9yIGQgaW4gcmV2ZXJzZWQobWlzc2luZyk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIG9zLm1rZGlyKGQpDQogICAgICAgICAgICBpZiBkIG5vdCBpbiBjcmVhdGVkX2RpcnNfc2V0Og0KICAgICAgICAgICAgICAgIGNyZWF0ZWRfZGlyc19zZXQuYWRkKGQpDQogICAgICAgICAgICAgICAgY3JlYXRlZF9kaXJzLmFwcGVuZChkKQ0KICAgICAgICBleGNlcHQgT1NFcnJvcjoNCiAgICAgICAgICAgIGlmIG9zLnBhdGguaXNkaXIoZCk6DQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIHJhaXNlDQoNCg0KZGVmIF9yb2xsYmFja19leHRyYWN0aW9uKG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICBtc2dzID0gX0VOT1NQQ19NU0dTW19nZXRfbGFuZygpXQ0KICAgIHJlbW92ZWRfZmlsZXMgPSAwDQogICAgZnJlZWRfYnl0ZXMgPSAwDQogICAgZmFpbGVkX2ZpbGVzID0gW10NCiAgICBzZWVuX2ZpbGVzID0gc2V0KCkNCiAgICBmb3IgcGF0aCwgc2l6ZSBpbiBjcmVhdGVkX2ZpbGVzOg0KICAgICAgICBub3JtID0gb3MucGF0aC5ub3JtcGF0aChvcy5wYXRoLmFic3BhdGgocGF0aCkpDQogICAgICAgIGlmIG5vcm0gaW4gc2Vlbl9maWxlczoNCiAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgIHNlZW5fZmlsZXMuYWRkKG5vcm0pDQogICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhub3JtKToNCiAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICBhY3R1YWxfc2l6ZSA9IG9zLnBhdGguZ2V0c2l6ZShub3JtKQ0KICAgICAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICAgICAgYWN0dWFsX3NpemUgPSBzaXplDQogICAgICAgICAgICBvcy5yZW1vdmUobm9ybSkNCiAgICAgICAgICAgIHJlbW92ZWRfZmlsZXMgKz0gMQ0KICAgICAgICAgICAgZnJlZWRfYnl0ZXMgKz0gYWN0dWFsX3NpemUNCiAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICBmYWlsZWRfZmlsZXMuYXBwZW5kKG5vcm0pDQoNCiAgICByZW1vdmVkX2RpcnMgPSAwDQogICAgcmVtYWluaW5nX2RpcnMgPSBbXQ0KICAgIGZvciBkIGluIHJldmVyc2VkKGNyZWF0ZWRfZGlycyk6DQogICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGQpOg0KICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgb3Mucm1kaXIoZCkNCiAgICAgICAgICAgIHJlbW92ZWRfZGlycyArPSAxDQogICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgcmVtYWluaW5nX2RpcnMuYXBwZW5kKGQpDQoNCiAgICBpZiByZW1vdmVkX2ZpbGVzID4gMCBvciByZW1vdmVkX2RpcnMgPiAwOg0KICAgICAgICBfY29uc29sZV93cml0ZSh1JyVzICVzXHJcbicgJSAoDQogICAgICAgICAgICBfQU5TSV9JTkZPLA0KICAgICAgICAgICAgbXNnc1snY2xlYW5lZCddLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBmaWxlcz1yZW1vdmVkX2ZpbGVzLA0KICAgICAgICAgICAgICAgIGZyZWVkPV9BTlNJX1lFTCArIF90b190ZXh0KF9mbXRfYnl0ZXMoZnJlZWRfYnl0ZXMpKSArIF9BTlNJX1JFUywNCiAgICAgICAgICAgICAgICBkaXJzPXJlbW92ZWRfZGlycywNCiAgICAgICAgICAgICksDQogICAgICAgICkpDQogICAgZWxpZiBub3QgZmFpbGVkX2ZpbGVzIGFuZCBub3QgcmVtYWluaW5nX2RpcnM6DQogICAgICAgIF9jb25zb2xlX3dyaXRlKHUnJXMgJXNcclxuJyAlIChfQU5TSV9JTkZPLCBtc2dzWydjbGVhbmVkX25vbmUnXSkpDQoNCiAgICBpZiBmYWlsZWRfZmlsZXMgb3IgcmVtYWluaW5nX2RpcnM6DQogICAgICAgIF9jb25zb2xlX3dyaXRlKHUnJXMgJXNcclxuJyAlIChfQU5TSV9XQVJOLCBtc2dzWydwYXJ0aWFsX3dhcm4nXSkpDQogICAgICAgIHJlbV9zZXQgPSBzZXQocmVtYWluaW5nX2RpcnMpDQogICAgICAgIHRvcF9yZW1haW5pbmcgPSBbDQogICAgICAgICAgICBkIGZvciBkIGluIGNyZWF0ZWRfZGlycw0KICAgICAgICAgICAgaWYgZCBpbiByZW1fc2V0IGFuZCBvcy5wYXRoLmRpcm5hbWUoZCkgbm90IGluIHJlbV9zZXQNCiAgICAgICAgXQ0KICAgICAgICBpZiB0b3BfcmVtYWluaW5nOg0KICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAlc1xyXG4nICUgbXNnc1snbWFudWFsX2RpcnMnXSkNCiAgICAgICAgICAgIGxpbWl0ID0gMzANCiAgICAgICAgICAgIGZvciBkIGluIHRvcF9yZW1haW5pbmdbOmxpbWl0XToNCiAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICAgLSAlcyVzJXNcclxuJyAlIChfQU5TSV9ZRUwsIF90b190ZXh0KGQpLCBfQU5TSV9SRVMpKQ0KICAgICAgICAgICAgaWYgbGVuKHRvcF9yZW1haW5pbmcpID4gbGltaXQ6DQogICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAgICVzXHJcbicgJSBtc2dzWydtb3JlJ10uZm9ybWF0KG49bGVuKHRvcF9yZW1haW5pbmcpIC0gbGltaXQpKQ0KDQogICAgICAgIHRvcF9wcmVmaXhlcyA9IHR1cGxlKG9zLnBhdGgubm9ybWNhc2UoX3RvX3RleHQoZCkpICsgb3Muc2VwIGZvciBkIGluIHRvcF9yZW1haW5pbmcpDQogICAgICAgIG9ycGhhbl9maWxlcyA9IFsNCiAgICAgICAgICAgIGZwIGZvciBmcCBpbiBmYWlsZWRfZmlsZXMNCiAgICAgICAgICAgIGlmIG5vdCBvcy5w"
        <nul set /p="YXRoLm5vcm1jYXNlKF90b190ZXh0KGZwKSkuc3RhcnRzd2l0aCh0b3BfcHJlZml4ZXMpDQogICAgICAgIF0NCiAgICAgICAgaWYgb3JwaGFuX2ZpbGVzOg0KICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAlc1xyXG4nICUgbXNnc1snbWFudWFsX2ZpbGVzJ10pDQogICAgICAgICAgICBsaW1pdCA9IDE1DQogICAgICAgICAgICBmb3IgZnAgaW4gb3JwaGFuX2ZpbGVzWzpsaW1pdF06DQogICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAgIC0gJXMlcyVzXHJcbicgJSAoX0FOU0lfWUVMLCBfdG9fdGV4dChmcCksIF9BTlNJX1JFUykpDQogICAgICAgICAgICBpZiBsZW4ob3JwaGFuX2ZpbGVzKSA+IGxpbWl0Og0KICAgICAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHUnICAgICAgICAgICAlc1xyXG4nICUgbXNnc1snbW9yZSddLmZvcm1hdChuPWxlbihvcnBoYW5fZmlsZXMpIC0gbGltaXQpKQ0KDQoNCmRlZiBfbWFrZWRpcnNfd2l0aF9lbm9zcGMocGF0aCwgYXJjaGl2ZV9wYXRoLCBvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCk6DQogICAgd2hpbGUgVHJ1ZToNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgX21ha2VkaXJzX3RyYWNrZWQocGF0aCwgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KQ0KICAgICAgICAgICAgcmV0dXJuIFRydWUNCiAgICAgICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKSBhcyBlOg0KICAgICAgICAgICAgaWYgbm90IF9pc19lbm9zcGMoZSk6DQogICAgICAgICAgICAgICAgcmFpc2UNCiAgICAgICAgICAgIGlmIF9wcm9tcHRfZW5vc3BjKGFyY2hpdmVfcGF0aCwgb3V0cHV0KToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgX3JvbGxiYWNrX2V4dHJhY3Rpb24ob3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpDQogICAgICAgICAgICByZXR1cm4gRmFsc2UNCg0KDQpkZWYgX3dyaXRlX2ZpbGVfd2l0aF9lbm9zcGMob3V0X3BhdGgsIGRhdGEsIGFyY2hpdmVfcGF0aCwgb3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpOg0KICAgIGV4aXN0ZWQgPSBvcy5wYXRoLmV4aXN0cyhvdXRfcGF0aCkNCiAgICB3aGlsZSBUcnVlOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIHdmOg0KICAgICAgICAgICAgICAgIHdmLndyaXRlKGRhdGEpDQogICAgICAgICAgICBpZiBub3QgZXhpc3RlZDoNCiAgICAgICAgICAgICAgICBjcmVhdGVkX2ZpbGVzLmFwcGVuZCgob3V0X3BhdGgsIGxlbihkYXRhKSkpDQogICAgICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgICAgICBleGNlcHQgKElPRXJyb3IsIE9TRXJyb3IpIGFzIGU6DQogICAgICAgICAgICBpZiBub3QgX2lzX2Vub3NwYyhlKToNCiAgICAgICAgICAgICAgICByYWlzZQ0KICAgICAgICAgICAgaWYgbm90IGV4aXN0ZWQgYW5kIG9zLnBhdGguZXhpc3RzKG91dF9wYXRoKToNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIG9zLnJlbW92ZShvdXRfcGF0aCkNCiAgICAgICAgICAgICAgICBleGNlcHQgT1NFcnJvcjoNCiAgICAgICAgICAgICAgICAgICAgY3JlYXRlZF9maWxlcy5hcHBlbmQoKG91dF9wYXRoLCAwKSkNCiAgICAgICAgICAgIGlmIF9wcm9tcHRfZW5vc3BjKGFyY2hpdmVfcGF0aCwgb3V0cHV0KToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgX3JvbGxiYWNrX2V4dHJhY3Rpb24ob3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpDQogICAgICAgICAgICByZXR1cm4gRmFsc2UNCg0KY2xhc3MgUmVuUHlBcmNoaXZlOg0KICAgIGZpbGUgPSBOb25lDQogICAgaGFuZGxlID0gTm9uZQ0KDQogICAgZmlsZXMgPSB7fQ0KICAgIGluZGV4ZXMgPSB7fQ0KDQogICAgdmVyc2lvbiA9IE5vbmUNCiAgICBwYWRsZW5ndGggPSAwDQogICAga2V5ID0gTm9uZQ0KICAgIHZlcmJvc2UgPSBGYWxzZQ0KDQogICAgUlBBMl9NQUdJQyA9ICdSUEEtMi4wICcNCiAgICBSUEEzX01BR0lDID0gJ1JQQS0zLjAgJw0KICAgIFJQQTNfMl9NQUdJQyA9ICdSUEEtMy4yICcNCg0KICAgICMgRm9yIGJhY2t3YXJkIGNvbXBhdGliaWxpdHksIG90aGVyd2lzZSBQeXRob24zLXBhY2tlZCBhcmNoaXZlcyB3b24ndCBiZSByZWFkIGJ5IFB5dGhvbjINCiAgICBQSUNLTEVfUFJPVE9DT0wgPSAyDQoNCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSA9IE5vbmUsIHZlcnNpb24gPSAzLCBwYWRsZW5ndGggPSAwLCBrZXkgPSAweERFQURCRUVGLCB2ZXJib3NlID0gRmFsc2UpOg0KICAgICAgICBzZWxmLnBhZGxlbmd0aCA9IHBhZGxlbmd0aA0KICAgICAgICBzZWxmLmtleSA9IGtleQ0KICAgICAgICBzZWxmLnZlcmJvc2UgPSB2ZXJib3NlDQoNCiAgICAgICAgaWYgZmlsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYubG9hZChmaWxlKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgc2VsZi52ZXJzaW9uID0gdmVyc2lvbg0KDQogICAgZGVmIF9fZGVsX18oc2VsZik6DQogICAgICAgIGlmIHNlbGYuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KDQogICAgIyBEZXRlcm1pbmUgYXJjaGl2ZSB2ZXJzaW9uLg0KICAgIGRlZiBnZXRfdmVyc2lvbihzZWxmKToNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlaygwKQ0KICAgICAgICBtYWdpYyA9IHNlbGYuaGFuZGxlLnJlYWRsaW5lKDI1NikuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykNCg0KICAgICAgICBpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuUlBBM18yX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzLjINCiAgICAgICAgZWxpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuUlBBM19NQUdJQyk6DQogICAgICAgICAgICByZXR1cm4gMw0KICAgICAgICBlbGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SUEEyX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAyDQogICAgICAgIGVsaWYgc2VsZi5maWxlLmVuZHN3aXRoKCcucnBpJyk6DQogICAgICAgICAgICByZXR1cm4gMQ0KDQogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ3RoZSBnaXZlbiBmaWxlIGlzIG5vdCBhIHZhbGlkIFJlblwnUHkgYXJjaGl2ZSwgb3IgYW4gdW5zdXBwb3J0ZWQgdmVyc2lvbicpDQoNCiAgICAjIEV4dHJhY3QgZmlsZSBpbmRleGVzIGZyb20gb3BlbmVkIGFyY2hpdmUuDQogICAgZGVmIGV4dHJhY3RfaW5kZXhlcyhzZWxmKToNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlaygwKQ0KICAgICAgICBpbmRleGVzID0gTm9uZQ0KDQogICAgICAgIGlmIHNlbGYudmVyc2lvbiBpbiBbMiwgMywgMy4yXToNCiAgICAgICAgICAgICMgRmV0Y2ggbWV0YWRhdGEuDQogICAgICAgICAgICBtZXRhZGF0YSA9IHNlbGYuaGFuZGxlLnJlYWRsaW5lKCkNCiAgICAgICAgICAgIHZhbHMgPSBtZXRhZGF0YS5zcGxpdCgpDQogICAgICAgICAgICBvZmZzZXQgPSBpbnQodmFsc1sxXSwgMTYpDQogICAgICAgICAgICBpZiBzZWxmLnZlcnNpb24gPT0gMzoNCiAgICAgICAgICAgICAgICBzZWxmLmtleSA9IDANCiAgICAgICAgICAgICAgICBmb3Igc3Via2V5IGluIHZhbHNbMjpdOg0KICAgICAgICAgICAgICAgICAgICBzZWxmLmtleSBePSBpbnQoc3Via2V5LCAxNikNCiAgICAgICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDMuMjoNCiAgICAgICAgICAgICAgICBzZWxmLmtleSA9IDANCiAgICAgICAgICAgICAgICBmb3Igc3Via2V5IGluIHZhbHNbMzpdOg0KICAgICAgICAgICAgICAgICAgICBzZWxmLmtleSBePSBpbnQoc3Via2V5LCAxNikNCg0KICAgICAgICAgICAgIyBMb2FkIGluIGluZGV4ZXMuDQogICAgICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgIGNvbnRlbnRzID0gemxpYi5kZWNvbXByZXNzKHNlbGYuaGFuZGxlLnJlYWQoKSkNCiAgICAgICAgICAgIGluZGV4ZXMgPSBfdW5waWNrbGUoY29udGVudHMpDQoNCiAgICAgICAgICAgICMgRGVvYmZ1c2NhdGUgaW5kZXhlcy4NCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiBpbiBbMywgMy4yXToNCiAgICAgICAgICAgICAgICBvYmZ1c2NhdGVkX2luZGV4ZXMgPSBpbmRleGVzDQogICAgICAgICAgICAgICAgaW5kZXhlcyA9IHt9DQogICAgICAgICAgICAgICAgZm9yIGkgaW4gb2JmdXNjYXRlZF9pbmRleGVzLmtleXMoKToNCiAgICAgICAgICAgICAgICAgICAgaWYgbGVuKG9iZnVzY2F0ZWRfaW5kZXhlc1tpXVswXSkgPT0gMjoNCiAgICAgICAgICAgICAgICAgICAgICAgIGluZGV4ZXNbaV0gPSBbIChvZmZzZXQgXiBzZWxmLmtleSwgbGVuZ3RoIF4gc2VsZi5rZXkpIGZvciBvZmZzZXQsIGxlbmd0aCBpbiBvYmZ1c2NhdGVkX2luZGV4ZXNbaV0gXQ0KICAgICAgICAgICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgICAgICAgICAgaW5kZXhlc1tpXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW5ndGggXiBzZWxmLmtleSwgcHJlZml4KSBmb3Igb2Zmc2V0LCBsZW5ndGgsIHByZWZpeCBpbiBvYmZ1c2NhdGVkX2luZGV4ZXNbaV0gXQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgaW5kZXhlcyA9IHBpY2tsZS5sb2Fkcyh6bGliLmRlY29tcHJlc3Moc2VsZi5oYW5kbGUucmVhZCgpKSkNCg0KICAgICAgICByZXR1cm4gaW5kZXhlcw0KDQogICAgIyBHZW5lcmF0ZSBwc2V1ZG9yYW5kb20gcGFkZGluZyAoZm9yIHdoYXRldmVyIHJlYXNvbikuDQogICAgZGVmIGdlbmVyYXRlX3BhZGRpbmcoc2VsZik6DQogICAgICAgIGltcG9ydCByYW5kb20NCiAgICAgICAgbGVuZ3RoID0gcmFuZG9tLnJhbmRpbnQoMSwgc2VsZi5wYWRsZW5ndGgpDQoNCiAgICAgICAgcGFkZGluZyA9ICcnDQogICAgICAgIHdoaWxlIGxlbmd0aCA+IDA6DQogICAgICAgICAgICBwYWRkaW5nICs9IGNocihyYW5kb20ucmFuZGludCgxLCAyNTUpKQ0KICAgICAgICAgICAgbGVuZ3RoIC09IDENCg0KICAgICAgICByZXR1cm4gcGFkZGluZw0KDQogICAgIyBDb252ZXJ0cyBhIGZpbGVuYW1lIHRvIGFyY2hpdmUgZm9ybWF0Lg0KICAgIGRlZiBjb252ZXJ0X2ZpbGVuYW1lKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpDQogICAgICAgIHJldHVybiBmaWxlbmFtZQ0KDQogICAgIyBEZWJ1ZyAodmVyYm9zZSkgbWVzc2FnZXMuDQogICAgZGVmIHZlcmJvc2VfcHJpbnQoc2VsZiwgbWVzc2FnZSk6DQogICAgICAgIGlmIHNlbGYudmVyYm9zZToNCiAgICAgICAgICAgIHByaW50KG1lc3NhZ2UpDQoNCg0KICAgICMgTGlzdCBmaWxlcyBpbiBhcmNoaXZlIGFuZCBjdXJyZW50IGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGxpc3Qoc2VsZik6DQogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcy5rZXlzKCkpICsgbGlzdChzZWxmLmZpbGVzLmtleXMoKSkNCg0KICAgICMgQ2hlY2sgaWYgYSBmaWxlIGV4aXN0cyBpbiB0aGUgYXJjaGl2ZS4NCiAgICBkZWYgaGFzX2ZpbGUoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KICAgICAgICByZXR1cm4gZmlsZW5hbWUgaW4gc2VsZi5pbmRl"
        <nul set /p="eGVzLmtleXMoKSBvciBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzLmtleXMoKQ0KDQogICAgIyBSZWFkIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIHJlYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShfdW5pY29kZShmaWxlbmFtZSkpDQoNCiAgICAgICAgIyBDaGVjayBpZiB0aGUgZmlsZSBleGlzdHMgaW4gb3VyIGluZGV4ZXMuDQogICAgICAgIGlmIGZpbGVuYW1lIG5vdCBpbiBzZWxmLmZpbGVzIGFuZCBmaWxlbmFtZSBub3QgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoZSBnaXZlbiBSZW5cJ1B5IGFyY2hpdmUnLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgIyBJZiBpdCdzIGluIG91ciBvcGVuZWQgYXJjaGl2ZSBpbmRleCwgYW5kIG91ciBhcmNoaXZlIGhhbmRsZSBpc24ndCB2YWxpZCwgc29tZXRoaW5nIGlzIG9idmlvdXNseSB3cm9uZy4NCiAgICAgICAgaWYgZmlsZW5hbWUgbm90IGluIHNlbGYuZmlsZXMgYW5kIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlcyBhbmQgc2VsZi5oYW5kbGUgaXMgTm9uZToNCiAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoZXJybm8uRU5PRU5ULCAndGhlIHJlcXVlc3RlZCBmaWxlIHswfSBkb2VzIG5vdCBleGlzdCBpbiB0aGUgZ2l2ZW4gUmVuXCdQeSBhcmNoaXZlJy5mb3JtYXQoDQogICAgICAgICAgICAgICAgX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KDQogICAgICAgICMgQ2hlY2sgb3VyIHNpbXBsaWZpZWQgaW50ZXJuYWwgaW5kZXhlcyBmaXJzdCwgaW4gY2FzZSBzb21lb25lIHdhbnRzIHRvIHJlYWQgYSBmaWxlIHRoZXkgYWRkZWQgYmVmb3JlIHdpdGhvdXQgc2F2aW5nLCBmb3Igc29tZSB1bmhvbHkgcmVhc29uLg0KICAgICAgICBpZiBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzOg0KICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZWFkaW5nIGZpbGUgezB9IGZyb20gaW50ZXJuYWwgc3RvcmFnZS4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIHJldHVybiBzZWxmLmZpbGVzW2ZpbGVuYW1lXQ0KICAgICAgICAjIFdlIG5lZWQgdG8gcmVhZCB0aGUgZmlsZSBmcm9tIG91ciBvcGVuIGFyY2hpdmUuDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICAjIFJlYWQgb2Zmc2V0IGFuZCBsZW5ndGgsIHNlZWsgdG8gdGhlIG9mZnNldCBhbmQgcmVhZCB0aGUgZmlsZSBjb250ZW50cy4NCiAgICAgICAgICAgIGlmIGxlbihzZWxmLmluZGV4ZXNbZmlsZW5hbWVdWzBdKSA9PSAzOg0KICAgICAgICAgICAgICAgIChvZmZzZXQsIGxlbmd0aCwgcHJlZml4KSA9IHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0NCiAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgKG9mZnNldCwgbGVuZ3RoKSA9IHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0NCiAgICAgICAgICAgICAgICBwcmVmaXggPSAnJw0KDQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBkYXRhIGZpbGUgezF9Li4uIChvZmZzZXQgPSB7Mn0sIGxlbmd0aCA9IHszfSBieXRlcyknLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgc2VsZi5maWxlLCBvZmZzZXQsIGxlbmd0aCkpDQogICAgICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgIHJldHVybiBfdW5tYW5nbGUocHJlZml4KSArIHNlbGYuaGFuZGxlLnJlYWQobGVuZ3RoIC0gbGVuKHByZWZpeCkpDQoNCiAgICAjIE1vZGlmeSBhIGZpbGUgaW4gYXJjaGl2ZSBvciBpbnRlcm5hbCBzdG9yYWdlLg0KICAgIGRlZiBjaGFuZ2Uoc2VsZiwgZmlsZW5hbWUsIGNvbnRlbnRzKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICAjIE91ciAnY2hhbmdlJyBpcyBiYXNpY2FsbHkgcmVtb3ZpbmcgdGhlIGZpbGUgZnJvbSBvdXIgaW5kZXhlcyBmaXJzdCwgYW5kIHRoZW4gcmUtYWRkaW5nIGl0Lg0KICAgICAgICBzZWxmLnJlbW92ZShmaWxlbmFtZSkNCiAgICAgICAgc2VsZi5hZGQoZmlsZW5hbWUsIGNvbnRlbnRzKQ0KDQogICAgIyBBZGQgYSBmaWxlIHRvIHRoZSBpbnRlcm5hbCBzdG9yYWdlLg0KICAgIGRlZiBhZGQoc2VsZiwgZmlsZW5hbWUsIGNvbnRlbnRzKToNCiAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmNvbnZlcnRfZmlsZW5hbWUoX3VuaWNvZGUoZmlsZW5hbWUpKQ0KICAgICAgICBpZiBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzIG9yIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlczoNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ2ZpbGUgezB9IGFscmVhZHkgZXhpc3RzIGluIGFyY2hpdmUnLmZvcm1hdChfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdBZGRpbmcgZmlsZSB7MH0gdG8gYXJjaGl2ZS4uLiAobGVuZ3RoID0gezF9IGJ5dGVzKScuZm9ybWF0KA0KICAgICAgICAgICAgX3ByaW50YWJsZShmaWxlbmFtZSksIGxlbihjb250ZW50cykpKQ0KICAgICAgICBzZWxmLmZpbGVzW2ZpbGVuYW1lXSA9IGNvbnRlbnRzDQoNCiAgICAjIFJlbW92ZSBhIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIHJlbW92ZShzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gX3VuaWNvZGUoZmlsZW5hbWUpDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXM6DQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlbW92aW5nIGZpbGUgezB9IGZyb20gaW50ZXJuYWwgc3RvcmFnZS4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIGRlbCBzZWxmLmZpbGVzW2ZpbGVuYW1lXQ0KICAgICAgICBlbGlmIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlczoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVtb3ZpbmcgZmlsZSB7MH0gZnJvbSBhcmNoaXZlIGluZGV4ZXMuLi4nLmZvcm1hdChfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQogICAgICAgICAgICBkZWwgc2VsZi5pbmRleGVzW2ZpbGVuYW1lXQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoaXMgYXJjaGl2ZScuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICMgTG9hZCBhcmNoaXZlLg0KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICBpZiBzZWxmLmhhbmRsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLmNsb3NlKCkNCiAgICAgICAgc2VsZi5maWxlID0gZmlsZW5hbWUNCiAgICAgICAgc2VsZi5maWxlcyA9IHt9DQogICAgICAgIHNlbGYuaGFuZGxlID0gb3BlbihzZWxmLmZpbGUsICdyYicpDQogICAgICAgIHNlbGYudmVyc2lvbiA9IHNlbGYuZ2V0X3ZlcnNpb24oKQ0KICAgICAgICBzZWxmLmluZGV4ZXMgPSBzZWxmLmV4dHJhY3RfaW5kZXhlcygpDQoNCiAgICAjIFNhdmUgY3VycmVudCBzdGF0ZSBpbnRvIGEgbmV3IGZpbGUsIG1lcmdpbmcgYXJjaGl2ZSBhbmQgaW50ZXJuYWwgc3RvcmFnZSwgcmVidWlsZGluZyBpbmRleGVzLCBhbmQgb3B0aW9uYWxseSBzYXZpbmcgaW4gYW5vdGhlciBmb3JtYXQgdmVyc2lvbi4NCiAgICBkZWYgc2F2ZShzZWxmLCBmaWxlbmFtZSA9IE5vbmUpOg0KICAgICAgICBpbXBvcnQgY29kZWNzDQogICAgICAgIGZpbGVuYW1lID0gX3VuaWNvZGUoZmlsZW5hbWUpDQoNCiAgICAgICAgaWYgZmlsZW5hbWUgaXMgTm9uZToNCiAgICAgICAgICAgIGZpbGVuYW1lID0gc2VsZi5maWxlDQogICAgICAgIGlmIGZpbGVuYW1lIGlzIE5vbmU6DQogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdubyB0YXJnZXQgZmlsZSBmb3VuZCBmb3Igc2F2aW5nIGFyY2hpdmUnKQ0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gIT0gMiBhbmQgc2VsZi52ZXJzaW9uICE9IDM6DQogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdzYXZpbmcgaXMgb25seSBzdXBwb3J0ZWQgZm9yIHZlcnNpb24gMiBhbmQgMyBhcmNoaXZlcycpDQoNCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZWJ1aWxkaW5nIGFyY2hpdmUgaW5kZXguLi4nKQ0KICAgICAgICAjIEZpbGwgb3VyIG93biBmaWxlcyBzdHJ1Y3R1cmUgd2l0aCB0aGUgZmlsZXMgYWRkZWQgb3IgY2hhbmdlZCBpbiB0aGlzIHNlc3Npb24uDQogICAgICAgIGZpbGVzID0gc2VsZi5maWxlcw0KICAgICAgICAjIEZpcnN0LCByZWFkIGZpbGVzIGZyb20gdGhlIGN1cnJlbnQgYXJjaGl2ZSBpbnRvIG91ciBmaWxlcyBzdHJ1Y3R1cmUuDQogICAgICAgIGZvciBmaWxlIGluIGxpc3Qoc2VsZi5pbmRleGVzLmtleXMoKSk6DQogICAgICAgICAgICBjb250ZW50ID0gc2VsZi5yZWFkKGZpbGUpDQogICAgICAgICAgICAjIFJlbW92ZSBmcm9tIGluZGV4ZXMgYXJyYXkgb25jZSByZWFkLCBhZGQgdG8gb3VyIG93biBhcnJheS4NCiAgICAgICAgICAgIGRlbCBzZWxmLmluZGV4ZXNbZmlsZV0NCiAgICAgICAgICAgIGZpbGVzW2ZpbGVdID0gY29udGVudA0KDQogICAgICAgICMgUHJlZGljdCBoZWFkZXIgbGVuZ3RoLCB3ZSdsbCB3cml0ZSB0aGF0IG9uZSBsYXN0Lg0KICAgICAgICBvZmZzZXQgPSAwDQogICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgb2Zmc2V0ID0gMzQNCiAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMjoNCiAgICAgICAgICAgIG9mZnNldCA9IDI1DQogICAgICAgIGFyY2hpdmUgPSBvcGVuKGZpbGVuYW1lLCAnd2InKQ0KICAgICAgICBhcmNoaXZlLnNlZWsob2Zmc2V0KQ0KDQogICAgICAgICMgQnVpbGQgb3VyIG93biBpbmRleGVzIHdoaWxlIHdyaXRpbmcgZmlsZXMgdG8gdGhlIGFyY2hpdmUuDQogICAgICAgIGluZGV4ZXMgPSB7fQ0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1dyaXRpbmcgZmlsZXMgdG8gYXJjaGl2ZSBmaWxlLi4uJykNCiAgICAgICAgZm9yIGZpbGUsIGNvbnRlbnQgaW4gZmlsZXMuaXRlbXMoKToNCiAgICAgICAgICAgICMgR2VuZXJhdGUgcmFuZG9tIHBhZGRpbmcsIGZvciB3aGF0ZXZlciByZWFzb24uDQogICAgICAgICAgICBpZiBzZWxmLnBhZGxlbmd0aCA+IDA6DQogICAgICAgICAgICAgICAgcGFkZGluZyA9IHNlbGYuZ2VuZXJhdGVfcGFkZGluZygpDQogICAgICAgICAgICAgICAgYXJjaGl2ZS53cml0ZShwYWRkaW5nKQ0KICAgICAgICAgICAgICAgIG9mZnNldCArPSBsZW4ocGFkZGluZykNCg0KICAgICAgICAgICAgYXJjaGl2ZS53cml0ZShjb250ZW50KQ0KICAgICAgICAgICAgIyBVcGRhdGUgaW5kZXguDQogICAgICAgICAgICBpZiBzZWxmLnZlcnNpb24gPT0gMzoNCiAgICAgICAgICAgICAgICBpbmRleGVzW2ZpbGVdID0gWyAob2Zmc2V0IF4gc2VsZi5rZXksIGxlbihjb250ZW50KSBeIHNlbGYua2V5KSBdDQogICAgICAgICAgICBlbGlmIHNlbGYudmVyc2lvbiA9PSAyOg0KICAgICAgICAgICAgICAgIGluZGV4ZXNbZmlsZV0gPSBbIChvZmZzZXQsIGxlbihjb250ZW50KSkgXQ0KICAg"
        <nul set /p="ICAgICAgICAgb2Zmc2V0ICs9IGxlbihjb250ZW50KQ0KDQogICAgICAgICMgV3JpdGUgdGhlIGluZGV4ZXMuDQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnV3JpdGluZyBhcmNoaXZlIGluZGV4IHRvIGFyY2hpdmUgZmlsZS4uLicpDQogICAgICAgIGFyY2hpdmUud3JpdGUoY29kZWNzLmVuY29kZShwaWNrbGUuZHVtcHMoaW5kZXhlcywgc2VsZi5QSUNLTEVfUFJPVE9DT0wpLCAnemxpYicpKQ0KICAgICAgICAjIE5vdyB3cml0ZSB0aGUgaGVhZGVyLg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1dyaXRpbmcgaGVhZGVyIHRvIGFyY2hpdmUgZmlsZS4uLiAodmVyc2lvbiA9IFJQQXZ7MH0pJy5mb3JtYXQoc2VsZi52ZXJzaW9uKSkNCiAgICAgICAgYXJjaGl2ZS5zZWVrKDApDQogICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgYXJjaGl2ZS53cml0ZShjb2RlY3MuZW5jb2RlKCd7fXs6MDE2eH0gezowOHh9XG4nLmZvcm1hdChzZWxmLlJQQTNfTUFHSUMsIG9mZnNldCwgc2VsZi5rZXkpKSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIGFyY2hpdmUud3JpdGUoY29kZWNzLmVuY29kZSgne317OjAxNnh9XG4nLmZvcm1hdChzZWxmLlJQQTJfTUFHSUMsIG9mZnNldCkpKQ0KICAgICAgICAjIFdlJ3JlIGRvbmUsIGNsb3NlIGl0Lg0KICAgICAgICBhcmNoaXZlLmNsb3NlKCkNCg0KICAgICAgICAjIFJlbG9hZCB0aGUgZmlsZSBpbiBvdXIgaW5uZXIgZGF0YWJhc2UuDQogICAgICAgIHNlbGYubG9hZChmaWxlbmFtZSkNCg0KICAgIGRlZiBleHRyYWN0X2Zhc3Qoc2VsZiwgb3V0cHV0LCBmaWxlcz1Ob25lKToNCiAgICAgICAgY3JlYXRlZF9kaXJzID0gW10NCiAgICAgICAgY3JlYXRlZF9kaXJzX3NldCA9IHNldCgpDQogICAgICAgIGNyZWF0ZWRfZmlsZXMgPSBbXQ0KDQogICAgICAgIGlmIG5vdCBfbWFrZWRpcnNfd2l0aF9lbm9zcGMob3V0cHV0LCBzZWxmLmZpbGUsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICAgICAgICAgIHJldHVybiBFWElUX0VOT1NQQw0KDQogICAgICAgIGlmIGZpbGVzOg0KICAgICAgICAgICAgZm9yIGZpbGVuYW1lIGluIGZpbGVzOg0KICAgICAgICAgICAgICAgIGlmIGZpbGVuYW1lLmZpbmQoJz0nKSAhPSAtMToNCiAgICAgICAgICAgICAgICAgICAgKG91dGZpbGUsIGZpbGVuYW1lKSA9IGZpbGVuYW1lLnNwbGl0KCc9JywgMikNCiAgICAgICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgICAgICBvdXRmaWxlID0gZmlsZW5hbWUNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzID0gc2VsZi5yZWFkKGZpbGVuYW1lKQ0KICAgICAgICAgICAgICAgICAgICBvdXRfcGF0aCA9IG9zLnBhdGguam9pbihvdXRwdXQsIG91dGZpbGUpDQogICAgICAgICAgICAgICAgICAgIG91dF9kaXIgPSBvcy5wYXRoLmRpcm5hbWUob3V0X3BhdGgpDQogICAgICAgICAgICAgICAgICAgIGlmIG91dF9kaXI6DQogICAgICAgICAgICAgICAgICAgICAgICBpZiBub3QgX21ha2VkaXJzX3dpdGhfZW5vc3BjKG91dF9kaXIsIHNlbGYuZmlsZSwgb3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiBFWElUX0VOT1NQQw0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgX3dyaXRlX2ZpbGVfd2l0aF9lbm9zcGMob3V0X3BhdGgsIGNvbnRlbnRzLCBzZWxmLmZpbGUsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiBFWElUX0VOT1NQQw0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICAgICAgX3NhZmVfc3RkZXJyKCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSkNCiAgICAgICAgICAgIHJldHVybiAwDQoNCiAgICAgICAgaXRlbXMgPSBbXQ0KICAgICAgICBkaXJzID0gc2V0KCkNCiAgICAgICAgZm9yIGZpbGVuYW1lLCBlbnRyaWVzIGluIHNlbGYuaW5kZXhlcy5pdGVtcygpOg0KICAgICAgICAgICAgb3V0X3BhdGggPSBvcy5wYXRoLmpvaW4ob3V0cHV0LCBmaWxlbmFtZSkNCiAgICAgICAgICAgIGRpcnMuYWRkKG9zLnBhdGguZGlybmFtZShvdXRfcGF0aCkpDQogICAgICAgICAgICBlbnRyeSA9IGVudHJpZXNbMF0NCiAgICAgICAgICAgIGlmIGxlbihlbnRyeSkgPT0gMzoNCiAgICAgICAgICAgICAgICBvZmZzZXQsIGxlbmd0aCwgcHJlZml4ID0gZW50cnkNCiAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgb2Zmc2V0LCBsZW5ndGggPSBlbnRyeQ0KICAgICAgICAgICAgICAgIHByZWZpeCA9IGInJw0KICAgICAgICAgICAgaXRlbXMuYXBwZW5kKChvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUpKQ0KDQogICAgICAgIGZvciBkIGluIHNvcnRlZChkaXJzKToNCiAgICAgICAgICAgIGlmIGQ6DQogICAgICAgICAgICAgICAgaWYgbm90IF9tYWtlZGlyc193aXRoX2Vub3NwYyhkLCBzZWxmLmZpbGUsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuIEVYSVRfRU5PU1BDDQoNCiAgICAgICAgaXRlbXMuc29ydChrZXk9bGFtYmRhIHg6IHhbMF0pDQogICAgICAgIGggPSBzZWxmLmhhbmRsZQ0KDQogICAgICAgIGlmIGxlbihpdGVtcykgPD0gNDoNCiAgICAgICAgICAgIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUgaW4gaXRlbXM6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBoLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgICAgICAgICBwZnggPSBfdW5tYW5nbGUocHJlZml4KSBpZiBwcmVmaXggZWxzZSBiJycNCiAgICAgICAgICAgICAgICAgICAgZGF0YSA9IHBmeCArIGgucmVhZChsZW5ndGggLSBsZW4ocGZ4KSkNCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgICAgIF9zYWZlX3N0ZGVycignQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSkpDQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgX3dyaXRlX2ZpbGVfd2l0aF9lbm9zcGMob3V0X3BhdGgsIGRhdGEsIHNlbGYuZmlsZSwgb3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpOg0KICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuIEVYSVRfRU5PU1BDDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBfc2FmZV9zdGRlcnIoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpKQ0KICAgICAgICAgICAgcmV0dXJuIDANCg0KICAgICAgICBxID0gZGVxdWUoKQ0KICAgICAgICBjb25kID0gdGhyZWFkaW5nLkNvbmRpdGlvbigpDQogICAgICAgIG51bV90aHJlYWRzID0gNg0KICAgICAgICBkb25lID0gW0ZhbHNlXQ0KICAgICAgICBwYXVzZWQgPSBbRmFsc2VdDQogICAgICAgIGFib3J0ZWQgPSBbRmFsc2VdDQogICAgICAgIHFfYnl0ZXMgPSBbMF0NCiAgICAgICAgYWN0aXZlX3dyaXRlcnMgPSBbMF0NCiAgICAgICAgYWxpdmVfd3JpdGVycyA9IFtudW1fdGhyZWFkc10NCiAgICAgICAgcmV0cnlfaXRlbXMgPSBbXQ0KICAgICAgICBNQVhfSVRFTVMgPSAzMg0KICAgICAgICBNQVhfQllURVMgPSA2NzEwODg2NA0KDQogICAgICAgIGRlZiB3cml0ZXIoKToNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICB3aGlsZSBUcnVlOg0KICAgICAgICAgICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgICAgICAgICB3aGlsZSBub3QgYWJvcnRlZFswXSBhbmQgKHBhdXNlZFswXSBvciAobm90IHEgYW5kIG5vdCBkb25lWzBdKSk6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgY29uZC53YWl0KCkNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIGFib3J0ZWRbMF06DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgICAgICAgICAgICAgICAgICBpZiBub3QgcSBhbmQgZG9uZVswXToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICByZXR1cm4NCiAgICAgICAgICAgICAgICAgICAgICAgIG91dF9wYXRoLCBkYXRhLCBmaWxlbmFtZSwgZXhpc3RlZF9vcmlnID0gcS5wb3BsZWZ0KCkNCiAgICAgICAgICAgICAgICAgICAgICAgIHFfYnl0ZXNbMF0gLT0gbGVuKGRhdGEpDQogICAgICAgICAgICAgICAgICAgICAgICBhY3RpdmVfd3JpdGVyc1swXSArPSAxDQogICAgICAgICAgICAgICAgICAgICAgICBjb25kLm5vdGlmeV9hbGwoKQ0KICAgICAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgICAgICBleGlzdGVkID0gb3MucGF0aC5leGlzdHMob3V0X3BhdGgpIGlmIGV4aXN0ZWRfb3JpZyBpcyBOb25lIGVsc2UgZXhpc3RlZF9vcmlnDQogICAgICAgICAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKG91dF9wYXRoLCAnd2InKSBhcyB3ZjoNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgd2Yud3JpdGUoZGF0YSkNCiAgICAgICAgICAgICAgICAgICAgICAgIGV4Y2VwdCAoSU9FcnJvciwgT1NFcnJvcikgYXMgZToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBfaXNfZW5vc3BjKGUpOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBwYXJ0aWFsX2xlZnQgPSBGYWxzZQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBub3QgZXhpc3RlZCBhbmQgb3MucGF0aC5leGlzdHMob3V0X3BhdGgpOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG9zLnJlbW92ZShvdXRfcGF0aCkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHBhcnRpYWxfbGVmdCA9IFRydWUNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgd2l0aCBjb25kOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgcGFydGlhbF9sZWZ0Og0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNyZWF0ZWRfZmlsZXMuYXBwZW5kKChvdXRfcGF0aCwgMCkpDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICByZXRyeV9pdGVtcy5hcHBlbmQoKG91dF9wYXRoLCBkYXRhLCBmaWxlbmFtZSwgZXhpc3RlZCkpDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBwYXVzZWRbMF0gPSBUcnVlDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb25kLm5vdGlmeV9hbGwoKQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb250aW51"
        <nul set /p="ZQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIF9zYWZlX3N0ZGVycignQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSkpDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBfc2FmZV9zdGRlcnIoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpKQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgICAgICAgICBpZiBub3QgZXhpc3RlZDoNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNyZWF0ZWRfZmlsZXMuYXBwZW5kKChvdXRfcGF0aCwgbGVuKGRhdGEpKSkNCiAgICAgICAgICAgICAgICAgICAgZmluYWxseToNCiAgICAgICAgICAgICAgICAgICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBhY3RpdmVfd3JpdGVyc1swXSAtPSAxDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgICAgIGZpbmFsbHk6DQogICAgICAgICAgICAgICAgd2l0aCBjb25kOg0KICAgICAgICAgICAgICAgICAgICBhbGl2ZV93cml0ZXJzWzBdIC09IDENCiAgICAgICAgICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCg0KICAgICAgICBkZWYgaGFuZGxlX3BhdXNlX2lmX25lZWRlZCgpOg0KICAgICAgICAgICAgd2l0aCBjb25kOg0KICAgICAgICAgICAgICAgIGlmIG5vdCBwYXVzZWRbMF06DQogICAgICAgICAgICAgICAgICAgIHJldHVybiBUcnVlDQogICAgICAgICAgICAgICAgd2hpbGUgYWN0aXZlX3dyaXRlcnNbMF0gPiAwIGFuZCBhbGl2ZV93cml0ZXJzWzBdID4gMDoNCiAgICAgICAgICAgICAgICAgICAgY29uZC53YWl0KCkNCiAgICAgICAgICAgIGlmIF9wcm9tcHRfZW5vc3BjKHNlbGYuZmlsZSwgb3V0cHV0KToNCiAgICAgICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgICAgIHdoaWxlIHJldHJ5X2l0ZW1zOg0KICAgICAgICAgICAgICAgICAgICAgICAgaXRlbSA9IHJldHJ5X2l0ZW1zLnBvcCgpDQogICAgICAgICAgICAgICAgICAgICAgICBxLmFwcGVuZGxlZnQoaXRlbSkNCiAgICAgICAgICAgICAgICAgICAgICAgIHFfYnl0ZXNbMF0gKz0gbGVuKGl0ZW1bMV0pDQogICAgICAgICAgICAgICAgICAgIHBhdXNlZFswXSA9IEZhbHNlDQogICAgICAgICAgICAgICAgICAgIGNvbmQubm90aWZ5X2FsbCgpDQogICAgICAgICAgICAgICAgcmV0dXJuIFRydWUNCiAgICAgICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgICAgICBhYm9ydGVkWzBdID0gVHJ1ZQ0KICAgICAgICAgICAgICAgIHBhdXNlZFswXSA9IEZhbHNlDQogICAgICAgICAgICAgICAgcS5jbGVhcigpDQogICAgICAgICAgICAgICAgcV9ieXRlc1swXSA9IDANCiAgICAgICAgICAgICAgICByZXRyeV9pdGVtc1s6XSA9IFtdDQogICAgICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgICAgIHJldHVybiBGYWxzZQ0KDQogICAgICAgIHRocmVhZHMgPSBbdGhyZWFkaW5nLlRocmVhZCh0YXJnZXQ9d3JpdGVyKSBmb3IgXyBpbiByYW5nZShudW1fdGhyZWFkcyldDQogICAgICAgIGZvciB0IGluIHRocmVhZHM6DQogICAgICAgICAgICB0LmRhZW1vbiA9IFRydWUNCiAgICAgICAgICAgIHQuc3RhcnQoKQ0KDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUgaW4gaXRlbXM6DQogICAgICAgICAgICAgICAgaWYgbm90IGhhbmRsZV9wYXVzZV9pZl9uZWVkZWQoKToNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIGlmIHNlbGYudmVyYm9zZToNCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVhZGluZyBmaWxlIHswfSBmcm9tIGRhdGEgZmlsZSB7MX0uLi4gKG9mZnNldCA9IHsyfSwgbGVuZ3RoID0gezN9IGJ5dGVzKScuZm9ybWF0KA0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpLCBzZWxmLmZpbGUsIG9mZnNldCwgbGVuZ3RoKSkNCiAgICAgICAgICAgICAgICAgICAgaC5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgICAgICAgICAgcGZ4ID0gX3VubWFuZ2xlKHByZWZpeCkgaWYgcHJlZml4IGVsc2UgYicnDQogICAgICAgICAgICAgICAgICAgIGRhdGEgPSBwZnggKyBoLnJlYWQobGVuZ3RoIC0gbGVuKHBmeCkpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBfc2FmZV9zdGRlcnIoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpKQ0KICAgICAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgICAgIGRsZW4gPSBsZW4oZGF0YSkNCiAgICAgICAgICAgICAgICB3aGlsZSBUcnVlOg0KICAgICAgICAgICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgICAgICAgICB3aGlsZSAobm90IHBhdXNlZFswXSBhbmQgbm90IGFib3J0ZWRbMF0gYW5kIGFsaXZlX3dyaXRlcnNbMF0gPiAwIGFuZA0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIChsZW4ocSkgPj0gTUFYX0lURU1TIG9yIChxIGFuZCBxX2J5dGVzWzBdID49IE1BWF9CWVRFUykpKToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb25kLndhaXQoKQ0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgYWJvcnRlZFswXSBvciBhbGl2ZV93cml0ZXJzWzBdID09IDA6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIG5vdCBwYXVzZWRbMF06DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgcS5hcHBlbmQoKG91dF9wYXRoLCBkYXRhLCBmaWxlbmFtZSwgTm9uZSkpDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgcV9ieXRlc1swXSArPSBkbGVuDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgaGFuZGxlX3BhdXNlX2lmX25lZWRlZCgpOg0KICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICBpZiBhYm9ydGVkWzBdIG9yIGFsaXZlX3dyaXRlcnNbMF0gPT0gMDoNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCg0KICAgICAgICAgICAgaWYgbm90IGFib3J0ZWRbMF06DQogICAgICAgICAgICAgICAgd2hpbGUgVHJ1ZToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBjb25kOg0KICAgICAgICAgICAgICAgICAgICAgICAgd2hpbGUgKG5vdCBwYXVzZWRbMF0gYW5kIG5vdCBhYm9ydGVkWzBdIGFuZCBhbGl2ZV93cml0ZXJzWzBdID4gMCBhbmQNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAocSBvciBhY3RpdmVfd3JpdGVyc1swXSA+IDApKToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb25kLndhaXQoKQ0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgYWJvcnRlZFswXSBvciBhbGl2ZV93cml0ZXJzWzBdID09IDA6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIG5vdCBwYXVzZWRbMF0gYW5kIG5vdCBxIGFuZCBhY3RpdmVfd3JpdGVyc1swXSA9PSAwOg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGRvbmVbMF0gPSBUcnVlDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgaGFuZGxlX3BhdXNlX2lmX25lZWRlZCgpOg0KICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgZXhjZXB0IEJhc2VFeGNlcHRpb246DQogICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgYWJvcnRlZFswXSA9IFRydWUNCiAgICAgICAgICAgICAgICBwYXVzZWRbMF0gPSBGYWxzZQ0KICAgICAgICAgICAgICAgIHEuY2xlYXIoKQ0KICAgICAgICAgICAgICAgIHFfYnl0ZXNbMF0gPSAwDQogICAgICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgICAgIGZvciB0IGluIHRocmVhZHM6DQogICAgICAgICAgICAgICAgdC5qb2luKCkNCiAgICAgICAgICAgIHJhaXNlDQoNCiAgICAgICAgZm9yIHQgaW4gdGhyZWFkczoNCiAgICAgICAgICAgIHQuam9pbigpDQoNCiAgICAgICAgaWYgYWJvcnRlZFswXToNCiAgICAgICAgICAgIF9yb2xsYmFja19leHRyYWN0aW9uKG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KQ0KICAgICAgICAgICAgcmV0dXJuIEVYSVRfRU5PU1BDDQogICAgICAgIHJldHVybiAwDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgaWYgbGVuKHN5cy5hcmd2KSA9PSA1IGFuZCBzeXMuYXJndlsxXSA9PSAnLW8nIGFuZCBzeXMuYXJndlszXSA9PSAnLXgnOg0KICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShzeXMuYXJndlsyXSkNCiAgICAgICAgYXJjaGl2ZV9wYXRoID0gX3VuaWNvZGUoc3lzLmFyZ3ZbNF0pDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQ0KICAgICAgICBleGNlcHQgKFZhbHVlRXJyb3IsIHpsaWIuZXJyb3IsIEluZGV4RXJyb3IsIEVPRkVycm9yLCBwaWNrbGUuVW5waWNrbGluZ0Vycm9yKSBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmVfcGF0aCwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHN5cy5leGl0KDIpDQogICAgICAgIGV4Y2VwdCBJT0Vycm9yIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgc3lzLmV4aXQoMSkNCiAgICAgICAgcmMgPSBhcmNoaXZlLmV4dHJhY3RfZmFzdChvdXRwdXQpDQogICAgICAgIGlmIGFyY2hpdmUuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgYXJjaGl2ZS5oYW5kbGUuY2xvc2UoKQ0KICAgICAgICAgICAgYXJjaGl2ZS5oYW5kbGUgPSBOb25lDQogICAgICAgIHN5cy5leGl0KHJjIG9yIDApDQoNCiAgICBpbXBvcnQgYXJncGFyc2UNCg0KICAgIHBhcnNlciA9IGFyZ3BhcnNlLkFyZ3VtZW50UGFyc2VyKA0KICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzLicsDQogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0"
        <nul set /p="ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sIC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLA0KICAgICAgICBhZGRfaGVscD1GYWxzZSkNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdmaWxlcycsIG1ldGF2YXI9J0ZJTEUnLCBuYXJncz0nKicsIGFjdGlvbj0nYXBwZW5kJywgaGVscD0nWmVybyBvciBtb3JlIGZpbGVzIHRvIG9wZXJhdGUgb24uJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgZmlsZXMgaW4gYXJjaGl2ZSBBUkNISVZFLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXgnLCAnLS1leHRyYWN0JywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nRXh0cmFjdCBGSUxFcyBmcm9tIEFSQ0hJVkUuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctYycsICctLWNyZWF0ZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0NyZWF0aXZlIEFSQ0hJVkUgZnJvbSBGSUxFcy4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1kJywgJy0tZGVsZXRlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nRGVsZXRlIEZJTEVzIGZyb20gQVJDSElWRS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1hJywgJy0tYXBwZW5kJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQXBwZW5kIEZJTEVzIHRvIEFSQ0hJVkUuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0yJywgJy0tdHdvJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nVXNlIHRoZSBSUEF2MiBmb3JtYXQgZm9yIGNyZWF0aW5nL2FwcGVuZGluZyB0byBhcmNoaXZlcy4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0zJywgJy0tdGhyZWUnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdVc2UgdGhlIFJQQXYzIGZvcm1hdCBmb3IgY3JlYXRpbmcvYXBwZW5kaW5nIHRvIGFyY2hpdmVzIChkZWZhdWx0KS4nKQ0KDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWsnLCAnLS1rZXknLCBtZXRhdmFyPSdLRVknLCBoZWxwPSdUaGUgb2JmdXNjYXRpb24ga2V5IHVzZWQgZm9yIGNyZWF0aW5nIFJQQXYzIGFyY2hpdmVzLCBpbiBoZXhhZGVjaW1hbCAoZGVmYXVsdDogMHhERUFEQkVFRikuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctcCcsICctLXBhZGRpbmcnLCBtZXRhdmFyPSdDT1VOVCcsIGhlbHA9J1RoZSBtYXhpbXVtIG51bWJlciBvZiBieXRlcyBvZiBwYWRkaW5nIHRvIGFkZCBiZXR3ZWVuIGZpbGVzIChkZWZhdWx0OiAwKS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1vJywgJy0tb3V0ZmlsZScsIGhlbHA9J0FuIGFsdGVybmF0aXZlIG91dHB1dCBhcmNoaXZlIGZpbGUgd2hlbiBhcHBlbmRpbmcgdG8gb3IgZGVsZXRpbmcgZnJvbSBhcmNoaXZlcywgb3Igb3V0cHV0IGRpcmVjdG9yeSB3aGVuIGV4dHJhY3RpbmcuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy12JywgJy0tdmVyYm9zZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0JlIGEgYml0IG1vcmUgdmVyYm9zZSB3aGlsZSBwZXJmb3JtaW5nIG9wZXJhdGlvbnMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctVicsICctLXZlcnNpb24nLCBhY3Rpb249J3ZlcnNpb24nLCB2ZXJzaW9uPSdycGF0b29sIHYwLjgnLCBoZWxwPSdTaG93IHZlcnNpb24gaW5mb3JtYXRpb24uJykNCiAgICBhcmd1bWVudHMgPSBwYXJzZXIucGFyc2VfYXJncygpDQoNCiAgICAjIERldGVybWluZSBSUEEgdmVyc2lvbi4NCiAgICBpZiBhcmd1bWVudHMudHdvOg0KICAgICAgICB2ZXJzaW9uID0gMg0KICAgIGVsc2U6DQogICAgICAgIHZlcnNpb24gPSAzDQoNCiAgICAjIERldGVybWluZSBSUEF2MyBrZXkuDQogICAgaWYgJ2tleScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMua2V5IGlzIG5vdCBOb25lOg0KICAgICAgICBrZXkgPSBpbnQoYXJndW1lbnRzLmtleSwgMTYpDQogICAgZWxzZToNCiAgICAgICAga2V5ID0gMHhERUFEQkVFRg0KDQogICAgIyBEZXRlcm1pbmUgcGFkZGluZyBieXRlcy4NCiAgICBpZiAncGFkZGluZycgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMucGFkZGluZyBpcyBub3QgTm9uZToNCiAgICAgICAgcGFkZGluZyA9IGludChhcmd1bWVudHMucGFkZGluZykNCiAgICBlbHNlOg0KICAgICAgICBwYWRkaW5nID0gMA0KDQogICAgIyBEZXRlcm1pbmUgb3V0cHV0IGZpbGUvZGlyZWN0b3J5IGFuZCBpbnB1dCBhcmNoaXZlDQogICAgaWYgYXJndW1lbnRzLmNyZWF0ZToNCiAgICAgICAgYXJjaGl2ZSA9IE5vbmUNCiAgICAgICAgb3V0cHV0ID0gX3VuaWNvZGUoYXJndW1lbnRzLmFyY2hpdmUpDQogICAgZWxzZToNCiAgICAgICAgYXJjaGl2ZSA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KICAgICAgICBpZiAnb3V0ZmlsZScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMub3V0ZmlsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5vdXRmaWxlKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgIyBEZWZhdWx0IG91dHB1dCBkaXJlY3RvcnkgZm9yIGV4dHJhY3Rpb24gaXMgdGhlIGN1cnJlbnQgZGlyZWN0b3J5Lg0KICAgICAgICAgICAgaWYgYXJndW1lbnRzLmV4dHJhY3Q6DQogICAgICAgICAgICAgICAgb3V0cHV0ID0gJy4nDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KDQogICAgIyBOb3JtYWxpemUgZmlsZXMuDQogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6DQogICAgICAgIGFyZ3VtZW50cy5maWxlcyA9IGFyZ3VtZW50cy5maWxlc1swXQ0KDQogICAgdHJ5Og0KICAgICAgICBhcmNoaXZlID0gUmVuUHlBcmNoaXZlKGFyY2hpdmUsIHBhZGxlbmd0aD1wYWRkaW5nLCBrZXk9a2V5LCB2ZXJzaW9uPXZlcnNpb24sIHZlcmJvc2U9YXJndW1lbnRzLnZlcmJvc2UpDQogICAgZXhjZXB0IChWYWx1ZUVycm9yLCB6bGliLmVycm9yLCBJbmRleEVycm9yLCBFT0ZFcnJvciwgcGlja2xlLlVucGlja2xpbmdFcnJvcikgYXMgZToNCiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDIpDQogICAgZXhjZXB0IElPRXJyb3IgYXMgZToNCiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICBpZiBhcmd1bWVudHMuY3JlYXRlIG9yIGFyZ3VtZW50cy5hcHBlbmQ6DQogICAgICAgICMgV2UgbmVlZCB0aGlzIHNlcGVyYXRlIGZ1bmN0aW9uIHRvIHJlY3Vyc2l2ZWx5IHByb2Nlc3MgZGlyZWN0b3JpZXMuDQogICAgICAgIGRlZiBhZGRfZmlsZShmaWxlbmFtZSk6DQogICAgICAgICAgICAjIElmIHRoZSBhcmNoaXZlIHBhdGggZGlmZmVycyBmcm9tIHRoZSBhY3R1YWwgZmlsZSBwYXRoLCBhcyBnaXZlbiBpbiB0aGUgYXJndW1lbnQsDQogICAgICAgICAgICAjIGV4dHJhY3QgdGhlIGFyY2hpdmUgcGF0aCBhbmQgYWN0dWFsIGZpbGUgcGF0aC4NCiAgICAgICAgICAgIGlmIGZpbGVuYW1lLmZpbmQoJz0nKSAhPSAtMToNCiAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvdXRmaWxlID0gZmlsZW5hbWUNCg0KICAgICAgICAgICAgaWYgb3MucGF0aC5pc2RpcihmaWxlbmFtZSk6DQogICAgICAgICAgICAgICAgZm9yIGZpbGUgaW4gb3MubGlzdGRpcihmaWxlbmFtZSk6DQogICAgICAgICAgICAgICAgICAgICMgV2UgbmVlZCB0byBkbyB0aGlzIGluIG9yZGVyIHRvIG1haW50YWluIGEgcG9zc2libGUgQVJDSElWRT1SRUFMIG1hcHBpbmcgYmV0d2VlbiBkaXJlY3Rvcmllcy4NCiAgICAgICAgICAgICAgICAgICAgYWRkX2ZpbGUob3V0ZmlsZSArIG9zLnNlcCArIGZpbGUgKyAnPScgKyBmaWxlbmFtZSArIG9zLnNlcCArIGZpbGUpDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZpbGVuYW1lLCAncmInKSBhcyBmaWxlOg0KICAgICAgICAgICAgICAgICAgICAgICAgYXJjaGl2ZS5hZGQob3V0ZmlsZSwgZmlsZS5yZWFkKCkpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGFkZCBmaWxlIHswfSB0byBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCg0KICAgICAgICAjIEl0ZXJhdGUgb3ZlciB0aGUgZ2l2ZW4gZmlsZXMgdG8gYWRkIHRvIGFyY2hpdmUuDQogICAgICAgIGZvciBmaWxlbmFtZSBpbiBhcmd1bWVudHMuZmlsZXM6DQogICAgICAgICAgICBhZGRfZmlsZShfdW5pY29kZShmaWxlbmFtZSkpDQoNCiAgICAgICAgIyBTZXQgdmVyc2lvbiBmb3Igc2F2aW5nLCBhbmQgc2F2ZS4NCiAgICAgICAgYXJjaGl2ZS52ZXJzaW9uID0gdmVyc2lvbg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBhcmNoaXZlLnNhdmUob3V0cHV0KQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IHNhdmUgYXJjaGl2ZSBmaWxlOiB7MH0nLmZvcm1hdChlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgIGVsaWYgYXJndW1lbnRzLmRlbGV0ZToNCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgdGhlIGdpdmVuIGZpbGVzIHRvIGRlbGV0ZSBmcm9tIHRoZSBhcmNoaXZlLg0KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gYXJndW1lbnRzLmZpbGVzOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGFyY2hpdmUucmVtb3ZlKGZpbGVuYW1lKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZGVsZXRlIGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQoNCiAgICAgICAgIyBTZXQgdmVyc2lvbiBmb3Igc2F2aW5nLCBhbmQgc2F2ZS4NCiAgICAgICAgYXJjaGl2ZS52ZXJzaW9uID0gdmVyc2lvbg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBhcmNoaXZlLnNhdmUob3V0cHV0KQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IHNhdmUgYXJjaGl2ZSBmaWxlOiB7MH0nLmZvcm1hdChlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgIGVsaWYgYXJndW1lbnRzLmV4dHJhY3Q6DQog"
        <nul set /p="ICAgICAgIHJjID0gYXJjaGl2ZS5leHRyYWN0X2Zhc3Qob3V0cHV0LCBhcmd1bWVudHMuZmlsZXMgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGVsc2UgTm9uZSkNCiAgICAgICAgaWYgcmM6DQogICAgICAgICAgICBzeXMuZXhpdChyYykNCiAgICBlbGlmIGFyZ3VtZW50cy5saXN0Og0KICAgICAgICAjIFByaW50IHRoZSBzb3J0ZWQgZmlsZSBsaXN0Lg0KICAgICAgICBsaXN0ID0gYXJjaGl2ZS5saXN0KCkNCiAgICAgICAgbGlzdC5zb3J0KCkNCiAgICAgICAgZm9yIGZpbGUgaW4gbGlzdDoNCiAgICAgICAgICAgIHByaW50KGZpbGUpDQogICAgZWxzZToNCiAgICAgICAgcHJpbnQoJ05vIG9wZXJhdGlvbiBnaXZlbiA6KCcpDQogICAgICAgIHByaW50KCdVc2UgezB9IC0taGVscCBmb3IgdXNhZ2UgZGV0YWlscy4nLmZvcm1hdChzeXMuYXJndlswXSkpDQoNCg=="
    )
) else (
    >"%rpatool%.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCiMgLSotIGNvZGluZzogdXRmLTggLSotCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24KaW1wb3J0IHN5cwppbXBvcnQgb3MKaW1wb3J0IGVycm5vCgpzeXMucGF0aC5hcHBlbmQoJy4uJykKdHJ5OgogICAgaW1wb3J0IG1haW4KZXhjZXB0OgogICAgcGFzcwppbXBvcnQgcmVucHkub2JqZWN0CmltcG9ydCByZW5weS5jb25maWcKaW1wb3J0IHJlbnB5LmxvYWRlcgp0cnk6CiAgICBpbXBvcnQgcmVucHkudXRpbApleGNlcHQ6CiAgICBwYXNzCgoKRVhJVF9FTk9TUEMgPSAyOAoKX0FOU0lfV0FSTiA9IHUnWyBceDFiWzM4OzU7MjA4bVdBUk5ceDFiWzBtIF0nCl9BTlNJX0lORk8gPSB1J1sgXHgxYls5Nm1JTkZPXHgxYlswbSBdJwpfQU5TSV9ZRUwgPSB1J1x4MWJbOTNtJwpfQU5TSV9SRVMgPSB1J1x4MWJbMG0nCgpfRU5PU1BDX01TR1MgPSB7CiAgICAnZW4nOiB7CiAgICAgICAgJ2hkcic6IHUnTm8gc3BhY2UgbGVmdCBvbiBkcml2ZSB7ZHJpdmV9ICh7ZnJlZX0gZnJlZSkgd2hpbGUgdW5wYWNraW5nOiB7bmFtZX0nLAogICAgICAgICdhc2snOiB1J0ZyZWUgdXAgZGlzayBzcGFjZSBhbmQgcHJlc3MgW1ldIHRvIGNvbnRpbnVlLCBvciBbTl0gdG8gY2FuY2VsIGFuZCByZW1vdmUgZXh0cmFjdGVkIGZpbGVzOiAnLAogICAgICAgICdjbGVhbmVkJzogdSdSZW1vdmVkIHtmaWxlc30gZXh0cmFjdGVkIGZpbGUocykgKHtmcmVlZH0gZnJlZWQpIGFuZCB7ZGlyc30gZm9sZGVyKHMpLicsCiAgICAgICAgJ2NsZWFuZWRfbm9uZSc6IHUnTm8gbmV3bHkgZXh0cmFjdGVkIGZpbGVzIGNvdWxkIGJlIHJlbW92ZWQgYXV0b21hdGljYWxseS4nLAogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0NvdWxkIG5vdCByZW1vdmUgYWxsIGV4dHJhY3RlZCBmaWxlcyBhdXRvbWF0aWNhbGx5LicsCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdDcmVhdGVkIGZvbGRlcnMgKHlvdSBjYW4gZGVsZXRlIHRoZW0gbWFudWFsbHkgdG8gZnJlZSBzcGFjZSk6JywKICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdGaWxlcyB0aGF0IGNvdWxkIG5vdCBiZSByZW1vdmVkOicsCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBhbmQge259IG1vcmUnLAogICAgfSwKICAgICdmcic6IHsKICAgICAgICAnaGRyJzogdSdFc3BhY2UgZGlzcXVlIGluc3VmZmlzYW50IHN1ciBsZSBsZWN0ZXVyIHtkcml2ZX0gKHtmcmVlfSBsaWJyZSkgbG9ycyBkZSBsYSBkXHUwMGU5Y29tcHJlc3Npb24gZGUgOiB7bmFtZX0nLAogICAgICAgICdhc2snOiB1J0xpYlx1MDBlOXJleiBkZSBsXCdlc3BhY2UgZGlzcXVlIGV0IGFwcHV5ZXogc3VyIFtPXSBwb3VyIGNvbnRpbnVlciwgb3UgW05dIHBvdXIgYW5udWxlciBldCBzdXBwcmltZXIgbGVzIGZpY2hpZXJzIGV4dHJhaXRzIDogJywKICAgICAgICAnY2xlYW5lZCc6IHUne2ZpbGVzfSBmaWNoaWVyKHMpIGV4dHJhaXQocykgKHtmcmVlZH0gbGliXHUwMGU5clx1MDBlOXMpIGV0IHtkaXJzfSBkb3NzaWVyKHMpIHN1cHByaW1cdTAwZTkocykuJywKICAgICAgICAnY2xlYW5lZF9ub25lJzogdSdBdWN1biBmaWNoaWVyIG5vdXZlbGxlbWVudCBleHRyYWl0IG5cJ2EgcHUgXHUwMGVhdHJlIHN1cHByaW1cdTAwZTkgYXV0b21hdGlxdWVtZW50LicsCiAgICAgICAgJ3BhcnRpYWxfd2Fybic6IHUnSW1wb3NzaWJsZSBkZSBzdXBwcmltZXIgYXV0b21hdGlxdWVtZW50IHRvdXMgbGVzIGZpY2hpZXJzIGV4dHJhaXRzLicsCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdEb3NzaWVycyBjclx1MDBlOVx1MDBlOXMgKHZvdXMgcG91dmV6IGxlcyBzdXBwcmltZXIgbWFudWVsbGVtZW50IHBvdXIgbGliXHUwMGU5cmVyIGRlIGxcJ2VzcGFjZSkgOicsCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnRmljaGllcnMgcXVpIG5cJ29udCBwYXMgcHUgXHUwMGVhdHJlIHN1cHByaW1cdTAwZTlzIDonLAogICAgICAgICdtb3JlJzogdScuLi4gZXQge259IGRlIHBsdXMnLAogICAgfSwKICAgICdlcyc6IHsKICAgICAgICAnaGRyJzogdSdObyBxdWVkYSBlc3BhY2lvIGVuIGxhIHVuaWRhZCB7ZHJpdmV9ICh7ZnJlZX0gbGlicmVzKSBhbCBkZXNjb21wcmltaXI6IHtuYW1lfScsCiAgICAgICAgJ2Fzayc6IHUnTGliZXJlIGVzcGFjaW8gZW4gZGlzY28geSBwcmVzaW9uZSBbU10gcGFyYSBjb250aW51YXIsIG8gW05dIHBhcmEgY2FuY2VsYXIgeSBlbGltaW5hciBsb3MgYXJjaGl2b3MgZXh0cmFcdTAwZWRkb3M6ICcsCiAgICAgICAgJ2NsZWFuZWQnOiB1J1NlIGVsaW1pbmFyb24ge2ZpbGVzfSBhcmNoaXZvKHMpIGV4dHJhXHUwMGVkZG8ocykgKHtmcmVlZH0gbGliZXJhZG9zKSB5IHtkaXJzfSBjYXJwZXRhKHMpLicsCiAgICAgICAgJ2NsZWFuZWRfbm9uZSc6IHUnTm8gc2UgcHVkaWVyb24gZWxpbWluYXIgYXV0b21cdTAwZTF0aWNhbWVudGUgYXJjaGl2b3MgcmVjaVx1MDBlOW4gZXh0cmFcdTAwZWRkb3MuJywKICAgICAgICAncGFydGlhbF93YXJuJzogdSdObyBzZSBwdWRpZXJvbiBlbGltaW5hciBhdXRvbVx1MDBlMXRpY2FtZW50ZSB0b2RvcyBsb3MgYXJjaGl2b3MgZXh0cmFcdTAwZWRkb3MuJywKICAgICAgICAnbWFudWFsX2RpcnMnOiB1J0NhcnBldGFzIGNyZWFkYXMgKHB1ZWRlIGVsaW1pbmFybGFzIG1hbnVhbG1lbnRlIHBhcmEgbGliZXJhciBlc3BhY2lvKTonLAogICAgICAgICdtYW51YWxfZmlsZXMnOiB1J0FyY2hpdm9zIHF1ZSBubyBzZSBwdWRpZXJvbiBlbGltaW5hcjonLAogICAgICAgICdtb3JlJzogdScuLi4geSB7bn0gbVx1MDBlMXMnLAogICAgfSwKICAgICdpdCc6IHsKICAgICAgICAnaGRyJzogdSdTcGF6aW8gaW5zdWZmaWNpZW50ZSBzdWxsXCd1bml0XHUwMGUwIHtkcml2ZX0gKHtmcmVlfSBsaWJlcmkpIGR1cmFudGUgbFwnZXN0cmF6aW9uZSBkaToge25hbWV9JywKICAgICAgICAnYXNrJzogdSdMaWJlcmEgc3BhemlvIHN1IGRpc2NvIGUgcHJlbWkgW1NdIHBlciBjb250aW51YXJlLCBvcHB1cmUgW05dIHBlciBhbm51bGxhcmUgZSByaW11b3ZlcmUgaSBmaWxlIGVzdHJhdHRpOiAnLAogICAgICAgICdjbGVhbmVkJzogdSdSaW1vc3NpIHtmaWxlc30gZmlsZSBlc3RyYXR0aSAoe2ZyZWVkfSBsaWJlcmF0aSkgZSB7ZGlyc30gY2FydGVsbGEvZS4nLAogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J0ltcG9zc2liaWxlIHJpbXVvdmVyZSBhdXRvbWF0aWNhbWVudGUgaSBmaWxlIGFwcGVuYSBlc3RyYXR0aS4nLAogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0ltcG9zc2liaWxlIHJpbXVvdmVyZSBhdXRvbWF0aWNhbWVudGUgdHV0dGkgaSBmaWxlIGVzdHJhdHRpLicsCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdDYXJ0ZWxsZSBjcmVhdGUgKHB1b2kgZWxpbWluYXJsZSBtYW51YWxtZW50ZSBwZXIgbGliZXJhcmUgc3BhemlvKTonLAogICAgICAgICdtYW51YWxfZmlsZXMnOiB1J0ZpbGUgY2hlIG5vbiBcdTAwZTggc3RhdG8gcG9zc2liaWxlIHJpbXVvdmVyZTonLAogICAgICAgICdtb3JlJzogdScuLi4gZSBhbHRyaSB7bn0nLAogICAgfSwKICAgICdkZSc6IHsKICAgICAgICAnaGRyJzogdSdLZWluIFNwZWljaGVycGxhdHogbWVociBhdWYgTGF1Zndlcmsge2RyaXZlfSAoe2ZyZWV9IGZyZWkpIGJlaW0gRW50cGFja2VuIHZvbjoge25hbWV9JywKICAgICAgICAnYXNrJzogdSdHZWJlbiBTaWUgU3BlaWNoZXJwbGF0eiBmcmVpIHVuZCBkclx1MDBmY2NrZW4gU2llIFtKXSB6dW0gRm9ydGZhaHJlbiBvZGVyIFtOXSB6dW0gQWJicmVjaGVuIHVuZCBMXHUwMGY2c2NoZW4gZGVyIGVudHBhY2t0ZW4gRGF0ZWllbjogJywKICAgICAgICAnY2xlYW5lZCc6IHUne2ZpbGVzfSBlbnRwYWNrdGUgRGF0ZWkoZW4pICh7ZnJlZWR9IGZyZWlnZWdlYmVuKSB1bmQge2RpcnN9IE9yZG5lciBlbnRmZXJudC4nLAogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J0VzIGtvbm50ZW4ga2VpbmUgbmV1IGVudHBhY2t0ZW4gRGF0ZWllbiBhdXRvbWF0aXNjaCBlbnRmZXJudCB3ZXJkZW4uJywKICAgICAgICAncGFydGlhbF93YXJuJzogdSdFcyBrb25udGVuIG5pY2h0IGFsbGUgZW50cGFja3RlbiBEYXRlaWVuIGF1dG9tYXRpc2NoIGVudGZlcm50IHdlcmRlbi4nLAogICAgICAgICdtYW51YWxfZGlycyc6IHUnRXJzdGVsbHRlIE9yZG5lciAoU2llIGtcdTAwZjZubmVuIHNpZSBtYW51ZWxsIGxcdTAwZjZzY2hlbiwgdW0gU3BlaWNoZXJwbGF0eiBmcmVpenVnZWJlbik6JywKICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdEYXRlaWVuLCBkaWUgbmljaHQgZW50ZmVybnQgd2VyZGVuIGtvbm50ZW46JywKICAgICAgICAnbW9yZSc6IHUnLi4uIHVuZCB7bn0gd2VpdGVyZScsCiAgICB9LAogICAgJ3J1JzogewogICAgICAgICdoZHInOiB1J1x1MDQxZFx1MDQzNVx1MDQzNFx1MDQzZVx1MDQ0MVx1MDQ0Mlx1MDQzMFx1MDQ0Mlx1MDQzZVx1MDQ0N1x1MDQzZFx1MDQzZSBcdTA0M2NcdTA0MzVcdTA0NDFcdTA0NDJcdTA0MzAgXHUwNDNkXHUwNDMwIFx1MDQzNFx1MDQzOFx1MDQ0MVx1MDQzYVx1MDQzNSB7ZHJpdmV9IChcdTA0NDFcdTA0MzJcdTA0M2VcdTA0MzFcdTA0M2VcdTA0MzRcdTA0M2RcdTA0M2Uge2ZyZWV9KSBcdTA0M2ZcdTA0NDBcdTA0MzggXHUwNDQwXHUwNDMwXHUwNDQxXHUwNDNmXHUwNDMwXHUwNDNhXHUwNDNlXHUwNDMyXHUwNDNhXHUwNDM1OiB7bmFtZX0nLAogICAgICAgICdhc2snOiB1J1x1MDQxZVx1MDQ0MVx1MDQzMlx1MDQzZVx1MDQzMVx1MDQzZVx1MDQzNFx1MDQzOFx1MDQ0Mlx1MDQzNSBcdTA0M2NcdTA0MzVcdTA0NDFcdTA0NDJcdTA0M2UgXHUwNDNkXHUwNDMwIFx1MDQzNFx1MDQzOFx1MDQ0MVx1MDQzYVx1MDQzNSBcdTA0MzggXHUwNDNkXHUwNDMwXHUwNDM2XHUwNDNjXHUwNDM4XHUwNDQyXHUwNDM1IFtZXSBcdTA0MzRcdTA0M2JcdTA0NGYgXHUwNDNmXHUwNDQwXHUwNDNlXHUwNDM0XHUwNDNlXHUwNDNiXHUwNDM2XHUwNDM1XHUwNDNkXHUwNDM4XHUwNDRmIFx1MDQzOFx1MDQzYlx1MDQzOCBbTl0gXHUwNDM0XHUwNDNiXHUwNDRmIFx1MDQzZVx1MDQ0Mlx1MDQzY1x1MDQzNVx1MDQzZFx1MDQ0YiBcdTA0MzggXHUwNDQzXHUwNDM0XHUwNDMwXHUwNDNiXHUwNDM1XHUwNDNkXHUwNDM4XHUwNDRmIFx1MDQzOFx1MDQzN1x1MDQzMlx1MDQzYlx1MDQzNVx1MDQ0N1x1MDQ1MVx1MDQzZFx1MDQzZFx1MDQ0Ylx1MDQ0NSBcdTA0NDRcdTA0MzBcdTA0MzlcdTA0M2JcdTA0M2VcdTA0MzI6ICcsCiAgICAgICAgJ2NsZWFuZWQnOiB1J1x1MDQyM1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzNVx1MDQzZFx1MDQzZSBcdTA0MzhcdTA0MzdcdTA0MzJcdTA0M2JcdTA0MzVcdTA0NDdcdTA0NTFcdTA0M2RcdTA0M2RcdTA0NGJcdTA0NDUgXHUwNDQ0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDNlXHUwNDMyOiB7ZmlsZXN9IChcdTA0M2VcdTA0NDFcdTA0MzJcdTA0M2VcdTA0MzFcdTA0M2VcdTA0MzZcdTA0MzRcdTA0MzVcdTA0M2RcdTA0M2Uge2ZyZWVkfSkgXHUwNDM4IFx1MDQzZlx1MDQzMFx1MDQzZlx1MDQzZVx1MDQzYToge2RpcnN9LicsCiAgICAgICAgJ2NsZWFuZWRfbm9uZSc6IHUnXHUwNDFkXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzZVx1MDQ0MVx1MDQ0YyBcdTA0MzBcdTA0MzJcdTA0NDJcdTA0M2VcdTA0M2NcdTA0MzBcdTA0NDJcdTA0MzhcdTA0NDdcdTA0MzVcdTA0NDFcdTA0M2FcdTA0MzggXHUwNDQzXHUwNDM0XHUwNDMwXHUwNDNiXHUwNDM4XHUwNDQyXHUwNDRjIFx1MDQzMlx1MDQzZFx1MDQz"
        <nul set /p="ZVx1MDQzMlx1MDQ0YyBcdTA0MzhcdTA0MzdcdTA0MzJcdTA0M2JcdTA0MzVcdTA0NDdcdTA0NTFcdTA0M2RcdTA0M2RcdTA0NGJcdTA0MzUgXHUwNDQ0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDRiLicsCiAgICAgICAgJ3BhcnRpYWxfd2Fybic6IHUnXHUwNDFkXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzZVx1MDQ0MVx1MDQ0YyBcdTA0MzBcdTA0MzJcdTA0NDJcdTA0M2VcdTA0M2NcdTA0MzBcdTA0NDJcdTA0MzhcdTA0NDdcdTA0MzVcdTA0NDFcdTA0M2FcdTA0MzggXHUwNDQzXHUwNDM0XHUwNDMwXHUwNDNiXHUwNDM4XHUwNDQyXHUwNDRjIFx1MDQzMlx1MDQ0MVx1MDQzNSBcdTA0MzhcdTA0MzdcdTA0MzJcdTA0M2JcdTA0MzVcdTA0NDdcdTA0NTFcdTA0M2RcdTA0M2RcdTA0NGJcdTA0MzUgXHUwNDQ0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDRiLicsCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdcdTA0MjFcdTA0M2VcdTA0MzdcdTA0MzRcdTA0MzBcdTA0M2RcdTA0M2RcdTA0NGJcdTA0MzUgXHUwNDNmXHUwNDMwXHUwNDNmXHUwNDNhXHUwNDM4IChcdTA0MzJcdTA0NGIgXHUwNDNjXHUwNDNlXHUwNDM2XHUwNDM1XHUwNDQyXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzOFx1MDQ0Mlx1MDQ0YyBcdTA0MzhcdTA0NDUgXHUwNDMyXHUwNDQwXHUwNDQzXHUwNDQ3XHUwNDNkXHUwNDQzXHUwNDRlLCBcdTA0NDdcdTA0NDJcdTA0M2VcdTA0MzFcdTA0NGIgXHUwNDNlXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDM4XHUwNDQyXHUwNDRjIFx1MDQzY1x1MDQzNVx1MDQ0MVx1MDQ0Mlx1MDQzZSk6JywKICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdcdTA0MjRcdTA0MzBcdTA0MzlcdTA0M2JcdTA0NGIsIFx1MDQzYVx1MDQzZVx1MDQ0Mlx1MDQzZVx1MDQ0MFx1MDQ0Ylx1MDQzNSBcdTA0M2RcdTA0MzUgXHUwNDQzXHUwNDM0XHUwNDMwXHUwNDNiXHUwNDNlXHUwNDQxXHUwNDRjIFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzOFx1MDQ0Mlx1MDQ0YzonLAogICAgICAgICdtb3JlJzogdScuLi4gXHUwNDM4IFx1MDQzNVx1MDQ0OVx1MDQ1MSB7bn0nLAogICAgfSwKICAgICd6aCc6IHsKICAgICAgICAnaGRyJzogdSdcdTg5ZTNcdTUzMDUge25hbWV9IFx1NjVmNlx1OWE3MVx1NTJhOFx1NTY2OCB7ZHJpdmV9IFx1N2E3YVx1OTVmNFx1NGUwZFx1OGRiM1x1ZmYwOFx1NTI2OVx1NGY1OSB7ZnJlZX1cdWZmMDknLAogICAgICAgICdhc2snOiB1J1x1OGJmN1x1OTFjYVx1NjUzZVx1NzhjMVx1NzZkOFx1N2E3YVx1OTVmNFx1NTQwZVx1NjMwOSBbWV0gXHU3ZWU3XHU3ZWVkXHVmZjBjXHU2MjE2XHU2MzA5IFtOXSBcdTUzZDZcdTZkODhcdTVlNzZcdTUyMjBcdTk2NjRcdTVkZjJcdTYzZDBcdTUzZDZcdTc2ODRcdTY1ODdcdTRlZjZcdWZmMWEnLAogICAgICAgICdjbGVhbmVkJzogdSdcdTVkZjJcdTUyMjBcdTk2NjQge2ZpbGVzfSBcdTRlMmFcdTVkZjJcdTYzZDBcdTUzZDZcdTc2ODRcdTY1ODdcdTRlZjZcdWZmMDhcdTkxY2FcdTY1M2Uge2ZyZWVkfVx1ZmYwOVx1NTQ4YyB7ZGlyc30gXHU0ZTJhXHU2NTg3XHU0ZWY2XHU1OTM5XHUzMDAyJywKICAgICAgICAnY2xlYW5lZF9ub25lJzogdSdcdTY1ZTBcdTZjZDVcdTgxZWFcdTUyYThcdTUyMjBcdTk2NjRcdTY1YjBcdTYzZDBcdTUzZDZcdTc2ODRcdTY1ODdcdTRlZjZcdTMwMDInLAogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J1x1NjVlMFx1NmNkNVx1ODFlYVx1NTJhOFx1NTIyMFx1OTY2NFx1NjI0MFx1NjcwOVx1NWRmMlx1NjNkMFx1NTNkNlx1NzY4NFx1NjU4N1x1NGVmNlx1MzAwMicsCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdcdTVkZjJcdTUyMWJcdTVlZmFcdTc2ODRcdTY1ODdcdTRlZjZcdTU5MzlcdWZmMDhcdTYwYThcdTUzZWZcdTRlZTVcdTYyNGJcdTUyYThcdTUyMjBcdTk2NjRcdTRlZTVcdTkxY2FcdTY1M2VcdTdhN2FcdTk1ZjRcdWZmMDlcdWZmMWEnLAogICAgICAgICdtYW51YWxfZmlsZXMnOiB1J1x1NjVlMFx1NmNkNVx1NTIyMFx1OTY2NFx1NzY4NFx1NjU4N1x1NGVmNlx1ZmYxYScsCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBcdTRlZTVcdTUzY2FcdTUzZTZcdTU5MTYge259IFx1OTg3OScsCiAgICB9LAp9CgoKZGVmIF90b190ZXh0KHMpOgogICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzOgogICAgICAgIGlmIGlzaW5zdGFuY2UocywgYnl0ZXMpOgogICAgICAgICAgICByZXR1cm4gcy5kZWNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQogICAgICAgIHJldHVybiBzCiAgICBpZiBpc2luc3RhbmNlKHMsIHVuaWNvZGUpOgogICAgICAgIHJldHVybiBzCiAgICByZXR1cm4gcy5kZWNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQoKCmRlZiBfZ2V0X2xhbmcoKToKICAgIGxuZyA9IChvcy5lbnZpcm9uLmdldCgnTE5HJykgb3IgJ2VuJykuc3RyaXAoKS5sb3dlcigpWzoyXQogICAgcmV0dXJuIGxuZyBpZiBsbmcgaW4gX0VOT1NQQ19NU0dTIGVsc2UgJ2VuJwoKCmRlZiBfaXNfZW5vc3BjKGV4Yyk6CiAgICBpZiBnZXRhdHRyKGV4YywgJ2Vycm5vJywgTm9uZSkgPT0gZXJybm8uRU5PU1BDOgogICAgICAgIHJldHVybiBUcnVlCiAgICBpZiBnZXRhdHRyKGV4YywgJ3dpbmVycm9yJywgTm9uZSkgaW4gKDM5LCAxMTIpOgogICAgICAgIHJldHVybiBUcnVlCiAgICByZXR1cm4gRmFsc2UKCgpkZWYgX3NhZmVfc3RkZXJyKG1zZyk6CiAgICB0cnk6CiAgICAgICAgcHJpbnQobXNnLCBmaWxlPXN5cy5zdGRlcnIpCiAgICBleGNlcHQgKElPRXJyb3IsIE9TRXJyb3IpOgogICAgICAgIHBhc3MKCgpkZWYgX2dldF9mcmVlX3NwYWNlKHBhdGgpOgogICAgdHJ5OgogICAgICAgIHRhcmdldCA9IG9zLnBhdGguYWJzcGF0aChwYXRoKQogICAgICAgIHdoaWxlIHRhcmdldCBhbmQgbm90IG9zLnBhdGguZXhpc3RzKHRhcmdldCk6CiAgICAgICAgICAgIHBhcmVudCA9IG9zLnBhdGguZGlybmFtZSh0YXJnZXQpCiAgICAgICAgICAgIGlmIHBhcmVudCA9PSB0YXJnZXQ6CiAgICAgICAgICAgICAgICBicmVhawogICAgICAgICAgICB0YXJnZXQgPSBwYXJlbnQKICAgICAgICBpZiBvcy5uYW1lID09ICdudCc6CiAgICAgICAgICAgIGltcG9ydCBjdHlwZXMKICAgICAgICAgICAgZnJlZV9ieXRlcyA9IGN0eXBlcy5jX3Vsb25nbG9uZygwKQogICAgICAgICAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMyBhbmQgbm90IGlzaW5zdGFuY2UodGFyZ2V0LCB1bmljb2RlKToKICAgICAgICAgICAgICAgIHRhcmdldCA9IHRhcmdldC5kZWNvZGUoc3lzLmdldGZpbGVzeXN0ZW1lbmNvZGluZygpIG9yICdtYmNzJywgJ3JlcGxhY2UnKQogICAgICAgICAgICByZXMgPSBjdHlwZXMud2luZGxsLmtlcm5lbDMyLkdldERpc2tGcmVlU3BhY2VFeFcoCiAgICAgICAgICAgICAgICBjdHlwZXMuY193Y2hhcl9wKHRhcmdldCksIGN0eXBlcy5ieXJlZihmcmVlX2J5dGVzKSwgTm9uZSwgTm9uZQogICAgICAgICAgICApCiAgICAgICAgICAgIGlmIHJlczoKICAgICAgICAgICAgICAgIHJldHVybiBmcmVlX2J5dGVzLnZhbHVlCiAgICAgICAgZWxpZiBoYXNhdHRyKG9zLCAnc3RhdHZmcycpOgogICAgICAgICAgICBzdCA9IG9zLnN0YXR2ZnModGFyZ2V0KQogICAgICAgICAgICByZXR1cm4gc3QuZl9iYXZhaWwgKiBzdC5mX2Zyc2l6ZQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICBwYXNzCiAgICByZXR1cm4gTm9uZQoKCmRlZiBfZm10X2J5dGVzKG4pOgogICAgaWYgbiBpcyBOb25lOgogICAgICAgIHJldHVybiAnPycKICAgIG4gPSBmbG9hdChuKQogICAgZm9yIHVuaXQgaW4gKCdCJywgJ0tCJywgJ01CJywgJ0dCJywgJ1RCJyk6CiAgICAgICAgaWYgbiA8IDEwMjQuMCBvciB1bml0ID09ICdUQic6CiAgICAgICAgICAgIGlmIHVuaXQgPT0gJ0InOgogICAgICAgICAgICAgICAgcmV0dXJuICclZCBCJyAlIGludChuKQogICAgICAgICAgICByZXR1cm4gJyUuMWYgJXMnICUgKG4sIHVuaXQpCiAgICAgICAgbiAvPSAxMDI0LjAKICAgIHJldHVybiAnJWQgQicgJSBpbnQobikKCgpkZWYgX2NvbnNvbGVfd3JpdGUodGV4dCk6CiAgICB0ZXh0ID0gX3RvX3RleHQodGV4dCkKICAgIGludGVyYWN0aXZlID0gKG9zLm5hbWUgPT0gJ250JyBhbmQgc3lzLnN0ZGluIGlzIG5vdCBOb25lIGFuZCBzeXMuc3RkaW4uaXNhdHR5KCkpCiAgICBpZiBpbnRlcmFjdGl2ZToKICAgICAgICB0cnk6CiAgICAgICAgICAgIGltcG9ydCBjdHlwZXMKICAgICAgICAgICAgaW1wb3J0IG1zdmNydAogICAgICAgICAgICB3aXRoIG9wZW4oJ0NPTk9VVCQnLCAnd2InLCAwKSBhcyBjb246CiAgICAgICAgICAgICAgICBoYW5kbGUgPSBtc3ZjcnQuZ2V0X29zZmhhbmRsZShjb24uZmlsZW5vKCkpCiAgICAgICAgICAgICAgICBrZXJuZWwzMiA9IGN0eXBlcy53aW5kbGwua2VybmVsMzIKICAgICAgICAgICAgICAgIHdyaXRlX2NvbnNvbGUgPSBrZXJuZWwzMi5Xcml0ZUNvbnNvbGVXCiAgICAgICAgICAgICAgICB3cml0ZV9jb25zb2xlLmFyZ3R5cGVzID0gWwogICAgICAgICAgICAgICAgICAgIGN0eXBlcy5jX3ZvaWRfcCwgY3R5cGVzLmNfd2NoYXJfcCwgY3R5cGVzLmNfdWxvbmcsCiAgICAgICAgICAgICAgICAgICAgY3R5cGVzLlBPSU5URVIoY3R5cGVzLmNfdWxvbmcpLCBjdHlwZXMuY192b2lkX3AKICAgICAgICAgICAgICAgIF0KICAgICAgICAgICAgICAgIHdyaXRlX2NvbnNvbGUucmVzdHlwZSA9IGN0eXBlcy5jX2ludAogICAgICAgICAgICAgICAgd3JpdHRlbiA9IGN0eXBlcy5jX3Vsb25nKDApCiAgICAgICAgICAgICAgICBpZiB3cml0ZV9jb25zb2xlKGN0eXBlcy5jX3ZvaWRfcChoYW5kbGUpLCB0ZXh0LCBsZW4odGV4dCksIGN0eXBlcy5ieXJlZih3cml0dGVuKSwgTm9uZSk6CiAgICAgICAgICAgICAgICAgICAgcmV0dXJuCiAgICAgICAgICAgICAgICBjcCA9IGtlcm5lbDMyLkdldENvbnNvbGVPdXRwdXRDUCgpIG9yIDY1MDAxCiAgICAgICAgICAgICAgICBlbmMgPSAndXRmLTgnIGlmIGNwID09IDY1MDAxIGVsc2UgKCdjcCVkJyAlIGNwKQogICAgICAgICAgICAgICAgY29uLndyaXRlKHRleHQuZW5jb2RlKGVuYywgJ3JlcGxhY2UnKSkKICAgICAgICAgICAgICAgIHJldHVybgogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHBhc3MKICAgIHRyeToKICAgICAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMzoKICAgICAgICAgICAgc3lzLnN0ZGVyci53cml0ZSh0ZXh0LmVuY29kZSgndXRmLTgnLCAncmVwbGFjZScpKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHN5cy5zdGRlcnIud3JpdGUodGV4dCkKICAgICAgICBzeXMuc3RkZXJyLmZsdXNoKCkKICAgIGV4Y2VwdCAoSU9FcnJvciwgT1NFcnJvcik6CiAgICAgICAgcGFzcwoKCmRlZiBfY29uc29sZV9yZWFkX3luKCk6CiAgICB5ZXNfY2hhcnMgPSB1J1lPU0onCiAgICBpZiBvcy5uYW1lID09ICdudCcgYW5kIHN5cy5zdGRpbiBpcyBub3QgTm9uZSBhbmQgc3lzLnN0ZGluLmlzYXR0eSgpOgogICAgICAgIHRyeToKICAgICAgICAgICAgaW1wb3J0IG1zdmNydAogICAgICAgICAgICB3aGlsZSBtc3ZjcnQua2JoaXQoKToKICAgICAgICAgICAgICAgIGNoID0gbXN2Y3J0LmdldHdjaCgpCiAgICAgICAgICAgICAgICBpZiBjaCBpbiAodSdceDAwJywgdSdceGUwJykgYW5kIG1zdmNydC5rYmhpdCgpOgogICAgICAgICAgICAgICAgICAgIG1zdmNydC5nZXR3Y2goKQogICAgICAgICAgICB3aGlsZSBU"
        <nul set /p="cnVlOgogICAgICAgICAgICAgICAgY2ggPSBtc3ZjcnQuZ2V0d2NoKCkKICAgICAgICAgICAgICAgIGlmIGNoIGluICh1J1x4MDAnLCB1J1x4ZTAnKToKICAgICAgICAgICAgICAgICAgICBtc3ZjcnQuZ2V0d2NoKCkKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgaWYgY2ggPT0gdSdceDAzJzoKICAgICAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1J05cclxuJykKICAgICAgICAgICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICAgICAgICAgIHVwID0gY2gudXBwZXIoKQogICAgICAgICAgICAgICAgaWYgdXAgaW4geWVzX2NoYXJzOgogICAgICAgICAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHVwICsgdSdcclxuJykKICAgICAgICAgICAgICAgICAgICByZXR1cm4gVHJ1ZQogICAgICAgICAgICAgICAgaWYgdXAgPT0gdSdOJzoKICAgICAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1J05cclxuJykKICAgICAgICAgICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBwYXNzCiAgICB0cnk6CiAgICAgICAgbGluZSA9IHN5cy5zdGRpbi5yZWFkbGluZSgpIGlmIHN5cy5zdGRpbiBpcyBub3QgTm9uZSBlbHNlICcnCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIGxpbmUgPSAnJwogICAgaWYgbm90IGxpbmU6CiAgICAgICAgX2NvbnNvbGVfd3JpdGUodSdOXHJcbicpCiAgICAgICAgcmV0dXJuIEZhbHNlCiAgICBhbnMgPSBfdG9fdGV4dChsaW5lKS5zdHJpcCgpLnVwcGVyKCkKICAgIGlmIGFucyBhbmQgYW5zWzBdIGluIHllc19jaGFyczoKICAgICAgICBfY29uc29sZV93cml0ZShhbnNbMF0gKyB1J1xyXG4nKQogICAgICAgIHJldHVybiBUcnVlCiAgICBfY29uc29sZV93cml0ZSh1J05cclxuJykKICAgIHJldHVybiBGYWxzZQoKCmRlZiBfcHJvbXB0X2Vub3NwYyhhcmNoaXZlX3BhdGgsIG91dHB1dCk6CiAgICBtc2dzID0gX0VOT1NQQ19NU0dTW19nZXRfbGFuZygpXQogICAgYWJzX291dCA9IG9zLnBhdGguYWJzcGF0aChvdXRwdXQpCiAgICBkcml2ZSA9IG9zLnBhdGguc3BsaXRkcml2ZShhYnNfb3V0KVswXSBvciBhYnNfb3V0CiAgICBmcmVlX3N0ciA9IF9mbXRfYnl0ZXMoX2dldF9mcmVlX3NwYWNlKGFic19vdXQpKQogICAgYXJjaF9uYW1lID0gb3MucGF0aC5iYXNlbmFtZShfdG9fdGV4dChhcmNoaXZlX3BhdGgpKSBpZiBhcmNoaXZlX3BhdGggZWxzZSB1JycKICAgIF9jb25zb2xlX3dyaXRlKHUnXHJcbicpCiAgICBfY29uc29sZV93cml0ZSh1JyVzICVzXHJcbicgJSAoCiAgICAgICAgX0FOU0lfV0FSTiwKICAgICAgICBtc2dzWydoZHInXS5mb3JtYXQoCiAgICAgICAgICAgIGRyaXZlPV9BTlNJX1lFTCArIF90b190ZXh0KGRyaXZlKSArIF9BTlNJX1JFUywKICAgICAgICAgICAgZnJlZT1fQU5TSV9ZRUwgKyBfdG9fdGV4dChmcmVlX3N0cikgKyBfQU5TSV9SRVMsCiAgICAgICAgICAgIG5hbWU9X0FOU0lfWUVMICsgYXJjaF9uYW1lICsgX0FOU0lfUkVTLAogICAgICAgICksCiAgICApKQogICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAlcycgJSBtc2dzWydhc2snXSkKICAgIHJldHVybiBfY29uc29sZV9yZWFkX3luKCkKCgpkZWYgX21ha2VkaXJzX3RyYWNrZWQocGF0aCwgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToKICAgIGlmIG5vdCBwYXRoOgogICAgICAgIHJldHVybgogICAgbm9ybSA9IG9zLnBhdGgubm9ybXBhdGgob3MucGF0aC5hYnNwYXRoKHBhdGgpKQogICAgaWYgbm9ybSBpbiBjcmVhdGVkX2RpcnNfc2V0IG9yIG9zLnBhdGguaXNkaXIobm9ybSk6CiAgICAgICAgcmV0dXJuCiAgICBtaXNzaW5nID0gW10KICAgIGN1ciA9IG5vcm0KICAgIHdoaWxlIGN1ciBhbmQgbm90IG9zLnBhdGguaXNkaXIoY3VyKToKICAgICAgICBtaXNzaW5nLmFwcGVuZChjdXIpCiAgICAgICAgcGFyZW50ID0gb3MucGF0aC5kaXJuYW1lKGN1cikKICAgICAgICBpZiBwYXJlbnQgPT0gY3VyOgogICAgICAgICAgICBicmVhawogICAgICAgIGN1ciA9IHBhcmVudAogICAgZm9yIGQgaW4gcmV2ZXJzZWQobWlzc2luZyk6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBvcy5ta2RpcihkKQogICAgICAgICAgICBpZiBkIG5vdCBpbiBjcmVhdGVkX2RpcnNfc2V0OgogICAgICAgICAgICAgICAgY3JlYXRlZF9kaXJzX3NldC5hZGQoZCkKICAgICAgICAgICAgICAgIGNyZWF0ZWRfZGlycy5hcHBlbmQoZCkKICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgaWYgb3MucGF0aC5pc2RpcihkKToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIHJhaXNlCgoKZGVmIF9yb2xsYmFja19leHRyYWN0aW9uKG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToKICAgIG1zZ3MgPSBfRU5PU1BDX01TR1NbX2dldF9sYW5nKCldCiAgICByZW1vdmVkX2ZpbGVzID0gMAogICAgZnJlZWRfYnl0ZXMgPSAwCiAgICBmYWlsZWRfZmlsZXMgPSBbXQogICAgc2Vlbl9maWxlcyA9IHNldCgpCiAgICBmb3IgcGF0aCwgc2l6ZSBpbiBjcmVhdGVkX2ZpbGVzOgogICAgICAgIG5vcm0gPSBvcy5wYXRoLm5vcm1wYXRoKG9zLnBhdGguYWJzcGF0aChwYXRoKSkKICAgICAgICBpZiBub3JtIGluIHNlZW5fZmlsZXM6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgc2Vlbl9maWxlcy5hZGQobm9ybSkKICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMobm9ybSk6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgdHJ5OgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBhY3R1YWxfc2l6ZSA9IG9zLnBhdGguZ2V0c2l6ZShub3JtKQogICAgICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgICAgIGFjdHVhbF9zaXplID0gc2l6ZQogICAgICAgICAgICBvcy5yZW1vdmUobm9ybSkKICAgICAgICAgICAgcmVtb3ZlZF9maWxlcyArPSAxCiAgICAgICAgICAgIGZyZWVkX2J5dGVzICs9IGFjdHVhbF9zaXplCiAgICAgICAgZXhjZXB0IE9TRXJyb3I6CiAgICAgICAgICAgIGZhaWxlZF9maWxlcy5hcHBlbmQobm9ybSkKCiAgICByZW1vdmVkX2RpcnMgPSAwCiAgICByZW1haW5pbmdfZGlycyA9IFtdCiAgICBmb3IgZCBpbiByZXZlcnNlZChjcmVhdGVkX2RpcnMpOgogICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGQpOgogICAgICAgICAgICBjb250aW51ZQogICAgICAgIHRyeToKICAgICAgICAgICAgb3Mucm1kaXIoZCkKICAgICAgICAgICAgcmVtb3ZlZF9kaXJzICs9IDEKICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgcmVtYWluaW5nX2RpcnMuYXBwZW5kKGQpCgogICAgaWYgcmVtb3ZlZF9maWxlcyA+IDAgb3IgcmVtb3ZlZF9kaXJzID4gMDoKICAgICAgICBfY29uc29sZV93cml0ZSh1JyVzICVzXHJcbicgJSAoCiAgICAgICAgICAgIF9BTlNJX0lORk8sCiAgICAgICAgICAgIG1zZ3NbJ2NsZWFuZWQnXS5mb3JtYXQoCiAgICAgICAgICAgICAgICBmaWxlcz1yZW1vdmVkX2ZpbGVzLAogICAgICAgICAgICAgICAgZnJlZWQ9X0FOU0lfWUVMICsgX3RvX3RleHQoX2ZtdF9ieXRlcyhmcmVlZF9ieXRlcykpICsgX0FOU0lfUkVTLAogICAgICAgICAgICAgICAgZGlycz1yZW1vdmVkX2RpcnMsCiAgICAgICAgICAgICksCiAgICAgICAgKSkKICAgIGVsaWYgbm90IGZhaWxlZF9maWxlcyBhbmQgbm90IHJlbWFpbmluZ19kaXJzOgogICAgICAgIF9jb25zb2xlX3dyaXRlKHUnJXMgJXNcclxuJyAlIChfQU5TSV9JTkZPLCBtc2dzWydjbGVhbmVkX25vbmUnXSkpCgogICAgaWYgZmFpbGVkX2ZpbGVzIG9yIHJlbWFpbmluZ19kaXJzOgogICAgICAgIF9jb25zb2xlX3dyaXRlKHUnJXMgJXNcclxuJyAlIChfQU5TSV9XQVJOLCBtc2dzWydwYXJ0aWFsX3dhcm4nXSkpCiAgICAgICAgcmVtX3NldCA9IHNldChyZW1haW5pbmdfZGlycykKICAgICAgICB0b3BfcmVtYWluaW5nID0gWwogICAgICAgICAgICBkIGZvciBkIGluIGNyZWF0ZWRfZGlycwogICAgICAgICAgICBpZiBkIGluIHJlbV9zZXQgYW5kIG9zLnBhdGguZGlybmFtZShkKSBub3QgaW4gcmVtX3NldAogICAgICAgIF0KICAgICAgICBpZiB0b3BfcmVtYWluaW5nOgogICAgICAgICAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICVzXHJcbicgJSBtc2dzWydtYW51YWxfZGlycyddKQogICAgICAgICAgICBsaW1pdCA9IDMwCiAgICAgICAgICAgIGZvciBkIGluIHRvcF9yZW1haW5pbmdbOmxpbWl0XToKICAgICAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHUnICAgICAgICAgICAtICVzJXMlc1xyXG4nICUgKF9BTlNJX1lFTCwgX3RvX3RleHQoZCksIF9BTlNJX1JFUykpCiAgICAgICAgICAgIGlmIGxlbih0b3BfcmVtYWluaW5nKSA+IGxpbWl0OgogICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAgICVzXHJcbicgJSBtc2dzWydtb3JlJ10uZm9ybWF0KG49bGVuKHRvcF9yZW1haW5pbmcpIC0gbGltaXQpKQoKICAgICAgICB0b3BfcHJlZml4ZXMgPSB0dXBsZShvcy5wYXRoLm5vcm1jYXNlKF90b190ZXh0KGQpKSArIG9zLnNlcCBmb3IgZCBpbiB0b3BfcmVtYWluaW5nKQogICAgICAgIG9ycGhhbl9maWxlcyA9IFsKICAgICAgICAgICAgZnAgZm9yIGZwIGluIGZhaWxlZF9maWxlcwogICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5ub3JtY2FzZShfdG9fdGV4dChmcCkpLnN0YXJ0c3dpdGgodG9wX3ByZWZpeGVzKQogICAgICAgIF0KICAgICAgICBpZiBvcnBoYW5fZmlsZXM6CiAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHUnICAgICAgICAgJXNcclxuJyAlIG1zZ3NbJ21hbnVhbF9maWxlcyddKQogICAgICAgICAgICBsaW1pdCA9IDE1CiAgICAgICAgICAgIGZvciBmcCBpbiBvcnBoYW5fZmlsZXNbOmxpbWl0XToKICAgICAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHUnICAgICAgICAgICAtICVzJXMlc1xyXG4nICUgKF9BTlNJX1lFTCwgX3RvX3RleHQoZnApLCBfQU5TSV9SRVMpKQogICAgICAgICAgICBpZiBsZW4ob3JwaGFuX2ZpbGVzKSA+IGxpbWl0OgogICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAgICVzXHJcbicgJSBtc2dzWydtb3JlJ10uZm9ybWF0KG49bGVuKG9ycGhhbl9maWxlcykgLSBsaW1pdCkpCgoKZGVmIF9tYWtlZGlyc193aXRoX2Vub3NwYyhwYXRoLCBhcmNoaXZlX3BhdGgsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToKICAgIHdoaWxlIFRydWU6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBfbWFrZWRpcnNfdHJhY2tlZChwYXRoLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpCiAgICAgICAgICAgIHJldHVybiBUcnVlCiAgICAgICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKSBhcyBlOgogICAgICAgICAgICBpZiBub3QgX2lzX2Vub3NwYyhlKToKICAgICAgICAgICAgICAgIHJhaXNlCiAgICAgICAgICAgIGlmIF9wcm9tcHRfZW5vc3BjKGFyY2hpdmVfcGF0aCwgb3V0cHV0KToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIF9yb2xsYmFja19leHRyYWN0aW9uKG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KQogICAgICAgICAgICByZXR1cm4gRmFsc2UKCgpkZWYgX3dyaXRlX2ZpbGVfd2l0aF9lbm9zcGMob3V0X3BhdGgsIGRhdGEsIGFy"
        <nul set /p="Y2hpdmVfcGF0aCwgb3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpOgogICAgZXhpc3RlZCA9IG9zLnBhdGguZXhpc3RzKG91dF9wYXRoKQogICAgd2hpbGUgVHJ1ZToKICAgICAgICB0cnk6CiAgICAgICAgICAgIHdpdGggb3BlbihvdXRfcGF0aCwgJ3diJykgYXMgd2Y6CiAgICAgICAgICAgICAgICB3Zi53cml0ZShkYXRhKQogICAgICAgICAgICBpZiBub3QgZXhpc3RlZDoKICAgICAgICAgICAgICAgIGNyZWF0ZWRfZmlsZXMuYXBwZW5kKChvdXRfcGF0aCwgbGVuKGRhdGEpKSkKICAgICAgICAgICAgcmV0dXJuIFRydWUKICAgICAgICBleGNlcHQgKElPRXJyb3IsIE9TRXJyb3IpIGFzIGU6CiAgICAgICAgICAgIGlmIG5vdCBfaXNfZW5vc3BjKGUpOgogICAgICAgICAgICAgICAgcmFpc2UKICAgICAgICAgICAgaWYgbm90IGV4aXN0ZWQgYW5kIG9zLnBhdGguZXhpc3RzKG91dF9wYXRoKToKICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICBvcy5yZW1vdmUob3V0X3BhdGgpCiAgICAgICAgICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgICAgICAgICBjcmVhdGVkX2ZpbGVzLmFwcGVuZCgob3V0X3BhdGgsIDApKQogICAgICAgICAgICBpZiBfcHJvbXB0X2Vub3NwYyhhcmNoaXZlX3BhdGgsIG91dHB1dCk6CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBfcm9sbGJhY2tfZXh0cmFjdGlvbihvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCkKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCgoKY2xhc3MgUmVuUHlBcmNoaXZlOgogICAgZmlsZSA9IE5vbmUKICAgIGhhbmRsZSA9IE5vbmUKCiAgICBmaWxlcyA9IHt9CiAgICBpbmRleGVzID0ge30KCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSk6CiAgICAgICAgc2VsZi5sb2FkKGZpbGUpCgogICAgIyBDb252ZXJ0cyBhIGZpbGVuYW1lIHRvIGFyY2hpdmUgZm9ybWF0LgogICAgZGVmIGNvbnZlcnRfZmlsZW5hbWUoc2VsZiwgZmlsZW5hbWUpOgogICAgICAgIChkcml2ZSwgZmlsZW5hbWUpID0gb3MucGF0aC5zcGxpdGRyaXZlKG9zLnBhdGgubm9ybXBhdGgoZmlsZW5hbWUpLnJlcGxhY2Uob3Muc2VwLCAnLycpKQogICAgICAgIHJldHVybiBmaWxlbmFtZQoKICAgICMgTGlzdCBmaWxlcyBpbiBhcmNoaXZlIGFuZCBjdXJyZW50IGludGVybmFsIHN0b3JhZ2UuCiAgICBkZWYgbGlzdChzZWxmKToKICAgICAgICByZXR1cm4gbGlzdChzZWxmLmluZGV4ZXMpCgogICAgIyBSZWFkIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6CiAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmNvbnZlcnRfZmlsZW5hbWUoZmlsZW5hbWUpCiAgICAgICAgaWYgZmlsZW5hbWUgIT0gJy4nIGFuZCBpc2luc3RhbmNlKHNlbGYuaW5kZXhlc1tmaWxlbmFtZV0sIGxpc3QpOgogICAgICAgICAgICBpZiBoYXNhdHRyKHJlbnB5LmxvYWRlciwgImxvYWRfZnJvbV9hcmNoaXZlIik6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfZnJvbV9hcmNoaXZlKGZpbGVuYW1lKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgc3ViZmlsZSA9IHJlbnB5LmxvYWRlci5sb2FkX2NvcmUoZmlsZW5hbWUpCiAgICAgICAgICAgIHJldHVybiBzdWJmaWxlLnJlYWQoKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBOb25lCgogICAgIyBMb2FkIGFyY2hpdmUuCiAgICBkZWYgbG9hZChzZWxmLCBmaWxlbmFtZSk6CiAgICAgICAgc2VsZi5maWxlID0gZmlsZW5hbWUKICAgICAgICBzZWxmLmZpbGVzID0ge30KICAgICAgICBzZWxmLmluZGV4ZXMgPSB7fQoKICAgICAgICBhYnNfcGF0aCA9IG9zLnBhdGgucmVhbHBhdGgoZmlsZW5hbWUpCiAgICAgICAgYXJjaGl2ZV9kaXIgPSBvcy5wYXRoLmRpcm5hbWUoYWJzX3BhdGgpCiAgICAgICAgYXJjaGl2ZV9iYXNlbmFtZSA9IG9zLnBhdGguYmFzZW5hbWUoYWJzX3BhdGgpCiAgICAgICAgYmFzZSwgZXh0ID0gYXJjaGl2ZV9iYXNlbmFtZS5yc3BsaXQoIi4iLCAxKQoKICAgICAgICAjIFJlbidQeSBleHBlY3RzIGFyY2hpdmUgbmFtZXMgcmVnaXN0ZXJlZCBpbiBjb25maWcuYXJjaGl2ZXMgdG8gYmUKICAgICAgICAjIHBsYWluIGJhc2VuYW1lcyAobm8gZGlyZWN0b3J5IGNvbXBvbmVudCksIG1hdGNoZWQgYWdhaW5zdCBmaWxlcwogICAgICAgICMgZm91bmQgb24gY29uZmlnLnNlYXJjaHBhdGguCiAgICAgICAgcmVucHkuY29uZmlnLmFyY2hpdmVzLmFwcGVuZChiYXNlKQogICAgICAgIHJlbnB5LmNvbmZpZy5zZWFyY2hwYXRoID0gW2FyY2hpdmVfZGlyXQogICAgICAgIHJlbnB5LmNvbmZpZy5iYXNlZGlyID0gb3MucGF0aC5kaXJuYW1lKGFyY2hpdmVfZGlyKQogICAgICAgIHJlbnB5LmxvYWRlci5pbmRleF9hcmNoaXZlcygpCgogICAgICAgICMgTG9vayB1cCB0aGUgbWF0Y2hpbmcgYXJjaGl2ZSBhbW9uZyB0aGUgb25lcyBpbmRleGVkIGJ5IFJlbidQeSwKICAgICAgICAjIGluc3RlYWQgb2YgYXNzdW1pbmcgYSBmaXhlZCBpbmRleCAodGhlIG9yaWdpbmFsIHNjcmlwdCBwaWNrZWQKICAgICAgICAjIHRoZSBhcmNoaXZlIGJhc2VkIG9uIGl0cyBwb3NpdGlvbiBpbiBhIGxpc3Qgb2Ygc2Nhbm5lZCBmaWxlcykuCiAgICAgICAgYXJjaGl2ZV9pbmRleCA9IE5vbmUKICAgICAgICBmb3IgaSwgKGFyY2hpdmVfYmFzZSwgXykgaW4gZW51bWVyYXRlKHJlbnB5LmxvYWRlci5hcmNoaXZlcyk6CiAgICAgICAgICAgIGlmIG9zLnBhdGguYmFzZW5hbWUoYXJjaGl2ZV9iYXNlKSA9PSBiYXNlOgogICAgICAgICAgICAgICAgYXJjaGl2ZV9pbmRleCA9IGkKICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgaWYgYXJjaGl2ZV9pbmRleCBpcyBOb25lOgogICAgICAgICAgICAjIEZhbGxiYWNrOiBpZiBvbmx5IG9uZSBhcmNoaXZlIHdhcyBpbmRleGVkLCB1c2UgdGhhdCBvbmUuCiAgICAgICAgICAgIGlmIGxlbihyZW5weS5sb2FkZXIuYXJjaGl2ZXMpID09IDE6CiAgICAgICAgICAgICAgICBhcmNoaXZlX2luZGV4ID0gMAogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaW5kZXhlZCA9IFthWzBdIGZvciBhIGluIHJlbnB5LmxvYWRlci5hcmNoaXZlc10KICAgICAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoCiAgICAgICAgICAgICAgICAgICAgJ2NvdWxkIG5vdCBmaW5kIGFyY2hpdmUgInswfSIgYW1vbmcgdGhlIGFyY2hpdmVzIGluZGV4ZWQgYnkgJwogICAgICAgICAgICAgICAgICAgICdSZW5cJ1B5LiBMb29rZWQgZm9yIGJhc2VuYW1lICJ7MX0iIGluIHNlYXJjaHBhdGggInsyfSIuICcKICAgICAgICAgICAgICAgICAgICAnQXJjaGl2ZXMgUmVuXCdQeSBhY3R1YWxseSBpbmRleGVkOiB7M30nLmZvcm1hdCgKICAgICAgICAgICAgICAgICAgICAgICAgZmlsZW5hbWUsIGJhc2UsIGFyY2hpdmVfZGlyLCBpbmRleGVkKSkKCiAgICAgICAgaXRlbXMgPSByZW5weS5sb2FkZXIuYXJjaGl2ZXNbYXJjaGl2ZV9pbmRleF1bMV0uaXRlbXMoKQogICAgICAgIGZvciBmaWxlLCBpbmRleCBpbiBpdGVtczoKICAgICAgICAgICAgc2VsZi5pbmRleGVzW2ZpbGVdID0gaW5kZXgKCgppZiBfX25hbWVfXyA9PSAiX19tYWluX18iOgogICAgaW1wb3J0IGFyZ3BhcnNlCgogICAgcGFyc2VyID0gYXJncGFyc2UuQXJndW1lbnRQYXJzZXIoCiAgICAgICAgZGVzY3JpcHRpb249J0EgdG9vbCBmb3Igd29ya2luZyB3aXRoIFJlblwnUHkgYXJjaGl2ZSBmaWxlcyAodXNlcyBSZW5cJ1B5XCdzIGludGVybmFsIGxvYWRlciwgc3VwcG9ydHMgZW5jcnlwdGVkL2N1c3RvbSBhcmNoaXZlcykuJywKICAgICAgICBlcGlsb2c9J1RoZSBGSUxFIGFyZ3VtZW50IGNhbiBvcHRpb25hbGx5IGJlIGluIEFSQ0hJVkU9UkVBTCBmb3JtYXQsIG1hcHBpbmcgYSBmaWxlIGluIHRoZSBhcmNoaXZlIGZpbGUgc3lzdGVtIHRvIGEgZmlsZSBvbiB5b3VyIHJlYWwgZmlsZSBzeXN0ZW0uIEFuIGV4YW1wbGUgb2YgdGhpczogcnBhdG9vbF9yZW5weS5weSAteCB0ZXN0LnJwYSBzY3JpcHQucnB5Yz0vaG9tZS9mb28vdGVzdC5ycHljJywKICAgICAgICBhZGRfaGVscD1GYWxzZSkKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdhcmNoaXZlJywgbWV0YXZhcj0nQVJDSElWRScsIGhlbHA9J1RoZSBSZW5cJ3B5IGFyY2hpdmUgZmlsZSB0byBvcGVyYXRlIG9uLicpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdmaWxlcycsIG1ldGF2YXI9J0ZJTEUnLCBuYXJncz0nKicsIGFjdGlvbj0nYXBwZW5kJywgaGVscD0nWmVybyBvciBtb3JlIGZpbGVzIHRvIG9wZXJhdGUgb24uJykKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbCcsICctLWxpc3QnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdMaXN0IEZJTEUoUykgaW4gYXJjaGl2ZSBBUkNISVZFLicpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCcteCcsICctLWV4dHJhY3QnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdFeHRyYWN0IEZJTEUoUykgZnJvbSBBUkNISVZFLicpCgogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLW8nLCAnLS1vdXRmaWxlJywgaGVscD0nQW4gYWx0ZXJuYXRpdmUgb3V0cHV0IGRpcmVjdG9yeSB3aGVuIGV4dHJhY3RpbmcuJykKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctaCcsICctLWhlbHAnLCBhY3Rpb249J2hlbHAnLCBoZWxwPSdQcmludCB0aGlzIGhlbHAgYW5kIGV4aXQuJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy12JywgJy0tdmVyYm9zZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0JlIGEgYml0IG1vcmUgdmVyYm9zZSB3aGlsZSBwZXJmb3JtaW5nIG9wZXJhdGlvbnMuJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1WJywgJy0tdmVyc2lvbicsIGFjdGlvbj0ndmVyc2lvbicsIHZlcnNpb249J3JwYXRvb2x2Mi5weSB2MC4xIChyZW5weS5sb2FkZXIgYmFja2VuZCknLCBoZWxwPSdTaG93IHZlcnNpb24gaW5mb3JtYXRpb24uJykKCiAgICBhcmd1bWVudHMgPSBwYXJzZXIucGFyc2VfYXJncygpCgogICAgYXJjaGl2ZV9wYXRoID0gYXJndW1lbnRzLmFyY2hpdmUKCiAgICBpZiAnb3V0ZmlsZScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMub3V0ZmlsZSBpcyBub3QgTm9uZToKICAgICAgICBvdXRwdXQgPSBhcmd1bWVudHMub3V0ZmlsZQogICAgZWxzZToKICAgICAgICBvdXRwdXQgPSAnLicKCiAgICAjIE5vcm1hbGl6ZSBmaWxlcy4KICAgIGlmIGxlbihhcmd1bWVudHMuZmlsZXMpID4gMCBhbmQgaXNpbnN0YW5jZShhcmd1bWVudHMuZmlsZXNbMF0sIGxpc3QpOgogICAgICAgIGFyZ3VtZW50cy5maWxlcyA9IGFyZ3VtZW50cy5maWxlc1swXQoKICAgIHRyeToKICAgICAgICBhcmNoaXZlID0gUmVuUHlBcmNoaXZlKGFyY2hpdmVfcGF0aCkKICAgIGV4Y2VwdCBWYWx1ZUVycm9yIGFzIGU6CiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmVfcGF0aCwgZSksIGZpbGU9c3lzLnN0ZGVycikKICAgICAgICBzeXMuZXhpdCgyKQogICAgZXhjZXB0IElPRXJyb3IgYXMgZToKICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJy"
        <nul set /p="KQogICAgICAgIHN5cy5leGl0KDEpCgogICAgaWYgYXJndW1lbnRzLmV4dHJhY3Q6CiAgICAgICAgIyBFaXRoZXIgZXh0cmFjdCB0aGUgZ2l2ZW4gZmlsZXMsIG9yIGFsbCBmaWxlcyBpZiBubyBmaWxlcyBhcmUgZ2l2ZW4uCiAgICAgICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwOgogICAgICAgICAgICBmaWxlcyA9IGFyZ3VtZW50cy5maWxlcwogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGZpbGVzID0gYXJjaGl2ZS5saXN0KCkKCiAgICAgICAgIyBDcmVhdGUgb3V0cHV0IGRpcmVjdG9yeSBpZiBub3QgcHJlc2VudC4KICAgICAgICBjcmVhdGVkX2RpcnMgPSBbXQogICAgICAgIGNyZWF0ZWRfZGlyc19zZXQgPSBzZXQoKQogICAgICAgIGNyZWF0ZWRfZmlsZXMgPSBbXQogICAgICAgIGlmIG5vdCBfbWFrZWRpcnNfd2l0aF9lbm9zcGMob3V0cHV0LCBhcmNoaXZlX3BhdGgsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToKICAgICAgICAgICAgc3lzLmV4aXQoRVhJVF9FTk9TUEMpCgogICAgICAgICMgSXRlcmF0ZSBvdmVyIGZpbGVzIHRvIGV4dHJhY3QuCiAgICAgICAgZm9yIGZpbGVuYW1lIGluIGZpbGVzOgogICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6CiAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lCgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBpZiBhcmd1bWVudHMudmVyYm9zZToKICAgICAgICAgICAgICAgICAgICBwcmludCgnRXh0cmFjdGluZyB7MH0uLi4nLmZvcm1hdChmaWxlbmFtZSkpCgogICAgICAgICAgICAgICAgY29udGVudHMgPSBhcmNoaXZlLnJlYWQoZmlsZW5hbWUpCiAgICAgICAgICAgICAgICBpZiBjb250ZW50cyBpcyBOb25lOgogICAgICAgICAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhlIGdpdmVuIFJlblwnUHkgYXJjaGl2ZScuZm9ybWF0KGZpbGVuYW1lKSkKCiAgICAgICAgICAgICAgICAjIENyZWF0ZSBvdXRwdXQgZGlyZWN0b3J5IGZvciBmaWxlIGlmIG5vdCBwcmVzZW50LgogICAgICAgICAgICAgICAgb3V0X3BhdGggPSBvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKQogICAgICAgICAgICAgICAgZGVzdF9kaXIgPSBvcy5wYXRoLmRpcm5hbWUob3V0X3BhdGgpCiAgICAgICAgICAgICAgICBpZiBkZXN0X2RpcjoKICAgICAgICAgICAgICAgICAgICBpZiBub3QgX21ha2VkaXJzX3dpdGhfZW5vc3BjKGRlc3RfZGlyLCBhcmNoaXZlX3BhdGgsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToKICAgICAgICAgICAgICAgICAgICAgICAgc3lzLmV4aXQoRVhJVF9FTk9TUEMpCgogICAgICAgICAgICAgICAgaWYgbm90IF93cml0ZV9maWxlX3dpdGhfZW5vc3BjKG91dF9wYXRoLCBjb250ZW50cywgYXJjaGl2ZV9wYXRoLCBvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCk6CiAgICAgICAgICAgICAgICAgICAgc3lzLmV4aXQoRVhJVF9FTk9TUEMpCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICAgICAgICAgIF9zYWZlX3N0ZGVycignQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSkpCiAgICBlbGlmIGFyZ3VtZW50cy5saXN0OgogICAgICAgICMgUHJpbnQgdGhlIHNvcnRlZCBmaWxlIGxpc3QuCiAgICAgICAgZmlsZV9saXN0ID0gYXJjaGl2ZS5saXN0KCkKICAgICAgICBmaWxlX2xpc3Quc29ydCgpCiAgICAgICAgZm9yIGZpbGUgaW4gZmlsZV9saXN0OgogICAgICAgICAgICBwcmludChmaWxlKQogICAgZWxzZToKICAgICAgICBwcmludCgnTm8gb3BlcmF0aW9uIGdpdmVuIDooJykKICAgICAgICBwcmludCgnVXNlIHswfSAtLWhlbHAgZm9yIHVzYWdlIGRldGFpbHMuJy5mb3JtYXQoc3lzLmFyZ3ZbMF0pKQo="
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
                set "_skip_this_rpa="
                if exist "!check_rpa_space!" call :check_single_rpa_space
                if defined _skip_this_rpa (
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
                    if !elevel! EQU 28 (
                        set "_enospc_abort=1"
                        set "_enospc_pause=1"
                        call :elog "%NOK%" "!extm19.%LNG%! %RED%!extm28.%LNG%!%RES%"
                        goto :rpa_cleanup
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
            if !elevel! EQU 28 (
                set "_enospc_abort=1"
                set "_enospc_pause=1"
                call :elog "%NOK%" "%RED%!extm28.%LNG%!%RES%"
                goto :rpa_cleanup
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
if defined check_rpa_space if exist "!check_rpa_space!" (
    echo del /f /q "!check_rpa_space!" >> "%UNRENLOG%"
    del /f /q "!check_rpa_space!" %DEBUGREDIR%
    set /a error=!error!+!errorlevel!
)

if !error! NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
) else (
    call :elog "%OK%"
)

if not defined _enospc_abort goto :_rpa_post_check
if not defined _enospc_pause (
    timeout /T 2 >nul
    goto :eof
)
call :elog .
    pause>nul|set /p=".      !extm29.%LNG%!..."
    echo.
    goto :eof
:_rpa_post_check
if "%OPTION%" == "5" call :decompile
if "%OPTION%" == "6" call :decompile
goto :eof

:check_single_rpa_space
echo "!PYTHONSYST!" !PYOPTS! "!check_rpa_space!" "!WORKDIR!" "!EXTRACTDIR!" --file "!rpafile!" >> "%UNRENLOG%"
"!PYTHONSYST!" !PYOPTS! "!check_rpa_space!" "!WORKDIR!" "!EXTRACTDIR!" --file "!rpafile!" > "%TEMP%\rpaspace.tmp" 2>> "%UNRENLOG%"
set "SP_STATUS="
set "SP_DRIVE="
set "SP_FREE="
set "SP_NEED="
set "SP_MAXNAME="
if exist "%TEMP%\rpaspace.tmp" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%TEMP%\rpaspace.tmp") do set "%%A=%%B"
    del /f /q "%TEMP%\rpaspace.tmp" %DEBUGREDIR%
)
if not "!SP_STATUS!" == "LOW_SPACE" goto :eof
call :elog "%WARN% !extm31.%LNG%! %YEL%!SP_DRIVE!%RES% (!extm32.%LNG%! %YEL%!SP_FREE!%RES%, !extm33.%LNG%! ~%YEL%!SP_NEED!%RES% - %YEL%!SP_MAXNAME!%RES%)."
call :choiceEx "         !extm37.%LNG%! !ENTERYN.%LNG%! " "OSJYN" "N" "-1" "-rawMsg"
set "_sp_ans=n"
if errorlevel 5 (
    set "_sp_ans=n"
) else if errorlevel 1 (
    set "_sp_ans=y"
)
if /i not "!_sp_ans!" == "y" set "_skip_this_rpa=1"
goto :eof

:ensure_altrpatool
if exist "%altrpatool%" goto :eof
>"%altrpatool%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIE1hZGUgYnkgKFNNKSBha2EgSm9lTHVybWVsIEAgZjk1em9uZS50bw0KIyBUaGlzIHNjcmlwdCBpcyBsaWNlbnNlZCB1bmRlciBHTlUgR1BMIHYzIC0gc2VlIExJQ0VOU0UgZm9yIGRldGFpbHMNCiMNCiMgQ29tcGF0aWJsZSB3aXRoIFB5dGhvbiAyLjcgYW5kIFB5dGhvbiAzLnguDQojDQojIERlZmF1bHQgYmVoYXZpb3I6IGV4dHJhY3QgcmVndWxhciBSZW4nUHkgYXJjaGl2ZXMgKC5ycGEpLg0KIyBPcHRpb25hbCBmZWF0dXJlcywgb25seSB1c2VkIHdoZW4gdGhlIGNvcnJlc3BvbmRpbmcgZGF0YSBpcyBlbmNvdW50ZXJlZDoNCiMgICAtIC5qYXMgYXJjaGl2ZXMgICAgICAgICAgICAtPiBKQVNBcmNoaXZlSGFuZGxlckxvY2FsDQojICAgLSAiSUwiLWVuY3J5cHRlZCBmaWxlcyAgICAgLT4gZGV0ZWN0ZWQgdGhyb3VnaCB0aGVpciBtYWdpYyBoZWFkZXIgYW5kDQojICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZGVjcnlwdGVkIGxpa2UgdGhlIGdhbWUncyBsb2FkZXIgaG9vayBkb2VzDQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCmltcG9ydCBzeXMNCmltcG9ydCBvcw0KaW1wb3J0IGVycm5vDQppbXBvcnQgYXJncGFyc2UNCmltcG9ydCBoYXNobGliDQppbXBvcnQgcGlja2xlDQppbXBvcnQgemxpYg0KaW1wb3J0IHN0cnVjdA0KaW1wb3J0IGJpbmFzY2lpDQppbXBvcnQgdW5pY29kZWRhdGENCg0Kc3lzLnBhdGguYXBwZW5kKCcuLicpDQp0cnk6DQogICAgaW1wb3J0IG1haW4gICMgbm9xYTogRjQwMQ0KZXhjZXB0Og0KICAgIHBhc3MNCg0KaW1wb3J0IHJlbnB5Lm9iamVjdCAgIyBub3FhOiBGNDAxDQojIFJlY2VudCBSZW4nUHkgKDguNCspOiByZW5weS9jb25maWcucHkgcmVmZXJlbmNlcyByZW5weS5lcnJvciBpbiBhIHR5cGUNCiMgYW5ub3RhdGlvbiwgc28gaXQgbXVzdCBiZSBpbXBvcnRlZCBiZWZvcmUgcmVucHkuY29uZmlnLiBNaXNzaW5nIG9uIG9sZGVyIHZlcnNpb25zLg0KdHJ5Og0KICAgIGltcG9ydCByZW5weS5lcnJvciAgIyBub3FhOiBGNDAxDQpleGNlcHQgSW1wb3J0RXJyb3I6DQogICAgcGFzcw0KaW1wb3J0IHJlbnB5LmNvbmZpZw0KaW1wb3J0IHJlbnB5LmxvYWRlcg0KdHJ5Og0KICAgIGltcG9ydCByZW5weS51dGlsICAjIG5vcWE6IEY0MDENCmV4Y2VwdDoNCiAgICBwYXNzDQoNCg0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCiMgUHl0aG9uIDIgLyAzIGhlbHBlcnMNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCl9URVhUID0gdHlwZSh1JycpDQoNCg0KZGVmIF90b19ieXRlcyhzKToNCiAgICBpZiBpc2luc3RhbmNlKHMsIGJ5dGVzKToNCiAgICAgICAgcmV0dXJuIHMNCiAgICByZXR1cm4gcy5lbmNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQ0KDQoNCl9DUkVBVEVEX0RJUlMgPSBzZXQoKQ0KDQpFWElUX0VOT1NQQyA9IDI4DQoNCl9BTlNJX1dBUk4gPSB1J1sgXHgxYlszODs1OzIwOG1XQVJOXHgxYlswbSBdJw0KX0FOU0lfSU5GTyA9IHUnWyBceDFiWzk2bUlORk9ceDFiWzBtIF0nDQpfQU5TSV9ZRUwgPSB1J1x4MWJbOTNtJw0KX0FOU0lfUkVTID0gdSdceDFiWzBtJw0KDQpfRU5PU1BDX01TR1MgPSB7DQogICAgJ2VuJzogew0KICAgICAgICAnaGRyJzogdSdObyBzcGFjZSBsZWZ0IG9uIGRyaXZlIHtkcml2ZX0gKHtmcmVlfSBmcmVlKSB3aGlsZSB1bnBhY2tpbmc6IHtuYW1lfScsDQogICAgICAgICdhc2snOiB1J0ZyZWUgdXAgZGlzayBzcGFjZSBhbmQgcHJlc3MgW1ldIHRvIGNvbnRpbnVlLCBvciBbTl0gdG8gY2FuY2VsIGFuZCByZW1vdmUgZXh0cmFjdGVkIGZpbGVzOiAnLA0KICAgICAgICAnY2xlYW5lZCc6IHUnUmVtb3ZlZCB7ZmlsZXN9IGV4dHJhY3RlZCBmaWxlKHMpICh7ZnJlZWR9IGZyZWVkKSBhbmQge2RpcnN9IGZvbGRlcihzKS4nLA0KICAgICAgICAnY2xlYW5lZF9ub25lJzogdSdObyBuZXdseSBleHRyYWN0ZWQgZmlsZXMgY291bGQgYmUgcmVtb3ZlZCBhdXRvbWF0aWNhbGx5LicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0NvdWxkIG5vdCByZW1vdmUgYWxsIGV4dHJhY3RlZCBmaWxlcyBhdXRvbWF0aWNhbGx5LicsDQogICAgICAgICdtYW51YWxfZGlycyc6IHUnQ3JlYXRlZCBmb2xkZXJzICh5b3UgY2FuIGRlbGV0ZSB0aGVtIG1hbnVhbGx5IHRvIGZyZWUgc3BhY2UpOicsDQogICAgICAgICdtYW51YWxfZmlsZXMnOiB1J0ZpbGVzIHRoYXQgY291bGQgbm90IGJlIHJlbW92ZWQ6JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBhbmQge259IG1vcmUnLA0KICAgIH0sDQogICAgJ2ZyJzogew0KICAgICAgICAnaGRyJzogdSdFc3BhY2UgZGlzcXVlIGluc3VmZmlzYW50IHN1ciBsZSBsZWN0ZXVyIHtkcml2ZX0gKHtmcmVlfSBsaWJyZSkgbG9ycyBkZSBsYSBkXHUwMGU5Y29tcHJlc3Npb24gZGUgOiB7bmFtZX0nLA0KICAgICAgICAnYXNrJzogdSdMaWJcdTAwZTlyZXogZGUgbFwnZXNwYWNlIGRpc3F1ZSBldCBhcHB1eWV6IHN1ciBbT10gcG91ciBjb250aW51ZXIsIG91IFtOXSBwb3VyIGFubnVsZXIgZXQgc3VwcHJpbWVyIGxlcyBmaWNoaWVycyBleHRyYWl0cyA6ICcsDQogICAgICAgICdjbGVhbmVkJzogdSd7ZmlsZXN9IGZpY2hpZXIocykgZXh0cmFpdChzKSAoe2ZyZWVkfSBsaWJcdTAwZTlyXHUwMGU5cykgZXQge2RpcnN9IGRvc3NpZXIocykgc3VwcHJpbVx1MDBlOShzKS4nLA0KICAgICAgICAnY2xlYW5lZF9ub25lJzogdSdBdWN1biBmaWNoaWVyIG5vdXZlbGxlbWVudCBleHRyYWl0IG5cJ2EgcHUgXHUwMGVhdHJlIHN1cHByaW1cdTAwZTkgYXV0b21hdGlxdWVtZW50LicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0ltcG9zc2libGUgZGUgc3VwcHJpbWVyIGF1dG9tYXRpcXVlbWVudCB0b3VzIGxlcyBmaWNoaWVycyBleHRyYWl0cy4nLA0KICAgICAgICAnbWFudWFsX2RpcnMnOiB1J0Rvc3NpZXJzIGNyXHUwMGU5XHUwMGU5cyAodm91cyBwb3V2ZXogbGVzIHN1cHByaW1lciBtYW51ZWxsZW1lbnQgcG91ciBsaWJcdTAwZTlyZXIgZGUgbFwnZXNwYWNlKSA6JywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnRmljaGllcnMgcXVpIG5cJ29udCBwYXMgcHUgXHUwMGVhdHJlIHN1cHByaW1cdTAwZTlzIDonLA0KICAgICAgICAnbW9yZSc6IHUnLi4uIGV0IHtufSBkZSBwbHVzJywNCiAgICB9LA0KICAgICdlcyc6IHsNCiAgICAgICAgJ2hkcic6IHUnTm8gcXVlZGEgZXNwYWNpbyBlbiBsYSB1bmlkYWQge2RyaXZlfSAoe2ZyZWV9IGxpYnJlcykgYWwgZGVzY29tcHJpbWlyOiB7bmFtZX0nLA0KICAgICAgICAnYXNrJzogdSdMaWJlcmUgZXNwYWNpbyBlbiBkaXNjbyB5IHByZXNpb25lIFtTXSBwYXJhIGNvbnRpbnVhciwgbyBbTl0gcGFyYSBjYW5jZWxhciB5IGVsaW1pbmFyIGxvcyBhcmNoaXZvcyBleHRyYVx1MDBlZGRvczogJywNCiAgICAgICAgJ2NsZWFuZWQnOiB1J1NlIGVsaW1pbmFyb24ge2ZpbGVzfSBhcmNoaXZvKHMpIGV4dHJhXHUwMGVkZG8ocykgKHtmcmVlZH0gbGliZXJhZG9zKSB5IHtkaXJzfSBjYXJwZXRhKHMpLicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J05vIHNlIHB1ZGllcm9uIGVsaW1pbmFyIGF1dG9tXHUwMGUxdGljYW1lbnRlIGFyY2hpdm9zIHJlY2lcdTAwZTluIGV4dHJhXHUwMGVkZG9zLicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J05vIHNlIHB1ZGllcm9uIGVsaW1pbmFyIGF1dG9tXHUwMGUxdGljYW1lbnRlIHRvZG9zIGxvcyBhcmNoaXZvcyBleHRyYVx1MDBlZGRvcy4nLA0KICAgICAgICAnbWFudWFsX2RpcnMnOiB1J0NhcnBldGFzIGNyZWFkYXMgKHB1ZWRlIGVsaW1pbmFybGFzIG1hbnVhbG1lbnRlIHBhcmEgbGliZXJhciBlc3BhY2lvKTonLA0KICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdBcmNoaXZvcyBxdWUgbm8gc2UgcHVkaWVyb24gZWxpbWluYXI6JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiB5IHtufSBtXHUwMGUxcycsDQogICAgfSwNCiAgICAnaXQnOiB7DQogICAgICAgICdoZHInOiB1J1NwYXppbyBpbnN1ZmZpY2llbnRlIHN1bGxcJ3VuaXRcdTAwZTAge2RyaXZlfSAoe2ZyZWV9IGxpYmVyaSkgZHVyYW50ZSBsXCdlc3RyYXppb25lIGRpOiB7bmFtZX0nLA0KICAgICAgICAnYXNrJzogdSdMaWJlcmEgc3BhemlvIHN1IGRpc2NvIGUgcHJlbWkgW1NdIHBlciBjb250aW51YXJlLCBvcHB1cmUgW05dIHBlciBhbm51bGxhcmUgZSByaW11b3ZlcmUgaSBmaWxlIGVzdHJhdHRpOiAnLA0KICAgICAgICAnY2xlYW5lZCc6IHUnUmltb3NzaSB7ZmlsZXN9IGZpbGUgZXN0cmF0dGkgKHtmcmVlZH0gbGliZXJhdGkpIGUge2RpcnN9IGNhcnRlbGxhL2UuJywNCiAgICAgICAgJ2NsZWFuZWRfbm9uZSc6IHUnSW1wb3NzaWJpbGUgcmltdW92ZXJlIGF1dG9tYXRpY2FtZW50ZSBpIGZpbGUgYXBwZW5hIGVzdHJhdHRpLicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J0ltcG9zc2liaWxlIHJpbXVvdmVyZSBhdXRvbWF0aWNhbWVudGUgdHV0dGkgaSBmaWxlIGVzdHJhdHRpLicsDQogICAgICAgICdtYW51YWxfZGlycyc6IHUnQ2FydGVsbGUgY3JlYXRlIChwdW9pIGVsaW1pbmFybGUgbWFudWFsbWVudGUgcGVyIGxpYmVyYXJlIHNwYXppbyk6JywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnRmlsZSBjaGUgbm9uIFx1MDBlOCBzdGF0byBwb3NzaWJpbGUgcmltdW92ZXJlOicsDQogICAgICAgICdtb3JlJzogdScuLi4gZSBhbHRyaSB7bn0nLA0KICAgIH0sDQogICAgJ2RlJzogew0KICAgICAgICAnaGRyJzogdSdLZWluIFNwZWljaGVycGxhdHogbWVociBhdWYgTGF1Zndlcmsge2RyaXZlfSAoe2ZyZWV9IGZyZWkpIGJlaW0gRW50cGFja2VuIHZvbjoge25hbWV9JywNCiAgICAgICAgJ2Fzayc6IHUnR2ViZW4gU2llIFNwZWljaGVycGxhdHogZnJlaSB1bmQgZHJcdTAwZmNja2VuIFNpZSBbSl0genVtIEZvcnRmYWhyZW4gb2RlciBbTl0genVtIEFiYnJlY2hlbiB1bmQgTFx1MDBmNnNjaGVuIGRlciBlbnRwYWNrdGVuIERhdGVpZW46ICcsDQogICAgICAgICdjbGVhbmVkJzogdSd7ZmlsZXN9IGVudHBhY2t0ZSBEYXRlaShlbikgKHtmcmVlZH0gZnJlaWdlZ2ViZW4pIHVuZCB7ZGlyc30gT3JkbmVyIGVudGZlcm50LicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J0VzIGtvbm50ZW4ga2VpbmUgbmV1IGVudHBhY2t0ZW4gRGF0ZWllbiBhdXRvbWF0aXNjaCBlbnRmZXJudCB3ZXJkZW4uJywNCiAgICAgICAgJ3BhcnRpYWxfd2Fybic6IHUnRXMga29ubnRlbiBuaWNodCBhbGxlIGVudHBhY2t0ZW4gRGF0ZWllbiBhdXRvbWF0aXNjaCBlbnRmZXJudCB3ZXJkZW4uJywNCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdFcnN0ZWxsdGUgT3JkbmVyIChTaWUga1x1MDBmNm5uZW4gc2llIG1hbnVlbGwgbFx1MDBmNnNjaGVuLCB1bSBTcGVpY2hlcnBsYXR6IGZyZWl6dWdlYmVuKTonLA0KICAgICAgICAnbWFudWFsX2ZpbGVzJzogdSdEYXRlaWVuLCBkaWUgbmljaHQgZW50ZmVybnQgd2VyZGVuIGtvbm50ZW46JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiB1bmQge259IHdlaXRlcmUnLA0KICAgIH0sDQogICAgJ3J1Jzogew0KICAgICAgICAnaGRyJzogdSdcdTA0MWRcdTA0MzVcdTA0MzRcdTA0M2VcdTA0NDFc"
    <nul set /p="dTA0NDJcdTA0MzBcdTA0NDJcdTA0M2VcdTA0NDdcdTA0M2RcdTA0M2UgXHUwNDNjXHUwNDM1XHUwNDQxXHUwNDQyXHUwNDMwIFx1MDQzZFx1MDQzMCBcdTA0MzRcdTA0MzhcdTA0NDFcdTA0M2FcdTA0MzUge2RyaXZlfSAoXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDNkXHUwNDNlIHtmcmVlfSkgXHUwNDNmXHUwNDQwXHUwNDM4IFx1MDQ0MFx1MDQzMFx1MDQ0MVx1MDQzZlx1MDQzMFx1MDQzYVx1MDQzZVx1MDQzMlx1MDQzYVx1MDQzNToge25hbWV9JywNCiAgICAgICAgJ2Fzayc6IHUnXHUwNDFlXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDM4XHUwNDQyXHUwNDM1IFx1MDQzY1x1MDQzNVx1MDQ0MVx1MDQ0Mlx1MDQzZSBcdTA0M2RcdTA0MzAgXHUwNDM0XHUwNDM4XHUwNDQxXHUwNDNhXHUwNDM1IFx1MDQzOCBcdTA0M2RcdTA0MzBcdTA0MzZcdTA0M2NcdTA0MzhcdTA0NDJcdTA0MzUgW1ldIFx1MDQzNFx1MDQzYlx1MDQ0ZiBcdTA0M2ZcdTA0NDBcdTA0M2VcdTA0MzRcdTA0M2VcdTA0M2JcdTA0MzZcdTA0MzVcdTA0M2RcdTA0MzhcdTA0NGYgXHUwNDM4XHUwNDNiXHUwNDM4IFtOXSBcdTA0MzRcdTA0M2JcdTA0NGYgXHUwNDNlXHUwNDQyXHUwNDNjXHUwNDM1XHUwNDNkXHUwNDRiIFx1MDQzOCBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0MzVcdTA0M2RcdTA0MzhcdTA0NGYgXHUwNDM4XHUwNDM3XHUwNDMyXHUwNDNiXHUwNDM1XHUwNDQ3XHUwNDUxXHUwNDNkXHUwNDNkXHUwNDRiXHUwNDQ1IFx1MDQ0NFx1MDQzMFx1MDQzOVx1MDQzYlx1MDQzZVx1MDQzMjogJywNCiAgICAgICAgJ2NsZWFuZWQnOiB1J1x1MDQyM1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzNVx1MDQzZFx1MDQzZSBcdTA0MzhcdTA0MzdcdTA0MzJcdTA0M2JcdTA0MzVcdTA0NDdcdTA0NTFcdTA0M2RcdTA0M2RcdTA0NGJcdTA0NDUgXHUwNDQ0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDNlXHUwNDMyOiB7ZmlsZXN9IChcdTA0M2VcdTA0NDFcdTA0MzJcdTA0M2VcdTA0MzFcdTA0M2VcdTA0MzZcdTA0MzRcdTA0MzVcdTA0M2RcdTA0M2Uge2ZyZWVkfSkgXHUwNDM4IFx1MDQzZlx1MDQzMFx1MDQzZlx1MDQzZVx1MDQzYToge2RpcnN9LicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J1x1MDQxZFx1MDQzNSBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0M2VcdTA0NDFcdTA0NGMgXHUwNDMwXHUwNDMyXHUwNDQyXHUwNDNlXHUwNDNjXHUwNDMwXHUwNDQyXHUwNDM4XHUwNDQ3XHUwNDM1XHUwNDQxXHUwNDNhXHUwNDM4IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzOFx1MDQ0Mlx1MDQ0YyBcdTA0MzJcdTA0M2RcdTA0M2VcdTA0MzJcdTA0NGMgXHUwNDM4XHUwNDM3XHUwNDMyXHUwNDNiXHUwNDM1XHUwNDQ3XHUwNDUxXHUwNDNkXHUwNDNkXHUwNDRiXHUwNDM1IFx1MDQ0NFx1MDQzMFx1MDQzOVx1MDQzYlx1MDQ0Yi4nLA0KICAgICAgICAncGFydGlhbF93YXJuJzogdSdcdTA0MWRcdTA0MzUgXHUwNDQzXHUwNDM0XHUwNDMwXHUwNDNiXHUwNDNlXHUwNDQxXHUwNDRjIFx1MDQzMFx1MDQzMlx1MDQ0Mlx1MDQzZVx1MDQzY1x1MDQzMFx1MDQ0Mlx1MDQzOFx1MDQ0N1x1MDQzNVx1MDQ0MVx1MDQzYVx1MDQzOCBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0MzhcdTA0NDJcdTA0NGMgXHUwNDMyXHUwNDQxXHUwNDM1IFx1MDQzOFx1MDQzN1x1MDQzMlx1MDQzYlx1MDQzNVx1MDQ0N1x1MDQ1MVx1MDQzZFx1MDQzZFx1MDQ0Ylx1MDQzNSBcdTA0NDRcdTA0MzBcdTA0MzlcdTA0M2JcdTA0NGIuJywNCiAgICAgICAgJ21hbnVhbF9kaXJzJzogdSdcdTA0MjFcdTA0M2VcdTA0MzdcdTA0MzRcdTA0MzBcdTA0M2RcdTA0M2RcdTA0NGJcdTA0MzUgXHUwNDNmXHUwNDMwXHUwNDNmXHUwNDNhXHUwNDM4IChcdTA0MzJcdTA0NGIgXHUwNDNjXHUwNDNlXHUwNDM2XHUwNDM1XHUwNDQyXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzOFx1MDQ0Mlx1MDQ0YyBcdTA0MzhcdTA0NDUgXHUwNDMyXHUwNDQwXHUwNDQzXHUwNDQ3XHUwNDNkXHUwNDQzXHUwNDRlLCBcdTA0NDdcdTA0NDJcdTA0M2VcdTA0MzFcdTA0NGIgXHUwNDNlXHUwNDQxXHUwNDMyXHUwNDNlXHUwNDMxXHUwNDNlXHUwNDM0XHUwNDM4XHUwNDQyXHUwNDRjIFx1MDQzY1x1MDQzNVx1MDQ0MVx1MDQ0Mlx1MDQzZSk6JywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnXHUwNDI0XHUwNDMwXHUwNDM5XHUwNDNiXHUwNDRiLCBcdTA0M2FcdTA0M2VcdTA0NDJcdTA0M2VcdTA0NDBcdTA0NGJcdTA0MzUgXHUwNDNkXHUwNDM1IFx1MDQ0M1x1MDQzNFx1MDQzMFx1MDQzYlx1MDQzZVx1MDQ0MVx1MDQ0YyBcdTA0NDNcdTA0MzRcdTA0MzBcdTA0M2JcdTA0MzhcdTA0NDJcdTA0NGM6JywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBcdTA0MzggXHUwNDM1XHUwNDQ5XHUwNDUxIHtufScsDQogICAgfSwNCiAgICAnemgnOiB7DQogICAgICAgICdoZHInOiB1J1x1ODllM1x1NTMwNSB7bmFtZX0gXHU2NWY2XHU5YTcxXHU1MmE4XHU1NjY4IHtkcml2ZX0gXHU3YTdhXHU5NWY0XHU0ZTBkXHU4ZGIzXHVmZjA4XHU1MjY5XHU0ZjU5IHtmcmVlfVx1ZmYwOScsDQogICAgICAgICdhc2snOiB1J1x1OGJmN1x1OTFjYVx1NjUzZVx1NzhjMVx1NzZkOFx1N2E3YVx1OTVmNFx1NTQwZVx1NjMwOSBbWV0gXHU3ZWU3XHU3ZWVkXHVmZjBjXHU2MjE2XHU2MzA5IFtOXSBcdTUzZDZcdTZkODhcdTVlNzZcdTUyMjBcdTk2NjRcdTVkZjJcdTYzZDBcdTUzZDZcdTc2ODRcdTY1ODdcdTRlZjZcdWZmMWEnLA0KICAgICAgICAnY2xlYW5lZCc6IHUnXHU1ZGYyXHU1MjIwXHU5NjY0IHtmaWxlc30gXHU0ZTJhXHU1ZGYyXHU2M2QwXHU1M2Q2XHU3Njg0XHU2NTg3XHU0ZWY2XHVmZjA4XHU5MWNhXHU2NTNlIHtmcmVlZH1cdWZmMDlcdTU0OGMge2RpcnN9IFx1NGUyYVx1NjU4N1x1NGVmNlx1NTkzOVx1MzAwMicsDQogICAgICAgICdjbGVhbmVkX25vbmUnOiB1J1x1NjVlMFx1NmNkNVx1ODFlYVx1NTJhOFx1NTIyMFx1OTY2NFx1NjViMFx1NjNkMFx1NTNkNlx1NzY4NFx1NjU4N1x1NGVmNlx1MzAwMicsDQogICAgICAgICdwYXJ0aWFsX3dhcm4nOiB1J1x1NjVlMFx1NmNkNVx1ODFlYVx1NTJhOFx1NTIyMFx1OTY2NFx1NjI0MFx1NjcwOVx1NWRmMlx1NjNkMFx1NTNkNlx1NzY4NFx1NjU4N1x1NGVmNlx1MzAwMicsDQogICAgICAgICdtYW51YWxfZGlycyc6IHUnXHU1ZGYyXHU1MjFiXHU1ZWZhXHU3Njg0XHU2NTg3XHU0ZWY2XHU1OTM5XHVmZjA4XHU2MGE4XHU1M2VmXHU0ZWU1XHU2MjRiXHU1MmE4XHU1MjIwXHU5NjY0XHU0ZWU1XHU5MWNhXHU2NTNlXHU3YTdhXHU5NWY0XHVmZjA5XHVmZjFhJywNCiAgICAgICAgJ21hbnVhbF9maWxlcyc6IHUnXHU2NWUwXHU2Y2Q1XHU1MjIwXHU5NjY0XHU3Njg0XHU2NTg3XHU0ZWY2XHVmZjFhJywNCiAgICAgICAgJ21vcmUnOiB1Jy4uLiBcdTRlZTVcdTUzY2FcdTUzZTZcdTU5MTYge259IFx1OTg3OScsDQogICAgfSwNCn0NCg0KDQpkZWYgX3RvX3RleHQocyk6DQogICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzOg0KICAgICAgICBpZiBpc2luc3RhbmNlKHMsIGJ5dGVzKToNCiAgICAgICAgICAgIHJldHVybiBzLmRlY29kZSgndXRmLTgnLCAncmVwbGFjZScpDQogICAgICAgIHJldHVybiBzDQogICAgaWYgaXNpbnN0YW5jZShzLCB1bmljb2RlKToNCiAgICAgICAgcmV0dXJuIHMNCiAgICByZXR1cm4gcy5kZWNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQ0KDQoNCmRlZiBfZ2V0X2xhbmcoKToNCiAgICBsbmcgPSAob3MuZW52aXJvbi5nZXQoJ0xORycpIG9yICdlbicpLnN0cmlwKCkubG93ZXIoKVs6Ml0NCiAgICByZXR1cm4gbG5nIGlmIGxuZyBpbiBfRU5PU1BDX01TR1MgZWxzZSAnZW4nDQoNCg0KZGVmIF9pc19lbm9zcGMoZXhjKToNCiAgICBpZiBnZXRhdHRyKGV4YywgJ2Vycm5vJywgTm9uZSkgPT0gZXJybm8uRU5PU1BDOg0KICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgIGlmIGdldGF0dHIoZXhjLCAnd2luZXJyb3InLCBOb25lKSBpbiAoMzksIDExMik6DQogICAgICAgIHJldHVybiBUcnVlDQogICAgcmV0dXJuIEZhbHNlDQoNCg0KZGVmIF9nZXRfZnJlZV9zcGFjZShwYXRoKToNCiAgICB0cnk6DQogICAgICAgIHRhcmdldCA9IG9zLnBhdGguYWJzcGF0aChwYXRoKQ0KICAgICAgICB3aGlsZSB0YXJnZXQgYW5kIG5vdCBvcy5wYXRoLmV4aXN0cyh0YXJnZXQpOg0KICAgICAgICAgICAgcGFyZW50ID0gb3MucGF0aC5kaXJuYW1lKHRhcmdldCkNCiAgICAgICAgICAgIGlmIHBhcmVudCA9PSB0YXJnZXQ6DQogICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgIHRhcmdldCA9IHBhcmVudA0KICAgICAgICBpZiBvcy5uYW1lID09ICdudCc6DQogICAgICAgICAgICBpbXBvcnQgY3R5cGVzDQogICAgICAgICAgICBmcmVlX2J5dGVzID0gY3R5cGVzLmNfdWxvbmdsb25nKDApDQogICAgICAgICAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMyBhbmQgbm90IGlzaW5zdGFuY2UodGFyZ2V0LCB1bmljb2RlKToNCiAgICAgICAgICAgICAgICB0YXJnZXQgPSB0YXJnZXQuZGVjb2RlKHN5cy5nZXRmaWxlc3lzdGVtZW5jb2RpbmcoKSBvciAnbWJjcycsICdyZXBsYWNlJykNCiAgICAgICAgICAgIHJlcyA9IGN0eXBlcy53aW5kbGwua2VybmVsMzIuR2V0RGlza0ZyZWVTcGFjZUV4VygNCiAgICAgICAgICAgICAgICBjdHlwZXMuY193Y2hhcl9wKHRhcmdldCksIGN0eXBlcy5ieXJlZihmcmVlX2J5dGVzKSwgTm9uZSwgTm9uZQ0KICAgICAgICAgICAgKQ0KICAgICAgICAgICAgaWYgcmVzOg0KICAgICAgICAgICAgICAgIHJldHVybiBmcmVlX2J5dGVzLnZhbHVlDQogICAgICAgIGVsaWYgaGFzYXR0cihvcywgJ3N0YXR2ZnMnKToNCiAgICAgICAgICAgIHN0ID0gb3Muc3RhdHZmcyh0YXJnZXQpDQogICAgICAgICAgICByZXR1cm4gc3QuZl9iYXZhaWwgKiBzdC5mX2Zyc2l6ZQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIHBhc3MNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBfZm10X2J5dGVzKG4pOg0KICAgIGlmIG4gaXMgTm9uZToNCiAgICAgICAgcmV0dXJuICc/Jw0KICAgIG4gPSBmbG9hdChuKQ0KICAgIGZvciB1bml0IGluICgnQicsICdLQicsICdNQicsICdHQicsICdUQicpOg0KICAgICAgICBpZiBuIDwgMTAyNC4wIG9yIHVuaXQgPT0gJ1RCJzoNCiAgICAgICAgICAgIGlmIHVuaXQgPT0gJ0InOg0KICAgICAgICAgICAgICAgIHJldHVybiAnJWQgQicgJSBpbnQobikNCiAgICAgICAgICAgIHJldHVybiAnJS4xZiAlcycgJSAobiwgdW5pdCkNCiAgICAgICAgbiAvPSAxMDI0LjANCiAgICByZXR1cm4gJyVkIEInICUgaW50KG4pDQoNCg0KZGVmIF9jb25zb2xlX3dyaXRlKHRleHQpOg0KICAgIHRleHQgPSBfdG9fdGV4dCh0ZXh0KQ0KICAgIGludGVyYWN0aXZlID0gKG9zLm5hbWUgPT0gJ250JyBhbmQgc3lzLnN0ZGluIGlzIG5vdCBOb25lIGFuZCBzeXMuc3RkaW4uaXNhdHR5KCkpDQogICAgaWYgaW50ZXJhY3RpdmU6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGltcG9ydCBjdHlwZXMNCiAgICAgICAgICAgIGltcG9ydCBtc3ZjcnQNCiAgICAgICAgICAgIHdpdGggb3BlbignQ09OT1VUJCcsICd3YicsIDApIGFzIGNvbjoNCiAgICAgICAgICAgICAgICBoYW5kbGUgPSBtc3ZjcnQuZ2V0X29zZmhhbmRsZShjb24uZmlsZW5vKCkpDQogICAgICAgICAgICAgICAga2VybmVsMzIgPSBjdHlwZXMud2luZGxsLmtlcm5l"
    <nul set /p="bDMyDQogICAgICAgICAgICAgICAgd3JpdGVfY29uc29sZSA9IGtlcm5lbDMyLldyaXRlQ29uc29sZVcNCiAgICAgICAgICAgICAgICB3cml0ZV9jb25zb2xlLmFyZ3R5cGVzID0gWw0KICAgICAgICAgICAgICAgICAgICBjdHlwZXMuY192b2lkX3AsIGN0eXBlcy5jX3djaGFyX3AsIGN0eXBlcy5jX3Vsb25nLA0KICAgICAgICAgICAgICAgICAgICBjdHlwZXMuUE9JTlRFUihjdHlwZXMuY191bG9uZyksIGN0eXBlcy5jX3ZvaWRfcA0KICAgICAgICAgICAgICAgIF0NCiAgICAgICAgICAgICAgICB3cml0ZV9jb25zb2xlLnJlc3R5cGUgPSBjdHlwZXMuY19pbnQNCiAgICAgICAgICAgICAgICB3cml0dGVuID0gY3R5cGVzLmNfdWxvbmcoMCkNCiAgICAgICAgICAgICAgICBpZiB3cml0ZV9jb25zb2xlKGN0eXBlcy5jX3ZvaWRfcChoYW5kbGUpLCB0ZXh0LCBsZW4odGV4dCksIGN0eXBlcy5ieXJlZih3cml0dGVuKSwgTm9uZSk6DQogICAgICAgICAgICAgICAgICAgIHJldHVybg0KICAgICAgICAgICAgICAgIGNwID0ga2VybmVsMzIuR2V0Q29uc29sZU91dHB1dENQKCkgb3IgNjUwMDENCiAgICAgICAgICAgICAgICBlbmMgPSAndXRmLTgnIGlmIGNwID09IDY1MDAxIGVsc2UgKCdjcCVkJyAlIGNwKQ0KICAgICAgICAgICAgICAgIGNvbi53cml0ZSh0ZXh0LmVuY29kZShlbmMsICdyZXBsYWNlJykpDQogICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICBwYXNzDQogICAgdHJ5Og0KICAgICAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMzoNCiAgICAgICAgICAgIHN5cy5zdGRlcnIud3JpdGUodGV4dC5lbmNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHN5cy5zdGRlcnIud3JpdGUodGV4dCkNCiAgICAgICAgc3lzLnN0ZGVyci5mbHVzaCgpDQogICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKToNCiAgICAgICAgcGFzcw0KDQoNCmRlZiBfY29uc29sZV9yZWFkX3luKCk6DQogICAgeWVzX2NoYXJzID0gdSdZT1NKJw0KICAgIGlmIG9zLm5hbWUgPT0gJ250JyBhbmQgc3lzLnN0ZGluIGlzIG5vdCBOb25lIGFuZCBzeXMuc3RkaW4uaXNhdHR5KCk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGltcG9ydCBtc3ZjcnQNCiAgICAgICAgICAgIHdoaWxlIG1zdmNydC5rYmhpdCgpOg0KICAgICAgICAgICAgICAgIGNoID0gbXN2Y3J0LmdldHdjaCgpDQogICAgICAgICAgICAgICAgaWYgY2ggaW4gKHUnXHgwMCcsIHUnXHhlMCcpIGFuZCBtc3ZjcnQua2JoaXQoKToNCiAgICAgICAgICAgICAgICAgICAgbXN2Y3J0LmdldHdjaCgpDQogICAgICAgICAgICB3aGlsZSBUcnVlOg0KICAgICAgICAgICAgICAgIGNoID0gbXN2Y3J0LmdldHdjaCgpDQogICAgICAgICAgICAgICAgaWYgY2ggaW4gKHUnXHgwMCcsIHUnXHhlMCcpOg0KICAgICAgICAgICAgICAgICAgICBtc3ZjcnQuZ2V0d2NoKCkNCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICBpZiBjaCA9PSB1J1x4MDMnOg0KICAgICAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1J05cclxuJykNCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuIEZhbHNlDQogICAgICAgICAgICAgICAgdXAgPSBjaC51cHBlcigpDQogICAgICAgICAgICAgICAgaWYgdXAgaW4geWVzX2NoYXJzOg0KICAgICAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1cCArIHUnXHJcbicpDQogICAgICAgICAgICAgICAgICAgIHJldHVybiBUcnVlDQogICAgICAgICAgICAgICAgaWYgdXAgPT0gdSdOJzoNCiAgICAgICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodSdOXHJcbicpDQogICAgICAgICAgICAgICAgICAgIHJldHVybiBGYWxzZQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgcGFzcw0KICAgIHRyeToNCiAgICAgICAgbGluZSA9IHN5cy5zdGRpbi5yZWFkbGluZSgpIGlmIHN5cy5zdGRpbiBpcyBub3QgTm9uZSBlbHNlICcnDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgbGluZSA9ICcnDQogICAgaWYgbm90IGxpbmU6DQogICAgICAgIF9jb25zb2xlX3dyaXRlKHUnTlxyXG4nKQ0KICAgICAgICByZXR1cm4gRmFsc2UNCiAgICBhbnMgPSBfdG9fdGV4dChsaW5lKS5zdHJpcCgpLnVwcGVyKCkNCiAgICBpZiBhbnMgYW5kIGFuc1swXSBpbiB5ZXNfY2hhcnM6DQogICAgICAgIF9jb25zb2xlX3dyaXRlKGFuc1swXSArIHUnXHJcbicpDQogICAgICAgIHJldHVybiBUcnVlDQogICAgX2NvbnNvbGVfd3JpdGUodSdOXHJcbicpDQogICAgcmV0dXJuIEZhbHNlDQoNCg0KZGVmIF9wcm9tcHRfZW5vc3BjKGFyY2hpdmVfcGF0aCwgb3V0cHV0KToNCiAgICBtc2dzID0gX0VOT1NQQ19NU0dTW19nZXRfbGFuZygpXQ0KICAgIGFic19vdXQgPSBvcy5wYXRoLmFic3BhdGgob3V0cHV0KQ0KICAgIGRyaXZlID0gb3MucGF0aC5zcGxpdGRyaXZlKGFic19vdXQpWzBdIG9yIGFic19vdXQNCiAgICBmcmVlX3N0ciA9IF9mbXRfYnl0ZXMoX2dldF9mcmVlX3NwYWNlKGFic19vdXQpKQ0KICAgIGFyY2hfbmFtZSA9IG9zLnBhdGguYmFzZW5hbWUoX3RvX3RleHQoYXJjaGl2ZV9wYXRoKSkgaWYgYXJjaGl2ZV9wYXRoIGVsc2UgdScnDQogICAgX2NvbnNvbGVfd3JpdGUodSdcclxuJykNCiAgICBfY29uc29sZV93cml0ZSh1JyVzICVzXHJcbicgJSAoDQogICAgICAgIF9BTlNJX1dBUk4sDQogICAgICAgIG1zZ3NbJ2hkciddLmZvcm1hdCgNCiAgICAgICAgICAgIGRyaXZlPV9BTlNJX1lFTCArIF90b190ZXh0KGRyaXZlKSArIF9BTlNJX1JFUywNCiAgICAgICAgICAgIGZyZWU9X0FOU0lfWUVMICsgX3RvX3RleHQoZnJlZV9zdHIpICsgX0FOU0lfUkVTLA0KICAgICAgICAgICAgbmFtZT1fQU5TSV9ZRUwgKyBhcmNoX25hbWUgKyBfQU5TSV9SRVMsDQogICAgICAgICksDQogICAgKSkNCiAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICVzJyAlIG1zZ3NbJ2FzayddKQ0KICAgIHJldHVybiBfY29uc29sZV9yZWFkX3luKCkNCg0KDQpkZWYgX21ha2VkaXJzX3RyYWNrZWQocGF0aCwgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICBpZiBub3QgcGF0aDoNCiAgICAgICAgcmV0dXJuDQogICAgbm9ybSA9IG9zLnBhdGgubm9ybXBhdGgob3MucGF0aC5hYnNwYXRoKHBhdGgpKQ0KICAgIGlmIG5vcm0gaW4gY3JlYXRlZF9kaXJzX3NldCBvciBvcy5wYXRoLmlzZGlyKG5vcm0pOg0KICAgICAgICByZXR1cm4NCiAgICBtaXNzaW5nID0gW10NCiAgICBjdXIgPSBub3JtDQogICAgd2hpbGUgY3VyIGFuZCBub3Qgb3MucGF0aC5pc2RpcihjdXIpOg0KICAgICAgICBtaXNzaW5nLmFwcGVuZChjdXIpDQogICAgICAgIHBhcmVudCA9IG9zLnBhdGguZGlybmFtZShjdXIpDQogICAgICAgIGlmIHBhcmVudCA9PSBjdXI6DQogICAgICAgICAgICBicmVhaw0KICAgICAgICBjdXIgPSBwYXJlbnQNCiAgICBmb3IgZCBpbiByZXZlcnNlZChtaXNzaW5nKToNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgb3MubWtkaXIoZCkNCiAgICAgICAgICAgIGlmIGQgbm90IGluIGNyZWF0ZWRfZGlyc19zZXQ6DQogICAgICAgICAgICAgICAgY3JlYXRlZF9kaXJzX3NldC5hZGQoZCkNCiAgICAgICAgICAgICAgICBjcmVhdGVkX2RpcnMuYXBwZW5kKGQpDQogICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgaWYgb3MucGF0aC5pc2RpcihkKToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgcmFpc2UNCg0KDQpkZWYgX3JvbGxiYWNrX2V4dHJhY3Rpb24ob3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpOg0KICAgIG1zZ3MgPSBfRU5PU1BDX01TR1NbX2dldF9sYW5nKCldDQogICAgcmVtb3ZlZF9maWxlcyA9IDANCiAgICBmcmVlZF9ieXRlcyA9IDANCiAgICBmYWlsZWRfZmlsZXMgPSBbXQ0KICAgIHNlZW5fZmlsZXMgPSBzZXQoKQ0KICAgIGZvciBwYXRoLCBzaXplIGluIGNyZWF0ZWRfZmlsZXM6DQogICAgICAgIG5vcm0gPSBvcy5wYXRoLm5vcm1wYXRoKG9zLnBhdGguYWJzcGF0aChwYXRoKSkNCiAgICAgICAgaWYgbm9ybSBpbiBzZWVuX2ZpbGVzOg0KICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgc2Vlbl9maWxlcy5hZGQobm9ybSkNCiAgICAgICAgaWYgbm90IG9zLnBhdGguZXhpc3RzKG5vcm0pOg0KICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGFjdHVhbF9zaXplID0gb3MucGF0aC5nZXRzaXplKG5vcm0pDQogICAgICAgICAgICBleGNlcHQgT1NFcnJvcjoNCiAgICAgICAgICAgICAgICBhY3R1YWxfc2l6ZSA9IHNpemUNCiAgICAgICAgICAgIG9zLnJlbW92ZShub3JtKQ0KICAgICAgICAgICAgcmVtb3ZlZF9maWxlcyArPSAxDQogICAgICAgICAgICBmcmVlZF9ieXRlcyArPSBhY3R1YWxfc2l6ZQ0KICAgICAgICBleGNlcHQgT1NFcnJvcjoNCiAgICAgICAgICAgIGZhaWxlZF9maWxlcy5hcHBlbmQobm9ybSkNCg0KICAgIHJlbW92ZWRfZGlycyA9IDANCiAgICByZW1haW5pbmdfZGlycyA9IFtdDQogICAgZm9yIGQgaW4gcmV2ZXJzZWQoY3JlYXRlZF9kaXJzKToNCiAgICAgICAgaWYgbm90IG9zLnBhdGguaXNkaXIoZCk6DQogICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICB0cnk6DQogICAgICAgICAgICBvcy5ybWRpcihkKQ0KICAgICAgICAgICAgcmVtb3ZlZF9kaXJzICs9IDENCiAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICByZW1haW5pbmdfZGlycy5hcHBlbmQoZCkNCg0KICAgIGlmIHJlbW92ZWRfZmlsZXMgPiAwIG9yIHJlbW92ZWRfZGlycyA+IDA6DQogICAgICAgIF9jb25zb2xlX3dyaXRlKHUnJXMgJXNcclxuJyAlICgNCiAgICAgICAgICAgIF9BTlNJX0lORk8sDQogICAgICAgICAgICBtc2dzWydjbGVhbmVkJ10uZm9ybWF0KA0KICAgICAgICAgICAgICAgIGZpbGVzPXJlbW92ZWRfZmlsZXMsDQogICAgICAgICAgICAgICAgZnJlZWQ9X0FOU0lfWUVMICsgX3RvX3RleHQoX2ZtdF9ieXRlcyhmcmVlZF9ieXRlcykpICsgX0FOU0lfUkVTLA0KICAgICAgICAgICAgICAgIGRpcnM9cmVtb3ZlZF9kaXJzLA0KICAgICAgICAgICAgKSwNCiAgICAgICAgKSkNCiAgICBlbGlmIG5vdCBmYWlsZWRfZmlsZXMgYW5kIG5vdCByZW1haW5pbmdfZGlyczoNCiAgICAgICAgX2NvbnNvbGVfd3JpdGUodSclcyAlc1xyXG4nICUgKF9BTlNJX0lORk8sIG1zZ3NbJ2NsZWFuZWRfbm9uZSddKSkNCg0KICAgIGlmIGZhaWxlZF9maWxlcyBvciByZW1haW5pbmdfZGlyczoNCiAgICAgICAgX2NvbnNvbGVfd3JpdGUodSclcyAlc1xyXG4nICUgKF9BTlNJX1dBUk4sIG1zZ3NbJ3BhcnRpYWxfd2FybiddKSkNCiAgICAgICAgcmVtX3NldCA9IHNldChyZW1haW5pbmdfZGlycykNCiAgICAgICAgdG9wX3JlbWFpbmluZyA9IFsNCiAgICAgICAgICAgIGQgZm9yIGQgaW4gY3JlYXRlZF9kaXJzDQogICAgICAgICAgICBpZiBkIGluIHJlbV9zZXQgYW5kIG9zLnBhdGguZGlybmFtZShkKSBub3QgaW4gcmVtX3NldA0KICAgICAgICBdDQogICAgICAgIGlmIHRvcF9yZW1haW5pbmc6DQogICAgICAgICAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICVzXHJcbicgJSBtc2dzWydtYW51YWxfZGlycyddKQ0KICAgICAgICAgICAgbGltaXQgPSAzMA0KICAgICAgICAgICAgZm9y"
    <nul set /p="IGQgaW4gdG9wX3JlbWFpbmluZ1s6bGltaXRdOg0KICAgICAgICAgICAgICAgIF9jb25zb2xlX3dyaXRlKHUnICAgICAgICAgICAtICVzJXMlc1xyXG4nICUgKF9BTlNJX1lFTCwgX3RvX3RleHQoZCksIF9BTlNJX1JFUykpDQogICAgICAgICAgICBpZiBsZW4odG9wX3JlbWFpbmluZykgPiBsaW1pdDoNCiAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICAgJXNcclxuJyAlIG1zZ3NbJ21vcmUnXS5mb3JtYXQobj1sZW4odG9wX3JlbWFpbmluZykgLSBsaW1pdCkpDQoNCiAgICAgICAgdG9wX3ByZWZpeGVzID0gdHVwbGUob3MucGF0aC5ub3JtY2FzZShfdG9fdGV4dChkKSkgKyBvcy5zZXAgZm9yIGQgaW4gdG9wX3JlbWFpbmluZykNCiAgICAgICAgb3JwaGFuX2ZpbGVzID0gWw0KICAgICAgICAgICAgZnAgZm9yIGZwIGluIGZhaWxlZF9maWxlcw0KICAgICAgICAgICAgaWYgbm90IG9zLnBhdGgubm9ybWNhc2UoX3RvX3RleHQoZnApKS5zdGFydHN3aXRoKHRvcF9wcmVmaXhlcykNCiAgICAgICAgXQ0KICAgICAgICBpZiBvcnBoYW5fZmlsZXM6DQogICAgICAgICAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICVzXHJcbicgJSBtc2dzWydtYW51YWxfZmlsZXMnXSkNCiAgICAgICAgICAgIGxpbWl0ID0gMTUNCiAgICAgICAgICAgIGZvciBmcCBpbiBvcnBoYW5fZmlsZXNbOmxpbWl0XToNCiAgICAgICAgICAgICAgICBfY29uc29sZV93cml0ZSh1JyAgICAgICAgICAgLSAlcyVzJXNcclxuJyAlIChfQU5TSV9ZRUwsIF90b190ZXh0KGZwKSwgX0FOU0lfUkVTKSkNCiAgICAgICAgICAgIGlmIGxlbihvcnBoYW5fZmlsZXMpID4gbGltaXQ6DQogICAgICAgICAgICAgICAgX2NvbnNvbGVfd3JpdGUodScgICAgICAgICAgICVzXHJcbicgJSBtc2dzWydtb3JlJ10uZm9ybWF0KG49bGVuKG9ycGhhbl9maWxlcykgLSBsaW1pdCkpDQoNCg0KZGVmIF9tYWtlZGlyc193aXRoX2Vub3NwYyhwYXRoLCBhcmNoaXZlX3BhdGgsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICB3aGlsZSBUcnVlOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBfbWFrZWRpcnNfdHJhY2tlZChwYXRoLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpDQogICAgICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgICAgICBleGNlcHQgKElPRXJyb3IsIE9TRXJyb3IpIGFzIGU6DQogICAgICAgICAgICBpZiBub3QgX2lzX2Vub3NwYyhlKToNCiAgICAgICAgICAgICAgICByYWlzZQ0KICAgICAgICAgICAgaWYgX3Byb21wdF9lbm9zcGMoYXJjaGl2ZV9wYXRoLCBvdXRwdXQpOg0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICBfcm9sbGJhY2tfZXh0cmFjdGlvbihvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCkNCiAgICAgICAgICAgIHJldHVybiBGYWxzZQ0KDQoNCmRlZiBfd3JpdGVfZmlsZV93aXRoX2Vub3NwYyhvdXRfcGF0aCwgZGF0YSwgYXJjaGl2ZV9wYXRoLCBvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCk6DQogICAgZXhpc3RlZCA9IG9zLnBhdGguZXhpc3RzKG91dF9wYXRoKQ0KICAgIHdoaWxlIFRydWU6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHdpdGggb3BlbihvdXRfcGF0aCwgJ3diJykgYXMgd2Y6DQogICAgICAgICAgICAgICAgd2Yud3JpdGUoZGF0YSkNCiAgICAgICAgICAgIGlmIG5vdCBleGlzdGVkOg0KICAgICAgICAgICAgICAgIGNyZWF0ZWRfZmlsZXMuYXBwZW5kKChvdXRfcGF0aCwgbGVuKGRhdGEpKSkNCiAgICAgICAgICAgIHJldHVybiBUcnVlDQogICAgICAgIGV4Y2VwdCAoSU9FcnJvciwgT1NFcnJvcikgYXMgZToNCiAgICAgICAgICAgIGlmIG5vdCBfaXNfZW5vc3BjKGUpOg0KICAgICAgICAgICAgICAgIHJhaXNlDQogICAgICAgICAgICBpZiBub3QgZXhpc3RlZCBhbmQgb3MucGF0aC5leGlzdHMob3V0X3BhdGgpOg0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgb3MucmVtb3ZlKG91dF9wYXRoKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgICAgICAgICBjcmVhdGVkX2ZpbGVzLmFwcGVuZCgob3V0X3BhdGgsIDApKQ0KICAgICAgICAgICAgaWYgX3Byb21wdF9lbm9zcGMoYXJjaGl2ZV9wYXRoLCBvdXRwdXQpOg0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICBfcm9sbGJhY2tfZXh0cmFjdGlvbihvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCkNCiAgICAgICAgICAgIHJldHVybiBGYWxzZQ0KDQoNCmRlZiBfbWFrZWRpcnMocGF0aCk6DQogICAgaWYgbm90IHBhdGggb3IgcGF0aCBpbiBfQ1JFQVRFRF9ESVJTOg0KICAgICAgICByZXR1cm4NCiAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihwYXRoKToNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgb3MubWFrZWRpcnMocGF0aCkNCiAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihwYXRoKToNCiAgICAgICAgICAgICAgICByYWlzZQ0KICAgIF9DUkVBVEVEX0RJUlMuYWRkKHBhdGgpDQoNCg0KZGVmIF9zYWZlX2pvaW4oYmFzZSwgbmFtZSk6DQogICAgIiIiSm9pbiBwYXRocywgcmVmdXNpbmcgbmFtZXMgdGhhdCB3b3VsZCBlc2NhcGUgdGhlIG91dHB1dCBkaXJlY3RvcnkuIiIiDQogICAgbmFtZSA9IG5hbWUucmVwbGFjZSgnXFwnLCAnLycpDQogICAgcGFydHMgPSBbcCBmb3IgcCBpbiBuYW1lLnNwbGl0KCcvJykgaWYgcCBub3QgaW4gKCcnLCAnLicpXQ0KICAgIGlmIG5vdCBwYXJ0cyBvciAnLi4nIGluIHBhcnRzOg0KICAgICAgICByZXR1cm4gTm9uZQ0KICAgIHJldHVybiBvcy5wYXRoLmpvaW4oYmFzZSwgKnBhcnRzKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIFNIQUtFLTI1NjogaGFzaGxpYiB3aGVuIGF2YWlsYWJsZSAoUHl0aG9uIDMuNispLCBvdGhlcndpc2UgYSBwdXJlIFB5dGhvbg0KIyBpbXBsZW1lbnRhdGlvbiAobmVlZGVkIGZvciBQeXRob24gMi43KS4gU2xvd2VyLCBidXQgZ2l2ZXMgaWRlbnRpY2FsIG91dHB1dC4NCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCl9NNjQgPSAweEZGRkZGRkZGRkZGRkZGRkYNCg0KX0tFQ0NBS19SQyA9IFsNCiAgICAweDAwMDAwMDAwMDAwMDAwMDEsIDB4MDAwMDAwMDAwMDAwODA4MiwgMHg4MDAwMDAwMDAwMDA4MDhBLA0KICAgIDB4ODAwMDAwMDA4MDAwODAwMCwgMHgwMDAwMDAwMDAwMDA4MDhCLCAweDAwMDAwMDAwODAwMDAwMDEsDQogICAgMHg4MDAwMDAwMDgwMDA4MDgxLCAweDgwMDAwMDAwMDAwMDgwMDksIDB4MDAwMDAwMDAwMDAwMDA4QSwNCiAgICAweDAwMDAwMDAwMDAwMDAwODgsIDB4MDAwMDAwMDA4MDAwODAwOSwgMHgwMDAwMDAwMDgwMDAwMDBBLA0KICAgIDB4MDAwMDAwMDA4MDAwODA4QiwgMHg4MDAwMDAwMDAwMDAwMDhCLCAweDgwMDAwMDAwMDAwMDgwODksDQogICAgMHg4MDAwMDAwMDAwMDA4MDAzLCAweDgwMDAwMDAwMDAwMDgwMDIsIDB4ODAwMDAwMDAwMDAwMDA4MCwNCiAgICAweDAwMDAwMDAwMDAwMDgwMEEsIDB4ODAwMDAwMDA4MDAwMDAwQSwgMHg4MDAwMDAwMDgwMDA4MDgxLA0KICAgIDB4ODAwMDAwMDAwMDAwODA4MCwgMHgwMDAwMDAwMDgwMDAwMDAxLCAweDgwMDAwMDAwODAwMDgwMDgsDQpdDQoNCl9LRUNDQUtfUk9UID0gWw0KICAgIFswLCAzNiwgMywgNDEsIDE4XSwNCiAgICBbMSwgNDQsIDEwLCA0NSwgMl0sDQogICAgWzYyLCA2LCA0MywgMTUsIDYxXSwNCiAgICBbMjgsIDU1LCAyNSwgMjEsIDU2XSwNCiAgICBbMjcsIDIwLCAzOSwgOCwgMTRdLA0KXQ0KDQoNCmRlZiBfcm9sNjQoYSwgbik6DQogICAgbiAlPSA2NA0KICAgIGlmIG4gPT0gMDoNCiAgICAgICAgcmV0dXJuIGENCiAgICByZXR1cm4gKChhIDw8IG4pIHwgKGEgPj4gKDY0IC0gbikpKSAmIF9NNjQNCg0KDQpkZWYgX2tlY2Nha19mKGxhbmVzKToNCiAgICBmb3Igcm5kIGluIHJhbmdlKDI0KToNCiAgICAgICAgIyB0aGV0YQ0KICAgICAgICBjID0gW2xhbmVzW3hdIF4gbGFuZXNbeCArIDVdIF4gbGFuZXNbeCArIDEwXSBeIGxhbmVzW3ggKyAxNV0gXiBsYW5lc1t4ICsgMjBdDQogICAgICAgICAgICAgZm9yIHggaW4gcmFuZ2UoNSldDQogICAgICAgIGQgPSBbY1soeCAtIDEpICUgNV0gXiBfcm9sNjQoY1soeCArIDEpICUgNV0sIDEpIGZvciB4IGluIHJhbmdlKDUpXQ0KICAgICAgICBsYW5lcyA9IFtsYW5lc1tpXSBeIGRbaSAlIDVdIGZvciBpIGluIHJhbmdlKDI1KV0NCiAgICAgICAgIyByaG8gKyBwaQ0KICAgICAgICBiID0gWzBdICogMjUNCiAgICAgICAgZm9yIHggaW4gcmFuZ2UoNSk6DQogICAgICAgICAgICBmb3IgeSBpbiByYW5nZSg1KToNCiAgICAgICAgICAgICAgICBiW3kgKyA1ICogKCgyICogeCArIDMgKiB5KSAlIDUpXSA9IF9yb2w2NChsYW5lc1t4ICsgNSAqIHldLA0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIF9LRUNDQUtfUk9UW3hdW3ldKQ0KICAgICAgICAjIGNoaQ0KICAgICAgICBsYW5lcyA9IFtiW3ggKyA1ICogeV0gXiAoKH5iWyh4ICsgMSkgJSA1ICsgNSAqIHldKSAmIGJbKHggKyAyKSAlIDUgKyA1ICogeV0pDQogICAgICAgICAgICAgICAgIGZvciB5IGluIHJhbmdlKDUpIGZvciB4IGluIHJhbmdlKDUpXQ0KICAgICAgICAjIGlvdGENCiAgICAgICAgbGFuZXNbMF0gXj0gX0tFQ0NBS19SQ1tybmRdDQogICAgcmV0dXJuIGxhbmVzDQoNCg0KZGVmIF9zaGFrZTI1Nl9wdXJlKGRhdGEsIG4pOg0KICAgIHJhdGUgPSAxMzYNCiAgICBidWYgPSBieXRlYXJyYXkoZGF0YSkNCiAgICBidWYuYXBwZW5kKDB4MUYpDQogICAgd2hpbGUgbGVuKGJ1ZikgJSByYXRlOg0KICAgICAgICBidWYuYXBwZW5kKDApDQogICAgYnVmWy0xXSB8PSAweDgwDQoNCiAgICBsYW5lcyA9IFswXSAqIDI1DQogICAgZm9yIG9mZiBpbiByYW5nZSgwLCBsZW4oYnVmKSwgcmF0ZSk6DQogICAgICAgIGJsb2NrID0gc3RydWN0LnVucGFjaygnPDE3UScsIGJ5dGVzKGJ1ZltvZmY6b2ZmICsgcmF0ZV0pKQ0KICAgICAgICBmb3IgaSBpbiByYW5nZSgxNyk6DQogICAgICAgICAgICBsYW5lc1tpXSBePSBibG9ja1tpXQ0KICAgICAgICBsYW5lcyA9IF9rZWNjYWtfZihsYW5lcykNCg0KICAgIG91dCA9IGJ5dGVhcnJheSgpDQogICAgd2hpbGUgVHJ1ZToNCiAgICAgICAgb3V0ICs9IHN0cnVjdC5wYWNrKCc8MTdRJywgKmxhbmVzWzoxN10pDQogICAgICAgIGlmIGxlbihvdXQpID49IG46DQogICAgICAgICAgICBicmVhaw0KICAgICAgICBsYW5lcyA9IF9rZWNjYWtfZihsYW5lcykNCiAgICByZXR1cm4gYnl0ZXMob3V0WzpuXSkNCg0KDQpkZWYgX3NoYWtlMjU2KGRhdGEsIG4pOg0KICAgIGlmIGhhc2F0dHIoaGFzaGxpYiwgJ3NoYWtlXzI1NicpOg0KICAgICAgICByZXR1cm4gaGFzaGxpYi5zaGFrZV8yNTYoZGF0YSkuZGlnZXN0KG4pDQogICAgcmV0dXJuIF9zaGFrZTI1Nl9wdXJlKGRhdGEsIG4pDQoNCg0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0t"
    <nul set /p="LS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCiMgIklMIiBlbmNyeXB0aW9uIChvcHRpb25hbDogb25seSBhcHBsaWVkIHdoZW4gdGhlIG1hZ2ljIGhlYWRlciBpcyBwcmVzZW50KQ0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCg0KX0tEID0gWzB4MTMsIDB4MTYsIDB4MDUsIDB4MEEsIDB4MDgsIDB4MTUsIDB4MEUsIDB4MUYsDQogICAgICAgMHgxOSwgMHgwRSwgMHgwNSwgMHg2OCwgMHg2QSwgMHg2OCwgMHg2RiwgMHgwNSwgMHgyQywgMHg2OF0NCl9TSyA9IGJ5dGVzKGJ5dGVhcnJheShiIF4gMHg1QSBmb3IgYiBpbiBfS0QpKQ0KDQpfTUggPSBiJ1x4MDBceDQ5XHg0Q1x4MDEnDQpfTUhMID0gbGVuKF9NSCkNCg0KDQpkZWYgX2tzKGZpbGVuYW1lLCBuKToNCiAgICAiIiJLZXlzdHJlYW0gZm9yIGEgZmlsZTogU0hBS0UtMjU2KHNlY3JldCArIGZpbGUgbmFtZSkuIiIiDQogICAgcmV0dXJuIF9zaGFrZTI1NihfU0sgKyBfdG9fYnl0ZXMoZmlsZW5hbWUpLCBuKQ0KDQoNCmRlZiBfeG9yKGEsIGIpOg0KICAgICIiIlhPUiB0d28gYnl0ZSBzdHJpbmdzIG9mIGVxdWFsIGxlbmd0aCAoZmFzdCwgd29ya3Mgb24gUHl0aG9uIDIgYW5kIDMpLiIiIg0KICAgIG4gPSBsZW4oYSkNCiAgICBpZiBuID09IDA6DQogICAgICAgIHJldHVybiBiJycNCiAgICB2YWwgPSBpbnQoYmluYXNjaWkuaGV4bGlmeShhKSwgMTYpIF4gaW50KGJpbmFzY2lpLmhleGxpZnkoYiksIDE2KQ0KICAgIHJldHVybiBiaW5hc2NpaS51bmhleGxpZnkoJyUwKngnICUgKDIgKiBuLCB2YWwpKQ0KDQoNCmRlZiBpc19pbF9lbmNyeXB0ZWQoZGF0YSk6DQogICAgcmV0dXJuIGJvb2woZGF0YSkgYW5kIGxlbihkYXRhKSA+IF9NSEwgYW5kIGRhdGFbOl9NSExdID09IF9NSA0KDQoNCmRlZiBfc2lnX2NoZWNrKGV4dCwgaGVhZCk6DQogICAgIiIiQ2hlY2sgdGhlIGZpbGUgc2lnbmF0dXJlIGZvciBhbiBleHRlbnNpb24uDQoNCiAgICBSZXR1cm5zIFRydWUvRmFsc2Ugd2hlbiB0aGUgc2lnbmF0dXJlIGZvciBgZXh0YCBpcyBrbm93biwgTm9uZSBvdGhlcndpc2UuDQogICAgIiIiDQogICAgaWYgZXh0ID09ICcucG5nJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ1x4ODlQTkcnKQ0KICAgIGlmIGV4dCBpbiAoJy5qcGcnLCAnLmpwZWcnLCAnLmpwZScpOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInXHhmZlx4ZDhceGZmJykNCiAgICBpZiBleHQgPT0gJy5naWYnOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInR0lGOCcpDQogICAgaWYgZXh0ID09ICcuYm1wJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0JNJykNCiAgICBpZiBleHQgPT0gJy53ZWJwJzoNCiAgICAgICAgcmV0dXJuIGhlYWRbOjRdID09IGInUklGRicgYW5kIGhlYWRbODoxMl0gPT0gYidXRUJQJw0KICAgIGlmIGV4dCA9PSAnLndhdic6DQogICAgICAgIHJldHVybiBoZWFkWzo0XSA9PSBiJ1JJRkYnIGFuZCBoZWFkWzg6MTJdID09IGInV0FWRScNCiAgICBpZiBleHQgaW4gKCcub2dnJywgJy5vZ2EnLCAnLm9ndicsICcub3B1cycpOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInT2dnUycpDQogICAgaWYgZXh0ID09ICcuZmxhYyc6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidmTGFDJykNCiAgICBpZiBleHQgPT0gJy5tcDMnOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInSUQzJykgb3IgKA0KICAgICAgICAgICAgbGVuKGhlYWQpID4gMSBhbmQgYnl0ZWFycmF5KGhlYWRbOjJdKVswXSA9PSAweEZGDQogICAgICAgICAgICBhbmQgKGJ5dGVhcnJheShoZWFkWzoyXSlbMV0gJiAweEUwKSA9PSAweEUwKQ0KICAgIGlmIGV4dCBpbiAoJy53ZWJtJywgJy5ta3YnKToNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ1x4MWFceDQ1XHhkZlx4YTMnKQ0KICAgIGlmIGV4dCBpbiAoJy5tcDQnLCAnLm00YScsICcubTR2JywgJy5hdmlmJyk6DQogICAgICAgIHJldHVybiBoZWFkWzQ6OF0gPT0gYidmdHlwJw0KICAgIGlmIGV4dCA9PSAnLnR0Zic6DQogICAgICAgIHJldHVybiBoZWFkWzo0XSBpbiAoYidceDAwXHgwMVx4MDBceDAwJywgYid0cnVlJywgYid0dGNmJykNCiAgICBpZiBleHQgPT0gJy5vdGYnOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInT1RUTycpDQogICAgcmV0dXJuIE5vbmUNCg0KDQpfU05JRkZfRVhUUyA9ICgnLnBuZycsICcuanBnJywgJy5naWYnLCAnLndlYnAnLCAnLndhdicsICcub2dnJywgJy5mbGFjJywNCiAgICAgICAgICAgICAgICcubXAzJywgJy53ZWJtJywgJy5tcDQnLCAnLnR0ZicsICcub3RmJywgJy5ibXAnKQ0KDQoNCmRlZiBfc25pZmZfYW55KGhlYWQpOg0KICAgICIiIlRydWUgaWYgdGhlIGRhdGEgbG9va3MgbGlrZSBhbnkga25vd24gZm9ybWF0LCB3aGF0ZXZlciB0aGUgZXh0ZW5zaW9uLiIiIg0KICAgIGZvciBleHQgaW4gX1NOSUZGX0VYVFM6DQogICAgICAgIGlmIF9zaWdfY2hlY2soZXh0LCBoZWFkKToNCiAgICAgICAgICAgIHJldHVybiBUcnVlDQogICAgcmV0dXJuIEZhbHNlDQoNCg0KZGVmIF9uYW1lX3ZhcmlhbnRzKGZpbGVuYW1lKToNCiAgICAiIiJDYW5kaWRhdGUga2V5IG5hbWVzOiB0aGUgZ2FtZSBtYXkgcmVxdWVzdCBhIG5hbWUgdGhhdCBkaWZmZXJzIGZyb20gdGhlIGluZGV4LiIiIg0KICAgIG91dCA9IFtdDQoNCiAgICBkZWYgYWRkKG4pOg0KICAgICAgICBpZiBuIG5vdCBpbiBvdXQ6DQogICAgICAgICAgICBvdXQuYXBwZW5kKG4pDQoNCiAgICBhZGQoZmlsZW5hbWUpDQogICAgbiA9IGZpbGVuYW1lLnJlcGxhY2UoJ1xcJywgJy8nKQ0KICAgIGFkZChuKQ0KICAgIGlmIG4uc3RhcnRzd2l0aCgnZ2FtZS8nKToNCiAgICAgICAgYWRkKG5bNTpdKQ0KICAgIGVsc2U6DQogICAgICAgIGFkZCgnZ2FtZS8nICsgbikNCiAgICBhZGQobi5sb3dlcigpKQ0KICAgIGFkZChuLnNwbGl0KCcvJylbLTFdKQ0KICAgIGlmIGlzaW5zdGFuY2UobiwgX1RFWFQpOg0KICAgICAgICBhZGQodW5pY29kZWRhdGEubm9ybWFsaXplKCdORkMnLCBuKSkNCiAgICAgICAgYWRkKHVuaWNvZGVkYXRhLm5vcm1hbGl6ZSgnTkZEJywgbikpDQogICAgcmV0dXJuIG91dA0KDQoNCmRlZiBkZWNyeXB0X2lsX2NoZWNrZWQoZmlsZW5hbWUsIGRhdGEpOg0KICAgICIiIkRlY3J5cHQgSUwgZGF0YSAobWFnaWMgaGVhZGVyIGluY2x1ZGVkKSBhbmQgdmVyaWZ5IHRoZSByZXN1bHQuDQoNCiAgICBSZXR1cm5zIChjb250ZW50LCBzdGF0dXMpIHdoZXJlIHN0YXR1cyBpczoNCiAgICAgICdvaycgICAgICAgICAgIHRoZSBkZWNyeXB0ZWQgZGF0YSBoYXMgYSB2YWxpZCBmaWxlIHNpZ25hdHVyZQ0KICAgICAgJ3VudmVyaWZpZWQnICAgbm8ga25vd24gc2lnbmF0dXJlIGZvciB0aGlzIGV4dGVuc2lvbiAoZmlsZSBuYW1lIHVzZWQgYXMga2V5KQ0KICAgICAgJ3VucmVjb2duaXplZCcgbm8ga2V5IG5hbWUgcHJvZHVjZWQgYSByZWNvZ25pemFibGUgZmlsZQ0KICAgICIiIg0KICAgIHBheWxvYWQgPSBkYXRhW19NSEw6XQ0KICAgIGV4dCA9IG9zLnBhdGguc3BsaXRleHQoZmlsZW5hbWUpWzFdLmxvd2VyKCkNCiAgICBoZWFkX2xlbiA9IG1pbigxNiwgbGVuKHBheWxvYWQpKQ0KDQogICAgaWYgX3NpZ19jaGVjayhleHQsIGInJykgaXMgTm9uZToNCiAgICAgICAgIyBObyBrbm93biBzaWduYXR1cmUgZm9yIHRoaXMgZXh0ZW5zaW9uOiBub3RoaW5nIHRvIHZlcmlmeSBhZ2FpbnN0Lg0KICAgICAgICByZXR1cm4gX3hvcihwYXlsb2FkLCBfa3MoZmlsZW5hbWUsIGxlbihwYXlsb2FkKSkpLCAndW52ZXJpZmllZCcNCg0KICAgIGhlYWQgPSBwYXlsb2FkWzpoZWFkX2xlbl0NCiAgICBmb3IgY2FuZCBpbiBfbmFtZV92YXJpYW50cyhmaWxlbmFtZSk6DQogICAgICAgICMgU0hBS0UgaXMgYSBzdHJlYW06IGRpZ2VzdCgxNikgaXMgdGhlIGJlZ2lubmluZyBvZiBkaWdlc3QobikuDQogICAgICAgIGlmIF9zaWdfY2hlY2soZXh0LCBfeG9yKGhlYWQsIF9rcyhjYW5kLCBoZWFkX2xlbikpKToNCiAgICAgICAgICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhjYW5kLCBsZW4ocGF5bG9hZCkpKSwgJ29rJw0KDQogICAgIyBObyBuYW1lIG1hdGNoZXMgdGhlIGV4dGVuc2lvbjogdGhlIGNvbnRlbnQgbWF5IHNpbXBseSBiZSBhbm90aGVyIGZvcm1hdA0KICAgICMgdGhhbiBpdHMgZXh0ZW5zaW9uIHNheXMgKGUuZy4gYW4gTVAzIG5hbWVkIC5vZ2cpLiBBY2NlcHQgYW55IGtub3duIGZvcm1hdC4NCiAgICBpZiBfc25pZmZfYW55KF94b3IoaGVhZCwgX2tzKGZpbGVuYW1lLCBoZWFkX2xlbikpKToNCiAgICAgICAgcmV0dXJuIF94b3IocGF5bG9hZCwgX2tzKGZpbGVuYW1lLCBsZW4ocGF5bG9hZCkpKSwgJ29rJw0KDQogICAgcmV0dXJuIF94b3IocGF5bG9hZCwgX2tzKGZpbGVuYW1lLCBsZW4ocGF5bG9hZCkpKSwgJ3VucmVjb2duaXplZCcNCg0KDQpjbGFzcyBJTFN0YXRzKG9iamVjdCk6DQogICAgIiIiQ29sbGVjdHMgdGhlIHJlc3VsdHMgb2YgSUwgZGVjcnlwdGlvbiBhbmQgcHJpbnRzIGEgc2hvcnQgcmVwb3J0LiIiIg0KDQogICAgZGVmIF9faW5pdF9fKHNlbGYsIHVucmVjb2duaXplZF93cml0dGVuPVRydWUpOg0KICAgICAgICBzZWxmLnVucmVjb2duaXplZF93cml0dGVuID0gdW5yZWNvZ25pemVkX3dyaXR0ZW4NCiAgICAgICAgc2VsZi5vayA9IDANCiAgICAgICAgc2VsZi51bnZlcmlmaWVkID0gMA0KICAgICAgICBzZWxmLnVucmVjb2duaXplZCA9IFtdDQoNCiAgICBkZWYgYWRkKHNlbGYsIGZpbGVuYW1lLCBzdGF0dXMpOg0KICAgICAgICBpZiBzdGF0dXMgPT0gJ29rJzoNCiAgICAgICAgICAgIHNlbGYub2sgKz0gMQ0KICAgICAgICBlbGlmIHN0YXR1cyA9PSAndW52ZXJpZmllZCc6DQogICAgICAgICAgICBzZWxmLnVudmVyaWZpZWQgKz0gMQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgc2VsZi51bnJlY29nbml6ZWQuYXBwZW5kKGZpbGVuYW1lKQ0KDQogICAgZGVmIHRvdGFsKHNlbGYpOg0KICAgICAgICByZXR1cm4gc2VsZi5vayArIHNlbGYudW52ZXJpZmllZCArIGxlbihzZWxmLnVucmVjb2duaXplZCkNCg0KICAgIGRlZiByZXBvcnQoc2VsZik6DQogICAgICAgIGlmIG5vdCBzZWxmLnRvdGFsKCk6DQogICAgICAgICAgICByZXR1cm4NCiAgICAgICAgcHJpbnQoJyAgSUw6ICVkIGZpbGUocykgZGVjcnlwdGVkICglZCB2ZXJpZmllZCwgJWQgdW52ZXJpZmllZCwgJWQgdW5yZWNvZ25pemVkKScNCiAgICAgICAgICAgICAgJSAoc2VsZi50b3RhbCgpLCBzZWxmLm9rLCBzZWxmLnVudmVyaWZpZWQsIGxlbihzZWxmLnVucmVjb2duaXplZCkpKQ0KICAgICAgICBub3RlID0gJ3dyaXR0ZW4nIGlmIHNlbGYudW5yZWNvZ25pemVkX3dyaXR0ZW4gZWxzZSAnbGVmdCB1bnRvdWNoZWQnDQogICAgICAgIGZvciBuYW1lIGluIHNlbGYudW5yZWNvZ25pemVkWzoxMF06DQogICAgICAgICAgICBwcmludCgnICBbIV0gVW5yZWNvZ25pemVkIHNpZ25hdHVyZSAoJXMpOiAlcycgJSAobm90ZSwgbmFtZSkpDQogICAgICAgIGlmIGxlbihzZWxmLnVucmVjb2duaXplZCkgPiAxMDoNCiAgICAgICAgICAgIHByaW50KCcgIFshXSAuLi4gYW5kICVkIG1vcmUnICUgKGxlbihzZWxmLnVucmVjb2duaXplZCkgLSAxMCkpDQogICAgICAgIGlmIG5vdCBoYXNhdHRyKGhhc2hs"
    <nul set /p="aWIsICdzaGFrZV8yNTYnKToNCiAgICAgICAgICAgIHByaW50KCcgIChwdXJlIFB5dGhvbiBTSEFLRS0yNTYgaW4gdXNlOiBzbG93ZXIgdGhhbiBoYXNobGliKScpDQoNCg0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCiMgQXJjaGl2ZSBoYW5kbGVycw0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCg0KY2xhc3MgSkFTQXJjaGl2ZUhhbmRsZXJMb2NhbChvYmplY3QpOg0KICAgICIiIg0KICAgIFN0YW5kYWxvbmUgSkFTIEhhbmRsZXIgKHdpdGhvdXQgUmVuJ1B5KQ0KICAgICIiIg0KDQogICAgZGVmIF9faW5pdF9fKHNlbGYsIGZpbGVfcGF0aCk6DQogICAgICAgIHNlbGYuZmlsZSA9IHN0cihmaWxlX3BhdGgpDQogICAgICAgIHNlbGYuaW5kZXggPSB7fQ0KICAgICAgICBzZWxmLl9sb2FkX2luZGV4KCkNCg0KICAgIGRlZiBfZGVjb2RlX2hlYWRlcihzZWxmLCBoZWFkZXIpOg0KICAgICAgICAjIFRoZSBkZXYgYWx3YXlzIHJldHVybnMgdGhpcyBzdHJpbmcsIHNvIHdlIGNhbiB1c2UgaXQgdG8gZmluZCB0aGUgb2Zmc2V0cyBhbmQga2V5DQogICAgICAgIHJldHVybiAiZGFuc3RvbmN1bGxhYmFsYXlldHRlIg0KDQogICAgQHN0YXRpY21ldGhvZA0KICAgIGRlZiBfbG9hZHMocmF3KToNCiAgICAgICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMocmF3LCBlbmNvZGluZz0idXRmLTgiKQ0KICAgICAgICAgICAgZXhjZXB0IFVuaWNvZGVEZWNvZGVFcnJvcjoNCiAgICAgICAgICAgICAgICByZXR1cm4gcGlja2xlLmxvYWRzKHJhdywgZW5jb2Rpbmc9ImxhdGluMSIpDQogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMocmF3KQ0KDQogICAgZGVmIF9sb2FkX2luZGV4KHNlbGYpOg0KICAgICAgICB3aXRoIG9wZW4oc2VsZi5maWxlLCAicmIiKSBhcyBmOg0KICAgICAgICAgICAgaGVhZGVyID0gZi5yZWFkKDQwKQ0KDQogICAgICAgICAgICAjIDEpIGRlY29kZSgpIC0+IHJldHVybnMgYSBmaXhlZCBzdHJpbmcNCiAgICAgICAgICAgIGRlY29kZWQgPSBzZWxmLl9kZWNvZGVfaGVhZGVyKGhlYWRlcikNCg0KICAgICAgICAgICAgIyAyKSBNRDUNCiAgICAgICAgICAgIG1kNWhleCA9IGhhc2hsaWIubWQ1KGRlY29kZWQuZW5jb2RlKCkpLmhleGRpZ2VzdCgpDQogICAgICAgICAgICB4NTAgPSBpbnQobWQ1aGV4WzBdLCAxNikgJSA4DQogICAgICAgICAgICB4NEIgPSBpbnQobWQ1aGV4WzFdLCAxNikgJSA0DQoNCiAgICAgICAgICAgICMgMykgZXh0cmFjdGlvbiBvZiBoZXggZmllbGRzDQogICAgICAgICAgICB4MjIgPSBoZWFkZXJbOCArIHg1MDogMjQgKyB4NTBdLmRlY29kZSgpLnJlcGxhY2UoIlgiLCAiMCIpDQogICAgICAgICAgICB4MjMgPSBoZWFkZXJbMjUgKyB4NEI6IDMzICsgeDRCXS5kZWNvZGUoKS5yZXBsYWNlKCJYIiwgIjAiKQ0KDQogICAgICAgICAgICB4NEYgPSBpbnQoeDIyLCAxNikgICMgb2Zmc2V0IGluZGV4DQogICAgICAgICAgICB4NkIgPSBpbnQoeDIzLCAxNikgICMgWE9SIGtleQ0KDQogICAgICAgICAgICAjIDQpIHJlYWRpbmcgdGhlIGluZGV4DQogICAgICAgICAgICBmLnNlZWsoeDRGKQ0KICAgICAgICAgICAgcmF3ID0gZi5yZWFkKCkNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICBpbmRleCA9IHNlbGYuX2xvYWRzKHpsaWIuZGVjb21wcmVzcyhyYXcpKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgICAgICByYWlzZSBSdW50aW1lRXJyb3IoIlVuYWJsZSB0byBkZWNvbXByZXNzIHRoZSBKQVMgaW5kZXgiKQ0KDQogICAgICAgICAgICAjIDUpIGRlY29kaW5nIHRoZSBvZmZzZXRzDQogICAgICAgICAgICBmaXhlZCA9IHt9DQogICAgICAgICAgICBmb3IgbmFtZSwgZW50cmllcyBpbiBpbmRleC5pdGVtcygpOg0KICAgICAgICAgICAgICAgIG5ld19lbnRyaWVzID0gW10NCiAgICAgICAgICAgICAgICBmb3IgZSBpbiBlbnRyaWVzOg0KICAgICAgICAgICAgICAgICAgICBpZiBsZW4oZSkgPT0gMjoNCiAgICAgICAgICAgICAgICAgICAgICAgIG9mZiwgc2l6ZSA9IGUNCiAgICAgICAgICAgICAgICAgICAgICAgIG5ld19lbnRyaWVzLmFwcGVuZCgob2ZmIF4geDZCLCBzaXplIF4geDZCKSkNCiAgICAgICAgICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICAgICAgICAgIG9mZiwgc2l6ZSwgZXh0cmEgPSBlDQogICAgICAgICAgICAgICAgICAgICAgICBuZXdfZW50cmllcy5hcHBlbmQoKG9mZiBeIHg2Qiwgc2l6ZSBeIHg2QiwgZXh0cmEpKQ0KICAgICAgICAgICAgICAgIGZpeGVkW25hbWVdID0gbmV3X2VudHJpZXMNCg0KICAgICAgICAgICAgc2VsZi5pbmRleCA9IGZpeGVkDQoNCiAgICBkZWYgbGlzdChzZWxmKToNCiAgICAgICAgcmV0dXJuIGxpc3Qoc2VsZi5pbmRleC5rZXlzKCkpDQoNCiAgICBkZWYgX19kZWxfXyhzZWxmKToNCiAgICAgICAgaWYgZ2V0YXR0cihzZWxmLCAiaGFuZGxlIiwgTm9uZSkgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBzZWxmLmhhbmRsZS5jbG9zZSgpDQoNCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGVudHJpZXMgPSBzZWxmLmluZGV4LmdldChmaWxlbmFtZSkNCiAgICAgICAgaWYgbm90IGVudHJpZXM6DQogICAgICAgICAgICByZXR1cm4gTm9uZQ0KDQogICAgICAgIG9mZiwgc2l6ZSA9IGVudHJpZXNbMF1bOjJdDQogICAgICAgIGlmIGdldGF0dHIoc2VsZiwgImhhbmRsZSIsIE5vbmUpIGlzIE5vbmU6DQogICAgICAgICAgICBzZWxmLmhhbmRsZSA9IG9wZW4oc2VsZi5maWxlLCAicmIiKQ0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKG9mZikNCiAgICAgICAgcmV0dXJuIHNlbGYuaGFuZGxlLnJlYWQoc2l6ZSkNCg0KDQpjbGFzcyBSZW5QeUFyY2hpdmUob2JqZWN0KToNCiAgICAiIiJBcmNoaXZlIHJlYWRlciBiYXNlZCBvbiBSZW4nUHkncyBvd24gbG9hZGVyLiIiIg0KDQogICAgZGVmIF9faW5pdF9fKHNlbGYsIGZpbGVfcGF0aCwgaW5kZXg9MCk6DQogICAgICAgIHNlbGYuZmlsZSA9IHN0cihmaWxlX3BhdGgpDQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHt9DQogICAgICAgIHNlbGYubG9hZChzZWxmLmZpbGUsIGluZGV4KQ0KDQogICAgZGVmIGNvbnZlcnRfZmlsZW5hbWUoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBkcml2ZSwgZmlsZW5hbWUgPSBvcy5wYXRoLnNwbGl0ZHJpdmUoDQogICAgICAgICAgICBvcy5wYXRoLm5vcm1wYXRoKGZpbGVuYW1lKS5yZXBsYWNlKG9zLnNlcCwgJy8nKQ0KICAgICAgICApDQogICAgICAgIHJldHVybiBmaWxlbmFtZQ0KDQogICAgZGVmIGxpc3Qoc2VsZik6DQogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcykNCg0KICAgIGRlZiByZWFkKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmNvbnZlcnRfZmlsZW5hbWUoZmlsZW5hbWUpDQogICAgICAgIGlkeCA9IHNlbGYuaW5kZXhlcy5nZXQoZmlsZW5hbWUpDQogICAgICAgIGlmIGZpbGVuYW1lICE9ICcuJyBhbmQgaXNpbnN0YW5jZShpZHgsIGxpc3QpOg0KICAgICAgICAgICAgaWYgaGFzYXR0cihyZW5weS5sb2FkZXIsICJsb2FkX2Zyb21fYXJjaGl2ZSIpOg0KICAgICAgICAgICAgICAgIHN1YmZpbGUgPSByZW5weS5sb2FkZXIubG9hZF9mcm9tX2FyY2hpdmUoZmlsZW5hbWUpDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIHN1YmZpbGUgPSByZW5weS5sb2FkZXIubG9hZF9jb3JlKGZpbGVuYW1lKQ0KICAgICAgICAgICAgcmV0dXJuIHN1YmZpbGUucmVhZCgpDQogICAgICAgIHJldHVybiBOb25lDQoNCiAgICBkZWYgbG9hZChzZWxmLCBmaWxlbmFtZSwgaW5kZXgpOg0KICAgICAgICBiYXNlID0gb3MucGF0aC5zcGxpdGV4dChvcy5wYXRoLmJhc2VuYW1lKGZpbGVuYW1lKSlbMF0NCg0KICAgICAgICBpZiBiYXNlIG5vdCBpbiByZW5weS5jb25maWcuYXJjaGl2ZXM6DQogICAgICAgICAgICByZW5weS5jb25maWcuYXJjaGl2ZXMuYXBwZW5kKGJhc2UpDQoNCiAgICAgICAgYXJjaGl2ZV9kaXIgPSBvcy5wYXRoLmRpcm5hbWUob3MucGF0aC5yZWFscGF0aChmaWxlbmFtZSkpDQogICAgICAgIHJlbnB5LmNvbmZpZy5zZWFyY2hwYXRoID0gW2FyY2hpdmVfZGlyXQ0KICAgICAgICByZW5weS5jb25maWcuYmFzZWRpciA9IG9zLnBhdGguZGlybmFtZShyZW5weS5jb25maWcuc2VhcmNocGF0aFswXSkNCiAgICAgICAgcmVucHkubG9hZGVyLmluZGV4X2FyY2hpdmVzKCkNCg0KICAgICAgICBhcmNoaXZlc19vYmogPSByZW5weS5sb2FkZXIuYXJjaGl2ZXMNCg0KICAgICAgICAjIEF1dG8tZGV0ZWN0aW9uOiBkaWN0IChvbGRlciBSZW4nUHkgOCkgb3IgbGlzdCBvZiAocHJlZml4LCBpbmRleCkgdHVwbGVzDQogICAgICAgIGVudHJ5ID0gTm9uZQ0KICAgICAgICBpZiBpc2luc3RhbmNlKGFyY2hpdmVzX29iaiwgZGljdCk6DQogICAgICAgICAgICBlbnRyeSA9IGFyY2hpdmVzX29iai5nZXQoYmFzZSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIGZvciBlIGluIGFyY2hpdmVzX29iajoNCiAgICAgICAgICAgICAgICBpZiBlWzBdID09IGJhc2U6DQogICAgICAgICAgICAgICAgICAgIGVudHJ5ID0gZQ0KICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgaWYgZW50cnkgaXMgTm9uZSBhbmQgMCA8PSBpbmRleCA8IGxlbihhcmNoaXZlc19vYmopOg0KICAgICAgICAgICAgICAgIGVudHJ5ID0gYXJjaGl2ZXNfb2JqW2luZGV4XQ0KDQogICAgICAgIGlmIGVudHJ5IGlzIE5vbmU6DQogICAgICAgICAgICByYWlzZSBSdW50aW1lRXJyb3IoIlJlbidQeSBkaWQgbm90IGluZGV4IHRoZSBhcmNoaXZlICclcyciICUgYmFzZSkNCg0KICAgICAgICBmb3IgZiwgaWR4IGluIGVudHJ5WzFdLml0ZW1zKCk6DQogICAgICAgICAgICBzZWxmLmluZGV4ZXNbZl0gPSBpZHgNCg0KDQpkZWYgX3BpY2tsZV9sb2Fkc19ieXRlcyhyYXcpOg0KICAgIGlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPj0gMzoNCiAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhyYXcsIGVuY29kaW5nPSJieXRlcyIpDQogICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhyYXcpDQoNCg0KZGVmIF9ub3JtX25hbWUobmFtZSk6DQogICAgaWYgc3lzLnZlcnNpb25faW5mb1swXSA+PSAzIGFuZCBpc2luc3RhbmNlKG5hbWUsIGJ5dGVzKToNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgcmV0dXJuIG5hbWUuZGVjb2RlKCJ1dGYtOCIpDQogICAgICAgIGV4Y2VwdCBVbmljb2RlRGVjb2RlRXJyb3I6DQogICAgICAgICAgICByZXR1cm4gbmFtZS5kZWNvZGUoImxhdGluLTEiKQ0KICAgIHJldHVybiBuYW1lDQoNCg0KZGVmIF9ub3JtX3ByZWZpeChwcmVmaXgpOg0KICAgIGlmIHByZWZpeCBpcyBOb25lOg0KICAgICAgICByZXR1cm4gYicnDQogICAgaWYgaXNpbnN0YW5jZShwcmVmaXgsIGJ5dGVzKToNCiAgICAgICAgcmV0dXJuIHByZWZpeA0KICAgIHJldHVybiBwcmVmaXguZW5jb2RlKCJsYXRpbi0xIikNCg0KDQpjbGFzcyBSUEFMb2NhbEhhbmRsZXIob2JqZWN0KToNCiAgICAiIiINCiAgICBTdGFuZGFsb25lIFJQQS0yLjAgLyAzLjAgLyAzLjIgcmVhZGVyICh3aXRob3V0IFJlbidQeSkuDQogICAgVXNl"
    <nul set /p="ZCBhcyBhIGZhbGxiYWNrIHdoZW4gUmVuJ1B5J3MgbG9hZGVyIGNhbm5vdCBpbmRleCB0aGUgYXJjaGl2ZS4NCiAgICAiIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlX3BhdGgpOg0KICAgICAgICBzZWxmLmZpbGUgPSBzdHIoZmlsZV9wYXRoKQ0KICAgICAgICBzZWxmLmluZGV4ID0ge30NCiAgICAgICAgc2VsZi5fbG9hZF9pbmRleCgpDQoNCiAgICBkZWYgX2xvYWRfaW5kZXgoc2VsZik6DQogICAgICAgIHdpdGggb3BlbihzZWxmLmZpbGUsICJyYiIpIGFzIGY6DQogICAgICAgICAgICBwYXJ0cyA9IGYucmVhZGxpbmUoMjAwKS5zcGxpdCgpDQogICAgICAgICAgICBpZiBub3QgcGFydHMgb3Igbm90IHBhcnRzWzBdLnN0YXJ0c3dpdGgoYiJSUEEtIik6DQogICAgICAgICAgICAgICAgcmFpc2UgUnVudGltZUVycm9yKCJVbnJlY29nbml6ZWQgUlBBIGhlYWRlciIpDQoNCiAgICAgICAgICAgIHZlcnNpb24gPSBwYXJ0c1swXQ0KICAgICAgICAgICAgb2Zmc2V0ID0gaW50KHBhcnRzWzFdLCAxNikNCiAgICAgICAgICAgIGlmIHZlcnNpb24uc3RhcnRzd2l0aChiIlJQQS0zLjIiKToNCiAgICAgICAgICAgICAgICBrZXlzID0gcGFydHNbMzpdDQogICAgICAgICAgICBlbGlmIHZlcnNpb24uc3RhcnRzd2l0aChiIlJQQS0zIik6DQogICAgICAgICAgICAgICAga2V5cyA9IHBhcnRzWzI6XQ0KICAgICAgICAgICAgZWxzZTogICMgUlBBLTIuMDogbm8ga2V5DQogICAgICAgICAgICAgICAga2V5cyA9IFtdDQoNCiAgICAgICAgICAgIGtleSA9IDANCiAgICAgICAgICAgIGZvciBrIGluIGtleXM6DQogICAgICAgICAgICAgICAga2V5IF49IGludChrLCAxNikNCg0KICAgICAgICAgICAgZi5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgIHJhdyA9IHpsaWIuZGVjb21wcmVzcyhmLnJlYWQoKSkNCg0KICAgICAgICBkYXRhID0gX3BpY2tsZV9sb2Fkc19ieXRlcyhyYXcpDQogICAgICAgIGZvciBuYW1lLCBlbnRyaWVzIGluIGRhdGEuaXRlbXMoKToNCiAgICAgICAgICAgIGZpeGVkID0gW10NCiAgICAgICAgICAgIGZvciBlIGluIGVudHJpZXM6DQogICAgICAgICAgICAgICAgb2ZmLCBzaXplID0gZVswXSBeIGtleSwgZVsxXSBeIGtleQ0KICAgICAgICAgICAgICAgIHByZWZpeCA9IF9ub3JtX3ByZWZpeChlWzJdKSBpZiBsZW4oZSkgPiAyIGVsc2UgYicnDQogICAgICAgICAgICAgICAgZml4ZWQuYXBwZW5kKChvZmYsIHNpemUsIHByZWZpeCkpDQogICAgICAgICAgICBzZWxmLmluZGV4W19ub3JtX25hbWUobmFtZSldID0gZml4ZWQNCg0KICAgIGRlZiBsaXN0KHNlbGYpOg0KICAgICAgICByZXR1cm4gbGlzdChzZWxmLmluZGV4LmtleXMoKSkNCg0KICAgIGRlZiBfX2RlbF9fKHNlbGYpOg0KICAgICAgICBpZiBnZXRhdHRyKHNlbGYsICJoYW5kbGUiLCBOb25lKSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLmNsb3NlKCkNCg0KICAgIGRlZiByZWFkKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZW50cmllcyA9IHNlbGYuaW5kZXguZ2V0KGZpbGVuYW1lKQ0KICAgICAgICBpZiBub3QgZW50cmllczoNCiAgICAgICAgICAgIHJldHVybiBOb25lDQogICAgICAgIG9mZiwgc2l6ZSwgcHJlZml4ID0gZW50cmllc1swXQ0KICAgICAgICBpZiBnZXRhdHRyKHNlbGYsICJoYW5kbGUiLCBOb25lKSBpcyBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgInJiIikNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlayhvZmYpDQogICAgICAgIHJldHVybiBwcmVmaXggKyBzZWxmLmhhbmRsZS5yZWFkKHNpemUgLSBsZW4ocHJlZml4KSkNCg0KDQpkZWYgcGlja19oYW5kbGVyKHBhdGgpOg0KICAgICIiIlJlblB5QXJjaGl2ZSBieSBkZWZhdWx0OyBKQVMgb25seSBmb3IgLmphcyBmaWxlcy4iIiINCiAgICBpZiBvcy5wYXRoLnNwbGl0ZXh0KHN0cihwYXRoKSlbMV0ubG93ZXIoKSA9PSAiLmphcyI6DQogICAgICAgIHJldHVybiBKQVNBcmNoaXZlSGFuZGxlckxvY2FsDQogICAgcmV0dXJuIFJlblB5QXJjaGl2ZQ0KDQoNCmRlZiBfcmVhZF9oZWFkZXIocGF0aCwgbj00OCk6DQogICAgdHJ5Og0KICAgICAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgIHJldHVybiBmLnJlYWQobikNCiAgICBleGNlcHQgKElPRXJyb3IsIE9TRXJyb3IpOg0KICAgICAgICByZXR1cm4gYicnDQoNCg0KZGVmIG9wZW5fYXJjaGl2ZShwYXRoLCBhcmNoaXZlX2NsYXNzPU5vbmUpOg0KICAgICIiIk9wZW4gYW4gYXJjaGl2ZSB3aXRoIHRoZSBjaG9zZW4gaGFuZGxlci4NCg0KICAgIElmIFJlbidQeSdzIGxvYWRlciBmYWlscywgZmFsbCBiYWNrIHRvIHRoZSBidWlsdC1pbiBSUEEgcmVhZGVyLCB0aGVuIHRvIEpBUy4NCiAgICAiIiINCiAgICBpZiBhcmNoaXZlX2NsYXNzIGlzIE5vbmU6DQogICAgICAgIGFyY2hpdmVfY2xhc3MgPSBwaWNrX2hhbmRsZXIocGF0aCkNCiAgICB0cnk6DQogICAgICAgIHJldHVybiBhcmNoaXZlX2NsYXNzKHBhdGgpDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgaWYgYXJjaGl2ZV9jbGFzcyBpcyBub3QgUmVuUHlBcmNoaXZlOg0KICAgICAgICAgICAgcmFpc2UNCg0KICAgIGlmIF9yZWFkX2hlYWRlcihwYXRoKS5zdGFydHN3aXRoKGInUlBBLScpOg0KICAgICAgICBwcmludCgiICBSZW4nUHkgbG9hZGVyIHVuYXZhaWxhYmxlLCB1c2luZyB0aGUgYnVpbHQtaW4gUlBBIHJlYWRlciIpDQogICAgICAgIHJldHVybiBSUEFMb2NhbEhhbmRsZXIocGF0aCkNCg0KICAgIHRyeToNCiAgICAgICAgYXJjaGl2ZSA9IEpBU0FyY2hpdmVIYW5kbGVyTG9jYWwocGF0aCkNCiAgICAgICAgaWYgYXJjaGl2ZS5pbmRleDoNCiAgICAgICAgICAgIHByaW50KCcgIEpBUyBhcmNoaXZlIGRldGVjdGVkJykNCiAgICAgICAgICAgIHJldHVybiBhcmNoaXZlDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcGFzcw0KDQogICAgcmFpc2UgUnVudGltZUVycm9yKCJVbnJlY29nbml6ZWQgYXJjaGl2ZSBmb3JtYXQ6ICVzIiAlIHBhdGgpDQoNCg0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCiMgTWFpbiBsb2dpYw0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCg0KZGVmIGxpc3RfYXJjaGl2ZShhcmNoX3BhdGgsIGFyY2hpdmVfY2xhc3M9Tm9uZSk6DQogICAgcHJpbnQoJ0NvbnRlbnRzIG9mICIlcyI6JyAlIGFyY2hfcGF0aCkNCiAgICBhcmNoaXZlID0gb3Blbl9hcmNoaXZlKGFyY2hfcGF0aCwgYXJjaGl2ZV9jbGFzcykNCiAgICBmb3IgZmlsZW5hbWUgaW4gYXJjaGl2ZS5saXN0KCk6DQogICAgICAgIHByaW50KCIgICIsIGZpbGVuYW1lKQ0KDQoNCmRlZiBfY29sbGVjdF9leHRzKG9iaik6DQogICAgIiIiRXh0ZW5zaW9ucyBkZWNsYXJlZCBieSBhIGhhbmRsZXIgKG9yIGJ5IGFuIG9iamVjdCBob2xkaW5nIGhhbmRsZXJzKS4iIiINCiAgICBleHRzID0gW10NCiAgICBmb3IgYXR0ciBpbiAoImdldF9zdXBwb3J0ZWRfZXh0ZW5zaW9ucyIsICJnZXRfc3VwcG9ydGVkX2V4dCIpOg0KICAgICAgICBmbiA9IGdldGF0dHIob2JqLCBhdHRyLCBOb25lKQ0KICAgICAgICBpZiBjYWxsYWJsZShmbik6DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgZXh0cy5leHRlbmQoZm4oKSkNCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICAgICAgcGFzcw0KICAgIHJldHVybiBleHRzDQoNCg0KZGVmIGRpc2NvdmVyX2V4dGVuc2lvbnMoKToNCiAgICBleHRzID0gW10NCiAgICBoYW5kbGVycyA9IGdldGF0dHIocmVucHkubG9hZGVyLCAiYXJjaGl2ZV9oYW5kbGVycyIsIE5vbmUpDQoNCiAgICBpZiBoYW5kbGVycyBpcyBub3QgTm9uZToNCiAgICAgICAgIyBSZWNlbnQgUmVuJ1B5OiBhbiBBcmNoaXZlSGFuZGxlcnMgb2JqZWN0IGV4cG9zaW5nIHRoZSBleHRlbnNpb25zIGRpcmVjdGx5DQogICAgICAgIGV4dHMuZXh0ZW5kKF9jb2xsZWN0X2V4dHMoaGFuZGxlcnMpKQ0KDQogICAgICAgICMgT2xkZXIgUmVuJ1B5OiBhIHBsYWluIGxpc3Qgb2YgaGFuZGxlcnMNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgZm9yIGhhbmRsZXIgaW4gaGFuZGxlcnM6DQogICAgICAgICAgICAgICAgZXh0cy5leHRlbmQoX2NvbGxlY3RfZXh0cyhoYW5kbGVyKSkNCiAgICAgICAgZXhjZXB0IFR5cGVFcnJvcjoNCiAgICAgICAgICAgICMgTm90IGl0ZXJhYmxlOiB0cnkgaXRzIGludGVybmFsIGNvbnRhaW5lcnMNCiAgICAgICAgICAgIGZvciBhdHRyIGluICgiaGFuZGxlcnMiLCAiX2hhbmRsZXJzIik6DQogICAgICAgICAgICAgICAgc3ViID0gZ2V0YXR0cihoYW5kbGVycywgYXR0ciwgTm9uZSkNCiAgICAgICAgICAgICAgICBpZiBzdWIgaXMgTm9uZToNCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIGZvciBoYW5kbGVyIGluIHN1YjoNCiAgICAgICAgICAgICAgICAgICAgICAgIGV4dHMuZXh0ZW5kKF9jb2xsZWN0X2V4dHMoaGFuZGxlcikpDQogICAgICAgICAgICAgICAgZXhjZXB0IFR5cGVFcnJvcjoNCiAgICAgICAgICAgICAgICAgICAgcGFzcw0KDQogICAgIyBOb3JtYWxpemUgdG8gIi5leHQiDQogICAgZXh0cyA9IFtlIGlmIGUuc3RhcnRzd2l0aCgnLicpIGVsc2UgJy4nICsgZSBmb3IgZSBpbiBleHRzIGlmIGVdDQoNCiAgICBpZiBub3QgZXh0czoNCiAgICAgICAgZXh0cy5hcHBlbmQoJy5ycGEnKQ0KDQogICAgIyBBZGQgbWFudWFsbHkgaWYgdGhlIGhhbmRsZXIgaXMgbm90IGRldGVjdGVkDQogICAgaWYgJy5qYXMnIG5vdCBpbiBleHRzOg0KICAgICAgICBleHRzLmFwcGVuZCgnLmphcycpDQoNCiAgICBpZiAnLnJwYycgbm90IGluIGV4dHM6DQogICAgICAgIGV4dHMuYXBwZW5kKCcucnBjJykNCg0KICAgIHJldHVybiBzb3J0ZWQoc2V0KGUubG93ZXIoKSBmb3IgZSBpbiBleHRzKSkNCg0KDQpkZWYgZGlzY292ZXJfYXJjaGl2ZXMoc2VhcmNoX2RpciwgZXh0ZW5zaW9ucyk6DQogICAgYXJjaGl2ZXMgPSBbXQ0KICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKHN0cihzZWFyY2hfZGlyKSk6DQogICAgICAgIGZvciBmaWxlIGluIGZpbGVzOg0KICAgICAgICAgICAgZXh0ID0gb3MucGF0aC5zcGxpdGV4dChmaWxlKVsxXS5sb3dlcigpDQogICAgICAgICAgICBpZiBleHQgYW5kIGV4dCBpbiBleHRlbnNpb25zIGFuZCAnJScgbm90IGluIGZpbGU6DQogICAgICAgICAgICAgICAgYXJjaGl2ZXMuYXBwZW5kKG9zLnBhdGguam9pbihyb290LCBmaWxlKSkNCiAgICByZXR1cm4gYXJjaGl2ZXMNCg0KDQpkZWYgZXh0cmFjdF9hcmNoaXZlKGFyY2hfcGF0aCwgb3V0cHV0LCBhcmNoaXZlX2NsYXNzPU5vbmUpOg0KICAgIGlmIGFyY2hpdmVfY2xhc3MgaXMgTm9uZToNCiAgICAgICAgYXJjaGl2ZV9jbGFzcyA9IHBpY2tfaGFuZGxlcihhcmNoX3BhdGgpDQoNCiAgICBwcmludCgnICBVbnBhY2tpbmcgIiVzIiAuLi4nICUgYXJjaF9wYXRoKQ0KICAgIGFyY2hpdmUgPSBvcGVuX2FyY2hpdmUoYXJjaF9wYXRoLCBhcmNoaXZlX2NsYXNzKQ0KICAgIGZpbGVzID0gYXJjaGl2ZS5saXN0KCkNCiAgICBpZiBoYXNhdHRyKGFyY2hpdmUsICdpbmRleCcpIGFuZCBpc2luc3RhbmNlKGFy"
    <nul set /p="Y2hpdmUuaW5kZXgsIGRpY3QpOg0KICAgICAgICBmaWxlcy5zb3J0KGtleT1sYW1iZGEgZm46IGFyY2hpdmUuaW5kZXhbZm5dWzBdWzBdIGlmIGFyY2hpdmUuaW5kZXguZ2V0KGZuKSBlbHNlIDApDQoNCiAgICBjcmVhdGVkX2RpcnMgPSBbXQ0KICAgIGNyZWF0ZWRfZGlyc19zZXQgPSBzZXQoKQ0KICAgIGNyZWF0ZWRfZmlsZXMgPSBbXQ0KICAgIGlmIG5vdCBfbWFrZWRpcnNfd2l0aF9lbm9zcGMob3V0cHV0LCBhcmNoX3BhdGgsIG91dHB1dCwgY3JlYXRlZF9maWxlcywgY3JlYXRlZF9kaXJzLCBjcmVhdGVkX2RpcnNfc2V0KToNCiAgICAgICAgcmV0dXJuIEVYSVRfRU5PU1BDDQoNCiAgICBpbCA9IElMU3RhdHMoKQ0KICAgIHdyaXR0ZW4gPSAwDQogICAgc2tpcHBlZCA9IDANCiAgICBmb3IgZmlsZW5hbWUgaW4gZmlsZXM6DQogICAgICAgIGNvbnRlbnRzID0gYXJjaGl2ZS5yZWFkKGZpbGVuYW1lKQ0KICAgICAgICBpZiBjb250ZW50cyBpcyBOb25lOg0KICAgICAgICAgICAgc2tpcHBlZCArPSAxDQogICAgICAgICAgICBjb250aW51ZQ0KDQogICAgICAgICMgT3B0aW9uYWw6IG9ubHkgd2hlbiB0aGUgSUwgbWFnaWMgaGVhZGVyIGlzIGRldGVjdGVkDQogICAgICAgIGlmIGlzX2lsX2VuY3J5cHRlZChjb250ZW50cyk6DQogICAgICAgICAgICBjb250ZW50cywgc3RhdHVzID0gZGVjcnlwdF9pbF9jaGVja2VkKGZpbGVuYW1lLCBjb250ZW50cykNCiAgICAgICAgICAgIGlsLmFkZChmaWxlbmFtZSwgc3RhdHVzKQ0KDQogICAgICAgIG91dGZpbGUgPSBfc2FmZV9qb2luKG91dHB1dCwgZmlsZW5hbWUpDQogICAgICAgIGlmIG91dGZpbGUgaXMgTm9uZToNCiAgICAgICAgICAgIHByaW50KCcgIFshXSBTa2lwcGVkIGludmFsaWQgcGF0aDogJXMnICUgZmlsZW5hbWUpDQogICAgICAgICAgICBza2lwcGVkICs9IDENCiAgICAgICAgICAgIGNvbnRpbnVlDQoNCiAgICAgICAgaWYgbm90IF9tYWtlZGlyc193aXRoX2Vub3NwYyhvcy5wYXRoLmRpcm5hbWUob3V0ZmlsZSksIGFyY2hfcGF0aCwgb3V0cHV0LCBjcmVhdGVkX2ZpbGVzLCBjcmVhdGVkX2RpcnMsIGNyZWF0ZWRfZGlyc19zZXQpOg0KICAgICAgICAgICAgcmV0dXJuIEVYSVRfRU5PU1BDDQogICAgICAgIGlmIG5vdCBfd3JpdGVfZmlsZV93aXRoX2Vub3NwYyhvdXRmaWxlLCBjb250ZW50cywgYXJjaF9wYXRoLCBvdXRwdXQsIGNyZWF0ZWRfZmlsZXMsIGNyZWF0ZWRfZGlycywgY3JlYXRlZF9kaXJzX3NldCk6DQogICAgICAgICAgICByZXR1cm4gRVhJVF9FTk9TUEMNCiAgICAgICAgd3JpdHRlbiArPSAxDQoNCiAgICBpbC5yZXBvcnQoKQ0KICAgIHByaW50KCcgICVkIGZpbGUocykgZXh0cmFjdGVkJyAlIHdyaXR0ZW4pDQogICAgaWYgc2tpcHBlZDoNCiAgICAgICAgcHJpbnQoJyAgWyFdICVkIGVudHJ5KGllcykgc2tpcHBlZCcgJSBza2lwcGVkKQ0KICAgIHJldHVybiAwDQoNCg0KZGVmIGRlY3J5cHRfdHJlZShyb290LCBxdWlldD1GYWxzZSk6DQogICAgIiIiRGVjcnlwdCBJTC1lbmNyeXB0ZWQgbG9vc2UgZmlsZXMgKG91dHNpZGUgYXJjaGl2ZXMpIGluIHBsYWNlLg0KDQogICAgVGhlIGtleSBuYW1lIGlzIHRoZSBwYXRoIHJlbGF0aXZlIHRvIGByb290YCAoaS5lLiByZWxhdGl2ZSB0byB0aGUgZ2FtZSBmb2xkZXIsDQogICAgd2hpY2ggaXMgd2hhdCB0aGUgZ2FtZSByZXF1ZXN0cykuIEZpbGVzIHdob3NlIHNpZ25hdHVyZSBpcyBub3QgcmVjb2duaXplZA0KICAgIGFmdGVyIGRlY3J5cHRpb24gYXJlIGxlZnQgdW50b3VjaGVkLg0KICAgICIiIg0KICAgIHJvb3QgPSBvcy5wYXRoLmFic3BhdGgocm9vdCkNCiAgICBzdHJpcF9nYW1lID0gb3MucGF0aC5iYXNlbmFtZShyb290KS5sb3dlcigpICE9ICdnYW1lJw0KICAgIGlsID0gSUxTdGF0cyh1bnJlY29nbml6ZWRfd3JpdHRlbj1GYWxzZSkNCiAgICBmb3IgZGlycGF0aCwgZGlycywgZmlsZXMgaW4gb3Mud2Fsayhyb290KToNCiAgICAgICAgZm9yIGZuIGluIGZpbGVzOg0KICAgICAgICAgICAgZnVsbCA9IG9zLnBhdGguam9pbihkaXJwYXRoLCBmbikNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICB3aXRoIG9wZW4oZnVsbCwgJ3JiJykgYXMgZjoNCiAgICAgICAgICAgICAgICAgICAgaGVhZCA9IGYucmVhZChfTUhMICsgMSkNCiAgICAgICAgICAgICAgICAgICAgaWYgbm90IGlzX2lsX2VuY3J5cHRlZChoZWFkKToNCiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgICAgIGRhdGEgPSBoZWFkICsgZi5yZWFkKCkNCiAgICAgICAgICAgIGV4Y2VwdCAoSU9FcnJvciwgT1NFcnJvcik6DQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIHJlbCA9IG9zLnBhdGgucmVscGF0aChmdWxsLCByb290KS5yZXBsYWNlKG9zLnNlcCwgJy8nKQ0KICAgICAgICAgICAgaWYgc3RyaXBfZ2FtZSBhbmQgcmVsLnN0YXJ0c3dpdGgoJ2dhbWUvJyk6DQogICAgICAgICAgICAgICAgcmVsID0gcmVsWzU6XQ0KICAgICAgICAgICAgY29udGVudHMsIHN0YXR1cyA9IGRlY3J5cHRfaWxfY2hlY2tlZChyZWwsIGRhdGEpDQogICAgICAgICAgICBpbC5hZGQocmVsLCBzdGF0dXMpDQogICAgICAgICAgICBpZiBzdGF0dXMgIT0gJ3VucmVjb2duaXplZCc6DQogICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZ1bGwsICd3YicpIGFzIGY6DQogICAgICAgICAgICAgICAgICAgIGYud3JpdGUoY29udGVudHMpDQogICAgaWYgbm90IGlsLnRvdGFsKCk6DQogICAgICAgIGlmIG5vdCBxdWlldDoNCiAgICAgICAgICAgIHByaW50KCdObyBJTC1lbmNyeXB0ZWQgZmlsZXMgZm91bmQgaW4gIiVzIi4nICUgcm9vdCkNCiAgICAgICAgcmV0dXJuDQogICAgcHJpbnQoJyAgSUwtZW5jcnlwdGVkIGZpbGVzIG91dHNpZGUgYXJjaGl2ZXMgaW4gIiVzIjonICUgcm9vdCkNCiAgICBpbC5yZXBvcnQoKQ0KDQoNCmRlZiBtYWluKCk6DQogICAgcGFyc2VyID0gYXJncGFyc2UuQXJndW1lbnRQYXJzZXIoDQogICAgICAgIGRlc2NyaXB0aW9uPSJUb29sIGZvciB3b3JraW5nIHdpdGggUmVuJ1B5IGFyY2hpdmUgZmlsZXMuIiwNCiAgICAgICAgYWRkX2hlbHA9VHJ1ZQ0KICAgICkNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbCcsICctLWxpc3QnLCBhY3Rpb249InN0b3JlX3RydWUiLCBkZXN0PSdsaXN0X29ubHknLA0KICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0iTGlzdCB0aGUgY29udGVudHMgb2YgdGhlIGFyY2hpdmUgd2l0aG91dCBleHRyYWN0aW5nIHRoZW0iKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1yJywgYWN0aW9uPSJzdG9yZV90cnVlIiwgZGVzdD0ncmVtb3ZlJywNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J1JlbW92ZSBhcmNoaXZlcyBhZnRlciBleHRyYWN0aW9uLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXgnLCBkZXN0PSdhcmNoaXZlJywgdHlwZT1zdHIsDQogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdTcGVjaWZpYyBhcmNoaXZlIGZpbGUgdG8gZXh0cmFjdCAoZnVsbCBwYXRoKS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1kJywgZGVzdD0nZGVjcnlwdF9kaXInLCB0eXBlPXN0ciwNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J0RlY3J5cHQgSUwtZW5jcnlwdGVkIGxvb3NlIGZpbGVzIGluIHBsYWNlIGluIHRoaXMgZm9sZGVyICcNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJyhwYXRocyByZWxhdGl2ZSB0byBpdCwgZS5nLiB0aGUgZ2FtZSBmb2xkZXIpLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLW8nLCBkZXN0PSdvdXRwdXQnLCB0eXBlPXN0ciwgZGVmYXVsdD0nLicsDQogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdPdXRwdXQgZGlyZWN0b3J5IGZvciBleHRyYWN0ZWQgZmlsZXMuJykNCiAgICBhcmdzID0gcGFyc2VyLnBhcnNlX2FyZ3MoKQ0KDQogICAgaWYgYXJncy5kZWNyeXB0X2RpcjoNCiAgICAgICAgZGVjcnlwdF90cmVlKGFyZ3MuZGVjcnlwdF9kaXIpDQogICAgICAgIHJldHVybg0KDQogICAgb3V0cHV0ID0gb3MucGF0aC5hYnNwYXRoKGFyZ3Mub3V0cHV0KQ0KICAgIGFyY2hpdmVfZmlsdGVyID0gYXJncy5hcmNoaXZlDQogICAgcmVtb3ZlID0gYXJncy5yZW1vdmUNCg0KICAgIGV4dGVuc2lvbnMgPSBkaXNjb3Zlcl9leHRlbnNpb25zKCkNCg0KICAgICMgLXggbW9kZTogZXh0cmFjdCBvbmx5IHRoZSBzcGVjaWZpZWQgYXJjaGl2ZSAoZXhhY3QgcGF0aCkNCiAgICBpZiBhcmNoaXZlX2ZpbHRlcjoNCiAgICAgICAgdGFyZ2V0ID0gb3MucGF0aC5hYnNwYXRoKGFyY2hpdmVfZmlsdGVyKQ0KDQogICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyh0YXJnZXQpOg0KICAgICAgICAgICAgYmFzZW5hbWUgPSBvcy5wYXRoLmJhc2VuYW1lKGFyY2hpdmVfZmlsdGVyKQ0KICAgICAgICAgICAgZm91bmQgPSBOb25lDQogICAgICAgICAgICBmb3Igcm9vdCwgZGlycywgZmlsZXMgaW4gb3Mud2FsaygnLicpOg0KICAgICAgICAgICAgICAgIGlmIGJhc2VuYW1lIGluIGZpbGVzOg0KICAgICAgICAgICAgICAgICAgICBmb3VuZCA9IG9zLnBhdGguam9pbihyb290LCBiYXNlbmFtZSkNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgIGlmIGZvdW5kIGlzIE5vbmU6DQogICAgICAgICAgICAgICAgcHJpbnQoJ0FyY2hpdmUgIiVzIiBub3QgZm91bmQuJyAlIGFyY2hpdmVfZmlsdGVyKQ0KICAgICAgICAgICAgICAgIHN5cy5leGl0KDEpDQogICAgICAgICAgICB0YXJnZXQgPSBvcy5wYXRoLmFic3BhdGgoZm91bmQpDQoNCiAgICAgICAgaGFuZGxlciA9IHBpY2tfaGFuZGxlcih0YXJnZXQpDQoNCiAgICAgICAgaWYgYXJncy5saXN0X29ubHk6DQogICAgICAgICAgICBsaXN0X2FyY2hpdmUodGFyZ2V0LCBoYW5kbGVyKQ0KICAgICAgICAgICAgcmV0dXJuDQoNCiAgICAgICAgcmMgPSBleHRyYWN0X2FyY2hpdmUodGFyZ2V0LCBvdXRwdXQsIGhhbmRsZXIpDQogICAgICAgIGlmIHJjOg0KICAgICAgICAgICAgc3lzLmV4aXQocmMpDQogICAgICAgIGRlY3J5cHRfdHJlZShvdXRwdXQsIHF1aWV0PVRydWUpICAjIElMLWVuY3J5cHRlZCBmaWxlcyBvdXRzaWRlIGFyY2hpdmVzLCBpZiBhbnkNCg0KICAgICAgICBpZiByZW1vdmU6DQogICAgICAgICAgICBvcy5yZW1vdmUodGFyZ2V0KQ0KICAgICAgICByZXR1cm4NCg0KICAgICMgRGVmYXVsdCBtb2RlDQogICAgYXJjaGl2ZXMgPSBkaXNjb3Zlcl9hcmNoaXZlcygnLicsIGV4dGVuc2lvbnMpDQoNCiAgICBpZiBub3QgYXJjaGl2ZXM6DQogICAgICAgIHByaW50KCJObyBhcmNoaXZlcyBmb3VuZC4iKQ0KICAgICAgICByZXR1cm4NCg0KICAgIGZvciBhcmNoIGluIGFyY2hpdmVzOg0KICAgICAgICBoYW5kbGVyID0gcGlja19oYW5kbGVyKGFyY2gpDQoNCiAgICAgICAgaWYgYXJncy5saXN0X29ubHk6DQogICAgICAgICAgICBsaXN0X2FyY2hpdmUoYXJjaCwgaGFuZGxlcikNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHJjID0gZXh0cmFjdF9hcmNoaXZlKGFyY2gsIG91dHB1dCwgaGFuZGxlcikNCiAgICAgICAgICAgIGlmIHJjOg0KICAgICAgICAgICAgICAgIHN5cy5leGl0KHJjKQ0KDQogICAgaWYgbm90IGFyZ3MubGlzdF9vbmx5Og0KICAgICAgICBkZWNyeXB0X3RyZWUob3V0cHV0LCBxdWlldD1UcnVlKSAgIyBJTC1lbmNyeXB0ZWQgZmlsZXMgb3V0c2lkZSBhcmNoaXZlcywgaWYgYW55DQoNCiAgICBpZiByZW1vdmU6DQogICAg"
    <nul set /p="ICAgIGZvciBhcmNoIGluIGFyY2hpdmVzOg0KICAgICAgICAgICAgb3MucmVtb3ZlKGFyY2gpDQoNCg0KaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoNCiAgICBtYWluKCk="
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
    <nul set /p="TVNDRgAAAADexQAAAAAAACwAAAAAAAAAAwEBAA0AAABRQwAAsAEAAAgAAxXrJwAAAAAAAAAAb1eqASAAZGVvYmZ1c2NhdGUucHkAEHYAAOsnAAAAAG9XqgEgAHVucnB5Yy5weQBriAAA+50AAAAAb1eqASAAX19pbml0X18ucHkAoiwAAGYmAQAAAG9XqgEgAGFzdGR1bXAucHkA0SEAAAhTAQAAAG9XqgEgAGF0bGRlY29tcGlsZXIucHkAq5MAANl0AQAAAG9XqgEgAGNvZGVnZW4ucHkAXXUAAIQIAgAAAG9XqgEgAG1hZ2ljLnB5ABISAADhfQIAAABvV6oBIAByZW5weWNvbXBhdC5weQC4dgAA848CAAAAb1eqASAAc2NyZWVuZGVjb21waWxlci5weQDhZwAAqwYDAAAAb1eqASAAc2wyZGVjb21waWxlci5weQD5FAAAjG4DAAAAb1eqASAAdGVzdGNhc2VkZWNvbXBpbGVyLnB5AIoVAACFgwMAAABvV6oBIAB0cmFuc2xhdGUucHkAxVUAAA+ZAwAAAG9XqgEgAHV0aWwucHkAbUKO0MQkAIBbgICNPhBF7WYHIkMANAAAb3XH6+WgM81uP2vqaKNJQqRwFMTsI3wByRDE7Ou+2rbDrrnl1XYyGd95/fcMN5kZyFBAkQIAMx7M7DTnM+dcOZnztjwn+888Pa8I/r1fRpLk5S3ky7z8jwsERUFRxzdcblVA9VHH6kFegQOoC9DxTnsADvD1Hb1aC/WKTdiDXYNalVX22XG7VYLZZdfeUBbMPrvuEmjPyWIdcJaTZNde5pMdfM8f5vu/y/8ACNEIFRVclZ0B+7nvve98vnucbznfeeZ95u/eMius/Lmr1qy1ZtaaWq9/++ouuqSFq5JUpaoKSSRjgIrIwiRSxWIQhRIFUoUflURAqJ6IiMA+po/BKO4f1jd2Ne+uZxlZlJssUdMTx02tdpi8xo03H+yb0zeyl3cuNxv1y5sXsjxXWSea4rmx1Zk0Ep1omt1Wn5usc/DLcGQ1UJ49u1lArObxi2pzyHc4tdDk5LzfnNOTU7uA/IgnRwk3pwd3KKS8nUlWwPt1JMfTz004WaOV3n2osoNTLk6CWeI3ieJNDJwad5/euP4n1Gci09GJA85CjgWkxxppf7qjuaShOYl0KJLTB5MGZbU/UXcXR7kqM6k3nEmQYgV6XdzcHkqkF4RSROqLGI2ZHWkEFeO0t4VyYEk6+sK7R75O8Qd7Ht4h3B5p900Rf3BfrE5H15z2NGSJhrpTeOlZbdKV2EUikyKQQFdITo44yVawNqptedSVuXWQJdQUQdmKvRcHsfzdRMMpwrqHfaw5VzNIHFIu8rTxynfHyngdItC017eNB3OBvC4E+Q7RR0nEdniAdx03zafnyCWBSZdgYzyFnNr2HCOv+7q/xOU3eZgakUxcUtDyJ6+cU8ufcPoD/tEpjmP6bjvp8zvi37eOF8ZqePflz+LFWHGjloxYaXaUGulL4OIZG/feUI3dKTvi86416oNC7FP9+l8siXUMgPxXsPGOtz/H7n74Jee+3BvxYhBae//jXsS9nb5Xu6dp686YGQ93OvlzomPeNTX8UC5cR8XFuX130a8czWlHgIvSqIkebG93+zpRp8ts3BgkGIXtDt579eG9zHfvxo2xY8FaMXHuO02jd9vKcSfFcCqOn2vWLUi+/ChPesIdd6XGMPF3xLKvyHXV0OPavzEVUn87AKPTb5S4Na9M+7JW3ggY91utXeVj7SFXoYycGHNHT4h4yETGVqobSJqTV1Cb6Zv6P2Law0fIhCDxqY3Dd/8nmm6l4ZC+NExe74ZQ1tc3ZmR8Q3Nnpq/cYmMzkyKSDUWbZ6tF3Pc9i/NOvRWFJX2UASaW6BjYb6jXtR0T/8p4H4mzBv9288DCR+DI72k3y3n7oykCbv/mJbtHpq6m2f0r3yQ8v8gfhxbR4+Z2k/xFcO81OTU76tKOnl+oKLS8uafloCcXFmw3qk6XE3vZgXmQeD09DfC0ZlefrKdxsnWikHj/XBUAm/m8ib8uMRTKQ9HvSeEc4QHx2e004v/d9gAWfJbx33E8qOnGYj/deaTtrfYRkJ8i1It+owaVcBqu8eoveVteCyXdjgm/ntRIzrpfroxcHm8uZ3WjdJd6d3ZGWnKTYQXMEUkLqYGfojAtUBBxO1mdXUoIejIydDeKaJqNcv5jwJ0mfqtxblHe6TN++XI1eCkZEBt6wLh1A37GcelOcYFF1V8C0VmGE8YZczRRC8ztNHCrfl/eGWhWDkhInJlD9M653M3OkZ3VPzV4grWhVn8D5qq8LdlJwBTrE7ElHcwWh/7TDs+7fkhTH1pXhyMypCdVtC22TYmn75BDxj6EhZ+L9/1xYutrdHsN03gtpCXPHNy5/w7RPlnS4obgPlGwx7g9oRNneKY5iRfC23h6mRlD2hhO8CQLaiaImZRlx+kXwLnUZIcE8TOO2VMbDlKaa7lH4grv+9FNRW6lZd1+IseedeuFz4V0h4x/VZFs7zy/hiRuwjh08M7LU6HT3/mXtb+ReUEpgpKD7zYe2bxPDcpLNRKa4eX9NRrIUP9DI8yR1GWXocFBxZghC6vJP8cf0E5ECpe1PDJn7i5UH872s/PWuTesKmf95nKTVbqfVyu/8n90oXN7PMWnvEJY9ueE6ef/Pi2eg7d5YzXw2xOSRWQJEnX4CLf/1VGy0Ac8vN5tZujvjWjpKZsj2ydu7XM58w8nmUy8kbkTe0T4rSno7kw4wxMhkcqZSh8vT3s2lsDzRjPA743JoNyW80AzR9mxOB2/nLUrTu61pv4jNG628L0h4fPy5+rRKKhk7NU3MuSEsZCME+Zutpim1HBfehPw6F55/tgFSgf4mxvzCUUwNzSZXDmSyP+IJGeIbtCgOHWeRUj+6AL04jUWeTU7E0SeJ+gy/OcENGW6BNblXg7eQHM5EegT3Nzz+32YaZj2zNfsjp2by+nOGnCPM2ttt8N/tf8DN3Di3a+7bv63c9V+3LDfiivenESLNeTfSuYHRKfo3YakqYfyhwd0dOyn03I51+4no7n+9RLE005KZStK+62NLZNd8nTknLuJmlFEjDzlQkj08oF6EpPMyf5T4qDeQBfLGuKxPQkotWWRSmO/oY/AqfA1fur0p/e6/+Ncv4JPMOG/2wDCiEb+1GOTCbMOg3vv00eAv0/v+zq2Tl8mJgf9GE1st/IFHIRliqDpBnRYzWU10t5xy1M9WX3LyqycIbKYwY23k0WMyAfowHq3Su1EI4Y8Eoo0IzAIMd7uyO1atiWFh/E2PrN8gGaWDcuB1i/BYYhVpsYtDfwurDuMDIBYlCyKN2qOtw0YLRyWxRhkPtmuQdzfoXuIEz+RfykvFlK9eYJcRN5coB7OzQBFKntEcrnlTKWhk0WLNSmIJUiK/TxOb9GRwa766U6Ljo/m15o5w3ukk6eW3GSmeYmMecpupgx1j6H0b/34IW0F4R6HHoexvyP7vU7nCc4Dsidn7hylHsmeyTxEn819hCiHvvKyLqWZhc1ertlS8vZrX/YPNNzj7i6b6mP/PNQYwvflJK9FcnQ2dkT15EDzfCgYA3Z4rnl+nNR80sXT/PF5RE0ZxuVVOWmigOBCbri050tnhQmonMzHia6SRqHsi4vqtAKe4WPRYYbRAvuSFvxF/hNt7IcH5wky/8srkoYo10NZL8lYy71HwT07OaQyXejDDIlBaBg2jY9EWyd9uI/zhgw9NzlHOzWo7TWQVtpsVirXZOB933xonMBU6J9Op4jb+qk0cgMSa35cT1MrzGd27LTu8AMfHfzbJv69riuucHiwMl1QsjZji8pUhK3QMnxC4Kx1MFRwAPDFJIJTY47a5noBxauDAqBUkMLAea4yClDo4N3ovwu+zfXltGv3Fcg8kvf+ySp15lrOd+40tzUB8oDawceJzh3E9YYOVOcVQxBKRkcuYIA1rNgAfmoVqGUWrUxD1eZ0DPMX0h0HYjxOOxPX7YrtsJ1tYX+N/un/81EKzWI5f8Bzv0jLdDw66ArFSM/3gwNztYYaiRsJecXQDF2YVq1gAR27UNv1Rfd7V0fx+u/84yiUQ/jKbxmxrbfHOPr5vy59ueOx7t+YO/13vN55L///09SfYP5ewK63726DnQX5dWvhPm2YyQcffjrEzrD7oOaBF1YeOF1t6JzAx+NseRbZ66dmw87vhf1WtLJRFLETjyjQRSkAowCbUW5LLc9LQdmzQ6m569VZJOIdaDSpT4ewW4NVED//7NA/z1WUhkpUeFe/kFAZKx19JnhHXu82DL1r9Wx/235uXbDmO59djxqQTyEtV8uOHHUkcPd6rSdINJvkZDGD9sjNHLhixD3nZxNtxXOTxlFP4roRxRLXHE4lFh2xhwLU50b1HInQh48C9iJ76Elqqh5qW5Qkj6NY9CpJKIUcgmSVVG1KJVei8+oJVV9rvLKljrfC4E+d+Geirax1qukOqem9mlRrHaF2ZMQhIrzbYa+Mu24qLKwBOx6R1Wffr+5TPDUDsikNolBlMhMSrKqoQM/y1n2ohcdPVjNCcbSNKhhCtYkpHbKfMtBP9To6DpZgMtS+7o613u/ARuAAZPxPtyJ3I/gxDZVnW52FY4f7pHug9Wu+k3NsgK0yaufXfOeE26m7gLyvsau2rmNd8zcZUeOrw2F3RQZfsWoX9m32QWbd560zRS1HSP2fpLFTz/gPZI7OvRBXuodPb2PNHn2hEmCoulTYoD80obM1yopwF1H7Vq8Z0ZbMD7GJFqBa8ArVjDXuHav8FHkb4aS06arrJyeWc7gi8ee9uZtmzmkaUkrMtBUO3IiNiAsC00QVG4UNHBCX1363yPOOc1WTQpub3isysW9oN/FNcrKmlnZU8RQc/WRXca7Xx5014J5Pxz6wvGMSu2474g+3e9BeLrSdXIs+0Ci0oeB9yfWU+aViDZ8eresfev+wMPbP7SVy17RyrM9MeIan09XB+2AfVuekQlhdaZqBgZW5MJoZZcSRIebJ5BgJiKYHjf+afpYl/mp0JEYOJd9ONRyMJVNAn8iCn2DJQ3/kT4Zzoo8d+9xOvfWJWmwpo6iCysgStye3Oy5B5KkySEGmBMT+OjorLGLzWlLYu7jZy0/IZOPZKZrtFnaU/2FPqxy4I1ORnWhIf9W1VRsMjjEoBJ/wUu6s5cGJfTpLmzYAZWRDO+xHasbZ91Ff6d26XkaVRmy+lVebCpNYaTw2lS2TaqwTT2tcT8h0m4LjGQEqxQW29Q+K5EW3ef0vQo6foFgKsv/ElRihGXC2eksxF7eAwN9iJJv08CyelYfmkaBi2CCCZOFW/2dGZRAbDXANP3dJV9dLSgF2vp6cgEd9ZAFBW6obDruFX47iEUMJrIUCCVe2bIQ2qzHZhVD9yKRjTQFbRA7fTNLeBf3GQvh+4SrUYYkKDytgotVqkD2Cq+HZUhMdvpECSgHBjPkoH8+aR2FCq85XWqqA1nFJg0AsQO0wJjeoDGqohjb1VW8aUH6yNTL30amo7QbrDoM/e67zRjjXnj80ukY5iqdWd/tdb2SIymsF+2xRn/ztfTXtI+dYnRx3HCRHKR5h4H/6jsp1u3Bx/ELnSokEpDmT5k6aCJSRHlE90DvhTpT9VDWNpb5ma1JoXkZH5U3PGuf1DdvV/+XtD9JvMk9P2wjueiW7kb9we04/dR2yw64v83tU4OqVyHSY8Q5AVX0HPXkUkvFCp8m8ExWfdnS2aEdurFzzeGj0bF2gTnJQb6gveDdHTNQIdvCv/4Uqv9Oe8MtU5Gj2NqSdL6o8yjKwk1JzCJ1wFKgrjCKEBkKWqrWQKZldPBT+OJhQ2VEnDw84aK+U106l9Xv1L2DjhFiIcLhUxRTJ34Xvcj0b32X2zsmK4ju9CrtohymnI5BtKOVa2hfSG1SMVCYcWyskXKkCacFgDAds1aZDZhsUPb84CKZMKXEUkiPy3pM9ZaqyjewH0uIKh+d2CPEszwhXRX8/0iluTJIuUaFpUcZxpdAEknQZT0/JoQXfr2102guiz1U9qskfer0/+3ngnERkac3ws0nW1gVyoDA5/J3DITRbWcq2Xpyp7ASMYEWZNQGwHZFLE46J2sr0VU0o2WCeSnPmhZp9wf5JExEV5EuCDjsJe6nmzQxIFfE+c0RwTohK8eDnijAgv0vbfnyfhkDb+Wl/KMVW1Fj102GbLHAP5UKQ7W97st3+rhkwy0nX18nMCz4OpMXoxMpI8EDiJGH6fYknXzReFxAcUrxvD3RuBaYxlktKvSiPWAujPF4XXKKImzbm8m22CA24QplFR0pzBlObrIx3BIv0LJLjjgpoPfhV3XObMuRh2mqFrZdbtFOp0EwAml1OBOn+lPx7Q7llRSJ/vUyzsHz7LrsGHRf5tYbMG+1H5QmnwkS+nzRE+10u3t65ggckJD+AhWiUdyWz0FzuaMZpnW9Nign0G+9ScCWhTNpX7k0WN6tKG2TIhx83Ik7ydlkie2OJXMgDYfU1yle1tn6yyRH46s0SW9Y7KYDtWgzJga5WA3XypiHRzCXARUZqx+dc6qDZMgn3eg7nuZaiYZU1o5S9NjDctD7f0Mjqulr7R9gfNcKhEMO0edCCm20gk9vjZn68HUmWisJ1CCT2wCoNDJQOWpj4JCQamHsJs0fiOb/e4RY35fWzocb75a9g2r0obxWsc6FSQCZqOAKxhO83KCcOQcFRTyiFLQRfT7PvucYKyD+8IduCjtu1ayhlNsjJPDRBC2vA7D0/0Nubf39RhIkhlFu8jog6pKkq+qUUBUpbaBS3HAeoq0u54Rw7KtnL4KBI0EANP93yeIq02Ak0q+evv8JcTgCPUfJS/PSgq1Qq2RQE/KiOyfaI0UN/1c+tfYpNscIDKQHq0CRUU3P5EsQW+imq2FZVqOT/KUptZQbObZ1CiUnaf/vWIK3Slr51xwHaJF+hdTYAZN6hHPY1bfNaSSg6FdIG+ftmrFe8F9fuMWAdEGkR0PHw1a4m21sbh9UZCYOOjEf2zfK2jYWJJQZZSduwSocOiNUvPVosqqg8BRJBl9YupfbmyA9fO0erACoBYiqlsXqKpgXZtx5DRHf2TUDo5zhnyJhLnDuNXhc4iWq2v7ul6+oIayoXl4xtO6OKURKsKu1eG94qL24cTUxZOK93jH14TWirR2+IPJ+1HrtgGwWi68LK6gjxnKVQ/XA9vFZdjNoq5st3WcS8J4SQqmxHCrD7ro6t8gUGeRs2cBt2sbPwYU8wl/EU1ndnzUo/VWhMBpE2OSqZRxIwBLNDHg11jZthLbRT+4eTuLqoy9331995BZpXSX6HuxEd5z8h5/yo83CpzawMWqDRieoEVp3uqBzc7wrUzVxx96Tpd75HoCmQXpDkgFOk/EA+1J3u+vmjezBHvr8jz/7u1GxBlXcBeV0cr+btODK+TaAPmZ1hCfQzHPQ+/Ch2w/OqVGfIUfeSJVjWX+/gH5XwRovoKGUxPJxbzRaC6LrTWFIokhGl0Wyk9zXnRMf1dFrqo7056gRmpEZ1UjRxFgfxwRGiTV2NyZEQ2Pxc1dinyd+RZQCcMdOJfCaE3PFWhw2MWZ3xn7ye3blL5ozV"
    <nul set /p="8ymsc15xBFTR0Tz6iLyDzii+lP4XABMjnL6X1kU6Qfzg84P1DTkhQaZMZT1BGDbBj7GfHzsqS6aVN5g3ydtxa/23w5HvfNVMUwkFNm9UWsPPY1W8VY4BMhPtNDxoSYwZv5MjkAM8xuXPLCDJWXyj9V66JnmxjN6ZbnO7tQlralpwYXQwfiL4QB92g4nwQDZ1Qn6Dh4OWQgTh0MIX5FGYyhZpbp/5/Ru7WAcQNDo99Ry77PbqqfCLdI2LyOzX2VBlfaJ9usTeTBawxi4+SGg3l0OSa0hm0Yz7JzemCTWVrCLKODmFeh2iFL3XpdJoucq96uLanmDrkUj/D/xNGHKfUb7704Hd2VF7GjiyUvcKCGXXvhw9B9nz7UYvW6aDhjKU+4WQHkvPrfhrjnGZh4cpBuVwyQA98jmaLdORAYNSgschlJIe+Igo9x7J6+n4z4agHyMF75mXwsghaVXq6jj0ZtCgM3tUHgbIrDmjLIpwIPW0tugoSu87usQh6aq1Wbxs5ykVW3KPijQI0Oz1veCIsVqKbpXUR9ygutblh58XK2KY1v2n5t9qNawiPLEN2+tBS1a7gERL5LbCWme9wl2yOn9J+ZLh0JLJIpMHj9YkOpnqjJCsnYb6+5GJE1xIyzPtbPVzBi069FX6wZwGzcVWjAJgsiDsQ2P9QW6krNXhF8iCOkodllPYo8CttGN70DwEbHwn7fHQ45wVeneED3gbUiANIJwm6U2atbCkVDI84Fal2ejXfG+NOkPi/Aqss4xAfz2CxQ3r/9lewst/URCbcARhD++gS3HDlSA4eSZ43BCk2hESFB1cZ+dpCdfEeD4njTt792i+ifIkitNj1kGBldIFnkGqfKFaIATOwSWAyVbKqhjtWYXg3kDbBEymskTGgwaaDjdGetMhaRC5s5OhaV6/5bXZ7eIEM7ojlnJeBunC91+MTspzqvXhm52LU90ow0a7S75ODxWFDnQJaVwWUK40xj1QtuHOCfwe4AJAQ9YOiuGpnH7rXcM79Y90/057Bhzy12ybCOjcSlPtO3G/Wusj+Rq/IcZFOEIMCw78jcD1Xt9Fg+h+gN4BDRuJ9Sjg6H4QL2GPagw6UrL61Io4djM9sMpTz2ZXyVHFa4d9c4cYgqzyEtpqSSL1ULyij/KXuvER4GWliWbBl+wttlT6dKkJ12U4U8TkCzGAwvy7ajwa+npAOWmTol+YrqTS0kWGm+fcSB3Ou9JWtKvDERgHB6lDgnnxgR8gYKgRdhAyxWQbk1jvZA7gAzii7faIYOP1rFmxLCR2Cl1uyTnOI1NDgWD6jPtFn7tR/P6zM+qMym0uQO0B+xSl67aQHLUN9WTpbIfQCUUsVIFRmTqkA58SGof3+k9YT05Mbhq5NPfA/fI0nhU2Ij9bJF5zyb3n2C4kJdIOEIXJPZ50qeOrPu9/1VjZgT03bwkoVLMjFmiSEB1MnZiWUB/LEpYAJUn66xmCsGIjyQ5HkNpKACxEc/tq9MeOLa3e280UsKEmOQOApYKAjAIhWDjUegxSw8CElSbsa13QSZLWzPIBKLRVn6FMQG/zJybObPlV2FGjT4iE/8IwI1nMFo/3TnMg9BCDDs/UBHRHVyK6BGp8f/72ESXpJVo725THkWbUfzBSsIB4GG7YzSN7xm6s+CbaSGSfVBpOsGvaDtWy/cH/5uUa/zRGoLUIyMSD+twd7iBd8Yy/2Kv4hznzzcjam3M5nnmGgHtUneM88jwufNe9bcr3p/WzfA81w3j8mPa57fc4nvr/Oh40/OhLnjYU/zF5RTPGu/odzgnW5Uf/3dt5ztcZbPCh9/wBM072vOmgyPiI5bHusNgJX/sKAe/Drce+8ONv+Pyf8W1Dt/qGjNjzN5M3BiPpgQXdZ6ujnBcdWgtOlKOYK9GUlgsVoY1NmJMCcPUVSoi9CyEKUw5mQidJmfwL2XeAMqCc+m5rQGmBfaI7v115AoUkT+MCIJXrWXduPXSRK26HPPoD8y0sinJ2t6VG4h9DjuGA5fLwmwUNALP6YLhBnOXTzdK7GK1tzTbfDo2oc1bDlebOALpzBjHGSyw7y1Ckh8Y2EbVQ6UrmAdNNCTWyVcm5UmfkHYZ1VUYaQwSQvWgDRN3Dx1nIkcUAxUQ6OTseHiAmiEevT2T9gQnfWpX8t47Az+CKh8qfDUnks5sAa+ZTCRp2Q2T7/1aT7dKz+LMznrEfQcJR0CJi/MAVK0WqYcUnNZrkQ2nZjXiG1ly78B1TN5sBBnDCGNUgdfkFOiJeV+MrykVRM3lcBYK0OFYhh5UFh+ihQ8tHzwo8rdw4CirfDcKU2ZF9NkOhxzi8V8RFYUIVA5qIhIR0jktJXfbSaMYGrOhkDD8Gk5/XwXelIjr4DGRCOXURCJ4TKvYz/UCnZdDWpjqmzh2q5E+evfAkrHH8KyHjUrLDtnq82fxn8/hxtmbW9FKvcKvQJD0I2nlGupfxbjQdurQ+soA0UCMfO3y8sbcgUgnfgOHl/+0c7CGPISzwIJYRnbTWVJrwAXUWznFcGE1j/TanTuW+0lfeh1ZYKhZhV0niL7QrCtO3mrcS+XHiv+1alJK7fjv2qqCfUZx8TinVd4cwWfYpjjIwNxROWUxMqTCK3AgCmkM5VKZBWWofHOCKMt/1zw2AkHfBx4RRgfEKjU02XcslsOUf2xzNYR5FTwIJj6E7bnBxn1ZyV7ISM5i905ZJp/3UAA8kWAagcuZaB8xIHpKOLijZu+Oio2V+PBEZp5P8/564q7vuG3779Vdt2rqKkVdd99y+mLjzH8UMr04xvdOHU5lFizl3LYCYjv361l+nBp7oowbQiWXr4fD2RgQ4vCsVAfvKDQp1/vE5mWsKEHoSEKYdazmyTdMa4yOxPZECb+XZR7hXN0bzJFQD3nte6ghgSP4QVVzW467vk5rEZ7zabx/9maTzK1ku0c2iNpj6465vb1SS/mNff3Yy6ohXl6V+fL4elmwTn5WBLAjpOLN3xd446vMuQ3s/yL+tPmmBTzX0GTC/Umt1bH9+CZ67h2ABQHcWYFe3oOgVXhWoUQG+Yy+WFhvtP13sc3Nuw84JENzamrnRcBtHkbeWOitLE3SrTWtpWULlNMQJdPvd5miBu6i9zBn18O2CHTHSr3bvYQOD01/VgNUohbc1oT8ZK647wDBWtWQly/+Xt5193SqM+O9OXl3Sj3uytmHWoTXk/fD6LUq8H2LTh/0MStqkqJI3yUZLXGSAjRjYV6jX5oMikxhg7C6nQTTVuPJLXlBhlwXW6tKpU3mWUiIoXLxoZLS+Ttij7k42Hyg6DhVEzBh7dQINIY0E3FRzCuiqs2apAZEAsHpktUO0FtlpMzLkoNd7pDc0Juxb4bOfoMjZ1d2CsILnZ5Fotksf2UZsPb4UIZfYKQ+Nwm87QhXONMoWJeOBfSy7CsM+EUME+vynhDQmtVQaBKFq2IbC50g2lYof48h1kCx4A01DzZZpBLAm03LxMugEL29hRvHiJR1HVkWdDu1BIeebcBtlBSJcBPvsfLO/gi0RCdjtt6xCBCnqBCx+K6f5ZtX/x8WbDUg8UZc7nDS7qe/4IVH/WYNnfyHC73Yuzi82cssdkdnLnvQhfyzhIsf26CaPN0gRgdTGa7oRmlTHJXkvOZH4tsYXjXsEig59e7oO5L+t/bdWHHcFf8bC2e33LNC1Ow9D4ypovatuVarkD1Mx7SlMiLnMgW41c92xcrgG4e6jIb/25xFlXiShUCk6nj8Y1GNdkLiT7+YFSRpQd1z/zpwynDbw2ffvkRsQ/XFiVezlRtRXyWd+S2U5LO4x+83lVOFtI4pCVBiHAwNlpgBNaB53efiVkN7QMU9Q3mgqW+lQiuvmd8bt/jrKpIQm9Zj9/ahQxEOLicphA3M1FS1xBIO62tLTDs8kw2qXf26uCJtQPWvDDaRJfaNVn5vVGWhggKUsL6sNwb9c+Oo3uDK3TGkEP8Os62OoEYHRgrlUbCm9gMCjoHps1Quou5PExBaGkStPxQ6kMaM77s4Si3jgUJJTEUYJ2aDeAIttCs/QWrsFS9ERhBFhLf38khy4d3i9iQeYUkTtHKhCoE/pAABSE6rAdkAOP6ze/9U8wgB7OhRbk5mF+njDRnkH9Ddp3GDvKASRIAy0ovQd4PCG4i88V4H/UeBAfd8BmlxYxWbqioumY88CYYb6XJYof/5bSeN3jE/5OqCW1mncC+TOSS+SyxNES8NGkuUSiIMesfxU6X3p3aD9nvV2b0fvpzy1csEDwezg5R+FOJAhEYbew8ku4tlT9lri9RT+yXhSmYqG1/UYPsiiH8V3y2sgcX56VxzFerLijAA4xn39wtTVGMC+RHZzjS2Hfa9gHQ/i1SJSWMHX1U1TtgS1A8rETmjJn3FNnC0rIIFwK2dDajFPW2/rDyUM2R788yABQyUF+RZQ6r+yWwjYzBrfYOSS8IfZbVQu+EDooa90rrnIDD8vSFRBR/fmD4MCXkYt4QzdaQ4O9Fo//Iv8Pb6xtee+7Qtnn7DmenDZrvSgly6AW7jlgnLNNe3Ffunx23y21FR/2J/mne/PrLnkBirlNJ2SwukXAFE/7t0Dy4brwAVtCVwR1hO1gC/WP3q3zUwGq8GGH29xrvFrXwYNZFgpbvrhg6Yf+hma9AolBHnGfZsysPzj/4BQibjzoLh7dpd1WTSYpR6hg/T1mp9ze8TnatGNNconcrZom21YjYgNSL7X0SZWVV2UOVHSaE/KpHwL3nCuGkgM7FU/XYkn09O9cVcAc26Xfn4dl3NEwTYv7bqTp3RzkHiZQAQXRW3OseDBx6Me3PBVtmSggMYqPWmeZdscJ5E3EMd1pWxIFJdbQo2Oy6PmQbfZOvHhdOtuDobzexud9boTyjawDkJ78z1rCD/vauIkyhRTuadIgZebbuCfnQU0t6skwTG8YcV1bO878uSmuXLzYme75BqeQIonK7lA1oS5biUXl/j4dRUvvD216Ak3SDQ6LLjh90ebINZwveKEc3D+orrEJaRx4HrDDHYkn/2k2qXWOASbABSF0PiLEIAG8E2BtrR4Ea/iTs/uMStxAfmIy+tZJIrpsPN3yba8PpgtD8iwGt1A5wG0X5DMFaBc+/bmjCO4HmsskDWkIJd68tZmSadXrmi+mkrR8/IZP8i/RlRQ6G+93h50Qde4REwI2a3j8IJIDKKPKieq3q2ME3NgGq5mNdzUffhXaqYD0w1FacgPYIKepIk8mo/f3uNpG/NxOmuqy8XbQInwjcG0XA/nqmFW27g0o3blzBeiZK59+iLl0MJvAjnC0U63Vuefbyty1+TQNk4Ac+P2Qu2553xhvrERrym6sXQP3RWuahFD2XhDpCvhpCD7Y3oG6qA00RY/z8jNFc2j4u6J4kzTM/NlEIjvLd1muB2HDdEVaF3di4hvD5MLbZWhHs59YTsU5rdAbvQkGR8tnod64u5vd1eBcTiAnrNGOJWwcSW6tEW4Bp6hUdtanz+jTduOPOm2Jb+g6srkqSSiWFNZ6tCxxSKkvsdzltaIhpglJREJW3vTkmtavSU1JgA65/W+m2gbAIAHoIxbCO1gxhiPt0Ir02hluEKQ529DCcz1qqjB04uQpQfIHZFSf+EBx73DTrV961J3LiNodLw6xFBlkeUCyDz3bNiKar7JFBzNsMRtxA1+g8CaHN3M9TU546qHyPIFi0P5ZR28teHho201Lyl2woX65qvrn/TnN7f3bQKK1444JCqRu6+Kb6ICnuJwju5FFVyNYVN3uj103U5yMClGeG1iyjlMjNw3RRIUlwlsQ+BzloVNojCCjhXVr5bLue2A57E0+3Jq8YZv5u/Kwr4PbxT+jz5Wvt2nsgFR4ZrXuhXcy0GHVeCqgDRI8kyMnnuvAOtKV0UP1h3Uhq451Sp67Usceg/3Z5lLOnW9PZhXM7G4JWyyw/Cp7ajaSzXr/t1DetVq0+GqLQuUhzaaoNooND0EHsWrlicaZuvF+UTJrkjOcwyUXeDV3gcc+DJeu/+pNVwWtrxNXJr8MLLQNHgakHAPFFkIpxh5Lb+IM4DYvHgFQGuSPS9t13fDg2lwuX+VC6+WaH4t9I0sw6wmkRSDXRqoyxMQZ8jjUcah8pVukISRLnodi+XaWAtyfZUHyyHLy7MrAYxmtEhuvBbymUp/TqzcIlzVR43yXchuOdw4EqWOh5YBy1LdUnBSpzw8FI5tKVJDVZlXDc6EoFU0drM831Gtc+tShn7H6F4RdcWpLocRl2NSPNJK1noQQckBeJY2bbVfkJqPlv59cYjJCOrV8OxmBIfQfI5GMhk4Bffucxvg0YJ64/RmCizt9Ey2bqJWC3rnl7b9SXLkjTMo4XgsMq09tNI6kYuvMqwr8Fh/uDHcNDsN6b9ruXoNLrzSbCfP5cqK2s/jRPf7W9Dz3FlqTTiLgFpN6+BFUwJJq81XomUkOLb7E/fEXCsSwcAWipBupTdv+ypX+9x1ASGl9BCUWk+twg3nd3nULAu9hevyLquQelLhH/zBBAMtpQlNkm5NXF1LOSs/vEwRqBDYXLnZz8LiBcjcSQKK/Zo9Cb+wZZBLd5VOYyiRjINaQfGUX9zLk/E7pAlRuwo7EbWWAWlkXPMtddIgLdv7lsPY3oR0AicGIFwTmp4t+0UYwBB9ViYchbQTdq8597cdj2UVxqPcI3wqPLp0hxX0PnnzndE46IaV1s9tUP7ZO872WbAUpJZr8jzLlQpm/w8C3zchbhD0FH+6E/wKbxzl6zWkw7NlfH/o8SrFiLPcgLRN1XZAezNaQs0r4S3NtYtrxLxdr2Wjsm4CNdEEhHIc+3qp8MNJHSav3yfO2XNwTpT60kD2Cduoq0hc8GGFcqnM2jRgCrQYKFJkAtnRJRoPWpY3IHm2gEsUPS0s2DN1JrDSSgoCnPpVI7d9Qqx/ewESf7X6U+1P5r7PXKmtrEZmTXYJH6AS59pnEMSpGGm1CmPcaGv72CdW0YYbilrOru4X0b80WT1t1re3E7orWiiWagThcb3PGIXawCZP28Erd3EVp7tldRL+IPrPVmsZGkmz+41SLRDUSpHcxFNQYyPgIvMQGwaTt/GSaVSk2aR242gPkfmdxIgnDkKXLik+y0WotjxUEH491je3z2AY4FdgyIt03BX5D7FGWyNHfbhdab79fG9Zret//fgNyBqkeKuwdEOtRfH2UuU8ZoqrPWMh1JNue9dHSIAFrrYZlLtEd8Tkbai1Xkn4j5jijRmfzyTmo6uN5PW6ESNdg6uBlAN+S2kepNoBDarMSLc5fle8j55J90p4oULQ+K9g81Sk/bA6Z+CANA/9eO5IH5wBpHFzz4PCMkRZ18rzaq0A+fTzJRKzIcyg8k41M5uYS1yIBdz/aXRPvEEAyKiODyxAJ50UIGq4RPMrCpIbcjBe8AFK3LF3rmQHEfYwPGEt0V1kj3pKJesd3VU5tdohhcvK3iV3Oaru+ALIR9JL1fhkynp+1YPRxFndS49qtmBWzFR6HHWdU8kJ9kVOlef7bZ65zGHunm53L4dCZUXb7fzxQuNjRzsed5xbQ6VvVNYpkRjNb+iNXtWSK0qw5Nx76YHTv+DDOmkOC7VvHt3sXkMJr9SWzZOQVCbfynTe2I962JdQ"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
    <nul set /p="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"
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
