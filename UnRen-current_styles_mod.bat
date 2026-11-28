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
:: Switch to code page 65001 for UTF-8
"%SystemRoot%\System32\chcp.com" 65001 >nul


:: In case it contains spaces, we need to use a temporary variable to avoid issues with delayed expansion
set "TEMPDIR=%~1"
if "%~1" == "--norestart" set "TEMPDIR=%~2"
if "%~1" == "--norelaunch" set "TEMPDIR=%~2"

set "NEW_COLS=110"
set "NEW_LINES=60"
set /a "NEW_LINES_UP=%NEW_LINES%+5"
if not defined WT_SESSION goto :_no_wt
if "%~1" == "--norelaunch" goto :_no_wt
if "%~1" == "--norestart" goto :_no_wt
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
set "UPD_TDIR=%TEMP%\UnRenUpdate"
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

if "%LOCALE%" == "fr-FR" if "%LNG%" == "zh" (
    "%SystemRoot%\System32\chcp.com" 936 %DEBUGREDIR%
) else if "%LNG%" == "zh" (
    "%SystemRoot%\System32\chcp.com" "%OLD_CP%" %DEBUGREDIR%
) else if "%LNG%" == "ru" (
    "%SystemRoot%\System32\chcp.com" "%OLD_CP%" %DEBUGREDIR%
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
set "ANYKEY.en=Press any key to exit"
set "ANYKEY.fr=Appuyez sur une touche pour quitter"
set "ANYKEY.es=Presione cualquier tecla para salir"
set "ANYKEY.it=Premere un tasto per uscire"
set "ANYKEY.de=Drücken Sie eine beliebige Taste, um zu beenden"
set "ANYKEY.ru=Нажмите любую клавишу для выхода"
set "ANYKEY.zh=按任意键退出"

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
set "APRESENT.es=Opci&oacute;n ya instalada."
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
set "UNEXTRACT.de=Fehler beim Herunterladen von:"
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

set "LOGCHK.en=Please check the "%UNRENLOG%" for details."
set "LOGCHK.fr=Veuillez consulter le "%UNRENLOG%" pour plus de détails."
set "LOGCHK.es=Por favor, consulte el "%UNRENLOG%" para más detalles."
set "LOGCHK.it=Controlla il "%UNRENLOG%" per ulteriori dettagli."
set "LOGCHK.de=Bitte überprüfen Sie das "%UNRENLOG%" auf Einzelheiten."
set "LOGCHK.ru=Пожалуйста, проверьте "%UNRENLOG%" для получения дополнительных сведений."
set "LOGCHK.zh=请查看 "%UNRENLOG%" 以了解详情。"

set "UNIT.en=bytes"
set "UNIT.fr=octets"
set "UNIT.es=bytes"
set "UNIT.it=byte"
set "UNIT.de=Bytes"
set "UNIT.ru=байт"
set "UNIT.zh=字节"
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
(
set "thanks1.en=A font must be installed to display the script correctly."
set "thanks1.fr=Une police doit être installée pour afficher correctement le script."
set "thanks1.es=Se debe instalar una fuente para mostrar correctamente el script."
set "thanks1.it=È necessario installare un font per visualizzare correttamente lo script."
set "thanks1.de=Eine Schriftart muss installiert werden, um das Skript korrekt anzuzeigen."
set "thanks1.ru=Для правильного отображения скрипта необходимо установить шрифт."
set "thanks1.zh=必须安装字体才能正确显示脚本。"

set "thanks2.en=Please click Yes on the administrator prompt that will follow."
set "thanks2.fr=Veuillez cliquer sur Oui à l'invite d'administrateur qui suivra."
set "thanks2.es=Haga clic en Sí en el aviso de administrador que seguirá."
set "thanks2.it=Fare clic su Sì al prompt dell'amministratore che seguirà."
set "thanks2.de=Bitte klicken Sie auf Ja in der Administratoraufforderung, die folgen wird."
set "thanks2.ru=Пожалуйста, нажмите Да в появившемся запросе администратора."
set "thanks2.zh=请在随后的管理员提示中单击“是”。"

set "thanks3.en=Font installed, please restart the script."
set "thanks3.fr=Police installée, veuillez relancer le script."
set "thanks3.es=Fuente instalada, por favor reinicie el script."
set "thanks3.it=Font installato, si prega di riavviare lo script."
set "thanks3.de=Schriftart installiert, bitte starten Sie das Skript neu."
set "thanks3.ru=Шрифт установлен, пожалуйста, перезапустите скрипт."
set "thanks3.zh=字体已安装，请重新启动脚本。"
)

::Force the Thanks dsplay for debug.
::%REGEXE% delete "HKCU\Software\UnRen" /va /f %DEBUGREDIR%

:: Install the fonts if it's not already done, and add registry entry for console to be able to use it.
:: Delete the previous entry of UnRen, to force the Thanks display at the first launch after the installation, and not on every launch.
if exist "%SCRIPTDIR%\fonts\unifont-16.0.04.ttf" if not exist "%SystemRoot%\Fonts\unifont-16.0.04.ttf" (
    %REGEXE% query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Console\TrueTypeFont" /f "Unifont Moyen" %DEBUGREDIR%
    if %errorlevel% neq 0 (
        net session %DEBUGREDIR%
        if !errorlevel! neq 0 (
            echo "!thanks1.%LNG%!"
            echo "!thanks2.%LNG%!"
            pause
            powershell -Command "Start-Process '%~f0' -Verb RunAs"
            exit /b
        )
        copy /y "%SCRIPTDIR%\fonts\unifont-16.0.04.ttf" "%SystemRoot%\Fonts" %DEBUGREDIR%
        %REGEXE% add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Console\TrueTypeFont" /v "000" /t REG_SZ /d "Unifont Moyen" /f %DEBUGREDIR%
        powershell -Command "Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class FontInstaller {[DllImport(\"gdi32.dll\")]public static extern int AddFontResource(string lpFileName);[DllImport(\"user32.dll\")]public static extern int SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);}';[FontInstaller]::AddFontResource('%SystemRoot%\Fonts\unifont-16.0.04.ttf');[FontInstaller]::SendMessage([IntPtr]0xFFFF, 0x001D, [IntPtr]0, [IntPtr]0);"
        echo "!thanks3.%LNG%!"
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."
        exit /b
    ) else (
        REM %REGEXE% delete "HKCU\Software\UnRen" /va /f %DEBUGREDIR%
    )
)
%REGEXE% query "HKCU\Software\UnRen" /v Thanks %DEBUGREDIR%
if %errorlevel% EQU 0 (
    goto :nothanks
)

:: Check if already restarted
if "%~1" == "--norestart" (
    shift
    goto :already_restarted
)

:: Save cmd.exe parameters for later use
for /f "tokens=2*" %%A in ('%REGEXE% query "HKCU\Console" /v FaceName 2^>nul') do set "OLD_FACE=%%B"
for /f "tokens=2*" %%A in ('%REGEXE% query "HKCU\Console" /v FontSize 2^>nul') do set "OLD_SIZE=%%B"
for /f "tokens=2*" %%A in ('%REGEXE% query "HKCU\Console" /v FontFamily 2^>nul') do set "OLD_FAMILY=%%B"
for /f "tokens=2*" %%A in ('%REGEXE% query "HKCU\Console" /v FontWeight 2^>nul') do set "OLD_WEIGHT=%%B"

:: Set "DejaVu Sans Mono" font for better display of the message.
:: This is done by adding registry entries. The script will be relaunched with the new settings,
:: and the old settings will be restored at the end of the script.
%REGEXE% add "HKCU\Console" /v FaceName /t REG_SZ /d "Unifont Moyen" /f %DEBUGREDIR%
%REGEXE% add "HKCU\Console" /v FontSize /t REG_DWORD /d 0x000E0010 /f %DEBUGREDIR%
%REGEXE% add "HKCU\Console" /v FontFamily /t REG_DWORD /d 0x00000040 /f %DEBUGREDIR%
%REGEXE% add "HKCU\Console" /v FontWeight /t REG_DWORD /d 0x00000190 /f %DEBUGREDIR%

:: Not relaunched yet → relaunch
setlocal disabledelayedexpansion
start "%SCRIPTNAME%" "%SystemRoot%\System32\cmd.exe" /c ""%~0" --norestart "%TEMPDIR%" "%LNG%""
exit /b

:already_restarted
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

:: Restore cmd.exe parameters
if defined OLD_FACE (
   %REGEXE% add "HKCU\Console" /v FaceName /t REG_SZ /d "%OLD_FACE%" /f >nul
) else (
   %REGEXE% delete "HKCU\Console" /v FaceName /f %DEBUGREDIR%
)

if defined OLD_SIZE (
   %REGEXE% add "HKCU\Console" /v FontSize /t REG_DWORD /d %OLD_SIZE% /f >nul
) else (
   %REGEXE% delete "HKCU\Console" /v FontSize /f %DEBUGREDIR%
)

if defined OLD_FAMILY (
   %REGEXE% add "HKCU\Console" /v FontFamily /t REG_DWORD /d %OLD_FAMILY% /f >nul
) else (
   %REGEXE% delete "HKCU\Console" /v FontFamily /f %DEBUGREDIR%
)

if defined OLD_WEIGHT (
   %REGEXE% add "HKCU\Console" /v FontWeight /t REG_DWORD /d %OLD_WEIGHT% /f >nul
) else (
   %REGEXE% delete "HKCU\Console" /v FontWeight /f %DEBUGREDIR%
)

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
    if "%WORKDIR%" == "." (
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
    setlocal disabledelayedexpansion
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
    endlocal & set "HAS_BAD=%HAS_BAD%"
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
    if %errorlevel% NEQ 0 (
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

setlocal disabledelayedexpansion
for /f "delims=" %%A in ("%WORKDIR%") do (
    endlocal
    cd /d "%%A"
)
set "missing="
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
set "choices.fr=Suppresion des sauvegardes."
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

set "choiceu.en=Start update check for UnRen and its components."
set "choiceu.fr=Lancer la vérification des mises à jour pour UnRen et ses composants."
set "choiceu.es=Iniciar la verificación de actualizaciones para UnRen y sus componentes."
set "choiceu.it=Avvia il controllo degli aggiornamenti per UnRen e i suoi componenti."
set "choiceu.de=Starten Sie die Update-Prüfung für UnRen und seine Komponenten."
set "choiceu.ru=Начать проверку обновлений для UnRen и его компонентов."
set "choiceu.zh=开始检查 UnRen 及其组件的更新"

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

set "mquest.en=Your choice (1-7,a-l,n,o,p,r,s,t,+,-,x,z by default [%YEL%%MDEFS2%%RES%]): "
set "mquest.fr=Votre choix (1-7, a-l, n, o, p, r, s, t, +, -, x, z par défaut [%YEL%%MDEFS2%%RES%]) : "
set "mquest.es=Su elección (1-7,a-l,n,o,p,r,s,t,+,-,x,z por defecto [%YEL%%MDEFS2%%RES%]): "
set "mquest.it=La tua scelta (1-7,a-l,n,o,p,r,s,t,+,-,x,z predefinito [%YEL%%MDEFS2%%RES%]): "
set "mquest.de=Ihre Wahl (1-7,a-l,n,o,p,r,s,t,+,-,x,z für Standard [%YEL%%MDEFS2%%RES%]): "
set "mquest.ru=Ваш выбор (1-7,a-l,n,o,p,r,s,t,+,-,x,z по умолчанию [%YEL%%MDEFS2%%RES%]): "
set "mquest.zh=您的选择（1-7, a-l, n, o, p, r, s, t, +, -，x, z 默认 [%YEL%%MDEFS2%%RES%]）："

set "choicex.en=Exit"
set "choicex.fr=Quitter"
set "choicex.es=Salir"
set "choicex.it=Esci"
set "choicex.de=Beenden"
set "choicex.ru=Выход"
set "choicex.zh=退出"

set "choicez.en=Suppress all your usernamme from logfile."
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
echo        o) %GRY%!choiceo.%LNG%!%RES%
echo        p) %CYA%!choicep.%LNG%!%RES%
echo        r) %YEL%!choicer.%LNG%!%RES%
echo        s) %YEL%!choices.%LNG%!%RES%
echo        t) %CYA%!choicet.%LNG%!%RES%
REM echo        u) %CYA%!choiceu.%LNG%!%RES%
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
set "VALID=1234567abctdefghijklnoprstz+-x"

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
set "ACT.o=unavailable"
set "ACT.p=add_custom_addon"
set "ACT.r=restore_files"
set "ACT.s=delete_backups"
set "ACT.t=extract_text"
REM set "ACT.u=check_update"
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


:: Check if all files were downloaded successfully
:check_all_files
set "cfile.en=Verification that all files are present"
set "cfile.fr=Vérification que tous les fichiers sont présents"
set "cfile.es=Verificación de que todos los archivos están presentes"
set "cfile.it=Verifica che tutti i file siano presenti"
set "cfile.de=Überprüfung, ob alle Dateien vorhanden sind"
set "cfile.ru=Проверка наличия всех файлов"
set "cfile.zh=验证所有文件是否存在"

set "cdwnld.en=Download the missing file from:"
set "cdwnld.fr=Télécharger le fichier manquant depuis :"
set "cdwnld.es=Descargar el archivo faltante de:"
set "cdwnld.it=Scarica il file mancante da:"
set "cdwnld.de=Fehlende Datei herunterladen von:"
set "cdwnld.ru=Скачать недостающий файл с:"
set "cdwnld.zh=从以下位置下载缺失的文件："

call :elog -n "%EMPTY%" "!cfile.%LNG%!..."
for %%F in (legacy current forall) do (
    if not exist "%SCRIPTDIR%UnRen-%%~F.bat" (
        call :elog "%NOK%" "%YEL%!FNOTFOUND.%LNG%! %YEL%UnRen-%%~F %RES%"
        call :elog .
        call :elog "!cdwnld.%LNG%! %RES%"
        call :elog "%MAG%%URL_REF% %RES%"
        call :elog .
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    ) else (
        <nul set /p="."
    )
)

:: Cleaning after an update
set "BASENAMENONEW=%BASENAME:-new=%"
if exist "%SCRIPTDIR%%BASENAMENONEW%-new.bat" (
    if "%SCRIPTNAME%" == "%BASENAMENONEW%-new.bat" (
        copy /y "%SCRIPTDIR%%BASENAMENONEW%-new.bat" "%SCRIPTDIR%%BASENAMENONEW%.bat" %DEBUGREDIR%
    ) else (
        del /f /q "%SCRIPTDIR%%BASENAME%-new.bat" %DEBUGREDIR%
    )
)
del /f /q "%SCRIPTDIR%%BASENAMENONEW%.old" %DEBUGREDIR%

call :elog "%OK%"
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
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQppbXBvcnQgc3lzDQppbXBvcnQgdGltZQ0KaW1wb3J0IG1zdmNydA0KaW1wb3J0IGNvZGVjcw0KDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMzoNCiAgICBpbXBvcnQgY3R5cGVzDQogICAgIyBGb3JjZSBsYSBjb25zb2xlIFdpbmRvd3MgZW4gVVRGLTgNCiAgICBjdHlwZXMud2luZGxsLmtlcm5lbDMyLlNldENvbnNvbGVDUCg2NTAwMSkNCiAgICBjdHlwZXMud2luZGxsLmtlcm5lbDMyLlNldENvbnNvbGVPdXRwdXRDUCg2NTAwMSkNCg0KICAgICMgQ1JVQ0lBTDogRW52ZWxvcHBlIHN0ZG91dCBhdmVjIHVuIHdyaXRlciBVVEYtOA0KICAgIHN5cy5zdGRvdXQgPSBjb2RlY3MuZ2V0d3JpdGVyKCd1dGYtOCcpKHN5cy5zdGRvdXQpDQogICAgc3lzLnN0ZGVyciA9IGNvZGVjcy5nZXR3cml0ZXIoJ3V0Zi04Jykoc3lzLnN0ZGVycikNCg0KIyBHw6hyZSBsZXMgZGV1eCBQeXRob24gMiBldCAzDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdIDwgMzoNCiAgICBtc2cgPSBzeXMuYXJndlsxXS5kZWNvZGUoJ2xhdGluLTEnKSBpZiBpc2luc3RhbmNlKHN5cy5hcmd2WzFdLCBzdHIpIGVsc2Ugc3lzLmFyZ3ZbMV0NCmVsc2U6DQogICAgbXNnID0gc3lzLmFyZ3ZbMV0NCg0KY2hvaWNlcyAgICAgPSBzeXMuYXJndlsyXQ0KZGVmYXVsdCAgICAgPSBzeXMuYXJndlszXQ0KdGltZW91dCAgICAgPSBpbnQoc3lzLmFyZ3ZbNF0pDQpyYXcgICAgICAgICA9IChsZW4oc3lzLmFyZ3YpID4gNSBhbmQgc3lzLmFyZ3ZbNV0gPT0gIi1yYXdNc2ciKQ0KDQppZiByYXc6DQogICAgZGlzcGxheSA9IG1zZw0KZWxzZToNCiAgICBkaXNwID0gWyJbJXNdIiAlIGMgaWYgYyA9PSBkZWZhdWx0IGVsc2UgYyBmb3IgYyBpbiBjaG9pY2VzXQ0KICAgIGRpc3BsYXkgPSAiJXMgKCVzLCB0aW1lb3V0ICVzcykgOiAiICUgKG1zZywgJy8nLmpvaW4oZGlzcCksIHRpbWVvdXQpDQoNCnN5cy5zdGRvdXQud3JpdGUoZGlzcGxheSkNCnN5cy5zdGRvdXQuZmx1c2goKQ0KDQplbmQgPSB0aW1lLnRpbWUoKSArIHRpbWVvdXQNCnJlc3VsdCA9IGRlZmF1bHQNCg0Kd2hpbGUgdGltZS50aW1lKCkgPCBlbmQ6DQogICAgaWYgbXN2Y3J0LmtiaGl0KCk6DQogICAgICAgIGtleSA9IG1zdmNydC5nZXR3Y2goKQ0KICAgICAgICBpZiBrZXkgPT0gIlxyIjogICMgRW50ZXINCiAgICAgICAgICAgIGJyZWFrDQogICAgICAgIGtleSA9IGtleS51cHBlcigpDQogICAgICAgIGlmIGtleSBpbiBjaG9pY2VzOg0KICAgICAgICAgICAgcmVzdWx0ID0ga2V5DQogICAgICAgICAgICBicmVhaw0KICAgIHRpbWUuc2xlZXAoMC4wNSkNCg0Kc3lzLnN0ZG91dC53cml0ZShyZXN1bHQpDQpzeXMuc3Rkb3V0LndyaXRlKCJcbiIpDQpzeXMuZXhpdChjaG9pY2VzLmluZGV4KHJlc3VsdCkgKyAxKQ=="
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
    del /f /q "%choiceEx%.b64" >> "%UNRENLOG%"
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
        echo "!PYTHONSYST!" !PYOPTS! "%TEMP%\b64decode.py" "!f2ps!.b64" "!f2ps!.tmp" >> "%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%TEMP%\b64decode.py" "!f2ps!.b64" "!f2ps!.tmp"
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
for /f "tokens=1,2,3" %%A in ('%REGEXE% query "HKCU\Control Panel\International" /v LocaleName 2^>nul') do (
    if /i "%%A" == "LocaleName" set "LOCALE=%%C"
)

:: Extract the first two characters of the language code (e.g., fr-FR -> fr)
set "lng=!LOCALE:~0,2!"

:: Converts to lowercase
set "lng=!lng:EN=en!"
set "lng=!lng:FR=fr!"
set "lng=!lng:ES=es!"
set "lng=!lng:IT=it!"
set "lng=!lng:DE=de!"
set "lng=!lng:RU=ru!"
set "lng=!lng:ZH=zh!"

:: Language support test (pure batch case-insensitive substring check)
:lngtest
set "SUPPORTED= de es en fr it ru zh "
if "!SUPPORTED: %lng% =!" == "!SUPPORTED!" set "lng=en"

:: To be able to take screenshots for F95zone
if not "%~2" == "" (
    if not "!SUPPORTED: %~2 =!" == "!SUPPORTED!" set "lng=%~2"
)
endlocal & set "LNG=%lng%"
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
        if !_pymin! GEQ 9 (
            set "pythonv3=%%~fD\python.exe"
            set "pythonv3opts=-E"
        )
    )
)

if not defined pythonv3 if exist "%SystemRoot%\py.exe" (
    for /f "tokens=1,2 delims=:" %%A in ('%SystemRoot%\py.exe --list 2^>nul') do (
        if not "%%B" == "" (
            for /f "tokens=1,2 delims=." %%M in ("%%B") do (
                for /f "tokens=1 delims= " %%V in ("%%N") do (
                    if "%%M" == "2" (
                        if "%%V" == "7" (
                            if not defined pythonv2 (
                                set "pythonv2=%SystemRoot%\py.exe"
                                set "pythonv2opts=-V:%%M.%%V -E"
                            )
                        )
                    ) else if "%%M" == "3" (
                        if %%V GEQ 9 (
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
                                if %%N GEQ 9 (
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
if exist "%WORKDIR%\lib\py2-windows-x86_64\python.exe" (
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
if exist "%WORKDIR%\lib\windows-x86_64\python.exe" (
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
set "pythonpath=%pythonhome%"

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

set "rpatool_new=n"
set "unrpyc_new=n"
:: Priority to Python 3.x if present
if %pythonmajor% GEQ 3 if exist "%WORKDIR%\lib\python!pythonmajor!.!pythonminor!" (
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
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
) else (
    set "pythonpath=!pythonhome!;!pythonpath!;!pythonpath!\site-packages"
    call :elog "%OK%" "!python2.%LNG%! %YEL%%PYTHONVERS%%RES%"
)
endlocal & set "PYTHONHOME=%pythonhome%" & set "PYTHONPATH=%pythonpath%" & set "PYTHONGAME=%pythongame%" & set "RPATOOL_NEW=%rpatool_new%" & set "UNRPYC_NEW=%unrpyc_new%" & set "PYTHONVERS=%pythonvers%" & set "PYTHONMAJOR=%pythonmajor%" & set "PYTHONMINOR=%pythonminor%" & set "PYNOASSERT=%pynoassert%"
exit /b


:: Check for Ren'Py version
:CheckRenpyVersion
setlocal enabledelayedexpansion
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
    endlocal & set "RENPYVERSION=%renpyversion%"
    exit /b
)
set "detect_renpy_version=%WORKDIR%\detect_renpy_version.py"
>"%detect_renpy_version%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KaW1wb3J0IG9zDQppbXBvcnQgc3lzDQppbXBvcnQgcmUNCg0KIyAtLS0gMS4gU3RhbmRhcmQgbWV0aG9kOiBpbXBvcnQgcmVucHkgLS0tDQp0cnk6DQogICAgaW1wb3J0IHJlbnB5DQogICAgcHJpbnQocmVucHkudmVyc2lvbl90dXBsZVswXSkNCiAgICBzeXMuZXhpdCgwKQ0KZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICBwYXNzICAjIGZhbGxiYWNrIGJlbG93DQoNCmRlZiBkZXRlY3RfZnJvbV9zY3JpcHRfdmVyc2lvbihnYW1lX2Rpcik6DQogICAgIyAxKSBSZW4nUHkgNy84IDogc2NyaXB0X3ZlcnNpb24udHh0DQogICAgcGF0aCA9IG9zLnBhdGguam9pbihnYW1lX2RpciwgInNjcmlwdF92ZXJzaW9uLnR4dCIpDQogICAgaWYgb3MucGF0aC5pc2ZpbGUocGF0aCk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHdpdGggb3BlbihwYXRoLCAiciIpIGFzIGY6DQogICAgICAgICAgICAgICAgY29udGVudCA9IGYucmVhZCgpLnN0cmlwKCkNCg0KICAgICAgICAgICAgIyBUdXBsZSBmb3JtYXQgOiAoOCwgMSwgMCkNCiAgICAgICAgICAgIG0gPSByZS5zZWFyY2gocidcKFxzKihcZCspXHMqLCcsIGNvbnRlbnQpDQogICAgICAgICAgICBpZiBtOg0KICAgICAgICAgICAgICAgIHJldHVybiBpbnQobS5ncm91cCgxKSkNCg0KICAgICAgICAgICAgIyBTaW1wbGUgZm9ybWF0IDogOC4xLjAgb3UgOA0KICAgICAgICAgICAgbSA9IHJlLm1hdGNoKHInXHMqKFxkKyknLCBjb250ZW50KQ0KICAgICAgICAgICAgaWYgbToNCiAgICAgICAgICAgICAgICByZXR1cm4gaW50KG0uZ3JvdXAoMSkpDQoNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHBhc3MNCg0KICAgICMgMikgUmVuJ1B5IDYgOiByZW5weS92ZXJzaW9uLnB5DQogICAgdmVyc2lvbl9weSA9IG9zLnBhdGguam9pbihnYW1lX2RpciwgInJlbnB5IiwgInZlcnNpb24ucHkiKQ0KICAgIGlmIG9zLnBhdGguaXNmaWxlKHZlcnNpb25fcHkpOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICB3aXRoIG9wZW4odmVyc2lvbl9weSwgInIiKSBhcyBmOg0KICAgICAgICAgICAgICAgIGNvbnRlbnQgPSBmLnJlYWQoKQ0KDQogICAgICAgICAgICAjIHZlcnNpb24gPSAiNi45OS4xNCINCiAgICAgICAgICAgIG0gPSByZS5zZWFyY2gocid2ZXJzaW9uXHMqPVxzKiIoXGQrKScsIGNvbnRlbnQpDQogICAgICAgICAgICBpZiBtOg0KICAgICAgICAgICAgICAgIHJldHVybiBpbnQobS5ncm91cCgxKSkNCg0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgcGFzcw0KDQogICAgcmV0dXJuIE5vbmUNCg0KDQpkZWYgZGV0ZWN0X2Zyb21fcnB5YyhnYW1lX2Rpcik6DQogICAgIiIiDQogICAgUmVhZHMgdGhlIG1hZ2ljIG51bWJlciBvZiAucnB5YyAvIC5ycHltYyBmaWxlcy4NCiAgICBSZW4nUHkgNjogbWFnaWMg4oCcUkVOUFkgUlBDMeKAnSAgLT4gbWFqb3IgNiAoYW5kIHNvbWUgZWFybHkgNykNCiAgICBSZW4nUHkgNzogbWFnaWMg4oCcUkVOUFkgUlBDMuKAnSAgLT4gbWFqb3IgNw0KICAgIFJlbidQeSA4OiBtYWdpYyDigJxSRU5QWSBSUEMy4oCdICB3aXRoIFB5dGhvbiAzIChjYW5ub3QgYmUgZWFzaWx5IGRpc3Rpbmd1aXNoZWQNCiAgICAgICAgICAgICAgICBmcm9tIDcgdXNpbmcgbWFnaWMgYWxvbmUsIG90aGVyIG1ldGhvZHMgYXJlIHVzZWQgdG8gY29tcGxldGUgdGhlIHByb2Nlc3MpDQogICAgTm90ZTogc29tZSBlYXJseSBSZW4nUHkgNyBtYXkgc3RpbGwgdXNlIOKAnFJFTlBZIFJQQzHigJ0gbWFnaWMsIGJ1dCB0aGV5IGFyZSByYXJlIGFuZCB3ZSBwcmlvcml0aXplIHRoZSBtb3JlIGNvbW1vbiBjYXNlLg0KICAgICIiIg0KICAgIG1hZ2ljX21hcCA9IHsNCiAgICAgICAgYiJSRU5QWSBSUEMxIjogNiwNCiAgICAgICAgYiJSRU5QWSBSUEMyIjogNywgICMgY2FuIGFsc28gYmUgOA0KICAgIH0NCiAgICBmb3Igcm9vdCwgZGlycywgZmlsZXMgaW4gb3Mud2FsayhnYW1lX2Rpcik6DQogICAgICAgIGZvciBmbmFtZSBpbiBmaWxlczoNCiAgICAgICAgICAgIGlmIGZuYW1lLmVuZHN3aXRoKCIucnB5YyIpIG9yIGZuYW1lLmVuZHN3aXRoKCIucnB5bWMiKToNCiAgICAgICAgICAgICAgICBmcGF0aCA9IG9zLnBhdGguam9pbihyb290LCBmbmFtZSkNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIHdpdGggb3BlbihmcGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlYWRlciA9IGYucmVhZCgxMCkNCiAgICAgICAgICAgICAgICAgICAgZm9yIG1hZ2ljLCBtYWpvciBpbiBtYWdpY19tYXAuaXRlbXMoKToNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIGhlYWRlci5zdGFydHN3aXRoKG1hZ2ljKToNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICByZXR1cm4gbWFqb3INCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgIHJldHVybiBOb25lDQoNCg0KZGVmIGRldGVjdF9mcm9tX2V4ZWN1dGFibGUoZ2FtZV9kaXIpOg0KICAgICIiIg0KICAgIExvb2sgZm9yIHZlcnNpb24gY2x1ZXMgaW4gdGhlIGV4ZWN1dGFibGVzL2xpYnMgcHJlc2VudA0KICAgIGluIHRoZSBnYW1lIGZvbGRlciAoc3RyaW5ncyDigJw3LuKAnSBvciDigJw4LuKAnSBjbG9zZSB0byDigJxSZW4nUHnigJ0pLg0KICAgICIiIg0KICAgIGJhc2UgPSBvcy5wYXRoLmRpcm5hbWUoZ2FtZV9kaXIpICAjIHBhcmVudCBmb2xkZXIgb2YgdGhlIGdhbWUvIGZvbGRlcg0KICAgIHNlYXJjaF9kaXJzID0gW2Jhc2UsIGdhbWVfZGlyXQ0KICAgIHBhdHRlcm5zID0gWw0KICAgICAgICAocmUuY29tcGlsZShyIlJlbi4/UHlccysoXGQpXC5cZCIpLCBOb25lKSwNCiAgICAgICAgKHJlLmNvbXBpbGUociJyZW5weVtfXC1dKFxkKVwuXGQiKSwgcmUuSUdOT1JFQ0FTRSksDQogICAgXQ0KICAgIGZvciBzZGlyIGluIHNlYXJjaF9kaXJzOg0KICAgICAgICBmb3IgZm5hbWUgaW4gb3MubGlzdGRpcihzZGlyKToNCiAgICAgICAgICAgIGZwYXRoID0gb3MucGF0aC5qb2luKHNkaXIsIGZuYW1lKQ0KICAgICAgICAgICAgaWYgbm90IG9zLnBhdGguaXNmaWxlKGZwYXRoKToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgIyBPbmx5IHNtYWxsIHRleHQgb3IgbG9nIGZpbGVzIGFyZSByZWFkLg0KICAgICAgICAgICAgaWYgZm5hbWUuZW5kc3dpdGgoKCIudHh0IiwgIi5sb2ciLCAiLmluaSIsICIuY2ZnIiwgIi5qc29uIikpOg0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZwYXRoLCAiciIpIGFzIGY6DQogICAgICAgICAgICAgICAgICAgICAgICBjb250ZW50ID0gZi5yZWFkKDQwOTYpDQogICAgICAgICAgICAgICAgICAgIGZvciBwYXQsIGZsYWdzIGluIHBhdHRlcm5zOg0KICAgICAgICAgICAgICAgICAgICAgICAgbSA9IHBhdC5zZWFyY2goY29udGVudCkNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIG06DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgbWFqb3IgPSBpbnQobS5ncm91cCgxKSkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBtYWpvciBpbiAoNiwgNywgOCk6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiBtYWpvcg0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICAgICAgICAgIHBhc3MNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBkZXRlY3RfZnJvbV9hcmNoaXZlKGdhbWVfZGlyKToNCiAgICAiIiINCiAgICBJbnNwZWN0IHRoZSAucnBhIGFyY2hpdmVzIHRvIGRldGVjdCB0aGUgdmVyc2lvbi4NCiAgICBSUEEtMS4wIC0+IFJlbidQeSA2IGVhcmx5DQogICAgUlBBLTIuMCAtPiBSZW4nUHkgNg0KICAgIFJQQS0zLjAgLT4gUmVuJ1B5IDYvNw0KICAgIFJQQU4zLjAgLT4gUmVuJ1B5IDggKG5ldyBuZXV0cm9uIGFyY2hpdmUpDQogICAgWmlYLTEyQSAtPiBSZW4nUHkgOCAobmV3IG5ldXRyb24gYXJjaGl2ZSkNCiAgICBaaVgtMTJCIC0+IFJlbidQeSA4IChuZXcgbmV1dHJvbiBhcmNoaXZlKQ0KICAgICIiIg0KICAgIHJwYV9tYWpvcl9tYXAgPSB7DQogICAgICAgIGIiUlBBLTEuMCI6IDYsDQogICAgICAgIGIiUlBBLTIuMCI6IDYsDQogICAgICAgIGIiUlBBLTMuMCI6IDcsICAgIyBNYXliZSA2IGFzIHdlbGwsIGJ1dCB3ZSdsbCByZWZpbmUgaXQgbGF0ZXIuDQogICAgICAgIGIiUlBBTjMuMCI6IDgsDQogICAgICAgIGIiWmlYLTEyQSI6IDgsDQogICAgICAgIGIiWmlYLTEyQiI6IDgsDQogICAgfQ0KICAgIGZvdW5kID0gTm9uZQ0KICAgIGZvciBmbmFtZSBpbiBvcy5saXN0ZGlyKGdhbWVfZGlyKToNCiAgICAgICAgaWYgbm90IGZuYW1lLmVuZHN3aXRoKCIucnBhIik6DQogICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICBmcGF0aCA9IG9zLnBhdGguam9pbihnYW1lX2RpciwgZm5hbWUpDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHdpdGggb3BlbihmcGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgICAgICBoZWFkZXIgPSBmLnJlYWQoOCkNCiAgICAgICAgICAgIGZvciBtYWdpYywgbWFqb3IgaW4gcnBhX21ham9yX21hcC5pdGVtcygpOg0KICAgICAgICAgICAgICAgIGlmIGhlYWRlci5zdGFydHN3aXRoKG1hZ2ljKToNCiAgICAgICAgICAgICAgICAgICAgIyBXZSBrZWVwIHRoZSBoaWdoZXN0IG1ham9yIGZvdW5kLg0KICAgICAgICAgICAgICAgICAgICBpZiBmb3VuZCBpcyBOb25lIG9yIG1ham9yID4gZm91bmQ6DQogICAgICAgICAgICAgICAgICAgICAgICBmb3VuZCA9IG1ham9yDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICBwYXNzDQogICAgcmV0dXJuIGZvdW5kDQoNCg0KZGVmIGRldGVjdF9yZW5weV9tYWpvcihnYW1lX3BhdGgpOg0KICAgICIiIg0KICAgIERldGVjdHMgdGhlIG1ham9yIFJlbidQeSB2ZXJzaW9uICg2LCA3LCBvciA4KSBmcm9tIHRoZSBnYW1lIHBhdGguDQogICAgZ2FtZV9wYXRoIGNhbiBiZSB0aGUgZ2FtZSdzIHJvb3QgZm9sZGVyIG9yIHRoZSDigJxnYW1lL+KAnSBzdWJmb2xkZXIuDQogICAgIiIiDQogICAgIyBOb3JtYWxpemU6IHdlIHdhbnQgdGhlIOKAnGdhbWUv4oCdIGZvbGRlcg0KICAgIGlmIG9zLnBhdGguYmFzZW5hbWUoZ2FtZV9wYXRoKSA9PSAiZ2FtZSI6DQogICAgICAgIGdhbWVfZGlyID0gZ2FtZV9wYXRoDQogICAgZWxzZToNCiAgICAgICAgY2FuZGlkYXRlID0gb3MucGF0aC5qb2luKGdhbWVfcGF0aCwgImdhbWUiKQ0KICAgICAgICBpZiBvcy5wYXRoLmlzZGlyKGNhbmRpZGF0ZSk6DQogICAgICAgICAgICBnYW1lX2RpciA9IGNhbmRpZGF0ZQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgZ2FtZV9kaXIgPSBnYW1lX3BhdGggICMgd2UgdHJ5IGRpcmVjdGx5DQoNCiAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihnYW1lX2Rpcik6DQogICAgICAgIHByaW50KCJFUlJPUjogZGlyZWN0b3J5IG5vdCBmb3VuZDoge30iLmZvcm1hdChnYW1lX2RpcikpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICAjIDEuIHNjcmlwdF92ZXJzaW9uLnR4dCAocHJpb3JpdHkgYnV0IG9wdGlvbmFsKQ0KICAgIG1ham9yID0gZGV0ZWN0X2Zyb21fc2NyaXB0X3ZlcnNpb24oZ2FtZV9kaXIpDQogICAgaWYgbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgIHJldHVybiBtYWpvcg0KDQogICAgIyAyLiBBcmNoaXZlcyAucnBhIChSZWxpYWJsZSBzaWduYXR1cmVzIGZvciBSZW4nUHkgOCkNCiAgICBtYWpvciA9IGRldGVjdF9mcm9tX2FyY2hpdmUoZ2FtZV9kaXIpDQogICAgaWYgbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgICMgUlBBLTMuMCBjYW4gYmUgNiBvciA3OyB3ZSByZWZpbmUgaXQgd2l0aCB0aGUgLnJweWMgZmlsZXMuDQogICAgICAgIGlmIG1ham9yID09IDc6DQogICAgICAgICAgICBycHljX21ham9yID0gZGV0ZWN0X2Zyb21fcnB5YyhnYW1lX2RpcikNCiAgICAgICAgICAgIGlmIHJweWNfbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgICAgICAgICAgcmV0dXJuIHJweWNfbWFqb3INCiAgICAgICAgcmV0dXJuIG1ham9yDQoNCiAgICAjIDMuIC5ycHljIGZpbGVzICh2ZXJ5IHJlbGlhYmxlIGZvciBSZW4nUHkgNiBhbmQgN"
    <nul set /p="ywgYnV0IGRvIG5vdCBkaXN0aW5ndWlzaCBiZXR3ZWVuIDcgYW5kIDgpOg0KICAgIG1ham9yID0gZGV0ZWN0X2Zyb21fcnB5YyhnYW1lX2RpcikNCiAgICBpZiBtYWpvciBpcyBub3QgTm9uZToNCiAgICAgICAgcmV0dXJuIG1ham9yDQoNCiAgICAjIDQuIFRleHQgZmlsZXMgaW4gdGhlIHJvb3QgZm9sZGVyIChtYXkgY29udGFpbiB2ZXJzaW9uIGluZm8sIGVzcGVjaWFsbHkgZm9yIFJlbidQeSA4KToNCiAgICBtYWpvciA9IGRldGVjdF9mcm9tX2V4ZWN1dGFibGUoZ2FtZV9kaXIpDQogICAgaWYgbWFqb3IgaXMgbm90IE5vbmU6DQogICAgICAgIHJldHVybiBtYWpvcg0KDQogICAgcmV0dXJuIE5vbmUNCg0KDQpkZWYgbWFpbigpOg0KICAgIGlmIGxlbihzeXMuYXJndikgPCAyOg0KICAgICAgICBwcmludCgiVXNhZ2U6IHt9IDxnYW1lX3BhdGg+Ii5mb3JtYXQoc3lzLmFyZ3ZbMF0pKQ0KICAgICAgICBzeXMuZXhpdCgxKQ0KDQogICAgZ2FtZV9wYXRoID0gc3lzLmFyZ3ZbMV0NCg0KICAgIG1ham9yID0gZGV0ZWN0X3JlbnB5X21ham9yKGdhbWVfcGF0aCkNCg0KICAgIGlmIG1ham9yIGlzIE5vbmU6DQogICAgICAgIHByaW50KCJFUlJPUjogaW1wb3NzaWJsZSB0byBkZXRlY3QgUmVuJ1B5IHZlcnNpb24gaW4gOiB7fSIuZm9ybWF0KGdhbWVfcGF0aCkpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICBpZiBtYWpvciBub3QgaW4gKDYsIDcsIDgpOg0KICAgICAgICBwcmludCgiRVJST1I6IHVuZXhwZWN0ZWQgUmVuJ1B5IHZlcnNpb24gZGV0ZWN0ZWQgOiB7fSIuZm9ybWF0KG1ham9yKSkNCiAgICAgICAgc3lzLmV4aXQoMSkNCg0KICAgIHByaW50KG1ham9yKQ0KDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgbWFpbigpDQo="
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
    "!PYTHONGAME!" !PYNOASSERT! "%detect_renpy_version%" "%WORKDIR%" > "%TEMP%\renpy_version.tmp"
    set /p renpyversion=<"%TEMP%\renpy_version.tmp"
    del "%TEMP%\renpy_version.tmp"
    if not defined RENPYVERSION (
        call :elog "%NOK%"
        call :elog .
        call :elog "    !renpyvers3.%LNG%!"
        call :elog "    !renpyvers4.%LNG%!. !UNACONT.%LNG%!"
        call :elog .
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        call :exitn 3
    ) else (
        call :elog "%OK%" "!renpyvers1.%LNG%! %YEL%!renpyversion!%RES%"
    )
)
echo del /f /q "%detect_renpy_version%" >> "%UNRENLOG%"
del /f /q "%detect_renpy_version%" %DEBUGREDIR%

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
if %RENPYVERSION% LEQ 7 (
    call :elog .
    call :elog .
    call :elog "!renpyvers5.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 3
)
endlocal & set "RENPYVERSION=%renpyversion%"
exit /b


:: elog  —  Enhanced echo with optional no-newline mode
:elog
setlocal EnableDelayedExpansion
if "%DEBUGLEVEL%" GEQ 1 (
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

if exist "%TEMP%\b64decode.py" (
    echo del /f /q "%TEMP%\b64decode.py" >> "%UNRENLOG%"
    del /f /q "%TEMP%\b64decode.py" %DEBUGREDIR%
)
if exist "%TEMP%\choiceEx.py" (
    echo del /f /q "%TEMP%\choiceEx.py" >> "%UNRENLOG%"
    del /f /q "%TEMP%\choiceEx.py" %DEBUGREDIR%
)

if "%DEBUGLEVEL%" GEQ 1 (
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

:: Detect RPA extension
set "rpaExt="
set "file_found="
for /R .\game %%f in (*.rpa) do (
    if exist "%%f" (
        set "file_found=1"
        set "rpaExt=rpa"
    )
    goto :fast_found_rpa
)
:fast_found_rpa
if defined file_found (
    echo.
    call :elog -n "%EMPTY%" "!extm8.%LNG%!..."
    call :elog "%OK%" "!extm23.%LNG%! %YEL%!rpaExt!%RES%"
    goto :found_ext
)

:: Create Python script to detect RPA extension
call :elog .
set "detect_rpa_ext=%WORKDIR%\detect_rpa_ext.py"
>"%detect_rpa_ext%.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIFdyaXR0ZW4gYnkgU00gYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCiMgVmVyc2lvbiAwLjQgLSAyMDI1LTEyLTI2DQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCmltcG9ydCBvcw0KaW1wb3J0IHN5cw0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIE5vcm1hbGl6ZSBpbnB1dCBwYXRoDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KZGVmIG5vcm1hbGl6ZV9wYXRoKGFyZyk6DQogICAgcCA9IGFyZy5zdHJpcCgpLnN0cmlwKCdcJyInKQ0KICAgIHJldHVybiBwDQoNCg0KaWYgbGVuKHN5cy5hcmd2KSA+IDE6DQogICAgcmF3ID0gc3lzLmFyZ3ZbMV0NCiAgICBnYW1lX2RpciA9IG5vcm1hbGl6ZV9wYXRoKHJhdykNCmVsc2U6DQogICAgZ2FtZV9kaXIgPSBvcy5nZXRjd2QoKQ0KDQpnYW1lX2RpciA9IG9zLnBhdGguYWJzcGF0aChnYW1lX2RpcikNCm9zLmNoZGlyKGdhbWVfZGlyKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIFRyeSB0byBsb2FkIFJlbidQeSBhcmNoaXZlIGhhbmRsZXJzIHNhZmVseQ0KIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0NCmRlZiB0cnlfcmVucHlfaGFuZGxlcnMoKToNCiAgICB0cnk6DQogICAgICAgIGltcG9ydCByZW5weS5vYmplY3QNCiAgICAgICAgaW1wb3J0IHJlbnB5LmxvYWRlcg0KDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGltcG9ydCByZW5weS5lcnJvcg0KICAgICAgICAgICAgaW1wb3J0IHJlbnB5LmNvbmZpZw0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgcGFzcw0KDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGFoID0gcmVucHkubG9hZGVyLmFyY2hpdmVfaGFuZGxlcnMNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHJldHVybiBOb25lDQoNCiAgICAgICAgaGFuZGxlcnMgPSBnZXRhdHRyKGFoLCAiaGFuZGxlcnMiLCBhaCkNCg0KICAgICAgICBleHRzID0gW10NCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgZm9yIGggaW4gaGFuZGxlcnM6DQogICAgICAgICAgICAgICAgaWYgaGFzYXR0cihoLCAiZ2V0X3N1cHBvcnRlZF9leHRlbnNpb25zIik6DQogICAgICAgICAgICAgICAgICAgIGV4dHMuZXh0ZW5kKGguZ2V0X3N1cHBvcnRlZF9leHRlbnNpb25zKCkpDQogICAgICAgICAgICAgICAgZWxpZiBoYXNhdHRyKGgsICJnZXRfc3VwcG9ydGVkX2V4dCIpOg0KICAgICAgICAgICAgICAgICAgICBleHRzLmV4dGVuZChoLmdldF9zdXBwb3J0ZWRfZXh0KCkpDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICByZXR1cm4gTm9uZQ0KDQogICAgICAgIGV4dHMgPSBzb3J0ZWQoc2V0KGUgZm9yIGUgaW4gZXh0cyBpZiBpc2luc3RhbmNlKGUsIChzdHIsIGJ5dGVzKSkpKQ0KICAgICAgICByZXR1cm4gZXh0cyBvciBOb25lDQoNCiAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICByZXR1cm4gTm9uZQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIERldGVjdCByZWFsIFJQQSBhcmNoaXZlcyBieSByZWFkaW5nIHRoZSBoZWFkZXINCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQpkZWYgaXNfcnBhX2ZpbGUocGF0aCk6DQogICAgdHJ5Og0KICAgICAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgIHNpZyA9IGYucmVhZCg4KQ0KICAgICAgICByZXR1cm4gc2lnLnN0YXJ0c3dpdGgoYiJSUEEtIikNCiAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICByZXR1cm4gRmFsc2UNCg0KDQpkZWYgc2Nhbl9wcmVzZW50X2FyY2hpdmVzKGJhc2VfZGlyKToNCiAgICBleHRzID0gc2V0KCkNCg0KICAgIGRlZiBzY2FuKGQpOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBmb3IgbmFtZSBpbiBvcy5saXN0ZGlyKGQpOg0KICAgICAgICAgICAgICAgIGZ1bGwgPSBvcy5wYXRoLmpvaW4oZCwgbmFtZSkNCiAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2ZpbGUoZnVsbCk6DQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgaWYgb3MucGF0aC5zcGxpdGV4dChuYW1lKVsxXS5sb3dlcigpID09ICcub3JnJzoNCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICBpZiBpc19ycGFfZmlsZShmdWxsKToNCiAgICAgICAgICAgICAgICAgICAgXywgZXh0ID0gb3MucGF0aC5zcGxpdGV4dChuYW1lKQ0KICAgICAgICAgICAgICAgICAgICBpZiBleHQ6DQogICAgICAgICAgICAgICAgICAgICAgICBleHRzLmFkZChleHQubG93ZXIoKSkNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHBhc3MNCg0KICAgIHNjYW4oYmFzZV9kaXIpDQoNCiAgICBnYW1lX3N1YiA9IG9zLnBhdGguam9pbihiYXNlX2RpciwgImdhbWUiKQ0KICAgIGlmIG9zLnBhdGguaXNkaXIoZ2FtZV9zdWIpOg0KICAgICAgICBzY2FuKGdhbWVfc3ViKQ0KDQogICAgcmV0dXJuIHNvcnRlZChleHRzKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIEh5YnJpZCBkZXRlY3Rpb24gc3RyYXRlZ3kNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQpkZWYgZGV0ZWN0X2FyY2hpdmVfZXh0ZW5zaW9ucyhiYXNlX2Rpcik6DQogICAgZXh0cyA9IHRyeV9yZW5weV9oYW5kbGVycygpDQogICAgaWYgZXh0czoNCiAgICAgICAgcmV0dXJuIGV4dHMNCg0KICAgIGV4dHMgPSBzY2FuX3ByZXNlbnRfYXJjaGl2ZXMoYmFzZV9kaXIpDQogICAgaWYgZXh0czoNCiAgICAgICAgcmV0dXJuIGV4dHMNCg0KICAgIHJldHVybiBbIi5ycGEiXQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIE1haW4gZW50cnkgcG9pbnQNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQpkZWYgbWFpbigpOg0KICAgIGV4dHMgPSBkZXRlY3RfYXJjaGl2ZV9leHRlbnNpb25zKGdhbWVfZGlyKQ0KDQogICAgdHJ5Og0KICAgICAgICBvdXQgPSBzeXMuc3Rkb3V0DQogICAgICAgIGlmIGhhc2F0dHIob3V0LCAiYnVmZmVyIik6DQogICAgICAgICAgICBvdXQuYnVmZmVyLndyaXRlKChyZXByKGV4dHMpICsgIlxuIikuZW5jb2RlKCJ1dGYtOCIsICJyZXBsYWNlIikpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBwcmludChyZXByKGV4dHMpKQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIHByaW50KGV4dHMpDQoNCiAgICBzeXMuZXhpdCgwIGlmIGV4dHMgZWxzZSAxKQ0KDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgbWFpbigp"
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
"!PYTHONGAME!" !PYNOASSERT! "%detect_rpa_ext%" "%WORKDIR%" > "%TEMP%\extlist.tmp"
set /p EXTLINE=<"%TEMP%\extlist.tmp"
del /f /q "%TEMP%\extlist.tmp" %DEBUGREDIR%
del /f /q "%detect_rpa_ext%" %DEBUGREDIR%

:: Clean the line to remove snags, dot and hooks.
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
:: Search first with known extensions
set "file_found="
for %%e in (!rpaExt!) do (
    for /R .\game %%f in (*.%%e) do (
        if exist "%%f" (
            set "file_found=1"
            set "rpaExt=%%e"
            if /I not "!rpaExt!" == "rpa" (
                call :elog "%OK%" "!extm10.%LNG%! %YEL%!rpaExt!%RES%"
            ) else (
                call :elog "%OK%" "!extm23.%LNG%! %YEL%!rpaExt!%RES%"
            )
        )
        goto :found_ext
    )
)

:: If no RPA found
if not defined file_found (
    call :elog "%SKIP%" "%YEL%!extm11.%LNG%!%RES%"
    timeout /T 2 >nul
    call :elog .
    goto :rpa_cleanup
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
:: rpatool2 by JoeLurmel v0.1 for Ren'Py <= 7
set "rpatool=%WORKDIR%\rpatool.py"
set "altrpatool=%WORKDIR%\altrpatool.py"
set "detect_archive="
if "%OPTION%" == "7" (
    call :ensure_altrpatool
    if not exist "%altrpatool%" goto :rpa_cleanup
    goto :rpatool_ready
)
if "%RPATOOL_NEW%" == "n" (
    if "%OPTION%" == "1" (
        >"%rpatool%.b64" (
            <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCg0KaW1wb3J0IHN5cw0KaW1wb3J0IG9zDQppbXBvcnQgemxpYg0KaW1wb3J0IHBpY2tsZQ0KaW1wb3J0IGVycm5vDQppbXBvcnQgdGhyZWFkaW5nDQpmcm9tIGNvbGxlY3Rpb25zIGltcG9ydCBkZXF1ZQ0KDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDM6DQogICAgZGVmIF91bmljb2RlKHRleHQpOg0KICAgICAgICByZXR1cm4gdGV4dA0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0DQoNCiAgICBkZWYgX3VubWFuZ2xlKGRhdGEpOg0KICAgICAgICBpZiB0eXBlKGRhdGEpID09IGJ5dGVzOg0KICAgICAgICAgICAgcmV0dXJuIGRhdGENCiAgICAgICAgcmV0dXJuIGRhdGEuZW5jb2RlKCdsYXRpbjEnKQ0KDQogICAgZGVmIF91bnBpY2tsZShkYXRhKToNCiAgICAgICAgIyBTcGVjaWZ5IGxhdGluMSBlbmNvZGluZyB0byBwcmV2ZW50IHJhdyBieXRlIHZhbHVlcyBmcm9tIGNhdXNpbmcgYW4gQVNDSUkgZGVjb2RlIGVycm9yLg0KICAgICAgICByZXR1cm4gcGlja2xlLmxvYWRzKGRhdGEsIGVuY29kaW5nPSdsYXRpbjEnKQ0KZWxpZiBzeXMudmVyc2lvbl9pbmZvWzBdID09IDI6DQogICAgZGVmIF91bmljb2RlKHRleHQpOg0KICAgICAgICBpZiBpc2luc3RhbmNlKHRleHQsIHVuaWNvZGUpOg0KICAgICAgICAgICAgcmV0dXJuIHRleHQNCiAgICAgICAgcmV0dXJuIHRleHQuZGVjb2RlKCd1dGYtOCcpDQoNCiAgICBkZWYgX3ByaW50YWJsZSh0ZXh0KToNCiAgICAgICAgcmV0dXJuIHRleHQuZW5jb2RlKCd1dGYtOCcpDQoNCiAgICBkZWYgX3VubWFuZ2xlKGRhdGEpOg0KICAgICAgICByZXR1cm4gZGF0YQ0KDQogICAgZGVmIF91bnBpY2tsZShkYXRhKToNCiAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhkYXRhKQ0KDQpjbGFzcyBSZW5QeUFyY2hpdmU6DQogICAgZmlsZSA9IE5vbmUNCiAgICBoYW5kbGUgPSBOb25lDQoNCiAgICBmaWxlcyA9IHt9DQogICAgaW5kZXhlcyA9IHt9DQoNCiAgICB2ZXJzaW9uID0gTm9uZQ0KICAgIHBhZGxlbmd0aCA9IDANCiAgICBrZXkgPSBOb25lDQogICAgdmVyYm9zZSA9IEZhbHNlDQoNCiAgICBSUEEyX01BR0lDID0gJ1JQQS0yLjAgJw0KICAgIFJQQTNfTUFHSUMgPSAnUlBBLTMuMCAnDQogICAgUlBBM18yX01BR0lDID0gJ1JQQS0zLjIgJw0KDQogICAgIyBGb3IgYmFja3dhcmQgY29tcGF0aWJpbGl0eSwgb3RoZXJ3aXNlIFB5dGhvbjMtcGFja2VkIGFyY2hpdmVzIHdvbid0IGJlIHJlYWQgYnkgUHl0aG9uMg0KICAgIFBJQ0tMRV9QUk9UT0NPTCA9IDINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlID0gTm9uZSwgdmVyc2lvbiA9IDMsIHBhZGxlbmd0aCA9IDAsIGtleSA9IDB4REVBREJFRUYsIHZlcmJvc2UgPSBGYWxzZSk6DQogICAgICAgIHNlbGYucGFkbGVuZ3RoID0gcGFkbGVuZ3RoDQogICAgICAgIHNlbGYua2V5ID0ga2V5DQogICAgICAgIHNlbGYudmVyYm9zZSA9IHZlcmJvc2UNCg0KICAgICAgICBpZiBmaWxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5sb2FkKGZpbGUpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBzZWxmLnZlcnNpb24gPSB2ZXJzaW9uDQoNCiAgICBkZWYgX19kZWxfXyhzZWxmKToNCiAgICAgICAgaWYgc2VsZi5oYW5kbGUgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBzZWxmLmhhbmRsZS5jbG9zZSgpDQoNCiAgICAjIERldGVybWluZSBhcmNoaXZlIHZlcnNpb24uDQogICAgZGVmIGdldF92ZXJzaW9uKHNlbGYpOg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIG1hZ2ljID0gc2VsZi5oYW5kbGUucmVhZGxpbmUoMjU2KS5kZWNvZGUoJ3V0Zi04JywgJ3JlcGxhY2UnKQ0KDQogICAgICAgIGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SUEEzXzJfTUFHSUMpOg0KICAgICAgICAgICAgcmV0dXJuIDMuMg0KICAgICAgICBlbGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SUEEzX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzDQogICAgICAgIGVsaWYgbWFnaWMuc3RhcnRzd2l0aChzZWxmLlJQQTJfTUFHSUMpOg0KICAgICAgICAgICAgcmV0dXJuIDINCiAgICAgICAgZWxpZiBzZWxmLmZpbGUuZW5kc3dpdGgoJy5ycGknKToNCiAgICAgICAgICAgIHJldHVybiAxDQoNCiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigndGhlIGdpdmVuIGZpbGUgaXMgbm90IGEgdmFsaWQgUmVuXCdQeSBhcmNoaXZlLCBvciBhbiB1bnN1cHBvcnRlZCB2ZXJzaW9uJykNCg0KICAgICMgRXh0cmFjdCBmaWxlIGluZGV4ZXMgZnJvbSBvcGVuZWQgYXJjaGl2ZS4NCiAgICBkZWYgZXh0cmFjdF9pbmRleGVzKHNlbGYpOg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIGluZGV4ZXMgPSBOb25lDQoNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFsyLCAzLCAzLjJdOg0KICAgICAgICAgICAgIyBGZXRjaCBtZXRhZGF0YS4NCiAgICAgICAgICAgIG1ldGFkYXRhID0gc2VsZi5oYW5kbGUucmVhZGxpbmUoKQ0KICAgICAgICAgICAgdmFscyA9IG1ldGFkYXRhLnNwbGl0KCkNCiAgICAgICAgICAgIG9mZnNldCA9IGludCh2YWxzWzFdLCAxNikNCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1syOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KICAgICAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMy4yOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1szOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KDQogICAgICAgICAgICAjIExvYWQgaW4gaW5kZXhlcy4NCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgY29udGVudHMgPSB6bGliLmRlY29tcHJlc3Moc2VsZi5oYW5kbGUucmVhZCgpKQ0KICAgICAgICAgICAgaW5kZXhlcyA9IF91bnBpY2tsZShjb250ZW50cykNCg0KICAgICAgICAgICAgIyBEZW9iZnVzY2F0ZSBpbmRleGVzLg0KICAgICAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFszLCAzLjJdOg0KICAgICAgICAgICAgICAgIG9iZnVzY2F0ZWRfaW5kZXhlcyA9IGluZGV4ZXMNCiAgICAgICAgICAgICAgICBpbmRleGVzID0ge30NCiAgICAgICAgICAgICAgICBmb3IgaSBpbiBvYmZ1c2NhdGVkX2luZGV4ZXMua2V5cygpOg0KICAgICAgICAgICAgICAgICAgICBpZiBsZW4ob2JmdXNjYXRlZF9pbmRleGVzW2ldWzBdKSA9PSAyOg0KICAgICAgICAgICAgICAgICAgICAgICAgaW5kZXhlc1tpXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW5ndGggXiBzZWxmLmtleSkgZm9yIG9mZnNldCwgbGVuZ3RoIGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgICAgICBpbmRleGVzW2ldID0gWyAob2Zmc2V0IF4gc2VsZi5rZXksIGxlbmd0aCBeIHNlbGYua2V5LCBwcmVmaXgpIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4IGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBpbmRleGVzID0gcGlja2xlLmxvYWRzKHpsaWIuZGVjb21wcmVzcyhzZWxmLmhhbmRsZS5yZWFkKCkpKQ0KDQogICAgICAgIHJldHVybiBpbmRleGVzDQoNCiAgICAjIEdlbmVyYXRlIHBzZXVkb3JhbmRvbSBwYWRkaW5nIChmb3Igd2hhdGV2ZXIgcmVhc29uKS4NCiAgICBkZWYgZ2VuZXJhdGVfcGFkZGluZyhzZWxmKToNCiAgICAgICAgaW1wb3J0IHJhbmRvbQ0KICAgICAgICBsZW5ndGggPSByYW5kb20ucmFuZGludCgxLCBzZWxmLnBhZGxlbmd0aCkNCg0KICAgICAgICBwYWRkaW5nID0gJycNCiAgICAgICAgd2hpbGUgbGVuZ3RoID4gMDoNCiAgICAgICAgICAgIHBhZGRpbmcgKz0gY2hyKHJhbmRvbS5yYW5kaW50KDEsIDI1NSkpDQogICAgICAgICAgICBsZW5ndGggLT0gMQ0KDQogICAgICAgIHJldHVybiBwYWRkaW5nDQoNCiAgICAjIENvbnZlcnRzIGEgZmlsZW5hbWUgdG8gYXJjaGl2ZSBmb3JtYXQuDQogICAgZGVmIGNvbnZlcnRfZmlsZW5hbWUoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICAoZHJpdmUsIGZpbGVuYW1lKSA9IG9zLnBhdGguc3BsaXRkcml2ZShvcy5wYXRoLm5vcm1wYXRoKGZpbGVuYW1lKS5yZXBsYWNlKG9zLnNlcCwgJy8nKSkNCiAgICAgICAgcmV0dXJuIGZpbGVuYW1lDQoNCiAgICAjIERlYnVnICh2ZXJib3NlKSBtZXNzYWdlcy4NCiAgICBkZWYgdmVyYm9zZV9wcmludChzZWxmLCBtZXNzYWdlKToNCiAgICAgICAgaWYgc2VsZi52ZXJib3NlOg0KICAgICAgICAgICAgcHJpbnQobWVzc2FnZSkNCg0KDQogICAgIyBMaXN0IGZpbGVzIGluIGFyY2hpdmUgYW5kIGN1cnJlbnQgaW50ZXJuYWwgc3RvcmFnZS4NCiAgICBkZWYgbGlzdChzZWxmKToNCiAgICAgICAgcmV0dXJuIGxpc3Qoc2VsZi5pbmRleGVzLmtleXMoKSkgKyBsaXN0KHNlbGYuZmlsZXMua2V5cygpKQ0KDQogICAgIyBDaGVjayBpZiBhIGZpbGUgZXhpc3RzIGluIHRoZSBhcmNoaXZlLg0KICAgIGRlZiBoYXNfZmlsZShzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gX3VuaWNvZGUoZmlsZW5hbWUpDQogICAgICAgIHJldHVybiBmaWxlbmFtZSBpbiBzZWxmLmluZGV4ZXMua2V5cygpIG9yIGZpbGVuYW1lIGluIHNlbGYuZmlsZXMua2V5cygpDQoNCiAgICAjIFJlYWQgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4NCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gc2VsZi5jb252ZXJ0X2ZpbGVuYW1lKF91bmljb2RlKGZpbGVuYW1lKSkNCg0KICAgICAgICAjIENoZWNrIGlmIHRoZSBmaWxlIGV4aXN0cyBpbiBvdXIgaW5kZXhlcy4NCiAgICAgICAgaWYgZmlsZW5hbWUgbm90IGluIHNlbGYuZmlsZXMgYW5kIGZpbGVuYW1lIG5vdCBpbiBzZWxmLmluZGV4ZXM6DQogICAgICAgICAgICByYWlzZSBJT0Vycm9yKGVycm5vLkVOT0VOVCwgJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhlIGdpdmVuIFJlblwnUHkgYXJjaGl2ZScuZm9ybWF0KA0KICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICAgICAjIElmIGl0J3MgaW4gb3VyIG9wZW5lZCBhcmNoaXZlIGluZGV4LCBhbmQgb3VyIGFyY2hpdmUgaGFuZGxlIGlzbid0IHZhbGlkLCBzb21ldGhpbmcgaXMgb2J2aW91c2x5IHdyb25nLg0KICAgICAgICBpZiBmaWxlbmFtZSBub3QgaW4gc2VsZi5maWxlcyBhbmQgZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzIGFuZCBzZWxmLmhhbmRsZSBpcyBOb25lOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoZSBnaXZlbiBSZW5cJ1B5IGFyY2hpdmUnLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgIyBDaGVjayBvdXIgc2ltcGxpZmllZCBpbnRlcm5hbCBpbmRleGVzIGZpcnN0LCBpbiBjYXNlIHNvbWVvbmUgd2FudHMgdG8gcmVhZCBhIGZpbGUgdGhleSBhZGRlZCBiZWZvcmUgd2l0aG91dCBzYXZpbmcsIGZvciBzb21lIHVuaG9seSByZWFzb24uDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXM6DQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBpbnRlcm5hbCBzdG9yYWdlLi4uJy5mb3JtYXQoX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KICAgICAgICAgICAgcmV0dXJuIHNlbGYuZmlsZXNbZmlsZW5hbWVdDQogICAgICAgICMgV2UgbmVlZCB0byByZWFkIHRoZSBmaWxlIGZyb20gb3VyIG9wZW4gYXJjaGl2ZS4NCiAgICAg"
            <nul set /p="ICAgZWxzZToNCiAgICAgICAgICAgICMgUmVhZCBvZmZzZXQgYW5kIGxlbmd0aCwgc2VlayB0byB0aGUgb2Zmc2V0IGFuZCByZWFkIHRoZSBmaWxlIGNvbnRlbnRzLg0KICAgICAgICAgICAgaWYgbGVuKHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0pID09IDM6DQogICAgICAgICAgICAgICAgKG9mZnNldCwgbGVuZ3RoLCBwcmVmaXgpID0gc2VsZi5pbmRleGVzW2ZpbGVuYW1lXVswXQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICAob2Zmc2V0LCBsZW5ndGgpID0gc2VsZi5pbmRleGVzW2ZpbGVuYW1lXVswXQ0KICAgICAgICAgICAgICAgIHByZWZpeCA9ICcnDQoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVhZGluZyBmaWxlIHswfSBmcm9tIGRhdGEgZmlsZSB7MX0uLi4gKG9mZnNldCA9IHsyfSwgbGVuZ3RoID0gezN9IGJ5dGVzKScuZm9ybWF0KA0KICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpLCBzZWxmLmZpbGUsIG9mZnNldCwgbGVuZ3RoKSkNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgcmV0dXJuIF91bm1hbmdsZShwcmVmaXgpICsgc2VsZi5oYW5kbGUucmVhZChsZW5ndGggLSBsZW4ocHJlZml4KSkNCg0KICAgICMgTW9kaWZ5IGEgZmlsZSBpbiBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGNoYW5nZShzZWxmLCBmaWxlbmFtZSwgY29udGVudHMpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KDQogICAgICAgICMgT3VyICdjaGFuZ2UnIGlzIGJhc2ljYWxseSByZW1vdmluZyB0aGUgZmlsZSBmcm9tIG91ciBpbmRleGVzIGZpcnN0LCBhbmQgdGhlbiByZS1hZGRpbmcgaXQuDQogICAgICAgIHNlbGYucmVtb3ZlKGZpbGVuYW1lKQ0KICAgICAgICBzZWxmLmFkZChmaWxlbmFtZSwgY29udGVudHMpDQoNCiAgICAjIEFkZCBhIGZpbGUgdG8gdGhlIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGFkZChzZWxmLCBmaWxlbmFtZSwgY29udGVudHMpOg0KICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShfdW5pY29kZShmaWxlbmFtZSkpDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXMgb3IgZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignZmlsZSB7MH0gYWxyZWFkeSBleGlzdHMgaW4gYXJjaGl2ZScuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ0FkZGluZyBmaWxlIHswfSB0byBhcmNoaXZlLi4uIChsZW5ndGggPSB7MX0gYnl0ZXMpJy5mb3JtYXQoDQogICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgbGVuKGNvbnRlbnRzKSkpDQogICAgICAgIHNlbGYuZmlsZXNbZmlsZW5hbWVdID0gY29udGVudHMNCg0KICAgICMgUmVtb3ZlIGEgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4NCiAgICBkZWYgcmVtb3ZlKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCiAgICAgICAgaWYgZmlsZW5hbWUgaW4gc2VsZi5maWxlczoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVtb3ZpbmcgZmlsZSB7MH0gZnJvbSBpbnRlcm5hbCBzdG9yYWdlLi4uJy5mb3JtYXQoX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KICAgICAgICAgICAgZGVsIHNlbGYuZmlsZXNbZmlsZW5hbWVdDQogICAgICAgIGVsaWYgZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZW1vdmluZyBmaWxlIHswfSBmcm9tIGFyY2hpdmUgaW5kZXhlcy4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIGRlbCBzZWxmLmluZGV4ZXNbZmlsZW5hbWVdDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByYWlzZSBJT0Vycm9yKGVycm5vLkVOT0VOVCwgJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhpcyBhcmNoaXZlJy5mb3JtYXQoX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KDQogICAgIyBMb2FkIGFyY2hpdmUuDQogICAgZGVmIGxvYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KDQogICAgICAgIGlmIHNlbGYuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KICAgICAgICBzZWxmLmZpbGUgPSBmaWxlbmFtZQ0KICAgICAgICBzZWxmLmZpbGVzID0ge30NCiAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgJ3JiJykNCiAgICAgICAgc2VsZi52ZXJzaW9uID0gc2VsZi5nZXRfdmVyc2lvbigpDQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHNlbGYuZXh0cmFjdF9pbmRleGVzKCkNCg0KICAgICMgU2F2ZSBjdXJyZW50IHN0YXRlIGludG8gYSBuZXcgZmlsZSwgbWVyZ2luZyBhcmNoaXZlIGFuZCBpbnRlcm5hbCBzdG9yYWdlLCByZWJ1aWxkaW5nIGluZGV4ZXMsIGFuZCBvcHRpb25hbGx5IHNhdmluZyBpbiBhbm90aGVyIGZvcm1hdCB2ZXJzaW9uLg0KICAgIGRlZiBzYXZlKHNlbGYsIGZpbGVuYW1lID0gTm9uZSk6DQogICAgICAgIGltcG9ydCBjb2RlY3MNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICBpZiBmaWxlbmFtZSBpcyBOb25lOg0KICAgICAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmZpbGUNCiAgICAgICAgaWYgZmlsZW5hbWUgaXMgTm9uZToNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ25vIHRhcmdldCBmaWxlIGZvdW5kIGZvciBzYXZpbmcgYXJjaGl2ZScpDQogICAgICAgIGlmIHNlbGYudmVyc2lvbiAhPSAyIGFuZCBzZWxmLnZlcnNpb24gIT0gMzoNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ3NhdmluZyBpcyBvbmx5IHN1cHBvcnRlZCBmb3IgdmVyc2lvbiAyIGFuZCAzIGFyY2hpdmVzJykNCg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYnVpbGRpbmcgYXJjaGl2ZSBpbmRleC4uLicpDQogICAgICAgICMgRmlsbCBvdXIgb3duIGZpbGVzIHN0cnVjdHVyZSB3aXRoIHRoZSBmaWxlcyBhZGRlZCBvciBjaGFuZ2VkIGluIHRoaXMgc2Vzc2lvbi4NCiAgICAgICAgZmlsZXMgPSBzZWxmLmZpbGVzDQogICAgICAgICMgRmlyc3QsIHJlYWQgZmlsZXMgZnJvbSB0aGUgY3VycmVudCBhcmNoaXZlIGludG8gb3VyIGZpbGVzIHN0cnVjdHVyZS4NCiAgICAgICAgZm9yIGZpbGUgaW4gbGlzdChzZWxmLmluZGV4ZXMua2V5cygpKToNCiAgICAgICAgICAgIGNvbnRlbnQgPSBzZWxmLnJlYWQoZmlsZSkNCiAgICAgICAgICAgICMgUmVtb3ZlIGZyb20gaW5kZXhlcyBhcnJheSBvbmNlIHJlYWQsIGFkZCB0byBvdXIgb3duIGFycmF5Lg0KICAgICAgICAgICAgZGVsIHNlbGYuaW5kZXhlc1tmaWxlXQ0KICAgICAgICAgICAgZmlsZXNbZmlsZV0gPSBjb250ZW50DQoNCiAgICAgICAgIyBQcmVkaWN0IGhlYWRlciBsZW5ndGgsIHdlJ2xsIHdyaXRlIHRoYXQgb25lIGxhc3QuDQogICAgICAgIG9mZnNldCA9IDANCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uID09IDM6DQogICAgICAgICAgICBvZmZzZXQgPSAzNA0KICAgICAgICBlbGlmIHNlbGYudmVyc2lvbiA9PSAyOg0KICAgICAgICAgICAgb2Zmc2V0ID0gMjUNCiAgICAgICAgYXJjaGl2ZSA9IG9wZW4oZmlsZW5hbWUsICd3YicpDQogICAgICAgIGFyY2hpdmUuc2VlayhvZmZzZXQpDQoNCiAgICAgICAgIyBCdWlsZCBvdXIgb3duIGluZGV4ZXMgd2hpbGUgd3JpdGluZyBmaWxlcyB0byB0aGUgYXJjaGl2ZS4NCiAgICAgICAgaW5kZXhlcyA9IHt9DQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnV3JpdGluZyBmaWxlcyB0byBhcmNoaXZlIGZpbGUuLi4nKQ0KICAgICAgICBmb3IgZmlsZSwgY29udGVudCBpbiBmaWxlcy5pdGVtcygpOg0KICAgICAgICAgICAgIyBHZW5lcmF0ZSByYW5kb20gcGFkZGluZywgZm9yIHdoYXRldmVyIHJlYXNvbi4NCiAgICAgICAgICAgIGlmIHNlbGYucGFkbGVuZ3RoID4gMDoNCiAgICAgICAgICAgICAgICBwYWRkaW5nID0gc2VsZi5nZW5lcmF0ZV9wYWRkaW5nKCkNCiAgICAgICAgICAgICAgICBhcmNoaXZlLndyaXRlKHBhZGRpbmcpDQogICAgICAgICAgICAgICAgb2Zmc2V0ICs9IGxlbihwYWRkaW5nKQ0KDQogICAgICAgICAgICBhcmNoaXZlLndyaXRlKGNvbnRlbnQpDQogICAgICAgICAgICAjIFVwZGF0ZSBpbmRleC4NCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgICAgIGluZGV4ZXNbZmlsZV0gPSBbIChvZmZzZXQgXiBzZWxmLmtleSwgbGVuKGNvbnRlbnQpIF4gc2VsZi5rZXkpIF0NCiAgICAgICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDI6DQogICAgICAgICAgICAgICAgaW5kZXhlc1tmaWxlXSA9IFsgKG9mZnNldCwgbGVuKGNvbnRlbnQpKSBdDQogICAgICAgICAgICBvZmZzZXQgKz0gbGVuKGNvbnRlbnQpDQoNCiAgICAgICAgIyBXcml0ZSB0aGUgaW5kZXhlcy4NCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdXcml0aW5nIGFyY2hpdmUgaW5kZXggdG8gYXJjaGl2ZSBmaWxlLi4uJykNCiAgICAgICAgYXJjaGl2ZS53cml0ZShjb2RlY3MuZW5jb2RlKHBpY2tsZS5kdW1wcyhpbmRleGVzLCBzZWxmLlBJQ0tMRV9QUk9UT0NPTCksICd6bGliJykpDQogICAgICAgICMgTm93IHdyaXRlIHRoZSBoZWFkZXIuDQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnV3JpdGluZyBoZWFkZXIgdG8gYXJjaGl2ZSBmaWxlLi4uICh2ZXJzaW9uID0gUlBBdnswfSknLmZvcm1hdChzZWxmLnZlcnNpb24pKQ0KICAgICAgICBhcmNoaXZlLnNlZWsoMCkNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uID09IDM6DQogICAgICAgICAgICBhcmNoaXZlLndyaXRlKGNvZGVjcy5lbmNvZGUoJ3t9ezowMTZ4fSB7OjA4eH1cbicuZm9ybWF0KHNlbGYuUlBBM19NQUdJQywgb2Zmc2V0LCBzZWxmLmtleSkpKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgYXJjaGl2ZS53cml0ZShjb2RlY3MuZW5jb2RlKCd7fXs6MDE2eH1cbicuZm9ybWF0KHNlbGYuUlBBMl9NQUdJQywgb2Zmc2V0KSkpDQogICAgICAgICMgV2UncmUgZG9uZSwgY2xvc2UgaXQuDQogICAgICAgIGFyY2hpdmUuY2xvc2UoKQ0KDQogICAgICAgICMgUmVsb2FkIHRoZSBmaWxlIGluIG91ciBpbm5lciBkYXRhYmFzZS4NCiAgICAgICAgc2VsZi5sb2FkKGZpbGVuYW1lKQ0KDQogICAgZGVmIGV4dHJhY3RfZmFzdChzZWxmLCBvdXRwdXQsIGZpbGVzPU5vbmUpOg0KICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihvdXRwdXQpOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKG91dHB1dCkNCiAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKG91dHB1dCk6DQogICAgICAgICAgICAgICAgICAgIHJhaXNlDQoNCiAgICAgICAgaWYgZmlsZXM6DQogICAgICAgICAgICBmb3IgZmlsZW5hbWUgaW4gZmlsZXM6DQogICAgICAgICAgICAgICAgaWYgZmlsZW5hbWUuZmluZCgnPScpICE9IC0xOg0KICAgICAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQ0KICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgIG91dGZpbGUgPSBmaWxlbmFtZQ0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgY29udGVudHMgPSBzZWxmLnJlYWQoZmlsZW5hbWUpDQogICAgICAgICAgICAgICAgICAgIG91dF9wYXRoID0gb3MucGF0aC5qb2luKG91dHB1dCwgb3V0ZmlsZSkNCiAgICAgICAgICAgICAgICAgICAgb3V0X2RpciA9IG9zLnBhdGguZGlybmFtZShvdXRfcGF0aCkNCiAgICAgICAgICAgICAgICAgICAgaWYgb3V0X2RpciBhbmQgbm90IG9zLnBhdGguaXNkaXIob3V0X2Rpcik6DQogICAgICAgICAgICAgICAgICAgICAgICBvcy5tYWtlZGly"
            <nul set /p="cyhvdXRfZGlyKQ0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIGZpbGU6DQogICAgICAgICAgICAgICAgICAgICAgICBmaWxlLndyaXRlKGNvbnRlbnRzKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICByZXR1cm4NCg0KICAgICAgICBpdGVtcyA9IFtdDQogICAgICAgIGRpcnMgPSBzZXQoKQ0KICAgICAgICBmb3IgZmlsZW5hbWUsIGVudHJpZXMgaW4gc2VsZi5pbmRleGVzLml0ZW1zKCk6DQogICAgICAgICAgICBvdXRfcGF0aCA9IG9zLnBhdGguam9pbihvdXRwdXQsIGZpbGVuYW1lKQ0KICAgICAgICAgICAgZGlycy5hZGQob3MucGF0aC5kaXJuYW1lKG91dF9wYXRoKSkNCiAgICAgICAgICAgIGVudHJ5ID0gZW50cmllc1swXQ0KICAgICAgICAgICAgaWYgbGVuKGVudHJ5KSA9PSAzOg0KICAgICAgICAgICAgICAgIG9mZnNldCwgbGVuZ3RoLCBwcmVmaXggPSBlbnRyeQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvZmZzZXQsIGxlbmd0aCA9IGVudHJ5DQogICAgICAgICAgICAgICAgcHJlZml4ID0gYicnDQogICAgICAgICAgICBpdGVtcy5hcHBlbmQoKG9mZnNldCwgbGVuZ3RoLCBwcmVmaXgsIG91dF9wYXRoLCBmaWxlbmFtZSkpDQoNCiAgICAgICAgZm9yIGQgaW4gc29ydGVkKGRpcnMpOg0KICAgICAgICAgICAgaWYgZCBhbmQgbm90IG9zLnBhdGguaXNkaXIoZCk6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBvcy5tYWtlZGlycyhkKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihkKToNCiAgICAgICAgICAgICAgICAgICAgICAgIHJhaXNlDQoNCiAgICAgICAgaXRlbXMuc29ydChrZXk9bGFtYmRhIHg6IHhbMF0pDQogICAgICAgIGggPSBzZWxmLmhhbmRsZQ0KDQogICAgICAgIGlmIGxlbihpdGVtcykgPD0gNDoNCiAgICAgICAgICAgIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUgaW4gaXRlbXM6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBoLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgICAgICAgICBwZnggPSBfdW5tYW5nbGUocHJlZml4KSBpZiBwcmVmaXggZWxzZSBiJycNCiAgICAgICAgICAgICAgICAgICAgZGF0YSA9IHBmeCArIGgucmVhZChsZW5ndGggLSBsZW4ocGZ4KSkNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKG91dF9wYXRoLCAnd2InKSBhcyB3ZjoNCiAgICAgICAgICAgICAgICAgICAgICAgIHdmLndyaXRlKGRhdGEpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHJldHVybg0KDQogICAgICAgIHEgPSBkZXF1ZSgpDQogICAgICAgIGNvbmQgPSB0aHJlYWRpbmcuQ29uZGl0aW9uKCkNCiAgICAgICAgc3RhdGUgPSBbRmFsc2UsIDBdDQogICAgICAgIE1BWF9JVEVNUyA9IDMyDQogICAgICAgIE1BWF9CWVRFUyA9IDY3MTA4ODY0DQoNCiAgICAgICAgZGVmIHdyaXRlcigpOg0KICAgICAgICAgICAgd2hpbGUgVHJ1ZToNCiAgICAgICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgICAgIHdoaWxlIG5vdCBxIGFuZCBub3Qgc3RhdGVbMF06DQogICAgICAgICAgICAgICAgICAgICAgICBjb25kLndhaXQoKQ0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgcToNCiAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybg0KICAgICAgICAgICAgICAgICAgICBvdXRfcGF0aCwgZGF0YSwgZmlsZW5hbWUgPSBxLnBvcGxlZnQoKQ0KICAgICAgICAgICAgICAgICAgICBzdGF0ZVsxXSAtPSBsZW4oZGF0YSkNCiAgICAgICAgICAgICAgICAgICAgY29uZC5ub3RpZnkoKQ0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKG91dF9wYXRoLCAnd2InKSBhcyB3ZjoNCiAgICAgICAgICAgICAgICAgICAgICAgIHdmLndyaXRlKGRhdGEpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCg0KICAgICAgICB0aHJlYWRzID0gW3RocmVhZGluZy5UaHJlYWQodGFyZ2V0PXdyaXRlcikgZm9yIF8gaW4gcmFuZ2UoNildDQogICAgICAgIGZvciB0IGluIHRocmVhZHM6DQogICAgICAgICAgICB0LnN0YXJ0KCkNCg0KICAgICAgICBmb3Igb2Zmc2V0LCBsZW5ndGgsIHByZWZpeCwgb3V0X3BhdGgsIGZpbGVuYW1lIGluIGl0ZW1zOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGlmIHNlbGYudmVyYm9zZToNCiAgICAgICAgICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZWFkaW5nIGZpbGUgezB9IGZyb20gZGF0YSBmaWxlIHsxfS4uLiAob2Zmc2V0ID0gezJ9LCBsZW5ndGggPSB7M30gYnl0ZXMpJy5mb3JtYXQoDQogICAgICAgICAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgc2VsZi5maWxlLCBvZmZzZXQsIGxlbmd0aCkpDQogICAgICAgICAgICAgICAgaC5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgICAgICBwZnggPSBfdW5tYW5nbGUocHJlZml4KSBpZiBwcmVmaXggZWxzZSBiJycNCiAgICAgICAgICAgICAgICBkYXRhID0gcGZ4ICsgaC5yZWFkKGxlbmd0aCAtIGxlbihwZngpKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICBkbGVuID0gbGVuKGRhdGEpDQogICAgICAgICAgICB3aXRoIGNvbmQ6DQogICAgICAgICAgICAgICAgd2hpbGUgbGVuKHEpID49IE1BWF9JVEVNUyBvciAocSBhbmQgc3RhdGVbMV0gPj0gTUFYX0JZVEVTKToNCiAgICAgICAgICAgICAgICAgICAgY29uZC53YWl0KCkNCiAgICAgICAgICAgICAgICBxLmFwcGVuZCgob3V0X3BhdGgsIGRhdGEsIGZpbGVuYW1lKSkNCiAgICAgICAgICAgICAgICBzdGF0ZVsxXSArPSBkbGVuDQogICAgICAgICAgICAgICAgY29uZC5ub3RpZnkoKQ0KDQogICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgIHN0YXRlWzBdID0gVHJ1ZQ0KICAgICAgICAgICAgY29uZC5ub3RpZnlfYWxsKCkNCiAgICAgICAgZm9yIHQgaW4gdGhyZWFkczoNCiAgICAgICAgICAgIHQuam9pbigpDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgaWYgbGVuKHN5cy5hcmd2KSA9PSA1IGFuZCBzeXMuYXJndlsxXSA9PSAnLW8nIGFuZCBzeXMuYXJndlszXSA9PSAnLXgnOg0KICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShzeXMuYXJndlsyXSkNCiAgICAgICAgYXJjaGl2ZV9wYXRoID0gX3VuaWNvZGUoc3lzLmFyZ3ZbNF0pDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQ0KICAgICAgICBleGNlcHQgVmFsdWVFcnJvciBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmVfcGF0aCwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHN5cy5leGl0KDIpDQogICAgICAgIGV4Y2VwdCBJT0Vycm9yIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgc3lzLmV4aXQoMSkNCiAgICAgICAgYXJjaGl2ZS5leHRyYWN0X2Zhc3Qob3V0cHV0KQ0KICAgICAgICBpZiBhcmNoaXZlLmhhbmRsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIGFyY2hpdmUuaGFuZGxlLmNsb3NlKCkNCiAgICAgICAgICAgIGFyY2hpdmUuaGFuZGxlID0gTm9uZQ0KICAgICAgICBzeXMuZXhpdCgwKQ0KDQogICAgaW1wb3J0IGFyZ3BhcnNlDQoNCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigNCiAgICAgICAgZGVzY3JpcHRpb249J0EgdG9vbCBmb3Igd29ya2luZyB3aXRoIFJlblwnUHkgYXJjaGl2ZSBmaWxlcy4nLA0KICAgICAgICBlcGlsb2c9J1RoZSBGSUxFIGFyZ3VtZW50IGNhbiBvcHRpb25hbGx5IGJlIGluIEFSQ0hJVkU9UkVBTCBmb3JtYXQsIG1hcHBpbmcgYSBmaWxlIGluIHRoZSBhcmNoaXZlIGZpbGUgc3lzdGVtIHRvIGEgZmlsZSBvbiB5b3VyIHJlYWwgZmlsZSBzeXN0ZW0uIEFuIGV4YW1wbGUgb2YgdGhpczogcnBhdG9vbCAteCB0ZXN0LnJwYSBzY3JpcHQucnB5Yz0vaG9tZS9mb28vdGVzdC5ycHljJywNCiAgICAgICAgYWRkX2hlbHA9RmFsc2UpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdhcmNoaXZlJywgbWV0YXZhcj0nQVJDSElWRScsIGhlbHA9J1RoZSBSZW5cJ3B5IGFyY2hpdmUgZmlsZSB0byBvcGVyYXRlIG9uLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnZmlsZXMnLCBtZXRhdmFyPSdGSUxFJywgbmFyZ3M9JyonLCBhY3Rpb249J2FwcGVuZCcsIGhlbHA9J1plcm8gb3IgbW9yZSBmaWxlcyB0byBvcGVyYXRlIG9uLicpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbCcsICctLWxpc3QnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdMaXN0IGZpbGVzIGluIGFyY2hpdmUgQVJDSElWRS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy14JywgJy0tZXh0cmFjdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0V4dHJhY3QgRklMRXMgZnJvbSBBUkNISVZFLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWMnLCAnLS1jcmVhdGUnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdDcmVhdGl2ZSBBUkNISVZFIGZyb20gRklMRXMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctZCcsICctLWRlbGV0ZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0RlbGV0ZSBGSUxFcyBmcm9tIEFSQ0hJVkUuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctYScsICctLWFwcGVuZCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0FwcGVuZCBGSUxFcyB0byBBUkNISVZFLicpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctMicsICctLXR3bycsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J1VzZSB0aGUgUlBBdjIgZm9ybWF0IGZvciBjcmVhdGluZy9hcHBlbmRpbmcgdG8gYXJjaGl2ZXMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctMycsICctLXRocmVlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nVXNlIHRoZSBSUEF2MyBmb3JtYXQgZm9yIGNyZWF0aW5nL2FwcGVuZGluZyB0byBhcmNoaXZlcyAoZGVmYXVsdCkuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1rJywgJy0ta2V5JywgbWV0YXZhcj0nS0VZJywgaGVscD0nVGhlIG9iZnVzY2F0aW9uIGtleSB1c2VkIGZvciBjcmVhdGluZyBSUEF2MyBhcmNoaXZlcywgaW4gaGV4YWRlY2ltYWwgKGRlZmF1bHQ6IDB4REVBREJFRUYpLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXAnLCAnLS1wYWRkaW5nJywgbWV0YXZhcj0nQ09VTlQnLCBoZWxwPSdUaGUgbWF4aW11bSBudW1iZXIgb2YgYnl0ZXMgb2YgcGFkZGluZyB0byBhZGQgYmV0d2VlbiBm"
            <nul set /p="aWxlcyAoZGVmYXVsdDogMCkuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsICctLW91dGZpbGUnLCBoZWxwPSdBbiBhbHRlcm5hdGl2ZSBvdXRwdXQgYXJjaGl2ZSBmaWxlIHdoZW4gYXBwZW5kaW5nIHRvIG9yIGRlbGV0aW5nIGZyb20gYXJjaGl2ZXMsIG9yIG91dHB1dCBkaXJlY3Rvcnkgd2hlbiBleHRyYWN0aW5nLicpDQoNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctaCcsICctLWhlbHAnLCBhY3Rpb249J2hlbHAnLCBoZWxwPSdQcmludCB0aGlzIGhlbHAgYW5kIGV4aXQuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctdicsICctLXZlcmJvc2UnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdCZSBhIGJpdCBtb3JlIHZlcmJvc2Ugd2hpbGUgcGVyZm9ybWluZyBvcGVyYXRpb25zLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLVYnLCAnLS12ZXJzaW9uJywgYWN0aW9uPSd2ZXJzaW9uJywgdmVyc2lvbj0ncnBhdG9vbCB2MC44JywgaGVscD0nU2hvdyB2ZXJzaW9uIGluZm9ybWF0aW9uLicpDQogICAgYXJndW1lbnRzID0gcGFyc2VyLnBhcnNlX2FyZ3MoKQ0KDQogICAgIyBEZXRlcm1pbmUgUlBBIHZlcnNpb24uDQogICAgaWYgYXJndW1lbnRzLnR3bzoNCiAgICAgICAgdmVyc2lvbiA9IDINCiAgICBlbHNlOg0KICAgICAgICB2ZXJzaW9uID0gMw0KDQogICAgIyBEZXRlcm1pbmUgUlBBdjMga2V5Lg0KICAgIGlmICdrZXknIGluIGFyZ3VtZW50cyBhbmQgYXJndW1lbnRzLmtleSBpcyBub3QgTm9uZToNCiAgICAgICAga2V5ID0gaW50KGFyZ3VtZW50cy5rZXksIDE2KQ0KICAgIGVsc2U6DQogICAgICAgIGtleSA9IDB4REVBREJFRUYNCg0KICAgICMgRGV0ZXJtaW5lIHBhZGRpbmcgYnl0ZXMuDQogICAgaWYgJ3BhZGRpbmcnIGluIGFyZ3VtZW50cyBhbmQgYXJndW1lbnRzLnBhZGRpbmcgaXMgbm90IE5vbmU6DQogICAgICAgIHBhZGRpbmcgPSBpbnQoYXJndW1lbnRzLnBhZGRpbmcpDQogICAgZWxzZToNCiAgICAgICAgcGFkZGluZyA9IDANCg0KICAgICMgRGV0ZXJtaW5lIG91dHB1dCBmaWxlL2RpcmVjdG9yeSBhbmQgaW5wdXQgYXJjaGl2ZQ0KICAgIGlmIGFyZ3VtZW50cy5jcmVhdGU6DQogICAgICAgIGFyY2hpdmUgPSBOb25lDQogICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KICAgIGVsc2U6DQogICAgICAgIGFyY2hpdmUgPSBfdW5pY29kZShhcmd1bWVudHMuYXJjaGl2ZSkNCiAgICAgICAgaWYgJ291dGZpbGUnIGluIGFyZ3VtZW50cyBhbmQgYXJndW1lbnRzLm91dGZpbGUgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShhcmd1bWVudHMub3V0ZmlsZSkNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgICMgRGVmYXVsdCBvdXRwdXQgZGlyZWN0b3J5IGZvciBleHRyYWN0aW9uIGlzIHRoZSBjdXJyZW50IGRpcmVjdG9yeS4NCiAgICAgICAgICAgIGlmIGFyZ3VtZW50cy5leHRyYWN0Og0KICAgICAgICAgICAgICAgIG91dHB1dCA9ICcuJw0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvdXRwdXQgPSBfdW5pY29kZShhcmd1bWVudHMuYXJjaGl2ZSkNCg0KICAgICMgTm9ybWFsaXplIGZpbGVzLg0KICAgIGlmIGxlbihhcmd1bWVudHMuZmlsZXMpID4gMCBhbmQgaXNpbnN0YW5jZShhcmd1bWVudHMuZmlsZXNbMF0sIGxpc3QpOg0KICAgICAgICBhcmd1bWVudHMuZmlsZXMgPSBhcmd1bWVudHMuZmlsZXNbMF0NCg0KICAgIHRyeToNCiAgICAgICAgYXJjaGl2ZSA9IFJlblB5QXJjaGl2ZShhcmNoaXZlLCBwYWRsZW5ndGg9cGFkZGluZywga2V5PWtleSwgdmVyc2lvbj12ZXJzaW9uLCB2ZXJib3NlPWFyZ3VtZW50cy52ZXJib3NlKQ0KICAgIGV4Y2VwdCBWYWx1ZUVycm9yIGFzIGU6DQogICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBzeXMuZXhpdCgyKQ0KICAgIGV4Y2VwdCBJT0Vycm9yIGFzIGU6DQogICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBzeXMuZXhpdCgxKQ0KDQogICAgaWYgYXJndW1lbnRzLmNyZWF0ZSBvciBhcmd1bWVudHMuYXBwZW5kOg0KICAgICAgICAjIFdlIG5lZWQgdGhpcyBzZXBlcmF0ZSBmdW5jdGlvbiB0byByZWN1cnNpdmVseSBwcm9jZXNzIGRpcmVjdG9yaWVzLg0KICAgICAgICBkZWYgYWRkX2ZpbGUoZmlsZW5hbWUpOg0KICAgICAgICAgICAgIyBJZiB0aGUgYXJjaGl2ZSBwYXRoIGRpZmZlcnMgZnJvbSB0aGUgYWN0dWFsIGZpbGUgcGF0aCwgYXMgZ2l2ZW4gaW4gdGhlIGFyZ3VtZW50LA0KICAgICAgICAgICAgIyBleHRyYWN0IHRoZSBhcmNoaXZlIHBhdGggYW5kIGFjdHVhbCBmaWxlIHBhdGguDQogICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6DQogICAgICAgICAgICAgICAgKG91dGZpbGUsIGZpbGVuYW1lKSA9IGZpbGVuYW1lLnNwbGl0KCc9JywgMikNCiAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lDQoNCiAgICAgICAgICAgIGlmIG9zLnBhdGguaXNkaXIoZmlsZW5hbWUpOg0KICAgICAgICAgICAgICAgIGZvciBmaWxlIGluIG9zLmxpc3RkaXIoZmlsZW5hbWUpOg0KICAgICAgICAgICAgICAgICAgICAjIFdlIG5lZWQgdG8gZG8gdGhpcyBpbiBvcmRlciB0byBtYWludGFpbiBhIHBvc3NpYmxlIEFSQ0hJVkU9UkVBTCBtYXBwaW5nIGJldHdlZW4gZGlyZWN0b3JpZXMuDQogICAgICAgICAgICAgICAgICAgIGFkZF9maWxlKG91dGZpbGUgKyBvcy5zZXAgKyBmaWxlICsgJz0nICsgZmlsZW5hbWUgKyBvcy5zZXAgKyBmaWxlKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIHdpdGggb3BlbihmaWxlbmFtZSwgJ3JiJykgYXMgZmlsZToNCiAgICAgICAgICAgICAgICAgICAgICAgIGFyY2hpdmUuYWRkKG91dGZpbGUsIGZpbGUucmVhZCgpKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBhZGQgZmlsZSB7MH0gdG8gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQoNCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgdGhlIGdpdmVuIGZpbGVzIHRvIGFkZCB0byBhcmNoaXZlLg0KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gYXJndW1lbnRzLmZpbGVzOg0KICAgICAgICAgICAgYWRkX2ZpbGUoX3VuaWNvZGUoZmlsZW5hbWUpKQ0KDQogICAgICAgICMgU2V0IHZlcnNpb24gZm9yIHNhdmluZywgYW5kIHNhdmUuDQogICAgICAgIGFyY2hpdmUudmVyc2lvbiA9IHZlcnNpb24NCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgYXJjaGl2ZS5zYXZlKG91dHB1dCkNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBzYXZlIGFyY2hpdmUgZmlsZTogezB9Jy5mb3JtYXQoZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICBlbGlmIGFyZ3VtZW50cy5kZWxldGU6DQogICAgICAgICMgSXRlcmF0ZSBvdmVyIHRoZSBnaXZlbiBmaWxlcyB0byBkZWxldGUgZnJvbSB0aGUgYXJjaGl2ZS4NCiAgICAgICAgZm9yIGZpbGVuYW1lIGluIGFyZ3VtZW50cy5maWxlczoNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICBhcmNoaXZlLnJlbW92ZShmaWxlbmFtZSkNCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToNCiAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGRlbGV0ZSBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KDQogICAgICAgICMgU2V0IHZlcnNpb24gZm9yIHNhdmluZywgYW5kIHNhdmUuDQogICAgICAgIGFyY2hpdmUudmVyc2lvbiA9IHZlcnNpb24NCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgYXJjaGl2ZS5zYXZlKG91dHB1dCkNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBzYXZlIGFyY2hpdmUgZmlsZTogezB9Jy5mb3JtYXQoZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICBlbGlmIGFyZ3VtZW50cy5leHRyYWN0Og0KICAgICAgICBhcmNoaXZlLmV4dHJhY3RfZmFzdChvdXRwdXQsIGFyZ3VtZW50cy5maWxlcyBpZiBsZW4oYXJndW1lbnRzLmZpbGVzKSA+IDAgZWxzZSBOb25lKQ0KICAgIGVsaWYgYXJndW1lbnRzLmxpc3Q6DQogICAgICAgICMgUHJpbnQgdGhlIHNvcnRlZCBmaWxlIGxpc3QuDQogICAgICAgIGxpc3QgPSBhcmNoaXZlLmxpc3QoKQ0KICAgICAgICBsaXN0LnNvcnQoKQ0KICAgICAgICBmb3IgZmlsZSBpbiBsaXN0Og0KICAgICAgICAgICAgcHJpbnQoZmlsZSkNCiAgICBlbHNlOg0KICAgICAgICBwcmludCgnTm8gb3BlcmF0aW9uIGdpdmVuIDooJykNCiAgICAgICAgcHJpbnQoJ1VzZSB7MH0gLS1oZWxwIGZvciB1c2FnZSBkZXRhaWxzLicuZm9ybWF0KHN5cy5hcmd2WzBdKSkNCg0K"
        )
    ) else (
        >"%rpatool%.b64" (
            <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24KaW1wb3J0IHN5cwppbXBvcnQgb3MKCnN5cy5wYXRoLmFwcGVuZCgnLi4nKQp0cnk6CiAgICBpbXBvcnQgbWFpbgpleGNlcHQ6CiAgICBwYXNzCmltcG9ydCByZW5weS5vYmplY3QKaW1wb3J0IHJlbnB5LmNvbmZpZwppbXBvcnQgcmVucHkubG9hZGVyCnRyeToKICAgIGltcG9ydCByZW5weS51dGlsCmV4Y2VwdDoKICAgIHBhc3MKCgpjbGFzcyBSZW5QeUFyY2hpdmU6CiAgICBmaWxlID0gTm9uZQogICAgaGFuZGxlID0gTm9uZQoKICAgIGZpbGVzID0ge30KICAgIGluZGV4ZXMgPSB7fQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlKToKICAgICAgICBzZWxmLmxvYWQoZmlsZSkKCiAgICAjIENvbnZlcnRzIGEgZmlsZW5hbWUgdG8gYXJjaGl2ZSBmb3JtYXQuCiAgICBkZWYgY29udmVydF9maWxlbmFtZShzZWxmLCBmaWxlbmFtZSk6CiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpCiAgICAgICAgcmV0dXJuIGZpbGVuYW1lCgogICAgIyBMaXN0IGZpbGVzIGluIGFyY2hpdmUgYW5kIGN1cnJlbnQgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiBsaXN0KHNlbGYpOgogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcykKCiAgICAjIFJlYWQgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiByZWFkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShmaWxlbmFtZSkKICAgICAgICBpZiBmaWxlbmFtZSAhPSAnLicgYW5kIGlzaW5zdGFuY2Uoc2VsZi5pbmRleGVzW2ZpbGVuYW1lXSwgbGlzdCk6CiAgICAgICAgICAgIGlmIGhhc2F0dHIocmVucHkubG9hZGVyLCAibG9hZF9mcm9tX2FyY2hpdmUiKToKICAgICAgICAgICAgICAgIHN1YmZpbGUgPSByZW5weS5sb2FkZXIubG9hZF9mcm9tX2FyY2hpdmUoZmlsZW5hbWUpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShmaWxlbmFtZSkKICAgICAgICAgICAgcmV0dXJuIHN1YmZpbGUucmVhZCgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAjIExvYWQgYXJjaGl2ZS4KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBzZWxmLmZpbGUgPSBmaWxlbmFtZQogICAgICAgIHNlbGYuZmlsZXMgPSB7fQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHt9CiAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgJ3JiJykKICAgICAgICBoZWFkZXIgPSBzZWxmLmhhbmRsZS5yZWFkKDgpCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlaygwKQogICAgICAgIGlmIG5vdCAoaGVhZGVyLnN0YXJ0c3dpdGgoYidSUEEtJykgb3IgaGVhZGVyLnN0YXJ0c3dpdGgoYidTVkFDLScpIG9yIGhlYWRlci5zdGFydHN3aXRoKGInUldBLTMuMCAnKSk6CiAgICAgICAgICAgIHN5cy5leGl0KDIpCgogICAgICAgIGFic19wYXRoID0gb3MucGF0aC5yZWFscGF0aChmaWxlbmFtZSkKICAgICAgICBhcmNoaXZlX2RpciA9IG9zLnBhdGguZGlybmFtZShhYnNfcGF0aCkKICAgICAgICBhcmNoaXZlX2Jhc2VuYW1lID0gb3MucGF0aC5iYXNlbmFtZShhYnNfcGF0aCkKICAgICAgICBiYXNlLCBleHQgPSBhcmNoaXZlX2Jhc2VuYW1lLnJzcGxpdCgiLiIsIDEpCgogICAgICAgICMgUmVuJ1B5IGV4cGVjdHMgYXJjaGl2ZSBuYW1lcyByZWdpc3RlcmVkIGluIGNvbmZpZy5hcmNoaXZlcyB0byBiZQogICAgICAgICMgcGxhaW4gYmFzZW5hbWVzIChubyBkaXJlY3RvcnkgY29tcG9uZW50KSwgbWF0Y2hlZCBhZ2FpbnN0IGZpbGVzCiAgICAgICAgIyBmb3VuZCBvbiBjb25maWcuc2VhcmNocGF0aC4KICAgICAgICByZW5weS5jb25maWcuYXJjaGl2ZXMuYXBwZW5kKGJhc2UpCiAgICAgICAgcmVucHkuY29uZmlnLnNlYXJjaHBhdGggPSBbYXJjaGl2ZV9kaXJdCiAgICAgICAgcmVucHkuY29uZmlnLmJhc2VkaXIgPSBvcy5wYXRoLmRpcm5hbWUoYXJjaGl2ZV9kaXIpCiAgICAgICAgcmVucHkubG9hZGVyLmluZGV4X2FyY2hpdmVzKCkKCiAgICAgICAgIyBMb29rIHVwIHRoZSBtYXRjaGluZyBhcmNoaXZlIGFtb25nIHRoZSBvbmVzIGluZGV4ZWQgYnkgUmVuJ1B5LAogICAgICAgICMgaW5zdGVhZCBvZiBhc3N1bWluZyBhIGZpeGVkIGluZGV4ICh0aGUgb3JpZ2luYWwgc2NyaXB0IHBpY2tlZAogICAgICAgICMgdGhlIGFyY2hpdmUgYmFzZWQgb24gaXRzIHBvc2l0aW9uIGluIGEgbGlzdCBvZiBzY2FubmVkIGZpbGVzKS4KICAgICAgICBhcmNoaXZlX2luZGV4ID0gTm9uZQogICAgICAgIGZvciBpLCAoYXJjaGl2ZV9iYXNlLCBfKSBpbiBlbnVtZXJhdGUocmVucHkubG9hZGVyLmFyY2hpdmVzKToKICAgICAgICAgICAgaWYgb3MucGF0aC5iYXNlbmFtZShhcmNoaXZlX2Jhc2UpID09IGJhc2U6CiAgICAgICAgICAgICAgICBhcmNoaXZlX2luZGV4ID0gaQogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBpZiBhcmNoaXZlX2luZGV4IGlzIE5vbmU6CiAgICAgICAgICAgICMgRmFsbGJhY2s6IGlmIG9ubHkgb25lIGFyY2hpdmUgd2FzIGluZGV4ZWQsIHVzZSB0aGF0IG9uZS4KICAgICAgICAgICAgaWYgbGVuKHJlbnB5LmxvYWRlci5hcmNoaXZlcykgPT0gMToKICAgICAgICAgICAgICAgIGFyY2hpdmVfaW5kZXggPSAwCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpbmRleGVkID0gW2FbMF0gZm9yIGEgaW4gcmVucHkubG9hZGVyLmFyY2hpdmVzXQogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigKICAgICAgICAgICAgICAgICAgICAnY291bGQgbm90IGZpbmQgYXJjaGl2ZSAiezB9IiBhbW9uZyB0aGUgYXJjaGl2ZXMgaW5kZXhlZCBieSAnCiAgICAgICAgICAgICAgICAgICAgJ1JlblwnUHkuIExvb2tlZCBmb3IgYmFzZW5hbWUgInsxfSIgaW4gc2VhcmNocGF0aCAiezJ9Ii4gJwogICAgICAgICAgICAgICAgICAgICdBcmNoaXZlcyBSZW5cJ1B5IGFjdHVhbGx5IGluZGV4ZWQ6IHszfScuZm9ybWF0KAogICAgICAgICAgICAgICAgICAgICAgICBmaWxlbmFtZSwgYmFzZSwgYXJjaGl2ZV9kaXIsIGluZGV4ZWQpKQoKICAgICAgICBpdGVtcyA9IHJlbnB5LmxvYWRlci5hcmNoaXZlc1thcmNoaXZlX2luZGV4XVsxXS5pdGVtcygpCiAgICAgICAgZm9yIGZpbGUsIGluZGV4IGluIGl0ZW1zOgogICAgICAgICAgICBzZWxmLmluZGV4ZXNbZmlsZV0gPSBpbmRleAoKCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6CiAgICBpbXBvcnQgYXJncGFyc2UKCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigKICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzICh1c2VzIFJlblwnUHlcJ3MgaW50ZXJuYWwgbG9hZGVyLCBzdXBwb3J0cyBlbmNyeXB0ZWQvY3VzdG9tIGFyY2hpdmVzKS4nLAogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sX3JlbnB5LnB5IC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLAogICAgICAgIGFkZF9oZWxwPUZhbHNlKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2ZpbGVzJywgbWV0YXZhcj0nRklMRScsIG5hcmdzPScqJywgYWN0aW9uPSdhcHBlbmQnLCBoZWxwPSdaZXJvIG9yIG1vcmUgZmlsZXMgdG8gb3BlcmF0ZSBvbi4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgRklMRShTKSBpbiBhcmNoaXZlIEFSQ0hJVkUuJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy14JywgJy0tZXh0cmFjdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0V4dHJhY3QgRklMRShTKSBmcm9tIEFSQ0hJVkUuJykKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsICctLW91dGZpbGUnLCBoZWxwPSdBbiBhbHRlcm5hdGl2ZSBvdXRwdXQgZGlyZWN0b3J5IHdoZW4gZXh0cmFjdGluZy4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXYnLCAnLS12ZXJib3NlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQmUgYSBiaXQgbW9yZSB2ZXJib3NlIHdoaWxlIHBlcmZvcm1pbmcgb3BlcmF0aW9ucy4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLVYnLCAnLS12ZXJzaW9uJywgYWN0aW9uPSd2ZXJzaW9uJywgdmVyc2lvbj0ncnBhdG9vbHYyLnB5IHYwLjEgKHJlbnB5LmxvYWRlciBiYWNrZW5kKScsIGhlbHA9J1Nob3cgdmVyc2lvbiBpbmZvcm1hdGlvbi4nKQoKICAgIGFyZ3VtZW50cyA9IHBhcnNlci5wYXJzZV9hcmdzKCkKCiAgICBhcmNoaXZlX3BhdGggPSBhcmd1bWVudHMuYXJjaGl2ZQoKICAgIGlmICdvdXRmaWxlJyBpbiBhcmd1bWVudHMgYW5kIGFyZ3VtZW50cy5vdXRmaWxlIGlzIG5vdCBOb25lOgogICAgICAgIG91dHB1dCA9IGFyZ3VtZW50cy5vdXRmaWxlCiAgICBlbHNlOgogICAgICAgIG91dHB1dCA9ICcuJwoKICAgICMgTm9ybWFsaXplIGZpbGVzLgogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6CiAgICAgICAgYXJndW1lbnRzLmZpbGVzID0gYXJndW1lbnRzLmZpbGVzWzBdCgogICAgdHJ5OgogICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQogICAgZXhjZXB0IElPRXJyb3IgYXMgZToKICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQogICAgICAgIHN5cy5leGl0KDEpCgogICAgaWYgYXJndW1lbnRzLmV4dHJhY3Q6CiAgICAgICAgIyBFaXRoZXIgZXh0cmFjdCB0aGUgZ2l2ZW4gZmlsZXMsIG9yIGFsbCBmaWxlcyBpZiBubyBmaWxlcyBhcmUgZ2l2ZW4uCiAgICAgICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwOgogICAgICAgICAgICBmaWxlcyA9IGFyZ3VtZW50cy5maWxlcwogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGZpbGVzID0gYXJjaGl2ZS5saXN0KCkKCiAgICAgICAgIyBDcmVhdGUgb3V0cHV0IGRpcmVjdG9yeSBpZiBub3QgcHJlc2VudC4KICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMob3V0cHV0KToKICAgICAgICAgICAgb3MubWFrZWRpcnMob3V0cHV0KQogICAgICAgIGNyZWF0ZWRfZGlycyA9IHtvdXRwdXR9CgogICAgICAgICMgSXRlcmF0ZSBvdmVyIGZpbGVzIHRvIGV4dHJhY3QuCiAgICAgICAgZm9yIGZpbGVuYW1lIGluIGZpbGVzOgogICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6CiAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lCgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBpZiBhcmd1bWVudHMudmVyYm9zZToKICAgICAgICAgICAgICAgICAgICBwcmludCgnRXh0cmFjdGluZyB7MH0uLi4nLmZvcm1hdChmaWxlbmFtZSkpCgogICAgICAgICAgICAgICAgY29udGVudHMgPSBhcmNo"
            <nul set /p="aXZlLnJlYWQoZmlsZW5hbWUpCiAgICAgICAgICAgICAgICBpZiBjb250ZW50cyBpcyBOb25lOgogICAgICAgICAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhlIGdpdmVuIFJlblwnUHkgYXJjaGl2ZScuZm9ybWF0KGZpbGVuYW1lKSkKCiAgICAgICAgICAgICAgICAjIENyZWF0ZSBvdXRwdXQgZGlyZWN0b3J5IGZvciBmaWxlIGlmIG5vdCBwcmVzZW50LgogICAgICAgICAgICAgICAgZGVzdF9kaXIgPSBvcy5wYXRoLmRpcm5hbWUob3MucGF0aC5qb2luKG91dHB1dCwgb3V0ZmlsZSkpCiAgICAgICAgICAgICAgICBpZiBkZXN0X2RpciBhbmQgZGVzdF9kaXIgbm90IGluIGNyZWF0ZWRfZGlyczoKICAgICAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMoZGVzdF9kaXIpOgogICAgICAgICAgICAgICAgICAgICAgICBvcy5tYWtlZGlycyhkZXN0X2RpcikKICAgICAgICAgICAgICAgICAgICBjcmVhdGVkX2RpcnMuYWRkKGRlc3RfZGlyKQoKICAgICAgICAgICAgICAgIHdpdGggb3Blbihvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKSwgJ3diJykgYXMgZmlsZToKICAgICAgICAgICAgICAgICAgICBmaWxlLndyaXRlKGNvbnRlbnRzKQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikKICAgIGVsaWYgYXJndW1lbnRzLmxpc3Q6CiAgICAgICAgIyBQcmludCB0aGUgc29ydGVkIGZpbGUgbGlzdC4KICAgICAgICBmaWxlX2xpc3QgPSBhcmNoaXZlLmxpc3QoKQogICAgICAgIGZpbGVfbGlzdC5zb3J0KCkKICAgICAgICBmb3IgZmlsZSBpbiBmaWxlX2xpc3Q6CiAgICAgICAgICAgIHByaW50KGZpbGUpCiAgICBlbHNlOgogICAgICAgIHByaW50KCdObyBvcGVyYXRpb24gZ2l2ZW4gOignKQogICAgICAgIHByaW50KCdVc2UgezB9IC0taGVscCBmb3IgdXNhZ2UgZGV0YWlscy4nLmZvcm1hdChzeXMuYXJndlswXSkpCg=="
        )
    )
)

:: rpatool2 by JoeLurmel v0.1 for Ren'Py >=8
::  Include SVAC-1.0 decoder & .jas file extension by JoeLurmel@f95zone
if "%RPATOOL_NEW%" == "y" (
    if "%OPTION%" == "1" (
        >"%rpatool%.b64" (
            <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uMw0KDQpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHByaW50X2Z1bmN0aW9uDQoNCmltcG9ydCBzeXMNCmltcG9ydCBvcw0KaW1wb3J0IGNvZGVjcw0KaW1wb3J0IHpsaWINCmltcG9ydCBlcnJubw0KaW1wb3J0IHRocmVhZGluZw0KZnJvbSBjb2xsZWN0aW9ucyBpbXBvcnQgZGVxdWUNCg0KaWYgc3lzLnZlcnNpb25faW5mbyA8ICgzLCA4KToNCiAgICB0cnk6DQogICAgICAgIGltcG9ydCBwaWNrbGU1IGFzIHBpY2tsZQ0KICAgIGV4Y2VwdDoNCiAgICAgICAgaW1wb3J0IHBpY2tsZQ0KICAgICAgICBwcmludCgnd2FybmluZzogcGlja2xlNSBtb2R1bGUgY291bGQgbm90IGJlIGxvYWRlZCBhbmQgUHl0aG9uIHZlcnNpb24gaXMgPCAzLjgsJywgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBwcmludCgnICAgICAgICAgbmV3ZXIgUmVuXCdQeSBnYW1lcyBtYXkgZmFpbCB0byB1bnBhY2shJywgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBpZiBzeXMudmVyc2lvbl9pbmZvID49ICgzLCA1KToNCiAgICAgICAgICAgIHByaW50KCcgICAgICAgICBpZiB0aGlzIG9jY3VycywgZml4IGl0IGJ5IGluc3RhbGxpbmcgcGlja2xlNTonLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICBwcmludCgnICAgICAgICAgICAgIHt9IC1tIHBpcCBpbnN0YWxsIHBpY2tsZTUnLmZvcm1hdChzeXMuZXhlY3V0YWJsZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHByaW50KCcgICAgICAgICBpZiB0aGlzIG9jY3VycywgcGxlYXNlIHVwZ3JhZGUgdG8gYSBuZXdlciBQeXRob24gKD49IDMuNSkuJywgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBwcmludChmaWxlPXN5cy5zdGRlcnIpDQplbHNlOg0KICAgIGltcG9ydCBwaWNrbGUNCg0KDQppZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDM6DQogICAgZGVmIF91bmljb2RlKHRleHQpOg0KICAgICAgICByZXR1cm4gdGV4dA0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0DQoNCiAgICBkZWYgX3VubWFuZ2xlKGRhdGEpOg0KICAgICAgICBpZiB0eXBlKGRhdGEpID09IGJ5dGVzOg0KICAgICAgICAgICAgcmV0dXJuIGRhdGENCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHJldHVybiBkYXRhLmVuY29kZSgnbGF0aW4xJykNCg0KICAgIGRlZiBfdW5waWNrbGUoZGF0YSk6DQogICAgICAgICMgU3BlY2lmeSBsYXRpbjEgZW5jb2RpbmcgdG8gcHJldmVudCByYXcgYnl0ZSB2YWx1ZXMgZnJvbSBjYXVzaW5nIGFuIEFTQ0lJIGRlY29kZSBlcnJvci4NCiAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhkYXRhLCBlbmNvZGluZz0nbGF0aW4xJykNCmVsaWYgc3lzLnZlcnNpb25faW5mb1swXSA9PSAyOg0KICAgIGRlZiBfdW5pY29kZSh0ZXh0KToNCiAgICAgICAgaWYgaXNpbnN0YW5jZSh0ZXh0LCB1bmljb2RlKToNCiAgICAgICAgICAgIHJldHVybiB0ZXh0DQogICAgICAgIHJldHVybiB0ZXh0LmRlY29kZSgndXRmLTgnKQ0KDQogICAgZGVmIF9wcmludGFibGUodGV4dCk6DQogICAgICAgIHJldHVybiB0ZXh0LmVuY29kZSgndXRmLTgnKQ0KDQogICAgZGVmIF91bm1hbmdsZShkYXRhKToNCiAgICAgICAgcmV0dXJuIGRhdGENCg0KICAgIGRlZiBfdW5waWNrbGUoZGF0YSk6DQogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMoZGF0YSkNCg0KY2xhc3MgUmVuUHlBcmNoaXZlOg0KICAgIGZpbGUgPSBOb25lDQogICAgaGFuZGxlID0gTm9uZQ0KDQogICAgZmlsZXMgPSB7fQ0KICAgIGluZGV4ZXMgPSB7fQ0KDQogICAgdmVyc2lvbiA9IE5vbmUNCiAgICBwYWRsZW5ndGggPSAwDQogICAga2V5ID0gTm9uZQ0KICAgIHZlcmJvc2UgPSBGYWxzZQ0KDQogICAgUlBBMl9NQUdJQyA9ICdSUEEtMi4wICcNCiAgICBSUEEzX01BR0lDID0gJ1JQQS0zLjAgJw0KICAgIFJXQTNfTUFHSUMgPSAnUldBLTMuMCAnDQogICAgUlBBM18yX01BR0lDID0gJ1JQQS0zLjIgJw0KICAgIFNWQUMxX01BR0lDID0gJ1NWQUMtMS4wICcNCg0KICAgICMgRm9yIGJhY2t3YXJkIGNvbXBhdGliaWxpdHksIG90aGVyd2lzZSBQeXRob24zLXBhY2tlZCBhcmNoaXZlcyB3b24ndCBiZSByZWFkIGJ5IFB5dGhvbjINCiAgICBQSUNLTEVfUFJPVE9DT0wgPSAyDQoNCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSA9IE5vbmUsIHZlcnNpb24gPSAzLCBwYWRsZW5ndGggPSAwLCBrZXkgPSAweERFQURCRUVGLCB2ZXJib3NlID0gRmFsc2UpOg0KICAgICAgICBzZWxmLnBhZGxlbmd0aCA9IHBhZGxlbmd0aA0KICAgICAgICBzZWxmLmtleSA9IGtleQ0KICAgICAgICBzZWxmLnZlcmJvc2UgPSB2ZXJib3NlDQoNCiAgICAgICAgaWYgZmlsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYubG9hZChmaWxlKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgc2VsZi52ZXJzaW9uID0gdmVyc2lvbg0KDQogICAgZGVmIF9fZGVsX18oc2VsZik6DQogICAgICAgIGlmIHNlbGYuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KDQogICAgIyBEZXRlcm1pbmUgYXJjaGl2ZSB2ZXJzaW9uLg0KICAgIGRlZiBnZXRfdmVyc2lvbihzZWxmKToNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlaygwKQ0KICAgICAgICBtYWdpYyA9IHNlbGYuaGFuZGxlLnJlYWRsaW5lKDI1NikuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykNCg0KICAgICAgICBpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuU1ZBQzFfTUFHSUMpOg0KICAgICAgICAgICAgcGFydHMgPSBtYWdpYy5zcGxpdCgpDQogICAgICAgICAgICBpZiBsZW4ocGFydHMpID09IDQ6DQogICAgICAgICAgICAgICAgcmV0dXJuIDQgICAgICAjIHRydWUgU1ZBQy0xLjAgYXJjaGl2ZQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICByZXR1cm4gMyAgICAjIGZhbHNlIFNWQUMsIGFjdHVhbGx5IFJQQS0zLjAgd2l0aCBhIGN1c3RvbSBoZWFkZXINCiAgICAgICAgZWxpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuUlBBM18yX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzLjINCiAgICAgICAgZWxpZiBtYWdpYy5zdGFydHN3aXRoKHNlbGYuUlBBM19NQUdJQyk6DQogICAgICAgICAgICByZXR1cm4gMw0KICAgICAgICBlbGlmIG1hZ2ljLnN0YXJ0c3dpdGgoc2VsZi5SV0EzX01BR0lDKToNCiAgICAgICAgICAgIHJldHVybiAzDQogICAgICAgIGVsaWYgbWFnaWMuc3RhcnRzd2l0aChzZWxmLlJQQTJfTUFHSUMpOg0KICAgICAgICAgICAgcmV0dXJuIDINCiAgICAgICAgZWxpZiBzZWxmLmZpbGUuZW5kc3dpdGgoJy5ycGknKToNCiAgICAgICAgICAgIHJldHVybiAxDQoNCiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigndGhlIGdpdmVuIGZpbGUgaXMgbm90IGEgdmFsaWQgUmVuXCdQeSBhcmNoaXZlLCBvciBhbiB1bnN1cHBvcnRlZCB2ZXJzaW9uJykNCg0KICAgICMgRXh0cmFjdCBmaWxlIGluZGV4ZXMgZnJvbSBvcGVuZWQgYXJjaGl2ZS4NCiAgICBkZWYgZXh0cmFjdF9pbmRleGVzKHNlbGYpOg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIGluZGV4ZXMgPSBOb25lDQoNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFsyLCAzLCAzLjJdOg0KICAgICAgICAgICAgIyBGZXRjaCBtZXRhZGF0YS4NCiAgICAgICAgICAgIG1ldGFkYXRhID0gc2VsZi5oYW5kbGUucmVhZGxpbmUoKQ0KICAgICAgICAgICAgdmFscyA9IG1ldGFkYXRhLnNwbGl0KCkNCiAgICAgICAgICAgIG9mZnNldCA9IGludCh2YWxzWzFdLCAxNikNCiAgICAgICAgICAgIGlmIHNlbGYudmVyc2lvbiA9PSAzOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1syOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KICAgICAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMy4yOg0KICAgICAgICAgICAgICAgIHNlbGYua2V5ID0gMA0KICAgICAgICAgICAgICAgIGZvciBzdWJrZXkgaW4gdmFsc1szOl06DQogICAgICAgICAgICAgICAgICAgIHNlbGYua2V5IF49IGludChzdWJrZXksIDE2KQ0KDQogICAgICAgICAgICAjIExvYWQgaW4gaW5kZXhlcy4NCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgY29udGVudHMgPSB6bGliLmRlY29tcHJlc3Moc2VsZi5oYW5kbGUucmVhZCgpKQ0KICAgICAgICAgICAgaW5kZXhlcyA9IF91bnBpY2tsZShjb250ZW50cykNCg0KICAgICAgICAgICAgIyBEZW9iZnVzY2F0ZSBpbmRleGVzLg0KICAgICAgICAgICAgaWYgc2VsZi52ZXJzaW9uIGluIFszLCAzLjJdOg0KICAgICAgICAgICAgICAgIG9iZnVzY2F0ZWRfaW5kZXhlcyA9IGluZGV4ZXMNCiAgICAgICAgICAgICAgICBpbmRleGVzID0ge30NCiAgICAgICAgICAgICAgICBmb3IgaSBpbiBvYmZ1c2NhdGVkX2luZGV4ZXMua2V5cygpOg0KICAgICAgICAgICAgICAgICAgICBpZiBsZW4ob2JmdXNjYXRlZF9pbmRleGVzW2ldWzBdKSA9PSAyOg0KICAgICAgICAgICAgICAgICAgICAgICAgaW5kZXhlc1tpXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW5ndGggXiBzZWxmLmtleSkgZm9yIG9mZnNldCwgbGVuZ3RoIGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgICAgICBpbmRleGVzW2ldID0gWyAob2Zmc2V0IF4gc2VsZi5rZXksIGxlbmd0aCBeIHNlbGYua2V5LCBwcmVmaXgpIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4IGluIG9iZnVzY2F0ZWRfaW5kZXhlc1tpXSBdDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBpbmRleGVzID0gcGlja2xlLmxvYWRzKHpsaWIuZGVjb21wcmVzcyhzZWxmLmhhbmRsZS5yZWFkKCkpKQ0KDQogICAgICAgIHJldHVybiBpbmRleGVzDQoNCiAgICAjIEdlbmVyYXRlIHBzZXVkb3JhbmRvbSBwYWRkaW5nIChmb3Igd2hhdGV2ZXIgcmVhc29uKS4NCiAgICBkZWYgZ2VuZXJhdGVfcGFkZGluZyhzZWxmKToNCiAgICAgICAgaW1wb3J0IHJhbmRvbQ0KICAgICAgICBsZW5ndGggPSByYW5kb20ucmFuZGludCgxLCBzZWxmLnBhZGxlbmd0aCkNCg0KICAgICAgICBwYWRkaW5nID0gJycNCiAgICAgICAgd2hpbGUgbGVuZ3RoID4gMDoNCiAgICAgICAgICAgIHBhZGRpbmcgKz0gY2hyKHJhbmRvbS5yYW5kaW50KDEsIDI1NSkpDQogICAgICAgICAgICBsZW5ndGggLT0gMQ0KDQogICAgICAgIHJldHVybiBieXRlcyhwYWRkaW5nLCAndXRmLTgnKQ0KDQogICAgIyBDb252ZXJ0cyBhIGZpbGVuYW1lIHRvIGFyY2hpdmUgZm9ybWF0Lg0KICAgIGRlZiBjb252ZXJ0X2ZpbGVuYW1lKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpDQogICAgICAgIHJldHVybiBmaWxlbmFtZQ0KDQogICAgIyBEZWJ1ZyAodmVyYm9zZSkgbWVzc2FnZXMuDQogICAgZGVmIHZlcmJvc2VfcHJpbnQoc2VsZiwgbWVzc2FnZSk6DQogICAgICAgIGlmIHNlbGYudmVyYm9zZToNCiAgICAgICAgICAgIHByaW50KG1lc3NhZ2UpDQoNCg0KICAgICMgTGlzdCBmaWxlcyBpbiBhcmNoaXZlIGFuZCBjdXJyZW50IGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIGxpc3Qoc2VsZik6DQogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcy5rZXlzKCkpICsgbGlzdChzZWxmLmZpbGVzLmtleXMoKSkNCg0KICAgICMgQ2hlY2sgaWYgYSBmaWxlIGV4aXN0cyBpbiB0aGUgYXJjaGl2ZS4NCiAgICBkZWYgaGFzX2ZpbGUoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KICAgICAgICByZXR1cm4gZmlsZW5hbWUgaW4gc2VsZi5pbmRleGVzLmtleXMoKSBvciBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzLmtleXMoKQ0KDQogICAgIyBSZWFkIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGlu"
            <nul set /p="dGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIHJlYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShfdW5pY29kZShmaWxlbmFtZSkpDQoNCiAgICAgICAgIyBDaGVjayBpZiB0aGUgZmlsZSBleGlzdHMgaW4gb3VyIGluZGV4ZXMuDQogICAgICAgIGlmIGZpbGVuYW1lIG5vdCBpbiBzZWxmLmZpbGVzIGFuZCBmaWxlbmFtZSBub3QgaW4gc2VsZi5pbmRleGVzOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoZSBnaXZlbiBSZW5cJ1B5IGFyY2hpdmUnLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgIyBJZiBpdCdzIGluIG91ciBvcGVuZWQgYXJjaGl2ZSBpbmRleCwgYW5kIG91ciBhcmNoaXZlIGhhbmRsZSBpc24ndCB2YWxpZCwgc29tZXRoaW5nIGlzIG9idmlvdXNseSB3cm9uZy4NCiAgICAgICAgaWYgZmlsZW5hbWUgbm90IGluIHNlbGYuZmlsZXMgYW5kIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlcyBhbmQgc2VsZi5oYW5kbGUgaXMgTm9uZToNCiAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoZXJybm8uRU5PRU5ULCAndGhlIHJlcXVlc3RlZCBmaWxlIHswfSBkb2VzIG5vdCBleGlzdCBpbiB0aGUgZ2l2ZW4gUmVuXCdQeSBhcmNoaXZlJy5mb3JtYXQoDQogICAgICAgICAgICAgICAgX3ByaW50YWJsZShmaWxlbmFtZSkpKQ0KDQogICAgICAgICMgQ2hlY2sgb3VyIHNpbXBsaWZpZWQgaW50ZXJuYWwgaW5kZXhlcyBmaXJzdCwgaW4gY2FzZSBzb21lb25lIHdhbnRzIHRvIHJlYWQgYSBmaWxlIHRoZXkgYWRkZWQgYmVmb3JlIHdpdGhvdXQgc2F2aW5nLCBmb3Igc29tZSB1bmhvbHkgcmVhc29uLg0KICAgICAgICBpZiBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzOg0KICAgICAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdSZWFkaW5nIGZpbGUgezB9IGZyb20gaW50ZXJuYWwgc3RvcmFnZS4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIHJldHVybiBzZWxmLmZpbGVzW2ZpbGVuYW1lXQ0KICAgICAgICAjIFdlIG5lZWQgdG8gcmVhZCB0aGUgZmlsZSBmcm9tIG91ciBvcGVuIGFyY2hpdmUuDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICAjIFJlYWQgb2Zmc2V0IGFuZCBsZW5ndGgsIHNlZWsgdG8gdGhlIG9mZnNldCBhbmQgcmVhZCB0aGUgZmlsZSBjb250ZW50cy4NCiAgICAgICAgICAgIGlmIGxlbihzZWxmLmluZGV4ZXNbZmlsZW5hbWVdWzBdKSA9PSAzOg0KICAgICAgICAgICAgICAgIChvZmZzZXQsIGxlbmd0aCwgcHJlZml4KSA9IHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0NCiAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgKG9mZnNldCwgbGVuZ3RoKSA9IHNlbGYuaW5kZXhlc1tmaWxlbmFtZV1bMF0NCiAgICAgICAgICAgICAgICBwcmVmaXggPSAnJw0KDQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBkYXRhIGZpbGUgezF9Li4uIChvZmZzZXQgPSB7Mn0sIGxlbmd0aCA9IHszfSBieXRlcyknLmZvcm1hdCgNCiAgICAgICAgICAgICAgICBfcHJpbnRhYmxlKGZpbGVuYW1lKSwgc2VsZi5maWxlLCBvZmZzZXQsIGxlbmd0aCkpDQogICAgICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKG9mZnNldCkNCiAgICAgICAgICAgIHJldHVybiBfdW5tYW5nbGUocHJlZml4KSArIHNlbGYuaGFuZGxlLnJlYWQobGVuZ3RoIC0gbGVuKHByZWZpeCkpDQoNCiAgICAjIE1vZGlmeSBhIGZpbGUgaW4gYXJjaGl2ZSBvciBpbnRlcm5hbCBzdG9yYWdlLg0KICAgIGRlZiBjaGFuZ2Uoc2VsZiwgZmlsZW5hbWUsIGNvbnRlbnRzKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICAjIE91ciAnY2hhbmdlJyBpcyBiYXNpY2FsbHkgcmVtb3ZpbmcgdGhlIGZpbGUgZnJvbSBvdXIgaW5kZXhlcyBmaXJzdCwgYW5kIHRoZW4gcmUtYWRkaW5nIGl0Lg0KICAgICAgICBzZWxmLnJlbW92ZShmaWxlbmFtZSkNCiAgICAgICAgc2VsZi5hZGQoZmlsZW5hbWUsIGNvbnRlbnRzKQ0KDQogICAgIyBBZGQgYSBmaWxlIHRvIHRoZSBpbnRlcm5hbCBzdG9yYWdlLg0KICAgIGRlZiBhZGQoc2VsZiwgZmlsZW5hbWUsIGNvbnRlbnRzKToNCiAgICAgICAgZmlsZW5hbWUgPSBzZWxmLmNvbnZlcnRfZmlsZW5hbWUoX3VuaWNvZGUoZmlsZW5hbWUpKQ0KICAgICAgICBpZiBmaWxlbmFtZSBpbiBzZWxmLmZpbGVzIG9yIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlczoNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ2ZpbGUgezB9IGFscmVhZHkgZXhpc3RzIGluIGFyY2hpdmUnLmZvcm1hdChfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQoNCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdBZGRpbmcgZmlsZSB7MH0gdG8gYXJjaGl2ZS4uLiAobGVuZ3RoID0gezF9IGJ5dGVzKScuZm9ybWF0KA0KICAgICAgICAgICAgX3ByaW50YWJsZShmaWxlbmFtZSksIGxlbihjb250ZW50cykpKQ0KICAgICAgICBzZWxmLmZpbGVzW2ZpbGVuYW1lXSA9IGNvbnRlbnRzDQoNCiAgICAjIFJlbW92ZSBhIGZpbGUgZnJvbSBhcmNoaXZlIG9yIGludGVybmFsIHN0b3JhZ2UuDQogICAgZGVmIHJlbW92ZShzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gX3VuaWNvZGUoZmlsZW5hbWUpDQogICAgICAgIGlmIGZpbGVuYW1lIGluIHNlbGYuZmlsZXM6DQogICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlbW92aW5nIGZpbGUgezB9IGZyb20gaW50ZXJuYWwgc3RvcmFnZS4uLicuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCiAgICAgICAgICAgIGRlbCBzZWxmLmZpbGVzW2ZpbGVuYW1lXQ0KICAgICAgICBlbGlmIGZpbGVuYW1lIGluIHNlbGYuaW5kZXhlczoNCiAgICAgICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVtb3ZpbmcgZmlsZSB7MH0gZnJvbSBhcmNoaXZlIGluZGV4ZXMuLi4nLmZvcm1hdChfcHJpbnRhYmxlKGZpbGVuYW1lKSkpDQogICAgICAgICAgICBkZWwgc2VsZi5pbmRleGVzW2ZpbGVuYW1lXQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgcmFpc2UgSU9FcnJvcihlcnJuby5FTk9FTlQsICd0aGUgcmVxdWVzdGVkIGZpbGUgezB9IGRvZXMgbm90IGV4aXN0IGluIHRoaXMgYXJjaGl2ZScuZm9ybWF0KF9wcmludGFibGUoZmlsZW5hbWUpKSkNCg0KICAgICMgTG9hZCBhcmNoaXZlLg0KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZmlsZW5hbWUgPSBfdW5pY29kZShmaWxlbmFtZSkNCg0KICAgICAgICBpZiBzZWxmLmhhbmRsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlLmNsb3NlKCkNCiAgICAgICAgc2VsZi5maWxlID0gZmlsZW5hbWUNCiAgICAgICAgc2VsZi5maWxlcyA9IHt9DQogICAgICAgIHNlbGYuaGFuZGxlID0gb3BlbihzZWxmLmZpbGUsICdyYicpDQogICAgICAgIHNlbGYudmVyc2lvbiA9IHNlbGYuZ2V0X3ZlcnNpb24oKQ0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gaW4gWzEsIDIsIDMsIDMuMl06DQogICAgICAgICAgICBzZWxmLmluZGV4ZXMgPSBzZWxmLmV4dHJhY3RfaW5kZXhlcygpDQogICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDQ6DQogICAgICAgICAgICBzZWxmLmluZGV4ZXMgPSBzZWxmLmV4dHJhY3Rfc3ZhYzFfaW5kZXhlcygpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCd1bnN1cHBvcnRlZCBSZW5cJ1B5IGFyY2hpdmUgdmVyc2lvbicpDQoNCiAgICAjIEV4dHJhY3QgZmlsZSBpbmRleGVzIGZyb20gb3BlbmVkIFNWQUMtMS4wIGFyY2hpdmUuDQogICAgZGVmIGV4dHJhY3Rfc3ZhYzFfaW5kZXhlcyhzZWxmKToNCiAgICAgICAgaW1wb3J0IGpzb24sIHpsaWINCg0KICAgICAgICBzZWxmLmhhbmRsZS5zZWVrKDApDQogICAgICAgIGhlYWRlciA9IHNlbGYuaGFuZGxlLnJlYWRsaW5lKCkuZGVjb2RlKCd1dGYtOCcpDQogICAgICAgIHBhcnRzID0gaGVhZGVyLnNwbGl0KCkNCg0KICAgICAgICAjIHBhcnRzWzFdID0gb2Zmc2V0IGhleA0KICAgICAgICBpbmRleF9vZmZzZXQgPSBpbnQocGFydHNbMV0sIDE2KQ0KDQogICAgICAgICMgR28gdG8gdGhlIE9nZ1MgYmxvY2sgY29udGFpbmluZyB0aGUgY29tcHJlc3NlZCBKU09OIGRhdGEsDQogICAgICAgICMgcmVhZCBpdCBhbmQgdHJ5IHRvIGRlY29kZSBpdCBhcyB6bGliIGZpcnN0LCBpZiB0aGF0IGZhaWxzLA0KICAgICAgICAjIGRlY29kZSBpdCBhcyBPZ2cgZW5jYXBzdWxhdGVkIFZvcmJpcyBjb21tZW50cy4NCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlayhpbmRleF9vZmZzZXQpDQogICAgICAgIGNvbXByZXNzZWQgPSBzZWxmLmhhbmRsZS5yZWFkKCkNCg0KICAgICAgICB0cnk6DQogICAgICAgICAgICAjIFZhcmlhbnQgQjogRGlyZWN0IHpsaWIgc3RyZWFtLCBubyBPZ2cgZW5jYXBzdWxhdGlvbg0KICAgICAgICAgICAganNvbl9kYXRhID0gemxpYi5kZWNvbXByZXNzKGNvbXByZXNzZWQpLmRlY29kZSgidXRmLTgiKQ0KICAgICAgICBleGNlcHQ6DQogICAgICAgICAgICAjIFZhcmlhbnQgQTogRW5jYXBzdWxhdGVkIE9nZyBzdHJlYW0sIGRlY29kZSBpdCB0byBleHRyYWN0IHRoZSBKU09OIGZyb20gVm9yYmlzIGNvbW1lbnRzDQogICAgICAgICAgICBqc29uX2RhdGEgPSBzZWxmLmRlY29kZV9zdmFjMV9vZ2coY29tcHJlc3NlZCkNCg0KICAgICAgICAjIExvYWQgSlNPTiBkYXRhIGludG8gYSBQeXRob24gZGljdA0KICAgICAgICByYXcgPSBqc29uLmxvYWRzKGpzb25fZGF0YSkNCg0KICAgICAgICAjIENvbnZlcnQgdG8gaW50ZXJuYWwgaW5kZXggZm9ybWF0DQogICAgICAgIGluZGV4ZXMgPSB7fQ0KICAgICAgICBmb3IgbmFtZSwgaW5mbyBpbiByYXdbImZpbGVzIl0uaXRlbXMoKToNCiAgICAgICAgICAgIG9mZnNldCwgbGVuZ3RoID0gaW5mbw0KICAgICAgICAgICAgaW5kZXhlc1tuYW1lXSA9IFsob2Zmc2V0LCBsZW5ndGgpXQ0KDQogICAgICAgIHJldHVybiBpbmRleGVzDQoNCiAgICBkZWYgZGVjb2RlX3N2YWMxX29nZyhzZWxmLCBkYXRhKToNCiAgICAgICAgIyBTZWFyY2ggZm9yIHBhY2tldCB0eXBlIDMg4oCcdm9yYmlz4oCdLCB3aGljaCBjb250YWlucyB0aGUgY29tbWVudHMgd2l0aCB0aGUgSlNPTiBkYXRhLg0KICAgICAgICBtYXJrZXIgPSBiIlx4MDN2b3JiaXMiDQogICAgICAgIHBvcyA9IGRhdGEuZmluZChtYXJrZXIpDQogICAgICAgIGlmIHBvcyA9PSAtMToNCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlNWQUMtMS4wOiBWb3JiaXMgcGFja2FnZSAodHlwZSAzKSBub3QgZm91bmQgaW4gT2dnIHN0cmVhbSIpDQoNCiAgICAgICAgIyBBZnRlciB0aGUgbWFya2VyLCB0aGVyZSBpcyBhIOKAnHZlbmRvcl9sZW5ndGjigJ0gZmllbGQgKDQgbGl0dGxlLWVuZGlhbiBieXRlcykuDQogICAgICAgIHZlbmRvcl9sZW4gPSBpbnQuZnJvbV9ieXRlcyhkYXRhW3Bvcys3OnBvcysxMV0sICJsaXR0bGUiKQ0KDQogICAgICAgICMgU2tpcCB0aGUgdmVuZG9yIHN0cmluZyAodmVuZG9yX2xlbmd0aCBieXRlcykgdG8gZ2V0IHRvIHRoZSBjb21tZW50IGxpc3QuDQogICAgICAgIGNvbW1lbnRfc3RhcnQgPSBwb3MgKyAxMSArIHZlbmRvcl9sZW4NCg0KICAgICAgICAjIFJlYWQgdGhlIG51bWJlciBvZiBjb21tZW50cyAoNCBieXRlcyBMRSkNCiAgICAgICAgY29tbWVudF9jb3VudCA9IGludC5mcm9tX2J5dGVzKGRhdGFbY29tbWVudF9zdGFydDpjb21tZW50X3N0YXJ0KzRdLCAibGl0dGxlIikNCiAgICAgICAgcCA9IGNvbW1lbnRfc3RhcnQgKyA0DQoNCiAgICAgICAgIyBCcm93c2UgVm9yYmlzIGNvbW1lbnRzIHRvIGZpbmQgdGhlIG9uZSBzdGFydGluZyB3aXRoICJKU09OPSIsIHdoaWNoIGNvbnRhaW5zIHRoZSBKU09OIGRhdGEuDQogICAgICAgIGZvciBfIGluIHJhbmdlKGNvbW1lbnRfY291bnQpOg0KICAgICAgICAgICAgbGVuZ3RoID0g"
            <nul set /p="aW50LmZyb21fYnl0ZXMoZGF0YVtwOnArNF0sICJsaXR0bGUiKQ0KICAgICAgICAgICAgcCArPSA0DQogICAgICAgICAgICBjb21tZW50ID0gZGF0YVtwOnArbGVuZ3RoXQ0KICAgICAgICAgICAgcCArPSBsZW5ndGgNCg0KICAgICAgICAgICAgIyBUaGUgSlNPTiBpcyBpbiBhIGNvbW1lbnQuDQogICAgICAgICAgICBpZiBjb21tZW50LnN0YXJ0c3dpdGgoYiJKU09OPSIpOg0KICAgICAgICAgICAgICAgIHJldHVybiBjb21tZW50WzU6XS5kZWNvZGUoInV0Zi04IikNCg0KICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJTVkFDLTEuMDogSlNPTiBub3QgZm91bmQgaW4gVm9yYmlzIGNvbW1lbnRzLiIpDQoNCiAgICAjIFNhdmUgY3VycmVudCBzdGF0ZSBpbnRvIGEgbmV3IGZpbGUsIG1lcmdpbmcgYXJjaGl2ZSBhbmQgaW50ZXJuYWwgc3RvcmFnZSwgcmVidWlsZGluZyBpbmRleGVzLCBhbmQgb3B0aW9uYWxseSBzYXZpbmcgaW4gYW5vdGhlciBmb3JtYXQgdmVyc2lvbi4NCiAgICBkZWYgc2F2ZShzZWxmLCBmaWxlbmFtZSA9IE5vbmUpOg0KICAgICAgICBmaWxlbmFtZSA9IF91bmljb2RlKGZpbGVuYW1lKQ0KDQogICAgICAgIGlmIGZpbGVuYW1lIGlzIE5vbmU6DQogICAgICAgICAgICBmaWxlbmFtZSA9IHNlbGYuZmlsZQ0KICAgICAgICBpZiBmaWxlbmFtZSBpcyBOb25lOg0KICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignbm8gdGFyZ2V0IGZpbGUgZm91bmQgZm9yIHNhdmluZyBhcmNoaXZlJykNCiAgICAgICAgaWYgc2VsZi52ZXJzaW9uICE9IDIgYW5kIHNlbGYudmVyc2lvbiAhPSAzOg0KICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignc2F2aW5nIGlzIG9ubHkgc3VwcG9ydGVkIGZvciB2ZXJzaW9uIDIgYW5kIDMgYXJjaGl2ZXMnKQ0KDQogICAgICAgIHNlbGYudmVyYm9zZV9wcmludCgnUmVidWlsZGluZyBhcmNoaXZlIGluZGV4Li4uJykNCiAgICAgICAgIyBGaWxsIG91ciBvd24gZmlsZXMgc3RydWN0dXJlIHdpdGggdGhlIGZpbGVzIGFkZGVkIG9yIGNoYW5nZWQgaW4gdGhpcyBzZXNzaW9uLg0KICAgICAgICBmaWxlcyA9IHNlbGYuZmlsZXMNCiAgICAgICAgIyBGaXJzdCwgcmVhZCBmaWxlcyBmcm9tIHRoZSBjdXJyZW50IGFyY2hpdmUgaW50byBvdXIgZmlsZXMgc3RydWN0dXJlLg0KICAgICAgICBmb3IgZmlsZSBpbiBsaXN0KHNlbGYuaW5kZXhlcy5rZXlzKCkpOg0KICAgICAgICAgICAgY29udGVudCA9IHNlbGYucmVhZChmaWxlKQ0KICAgICAgICAgICAgIyBSZW1vdmUgZnJvbSBpbmRleGVzIGFycmF5IG9uY2UgcmVhZCwgYWRkIHRvIG91ciBvd24gYXJyYXkuDQogICAgICAgICAgICBkZWwgc2VsZi5pbmRleGVzW2ZpbGVdDQogICAgICAgICAgICBmaWxlc1tmaWxlXSA9IGNvbnRlbnQNCg0KICAgICAgICAjIFByZWRpY3QgaGVhZGVyIGxlbmd0aCwgd2UnbGwgd3JpdGUgdGhhdCBvbmUgbGFzdC4NCiAgICAgICAgb2Zmc2V0ID0gMA0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gPT0gMzoNCiAgICAgICAgICAgIG9mZnNldCA9IDM0DQogICAgICAgIGVsaWYgc2VsZi52ZXJzaW9uID09IDI6DQogICAgICAgICAgICBvZmZzZXQgPSAyNQ0KICAgICAgICBhcmNoaXZlID0gb3BlbihmaWxlbmFtZSwgJ3diJykNCiAgICAgICAgYXJjaGl2ZS5zZWVrKG9mZnNldCkNCg0KICAgICAgICAjIEJ1aWxkIG91ciBvd24gaW5kZXhlcyB3aGlsZSB3cml0aW5nIGZpbGVzIHRvIHRoZSBhcmNoaXZlLg0KICAgICAgICBpbmRleGVzID0ge30NCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdXcml0aW5nIGZpbGVzIHRvIGFyY2hpdmUgZmlsZS4uLicpDQogICAgICAgIGZvciBmaWxlLCBjb250ZW50IGluIGZpbGVzLml0ZW1zKCk6DQogICAgICAgICAgICAjIEdlbmVyYXRlIHJhbmRvbSBwYWRkaW5nLCBmb3Igd2hhdGV2ZXIgcmVhc29uLg0KICAgICAgICAgICAgaWYgc2VsZi5wYWRsZW5ndGggPiAwOg0KICAgICAgICAgICAgICAgIHBhZGRpbmcgPSBzZWxmLmdlbmVyYXRlX3BhZGRpbmcoKQ0KICAgICAgICAgICAgICAgIGFyY2hpdmUud3JpdGUocGFkZGluZykNCiAgICAgICAgICAgICAgICBvZmZzZXQgKz0gbGVuKHBhZGRpbmcpDQoNCiAgICAgICAgICAgIGFyY2hpdmUud3JpdGUoY29udGVudCkNCiAgICAgICAgICAgICMgVXBkYXRlIGluZGV4Lg0KICAgICAgICAgICAgaWYgc2VsZi52ZXJzaW9uID09IDM6DQogICAgICAgICAgICAgICAgaW5kZXhlc1tmaWxlXSA9IFsgKG9mZnNldCBeIHNlbGYua2V5LCBsZW4oY29udGVudCkgXiBzZWxmLmtleSkgXQ0KICAgICAgICAgICAgZWxpZiBzZWxmLnZlcnNpb24gPT0gMjoNCiAgICAgICAgICAgICAgICBpbmRleGVzW2ZpbGVdID0gWyAob2Zmc2V0LCBsZW4oY29udGVudCkpIF0NCiAgICAgICAgICAgIG9mZnNldCArPSBsZW4oY29udGVudCkNCg0KICAgICAgICAjIFdyaXRlIHRoZSBpbmRleGVzLg0KICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1dyaXRpbmcgYXJjaGl2ZSBpbmRleCB0byBhcmNoaXZlIGZpbGUuLi4nKQ0KICAgICAgICBhcmNoaXZlLndyaXRlKGNvZGVjcy5lbmNvZGUocGlja2xlLmR1bXBzKGluZGV4ZXMsIHNlbGYuUElDS0xFX1BST1RPQ09MKSwgJ3psaWInKSkNCiAgICAgICAgIyBOb3cgd3JpdGUgdGhlIGhlYWRlci4NCiAgICAgICAgc2VsZi52ZXJib3NlX3ByaW50KCdXcml0aW5nIGhlYWRlciB0byBhcmNoaXZlIGZpbGUuLi4gKHZlcnNpb24gPSBSUEF2ezB9KScuZm9ybWF0KHNlbGYudmVyc2lvbikpDQogICAgICAgIGFyY2hpdmUuc2VlaygwKQ0KICAgICAgICBpZiBzZWxmLnZlcnNpb24gPT0gMzoNCiAgICAgICAgICAgIGFyY2hpdmUud3JpdGUoY29kZWNzLmVuY29kZSgne317OjAxNnh9IHs6MDh4fVxuJy5mb3JtYXQoc2VsZi5SUEEzX01BR0lDLCBvZmZzZXQsIHNlbGYua2V5KSkpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBhcmNoaXZlLndyaXRlKGNvZGVjcy5lbmNvZGUoJ3t9ezowMTZ4fVxuJy5mb3JtYXQoc2VsZi5SUEEyX01BR0lDLCBvZmZzZXQpKSkNCiAgICAgICAgIyBXZSdyZSBkb25lLCBjbG9zZSBpdC4NCiAgICAgICAgYXJjaGl2ZS5jbG9zZSgpDQoNCiAgICAgICAgIyBSZWxvYWQgdGhlIGZpbGUgaW4gb3VyIGlubmVyIGRhdGFiYXNlLg0KICAgICAgICBzZWxmLmxvYWQoZmlsZW5hbWUpDQoNCiAgICBkZWYgZXh0cmFjdF9mYXN0KHNlbGYsIG91dHB1dCwgZmlsZXM9Tm9uZSk6DQogICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKG91dHB1dCk6DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgb3MubWFrZWRpcnMob3V0cHV0KQ0KICAgICAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICAgICAgaWYgbm90IG9zLnBhdGguaXNkaXIob3V0cHV0KToNCiAgICAgICAgICAgICAgICAgICAgcmFpc2UNCg0KICAgICAgICBpZiBmaWxlczoNCiAgICAgICAgICAgIGZvciBmaWxlbmFtZSBpbiBmaWxlczoNCiAgICAgICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6DQogICAgICAgICAgICAgICAgICAgIChvdXRmaWxlLCBmaWxlbmFtZSkgPSBmaWxlbmFtZS5zcGxpdCgnPScsIDIpDQogICAgICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBjb250ZW50cyA9IHNlbGYucmVhZChmaWxlbmFtZSkNCiAgICAgICAgICAgICAgICAgICAgb3V0X3BhdGggPSBvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKQ0KICAgICAgICAgICAgICAgICAgICBvdXRfZGlyID0gb3MucGF0aC5kaXJuYW1lKG91dF9wYXRoKQ0KICAgICAgICAgICAgICAgICAgICBpZiBvdXRfZGlyIGFuZCBub3Qgb3MucGF0aC5pc2RpcihvdXRfZGlyKToNCiAgICAgICAgICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKG91dF9kaXIpDQogICAgICAgICAgICAgICAgICAgIHdpdGggb3BlbihvdXRfcGF0aCwgJ3diJykgYXMgZmlsZToNCiAgICAgICAgICAgICAgICAgICAgICAgIGZpbGUud3JpdGUoY29udGVudHMpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgICAgIHJldHVybg0KDQogICAgICAgIGl0ZW1zID0gW10NCiAgICAgICAgZGlycyA9IHNldCgpDQogICAgICAgIGZvciBmaWxlbmFtZSwgZW50cmllcyBpbiBzZWxmLmluZGV4ZXMuaXRlbXMoKToNCiAgICAgICAgICAgIG91dF9wYXRoID0gb3MucGF0aC5qb2luKG91dHB1dCwgZmlsZW5hbWUpDQogICAgICAgICAgICBkaXJzLmFkZChvcy5wYXRoLmRpcm5hbWUob3V0X3BhdGgpKQ0KICAgICAgICAgICAgZW50cnkgPSBlbnRyaWVzWzBdDQogICAgICAgICAgICBpZiBsZW4oZW50cnkpID09IDM6DQogICAgICAgICAgICAgICAgb2Zmc2V0LCBsZW5ndGgsIHByZWZpeCA9IGVudHJ5DQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIG9mZnNldCwgbGVuZ3RoID0gZW50cnkNCiAgICAgICAgICAgICAgICBwcmVmaXggPSBiJycNCiAgICAgICAgICAgIGl0ZW1zLmFwcGVuZCgob2Zmc2V0LCBsZW5ndGgsIHByZWZpeCwgb3V0X3BhdGgsIGZpbGVuYW1lKSkNCg0KICAgICAgICBmb3IgZCBpbiBzb3J0ZWQoZGlycyk6DQogICAgICAgICAgICBpZiBkIGFuZCBub3Qgb3MucGF0aC5pc2RpcihkKToNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIG9zLm1ha2VkaXJzKGQpDQogICAgICAgICAgICAgICAgZXhjZXB0IE9TRXJyb3I6DQogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGQpOg0KICAgICAgICAgICAgICAgICAgICAgICAgcmFpc2UNCg0KICAgICAgICBpdGVtcy5zb3J0KGtleT1sYW1iZGEgeDogeFswXSkNCiAgICAgICAgaCA9IHNlbGYuaGFuZGxlDQoNCiAgICAgICAgaWYgbGVuKGl0ZW1zKSA8PSA0Og0KICAgICAgICAgICAgZm9yIG9mZnNldCwgbGVuZ3RoLCBwcmVmaXgsIG91dF9wYXRoLCBmaWxlbmFtZSBpbiBpdGVtczoNCiAgICAgICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgICAgIGguc2VlayhvZmZzZXQpDQogICAgICAgICAgICAgICAgICAgIHBmeCA9IF91bm1hbmdsZShwcmVmaXgpIGlmIHByZWZpeCBlbHNlIGInJw0KICAgICAgICAgICAgICAgICAgICBkYXRhID0gcGZ4ICsgaC5yZWFkKGxlbmd0aCAtIGxlbihwZngpKQ0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIHdmOg0KICAgICAgICAgICAgICAgICAgICAgICAgd2Yud3JpdGUoZGF0YSkNCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgcmV0dXJuDQoNCiAgICAgICAgcSA9IGRlcXVlKCkNCiAgICAgICAgY29uZCA9IHRocmVhZGluZy5Db25kaXRpb24oKQ0KICAgICAgICBzdGF0ZSA9IFtGYWxzZSwgMF0NCiAgICAgICAgTUFYX0lURU1TID0gMzINCiAgICAgICAgTUFYX0JZVEVTID0gNjcxMDg4NjQNCg0KICAgICAgICBkZWYgd3JpdGVyKCk6DQogICAgICAgICAgICB3aGlsZSBUcnVlOg0KICAgICAgICAgICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgICAgICAgICAgd2hpbGUgbm90IHEgYW5kIG5vdCBzdGF0ZVswXToNCiAgICAgICAgICAgICAgICAgICAgICAgIGNvbmQud2FpdCgpDQogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBxOg0KICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgICAgICAgICAgICAgIG91dF9wYXRoLCBkYXRhLCBmaWxlbmFtZSA9IHEucG9wbGVmdCgpDQogICAgICAgICAgICAgICAgICAgIHN0YXRlWzFdIC09IGxlbihkYXRhKQ0KICAgICAg"
            <nul set /p="ICAgICAgICAgICAgICBjb25kLm5vdGlmeSgpDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4ob3V0X3BhdGgsICd3YicpIGFzIHdmOg0KICAgICAgICAgICAgICAgICAgICAgICAgd2Yud3JpdGUoZGF0YSkNCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZXh0cmFjdCBmaWxlIHswfSBmcm9tIGFyY2hpdmU6IHsxfScuZm9ybWF0KGZpbGVuYW1lLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KDQogICAgICAgIHRocmVhZHMgPSBbdGhyZWFkaW5nLlRocmVhZCh0YXJnZXQ9d3JpdGVyKSBmb3IgXyBpbiByYW5nZSg2KV0NCiAgICAgICAgZm9yIHQgaW4gdGhyZWFkczoNCiAgICAgICAgICAgIHQuc3RhcnQoKQ0KDQogICAgICAgIGZvciBvZmZzZXQsIGxlbmd0aCwgcHJlZml4LCBvdXRfcGF0aCwgZmlsZW5hbWUgaW4gaXRlbXM6DQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgaWYgc2VsZi52ZXJib3NlOg0KICAgICAgICAgICAgICAgICAgICBzZWxmLnZlcmJvc2VfcHJpbnQoJ1JlYWRpbmcgZmlsZSB7MH0gZnJvbSBkYXRhIGZpbGUgezF9Li4uIChvZmZzZXQgPSB7Mn0sIGxlbmd0aCA9IHszfSBieXRlcyknLmZvcm1hdCgNCiAgICAgICAgICAgICAgICAgICAgICAgIF9wcmludGFibGUoZmlsZW5hbWUpLCBzZWxmLmZpbGUsIG9mZnNldCwgbGVuZ3RoKSkNCiAgICAgICAgICAgICAgICBoLnNlZWsob2Zmc2V0KQ0KICAgICAgICAgICAgICAgIHBmeCA9IF91bm1hbmdsZShwcmVmaXgpIGlmIHByZWZpeCBlbHNlIGInJw0KICAgICAgICAgICAgICAgIGRhdGEgPSBwZnggKyBoLnJlYWQobGVuZ3RoIC0gbGVuKHBmeCkpDQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBleHRyYWN0IGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIGRsZW4gPSBsZW4oZGF0YSkNCiAgICAgICAgICAgIHdpdGggY29uZDoNCiAgICAgICAgICAgICAgICB3aGlsZSBsZW4ocSkgPj0gTUFYX0lURU1TIG9yIChxIGFuZCBzdGF0ZVsxXSA+PSBNQVhfQllURVMpOg0KICAgICAgICAgICAgICAgICAgICBjb25kLndhaXQoKQ0KICAgICAgICAgICAgICAgIHEuYXBwZW5kKChvdXRfcGF0aCwgZGF0YSwgZmlsZW5hbWUpKQ0KICAgICAgICAgICAgICAgIHN0YXRlWzFdICs9IGRsZW4NCiAgICAgICAgICAgICAgICBjb25kLm5vdGlmeSgpDQoNCiAgICAgICAgd2l0aCBjb25kOg0KICAgICAgICAgICAgc3RhdGVbMF0gPSBUcnVlDQogICAgICAgICAgICBjb25kLm5vdGlmeV9hbGwoKQ0KICAgICAgICBmb3IgdCBpbiB0aHJlYWRzOg0KICAgICAgICAgICAgdC5qb2luKCkNCg0KaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoNCiAgICBpZiBsZW4oc3lzLmFyZ3YpID09IDUgYW5kIHN5cy5hcmd2WzFdID09ICctbycgYW5kIHN5cy5hcmd2WzNdID09ICcteCc6DQogICAgICAgIG91dHB1dCA9IF91bmljb2RlKHN5cy5hcmd2WzJdKQ0KICAgICAgICBhcmNoaXZlX3BhdGggPSBfdW5pY29kZShzeXMuYXJndls0XSkNCiAgICAgICAgdHJ5Og0KICAgICAgICAgICAgYXJjaGl2ZSA9IFJlblB5QXJjaGl2ZShhcmNoaXZlX3BhdGgpDQogICAgICAgIGV4Y2VwdCBWYWx1ZUVycm9yIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxlIHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICAgICAgc3lzLmV4aXQoMikNCiAgICAgICAgZXhjZXB0IElPRXJyb3IgYXMgZToNCiAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3Qgb3BlbiBhcmNoaXZlIGZpbGUgezB9IGZvciByZWFkaW5nOiB7MX0nLmZvcm1hdChhcmNoaXZlX3BhdGgsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgICAgICBzeXMuZXhpdCgxKQ0KICAgICAgICBhcmNoaXZlLmV4dHJhY3RfZmFzdChvdXRwdXQpDQogICAgICAgIGlmIGFyY2hpdmUuaGFuZGxlIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgYXJjaGl2ZS5oYW5kbGUuY2xvc2UoKQ0KICAgICAgICAgICAgYXJjaGl2ZS5oYW5kbGUgPSBOb25lDQogICAgICAgIHN5cy5leGl0KDApDQoNCiAgICBpbXBvcnQgYXJncGFyc2UNCg0KICAgIHBhcnNlciA9IGFyZ3BhcnNlLkFyZ3VtZW50UGFyc2VyKA0KICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzLicsDQogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sIC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLA0KICAgICAgICBhZGRfaGVscD1GYWxzZSkNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCdmaWxlcycsIG1ldGF2YXI9J0ZJTEUnLCBuYXJncz0nKicsIGFjdGlvbj0nYXBwZW5kJywgaGVscD0nWmVybyBvciBtb3JlIGZpbGVzIHRvIG9wZXJhdGUgb24uJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgZmlsZXMgaW4gYXJjaGl2ZSBBUkNISVZFLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXgnLCAnLS1leHRyYWN0JywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nRXh0cmFjdCBGSUxFcyBmcm9tIEFSQ0hJVkUuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctYycsICctLWNyZWF0ZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0NyZWF0aXZlIEFSQ0hJVkUgZnJvbSBGSUxFcy4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1kJywgJy0tZGVsZXRlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nRGVsZXRlIEZJTEVzIGZyb20gQVJDSElWRS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1hJywgJy0tYXBwZW5kJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQXBwZW5kIEZJTEVzIHRvIEFSQ0hJVkUuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0yJywgJy0tdHdvJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nVXNlIHRoZSBSUEF2MiBmb3JtYXQgZm9yIGNyZWF0aW5nL2FwcGVuZGluZyB0byBhcmNoaXZlcy4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0zJywgJy0tdGhyZWUnLCBhY3Rpb249J3N0b3JlX3RydWUnLCBoZWxwPSdVc2UgdGhlIFJQQXYzIGZvcm1hdCBmb3IgY3JlYXRpbmcvYXBwZW5kaW5nIHRvIGFyY2hpdmVzIChkZWZhdWx0KS4nKQ0KDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWsnLCAnLS1rZXknLCBtZXRhdmFyPSdLRVknLCBoZWxwPSdUaGUgb2JmdXNjYXRpb24ga2V5IHVzZWQgZm9yIGNyZWF0aW5nIFJQQXYzIGFyY2hpdmVzLCBpbiBoZXhhZGVjaW1hbCAoZGVmYXVsdDogMHhERUFEQkVFRikuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctcCcsICctLXBhZGRpbmcnLCBtZXRhdmFyPSdDT1VOVCcsIGhlbHA9J1RoZSBtYXhpbXVtIG51bWJlciBvZiBieXRlcyBvZiBwYWRkaW5nIHRvIGFkZCBiZXR3ZWVuIGZpbGVzIChkZWZhdWx0OiAwKS4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1vJywgJy0tb3V0ZmlsZScsIGhlbHA9J0FuIGFsdGVybmF0aXZlIG91dHB1dCBhcmNoaXZlIGZpbGUgd2hlbiBhcHBlbmRpbmcgdG8gb3IgZGVsZXRpbmcgZnJvbSBhcmNoaXZlcywgb3Igb3V0cHV0IGRpcmVjdG9yeSB3aGVuIGV4dHJhY3RpbmcuJykNCg0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy12JywgJy0tdmVyYm9zZScsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0JlIGEgYml0IG1vcmUgdmVyYm9zZSB3aGlsZSBwZXJmb3JtaW5nIG9wZXJhdGlvbnMuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctVicsICctLXZlcnNpb24nLCBhY3Rpb249J3ZlcnNpb24nLCB2ZXJzaW9uPSdycGF0b29sIHYwLjgnLCBoZWxwPSdTaG93IHZlcnNpb24gaW5mb3JtYXRpb24uJykNCiAgICBhcmd1bWVudHMgPSBwYXJzZXIucGFyc2VfYXJncygpDQoNCiAgICAjIERldGVybWluZSBSUEEgdmVyc2lvbi4NCiAgICBpZiBhcmd1bWVudHMudHdvOg0KICAgICAgICB2ZXJzaW9uID0gMg0KICAgIGVsc2U6DQogICAgICAgIHZlcnNpb24gPSAzDQoNCiAgICAjIERldGVybWluZSBSUEF2MyBrZXkuDQogICAgaWYgJ2tleScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMua2V5IGlzIG5vdCBOb25lOg0KICAgICAgICBrZXkgPSBpbnQoYXJndW1lbnRzLmtleSwgMTYpDQogICAgZWxzZToNCiAgICAgICAga2V5ID0gMHhERUFEQkVFRg0KDQogICAgIyBEZXRlcm1pbmUgcGFkZGluZyBieXRlcy4NCiAgICBpZiAncGFkZGluZycgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMucGFkZGluZyBpcyBub3QgTm9uZToNCiAgICAgICAgcGFkZGluZyA9IGludChhcmd1bWVudHMucGFkZGluZykNCiAgICBlbHNlOg0KICAgICAgICBwYWRkaW5nID0gMA0KDQogICAgIyBEZXRlcm1pbmUgb3V0cHV0IGZpbGUvZGlyZWN0b3J5IGFuZCBpbnB1dCBhcmNoaXZlDQogICAgaWYgYXJndW1lbnRzLmNyZWF0ZToNCiAgICAgICAgYXJjaGl2ZSA9IE5vbmUNCiAgICAgICAgb3V0cHV0ID0gX3VuaWNvZGUoYXJndW1lbnRzLmFyY2hpdmUpDQogICAgZWxzZToNCiAgICAgICAgYXJjaGl2ZSA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KICAgICAgICBpZiAnb3V0ZmlsZScgaW4gYXJndW1lbnRzIGFuZCBhcmd1bWVudHMub3V0ZmlsZSBpcyBub3QgTm9uZToNCiAgICAgICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5vdXRmaWxlKQ0KICAgICAgICBlbHNlOg0KICAgICAgICAgICAgIyBEZWZhdWx0IG91dHB1dCBkaXJlY3RvcnkgZm9yIGV4dHJhY3Rpb24gaXMgdGhlIGN1cnJlbnQgZGlyZWN0b3J5Lg0KICAgICAgICAgICAgaWYgYXJndW1lbnRzLmV4dHJhY3Q6DQogICAgICAgICAgICAgICAgb3V0cHV0ID0gJy4nDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIG91dHB1dCA9IF91bmljb2RlKGFyZ3VtZW50cy5hcmNoaXZlKQ0KDQogICAgIyBOb3JtYWxpemUgZmlsZXMuDQogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6DQogICAgICAgIGFyZ3VtZW50cy5maWxlcyA9IGFyZ3VtZW50cy5maWxlc1swXQ0KDQogICAgdHJ5Og0KICAgICAgICBhcmNoaXZlID0gUmVuUHlBcmNoaXZlKGFyY2hpdmUsIHBhZGxlbmd0aD1wYWRkaW5nLCBrZXk9a2V5LCB2ZXJzaW9uPXZlcnNpb24sIHZlcmJvc2U9YXJndW1lbnRzLnZlcmJvc2UpDQogICAgZXhjZXB0IFZhbHVlRXJyb3IgYXMgZToNCiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDIpDQogICAgZXhjZXB0IElPRXJyb3IgYXMgZToNCiAgICAgICAgcHJpbnQoJ0NvdWxkIG5vdCBvcGVuIGFyY2hpdmUgZmlsZSB7MH0gZm9yIHJlYWRpbmc6IHsxfScuZm9ybWF0KGFyY2hpdmUs"
            <nul set /p="IGUpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICBpZiBhcmd1bWVudHMuY3JlYXRlIG9yIGFyZ3VtZW50cy5hcHBlbmQ6DQogICAgICAgICMgV2UgbmVlZCB0aGlzIHNlcGVyYXRlIGZ1bmN0aW9uIHRvIHJlY3Vyc2l2ZWx5IHByb2Nlc3MgZGlyZWN0b3JpZXMuDQogICAgICAgIGRlZiBhZGRfZmlsZShmaWxlbmFtZSk6DQogICAgICAgICAgICAjIElmIHRoZSBhcmNoaXZlIHBhdGggZGlmZmVycyBmcm9tIHRoZSBhY3R1YWwgZmlsZSBwYXRoLCBhcyBnaXZlbiBpbiB0aGUgYXJndW1lbnQsDQogICAgICAgICAgICAjIGV4dHJhY3QgdGhlIGFyY2hpdmUgcGF0aCBhbmQgYWN0dWFsIGZpbGUgcGF0aC4NCiAgICAgICAgICAgIGlmIGZpbGVuYW1lLmZpbmQoJz0nKSAhPSAtMToNCiAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBvdXRmaWxlID0gZmlsZW5hbWUNCg0KICAgICAgICAgICAgaWYgb3MucGF0aC5pc2RpcihmaWxlbmFtZSk6DQogICAgICAgICAgICAgICAgZm9yIGZpbGUgaW4gb3MubGlzdGRpcihmaWxlbmFtZSk6DQogICAgICAgICAgICAgICAgICAgICMgV2UgbmVlZCB0byBkbyB0aGlzIGluIG9yZGVyIHRvIG1haW50YWluIGEgcG9zc2libGUgQVJDSElWRT1SRUFMIG1hcHBpbmcgYmV0d2VlbiBkaXJlY3Rvcmllcy4NCiAgICAgICAgICAgICAgICAgICAgYWRkX2ZpbGUob3V0ZmlsZSArIG9zLnNlcCArIGZpbGUgKyAnPScgKyBmaWxlbmFtZSArIG9zLnNlcCArIGZpbGUpDQogICAgICAgICAgICBlbHNlOg0KICAgICAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZpbGVuYW1lLCAncmInKSBhcyBmaWxlOg0KICAgICAgICAgICAgICAgICAgICAgICAgYXJjaGl2ZS5hZGQob3V0ZmlsZSwgZmlsZS5yZWFkKCkpDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGFkZCBmaWxlIHswfSB0byBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikNCg0KICAgICAgICAjIEl0ZXJhdGUgb3ZlciB0aGUgZ2l2ZW4gZmlsZXMgdG8gYWRkIHRvIGFyY2hpdmUuDQogICAgICAgIGZvciBmaWxlbmFtZSBpbiBhcmd1bWVudHMuZmlsZXM6DQogICAgICAgICAgICBhZGRfZmlsZShfdW5pY29kZShmaWxlbmFtZSkpDQoNCiAgICAgICAgIyBTZXQgdmVyc2lvbiBmb3Igc2F2aW5nLCBhbmQgc2F2ZS4NCiAgICAgICAgYXJjaGl2ZS52ZXJzaW9uID0gdmVyc2lvbg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBhcmNoaXZlLnNhdmUob3V0cHV0KQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IHNhdmUgYXJjaGl2ZSBmaWxlOiB7MH0nLmZvcm1hdChlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgIGVsaWYgYXJndW1lbnRzLmRlbGV0ZToNCiAgICAgICAgIyBJdGVyYXRlIG92ZXIgdGhlIGdpdmVuIGZpbGVzIHRvIGRlbGV0ZSBmcm9tIHRoZSBhcmNoaXZlLg0KICAgICAgICBmb3IgZmlsZW5hbWUgaW4gYXJndW1lbnRzLmZpbGVzOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGFyY2hpdmUucmVtb3ZlKGZpbGVuYW1lKQ0KICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOg0KICAgICAgICAgICAgICAgIHByaW50KCdDb3VsZCBub3QgZGVsZXRlIGZpbGUgezB9IGZyb20gYXJjaGl2ZTogezF9Jy5mb3JtYXQoZmlsZW5hbWUsIGUpLCBmaWxlPXN5cy5zdGRlcnIpDQoNCiAgICAgICAgIyBTZXQgdmVyc2lvbiBmb3Igc2F2aW5nLCBhbmQgc2F2ZS4NCiAgICAgICAgYXJjaGl2ZS52ZXJzaW9uID0gdmVyc2lvbg0KICAgICAgICB0cnk6DQogICAgICAgICAgICBhcmNoaXZlLnNhdmUob3V0cHV0KQ0KICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6DQogICAgICAgICAgICBwcmludCgnQ291bGQgbm90IHNhdmUgYXJjaGl2ZSBmaWxlOiB7MH0nLmZvcm1hdChlKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgIGVsaWYgYXJndW1lbnRzLmV4dHJhY3Q6DQogICAgICAgIGFyY2hpdmUuZXh0cmFjdF9mYXN0KG91dHB1dCwgYXJndW1lbnRzLmZpbGVzIGlmIGxlbihhcmd1bWVudHMuZmlsZXMpID4gMCBlbHNlIE5vbmUpDQogICAgZWxpZiBhcmd1bWVudHMubGlzdDoNCiAgICAgICAgIyBQcmludCB0aGUgc29ydGVkIGZpbGUgbGlzdC4NCiAgICAgICAgbGlzdCA9IGFyY2hpdmUubGlzdCgpDQogICAgICAgIGxpc3Quc29ydCgpDQogICAgICAgIGZvciBmaWxlIGluIGxpc3Q6DQogICAgICAgICAgICBwcmludChmaWxlKQ0KICAgIGVsc2U6DQogICAgICAgIHByaW50KCdObyBvcGVyYXRpb24gZ2l2ZW4gOignKQ0KICAgICAgICBwcmludCgnVXNlIHswfSAtLWhlbHAgZm9yIHVzYWdlIGRldGFpbHMuJy5mb3JtYXQoc3lzLmFyZ3ZbMF0pKQ0KDQo="
        )
    ) else (
        >"%rpatool%.b64" (
            <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24KaW1wb3J0IHN5cwppbXBvcnQgb3MKCmltcG9ydCByZW5weQp0cnk6CiAgICBpbXBvcnQgcmVucHkuZXJyb3IKZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOgogICAgaWYgb3MuZW52aXJvbi5nZXQoJ1JQQVRPT0xfREVCVUcnKToKICAgICAgICBwcmludCgnREVCVUc6IGltcG9ydCByZW5weS5lcnJvciBmYWlsZWQ6IHswIXJ9Jy5mb3JtYXQoZSkpCmltcG9ydCByZW5weS5vYmplY3QKaW1wb3J0IHJlbnB5LmNvbmZpZwppbXBvcnQgcmVucHkubG9hZGVyCnRyeToKICAgIGltcG9ydCByZW5weS51dGlsCmV4Y2VwdDoKICAgIHBhc3MKCgpjbGFzcyBSZW5QeUFyY2hpdmU6CiAgICBmaWxlID0gTm9uZQogICAgaGFuZGxlID0gTm9uZQoKICAgIGZpbGVzID0ge30KICAgIGluZGV4ZXMgPSB7fQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlKToKICAgICAgICBzZWxmLmxvYWQoZmlsZSkKCiAgICAjIENvbnZlcnRzIGEgZmlsZW5hbWUgdG8gYXJjaGl2ZSBmb3JtYXQuCiAgICBkZWYgY29udmVydF9maWxlbmFtZShzZWxmLCBmaWxlbmFtZSk6CiAgICAgICAgKGRyaXZlLCBmaWxlbmFtZSkgPSBvcy5wYXRoLnNwbGl0ZHJpdmUob3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykpCiAgICAgICAgcmV0dXJuIGZpbGVuYW1lCgogICAgIyBMaXN0IGZpbGVzIGluIGFyY2hpdmUgYW5kIGN1cnJlbnQgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiBsaXN0KHNlbGYpOgogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcykKCiAgICAjIFJlYWQgZmlsZSBmcm9tIGFyY2hpdmUgb3IgaW50ZXJuYWwgc3RvcmFnZS4KICAgIGRlZiByZWFkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBmaWxlbmFtZSA9IHNlbGYuY29udmVydF9maWxlbmFtZShmaWxlbmFtZSkKICAgICAgICBpZiBmaWxlbmFtZSAhPSAnLicgYW5kIGlzaW5zdGFuY2Uoc2VsZi5pbmRleGVzW2ZpbGVuYW1lXSwgbGlzdCk6CiAgICAgICAgICAgIGlmIGhhc2F0dHIocmVucHkubG9hZGVyLCAibG9hZF9mcm9tX2FyY2hpdmUiKToKICAgICAgICAgICAgICAgIHN1YmZpbGUgPSByZW5weS5sb2FkZXIubG9hZF9mcm9tX2FyY2hpdmUoZmlsZW5hbWUpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShmaWxlbmFtZSkKICAgICAgICAgICAgcmV0dXJuIHN1YmZpbGUucmVhZCgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAjIExvYWQgYXJjaGl2ZS4KICAgIGRlZiBsb2FkKHNlbGYsIGZpbGVuYW1lKToKICAgICAgICBzZWxmLmZpbGUgPSBmaWxlbmFtZQogICAgICAgIHNlbGYuZmlsZXMgPSB7fQogICAgICAgIHNlbGYuaW5kZXhlcyA9IHt9CiAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgJ3JiJykKICAgICAgICBoZWFkZXIgPSBzZWxmLmhhbmRsZS5yZWFkKDgpCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlaygwKQogICAgICAgIGlmIG5vdCAoaGVhZGVyLnN0YXJ0c3dpdGgoYidSUEEtJykgb3IgaGVhZGVyLnN0YXJ0c3dpdGgoYidTVkFDLScpIG9yIGhlYWRlci5zdGFydHN3aXRoKGInUldBLTMuMCAnKSk6CiAgICAgICAgICAgIHN5cy5leGl0KDIpCgogICAgICAgIGFic19wYXRoID0gb3MucGF0aC5yZWFscGF0aChmaWxlbmFtZSkKICAgICAgICBhcmNoaXZlX2RpciA9IG9zLnBhdGguZGlybmFtZShhYnNfcGF0aCkKICAgICAgICBhcmNoaXZlX2Jhc2VuYW1lID0gb3MucGF0aC5iYXNlbmFtZShhYnNfcGF0aCkKICAgICAgICBiYXNlLCBleHQgPSBhcmNoaXZlX2Jhc2VuYW1lLnJzcGxpdCgiLiIsIDEpCgogICAgICAgICMgY29uZmlnLmFyY2hpdmVzIGxpc3RzIGFyY2hpdmUgYmFzZW5hbWVzICh3aXRob3V0IGV4dGVuc2lvbikgdGhhdAogICAgICAgICMgUmVuJ1B5IGlzIGFsbG93ZWQgdG8gdXNlOyBjb25maWcuc2VhcmNocGF0aCBpcyB3aGVyZSBpdCBsb29rcyBmb3IKICAgICAgICAjIGFyY2hpdmUgZmlsZXMgYW5kIG90aGVyIGFzc2V0cy4KICAgICAgICByZW5weS5jb25maWcuYXJjaGl2ZXMuYXBwZW5kKGJhc2UpCiAgICAgICAgcmVucHkuY29uZmlnLnNlYXJjaHBhdGggPSBbYXJjaGl2ZV9kaXJdCiAgICAgICAgcmVucHkuY29uZmlnLmJhc2VkaXIgPSBvcy5wYXRoLmRpcm5hbWUoYXJjaGl2ZV9kaXIpCgogICAgICAgICMgTmV3ZXIgUmVuJ1B5IGJ1aWxkcyAoOC41Kykgbm8gbG9uZ2VyIGhhdmUgaW5kZXhfYXJjaGl2ZXMoKSBzY2FuCiAgICAgICAgIyB0aGUgc2VhcmNocGF0aCBpdHNlbGY6IGl0IG5vdyBvbmx5IHByb2Nlc3NlcyB0aGUgZ2xvYmFsIGFyY19maWxlcwogICAgICAgICMgbGlzdCwgd2hpY2ggbXVzdCBmaXJzdCBiZSBwb3B1bGF0ZWQgYnkgc2NhbmRpcmZpbGVzKCkgd2Fsa2luZyB0aGUKICAgICAgICAjIGZpbGVzeXN0ZW0gdmlhIHRoZSBzY2FuZGlyZmlsZXNfZnJvbV9maWxlc3lzdGVtIGNhbGxiYWNrLiBPbGRlcgogICAgICAgICMgYnVpbGRzIGRvbid0IGhhdmUgdGhpcyB0d28tc3RlcCBzcGxpdCwgc28gd2UgY2FsbCBpdCBvbmx5IGlmCiAgICAgICAgIyBhdmFpbGFibGUuCiAgICAgICAgaWYgaGFzYXR0cihyZW5weS5sb2FkZXIsICJzY2FuZGlyZmlsZXMiKToKICAgICAgICAgICAgcmVucHkubG9hZGVyLnNjYW5kaXJmaWxlcygpCgogICAgICAgIHJlbnB5LmxvYWRlci5pbmRleF9hcmNoaXZlcygpCgogICAgICAgICMgTG9vayB1cCB0aGUgbWF0Y2hpbmcgYXJjaGl2ZSBhbW9uZyB0aGUgb25lcyBpbmRleGVkIGJ5IFJlbidQeSwKICAgICAgICAjIGluc3RlYWQgb2YgYXNzdW1pbmcgYSBmaXhlZCBpbmRleCAodGhlIG9yaWdpbmFsIHNjcmlwdCBwaWNrZWQKICAgICAgICAjIHRoZSBhcmNoaXZlIGJhc2VkIG9uIGl0cyBwb3NpdGlvbiBpbiBhIGxpc3Qgb2Ygc2Nhbm5lZCBmaWxlcykuCiAgICAgICAgIyBOb3RlOiBvbiBuZXdlciBSZW4nUHkgYnVpbGRzLCByZW5weS5sb2FkZXIuYXJjaGl2ZXMgZW50cmllcyBhcmUKICAgICAgICAjIChmdWxsX2ZpbGVfcGF0aCwgaW5kZXgpIHR1cGxlcywgc28gd2UgY29tcGFyZSBhZ2FpbnN0IHRoZSBmdWxsCiAgICAgICAgIyBiYXNlbmFtZSAoaW5jbHVkaW5nIGV4dGVuc2lvbikgcmF0aGVyIHRoYW4gdGhlIGV4dGVuc2lvbi1sZXNzIGJhc2UuCiAgICAgICAgYXJjaGl2ZV9pbmRleCA9IE5vbmUKICAgICAgICBmb3IgaSwgKGFyY2hpdmVfYmFzZSwgXykgaW4gZW51bWVyYXRlKHJlbnB5LmxvYWRlci5hcmNoaXZlcyk6CiAgICAgICAgICAgIGlmIG9zLnBhdGguYmFzZW5hbWUoYXJjaGl2ZV9iYXNlKSBpbiAoYXJjaGl2ZV9iYXNlbmFtZSwgYmFzZSk6CiAgICAgICAgICAgICAgICBhcmNoaXZlX2luZGV4ID0gaQogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBpZiBhcmNoaXZlX2luZGV4IGlzIE5vbmU6CiAgICAgICAgICAgICMgRmFsbGJhY2s6IGlmIG9ubHkgb25lIGFyY2hpdmUgd2FzIGluZGV4ZWQsIHVzZSB0aGF0IG9uZS4KICAgICAgICAgICAgaWYgbGVuKHJlbnB5LmxvYWRlci5hcmNoaXZlcykgPT0gMToKICAgICAgICAgICAgICAgIGFyY2hpdmVfaW5kZXggPSAwCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpbmRleGVkID0gW2FbMF0gZm9yIGEgaW4gcmVucHkubG9hZGVyLmFyY2hpdmVzXQogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigKICAgICAgICAgICAgICAgICAgICAnY291bGQgbm90IGZpbmQgYXJjaGl2ZSAiezB9IiBhbW9uZyB0aGUgYXJjaGl2ZXMgaW5kZXhlZCBieSAnCiAgICAgICAgICAgICAgICAgICAgJ1JlblwnUHkuIExvb2tlZCBmb3IgYmFzZW5hbWUgInsxfSIgaW4gc2VhcmNocGF0aCAiezJ9Ii4gJwogICAgICAgICAgICAgICAgICAgICdBcmNoaXZlcyBSZW5cJ1B5IGFjdHVhbGx5IGluZGV4ZWQ6IHszfScuZm9ybWF0KAogICAgICAgICAgICAgICAgICAgICAgICBmaWxlbmFtZSwgYmFzZSwgYXJjaGl2ZV9kaXIsIGluZGV4ZWQpKQoKICAgICAgICBpdGVtcyA9IHJlbnB5LmxvYWRlci5hcmNoaXZlc1thcmNoaXZlX2luZGV4XVsxXS5pdGVtcygpCiAgICAgICAgZm9yIGZpbGUsIGluZGV4IGluIGl0ZW1zOgogICAgICAgICAgICBzZWxmLmluZGV4ZXNbZmlsZV0gPSBpbmRleAoKCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6CiAgICBpbXBvcnQgYXJncGFyc2UKCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigKICAgICAgICBkZXNjcmlwdGlvbj0nQSB0b29sIGZvciB3b3JraW5nIHdpdGggUmVuXCdQeSBhcmNoaXZlIGZpbGVzICh1c2VzIFJlblwnUHlcJ3MgaW50ZXJuYWwgbG9hZGVyLCBzdXBwb3J0cyBlbmNyeXB0ZWQvY3VzdG9tIGFyY2hpdmVzKS4nLAogICAgICAgIGVwaWxvZz0nVGhlIEZJTEUgYXJndW1lbnQgY2FuIG9wdGlvbmFsbHkgYmUgaW4gQVJDSElWRT1SRUFMIGZvcm1hdCwgbWFwcGluZyBhIGZpbGUgaW4gdGhlIGFyY2hpdmUgZmlsZSBzeXN0ZW0gdG8gYSBmaWxlIG9uIHlvdXIgcmVhbCBmaWxlIHN5c3RlbS4gQW4gZXhhbXBsZSBvZiB0aGlzOiBycGF0b29sX3JlbnB5LnB5IC14IHRlc3QucnBhIHNjcmlwdC5ycHljPS9ob21lL2Zvby90ZXN0LnJweWMnLAogICAgICAgIGFkZF9oZWxwPUZhbHNlKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2FyY2hpdmUnLCBtZXRhdmFyPSdBUkNISVZFJywgaGVscD0nVGhlIFJlblwncHkgYXJjaGl2ZSBmaWxlIHRvIG9wZXJhdGUgb24uJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJ2ZpbGVzJywgbWV0YXZhcj0nRklMRScsIG5hcmdzPScqJywgYWN0aW9uPSdhcHBlbmQnLCBoZWxwPSdaZXJvIG9yIG1vcmUgZmlsZXMgdG8gb3BlcmF0ZSBvbi4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0xpc3QgRklMRShTKSBpbiBhcmNoaXZlIEFSQ0hJVkUuJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy14JywgJy0tZXh0cmFjdCcsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsIGhlbHA9J0V4dHJhY3QgRklMRShTKSBmcm9tIEFSQ0hJVkUuJykKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsICctLW91dGZpbGUnLCBoZWxwPSdBbiBhbHRlcm5hdGl2ZSBvdXRwdXQgZGlyZWN0b3J5IHdoZW4gZXh0cmFjdGluZy4nKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1oJywgJy0taGVscCcsIGFjdGlvbj0naGVscCcsIGhlbHA9J1ByaW50IHRoaXMgaGVscCBhbmQgZXhpdC4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXYnLCAnLS12ZXJib3NlJywgYWN0aW9uPSdzdG9yZV90cnVlJywgaGVscD0nQmUgYSBiaXQgbW9yZSB2ZXJib3NlIHdoaWxlIHBlcmZvcm1pbmcgb3BlcmF0aW9ucy4nKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLVYnLCAnLS12ZXJzaW9uJywgYWN0aW9uPSd2ZXJzaW9uJywgdmVyc2lvbj0ncnBhdG9vbHYzLnB5IHYwLjEgKHJlbnB5LmxvYWRlciBiYWNrZW5kKScsIGhlbHA9J1Nob3cgdmVyc2lvbiBpbmZvcm1hdGlvbi4nKQoKICAgIGFyZ3VtZW50cyA9IHBhcnNlci5wYXJzZV9hcmdzKCkKCiAgICBhcmNoaXZlX3BhdGggPSBhcmd1bWVudHMuYXJjaGl2ZQoKICAgIGlmICdvdXRmaWxlJyBpbiBhcmd1bWVudHMgYW5kIGFyZ3VtZW50cy5vdXRmaWxlIGlzIG5vdCBOb25lOgogICAgICAgIG91dHB1dCA9IGFyZ3VtZW50cy5vdXRmaWxlCiAgICBlbHNlOgogICAgICAgIG91dHB1dCA9ICcuJwoKICAgICMgTm9ybWFsaXplIGZpbGVzLgogICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwIGFuZCBpc2luc3RhbmNlKGFyZ3VtZW50cy5maWxlc1swXSwgbGlzdCk6CiAgICAgICAgYXJndW1lbnRzLmZpbGVzID0gYXJndW1lbnRzLmZpbGVzWzBdCgogICAgdHJ5OgogICAgICAgIGFyY2hpdmUgPSBSZW5QeUFyY2hpdmUoYXJjaGl2ZV9wYXRoKQogICAgZXhjZXB0IElPRXJyb3IgYXMgZToKICAgICAgICBwcmludCgnQ291bGQgbm90IG9wZW4gYXJjaGl2ZSBmaWxl"
            <nul set /p="IHswfSBmb3IgcmVhZGluZzogezF9Jy5mb3JtYXQoYXJjaGl2ZV9wYXRoLCBlKSwgZmlsZT1zeXMuc3RkZXJyKQogICAgICAgIHN5cy5leGl0KDEpCgogICAgaWYgYXJndW1lbnRzLmV4dHJhY3Q6CiAgICAgICAgIyBFaXRoZXIgZXh0cmFjdCB0aGUgZ2l2ZW4gZmlsZXMsIG9yIGFsbCBmaWxlcyBpZiBubyBmaWxlcyBhcmUgZ2l2ZW4uCiAgICAgICAgaWYgbGVuKGFyZ3VtZW50cy5maWxlcykgPiAwOgogICAgICAgICAgICBmaWxlcyA9IGFyZ3VtZW50cy5maWxlcwogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGZpbGVzID0gYXJjaGl2ZS5saXN0KCkKCiAgICAgICAgIyBDcmVhdGUgb3V0cHV0IGRpcmVjdG9yeSBpZiBub3QgcHJlc2VudC4KICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMob3V0cHV0KToKICAgICAgICAgICAgb3MubWFrZWRpcnMob3V0cHV0KQogICAgICAgIGNyZWF0ZWRfZGlycyA9IHtvdXRwdXR9CgogICAgICAgICMgSXRlcmF0ZSBvdmVyIGZpbGVzIHRvIGV4dHJhY3QuCiAgICAgICAgZm9yIGZpbGVuYW1lIGluIGZpbGVzOgogICAgICAgICAgICBpZiBmaWxlbmFtZS5maW5kKCc9JykgIT0gLTE6CiAgICAgICAgICAgICAgICAob3V0ZmlsZSwgZmlsZW5hbWUpID0gZmlsZW5hbWUuc3BsaXQoJz0nLCAyKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgb3V0ZmlsZSA9IGZpbGVuYW1lCgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBpZiBhcmd1bWVudHMudmVyYm9zZToKICAgICAgICAgICAgICAgICAgICBwcmludCgnRXh0cmFjdGluZyB7MH0uLi4nLmZvcm1hdChmaWxlbmFtZSkpCgogICAgICAgICAgICAgICAgY29udGVudHMgPSBhcmNoaXZlLnJlYWQoZmlsZW5hbWUpCiAgICAgICAgICAgICAgICBpZiBjb250ZW50cyBpcyBOb25lOgogICAgICAgICAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoJ3RoZSByZXF1ZXN0ZWQgZmlsZSB7MH0gZG9lcyBub3QgZXhpc3QgaW4gdGhlIGdpdmVuIFJlblwnUHkgYXJjaGl2ZScuZm9ybWF0KGZpbGVuYW1lKSkKCiAgICAgICAgICAgICAgICAjIENyZWF0ZSBvdXRwdXQgZGlyZWN0b3J5IGZvciBmaWxlIGlmIG5vdCBwcmVzZW50LgogICAgICAgICAgICAgICAgZGVzdF9kaXIgPSBvcy5wYXRoLmRpcm5hbWUob3MucGF0aC5qb2luKG91dHB1dCwgb3V0ZmlsZSkpCiAgICAgICAgICAgICAgICBpZiBkZXN0X2RpciBhbmQgZGVzdF9kaXIgbm90IGluIGNyZWF0ZWRfZGlyczoKICAgICAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMoZGVzdF9kaXIpOgogICAgICAgICAgICAgICAgICAgICAgICBvcy5tYWtlZGlycyhkZXN0X2RpcikKICAgICAgICAgICAgICAgICAgICBjcmVhdGVkX2RpcnMuYWRkKGRlc3RfZGlyKQoKICAgICAgICAgICAgICAgIHdpdGggb3Blbihvcy5wYXRoLmpvaW4ob3V0cHV0LCBvdXRmaWxlKSwgJ3diJykgYXMgZmlsZToKICAgICAgICAgICAgICAgICAgICBmaWxlLndyaXRlKGNvbnRlbnRzKQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICBwcmludCgnQ291bGQgbm90IGV4dHJhY3QgZmlsZSB7MH0gZnJvbSBhcmNoaXZlOiB7MX0nLmZvcm1hdChmaWxlbmFtZSwgZSksIGZpbGU9c3lzLnN0ZGVycikKICAgIGVsaWYgYXJndW1lbnRzLmxpc3Q6CiAgICAgICAgIyBQcmludCB0aGUgc29ydGVkIGZpbGUgbGlzdC4KICAgICAgICBmaWxlX2xpc3QgPSBhcmNoaXZlLmxpc3QoKQogICAgICAgIGZpbGVfbGlzdC5zb3J0KCkKICAgICAgICBmb3IgZmlsZSBpbiBmaWxlX2xpc3Q6CiAgICAgICAgICAgIHByaW50KGZpbGUpCiAgICBlbHNlOgogICAgICAgIHByaW50KCdObyBvcGVyYXRpb24gZ2l2ZW4gOignKQogICAgICAgIHByaW50KCdVc2UgezB9IC0taGVscCBmb3IgdXNhZ2UgZGV0YWlscy4nLmZvcm1hdChzeXMuYXJndlswXSkpCg=="
        )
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
for /R "game" %%f in (*.%rpaExt%) do (
    set "currDir=%%~dpf"
    set "rpafile=%%~dpnf.%rpaExt%"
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
    if exist "!rpafile!" if not "!relativePath!" == "saves\persistent" (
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
                    if !OPTION! EQU 1 (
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
                        call :elog -n"%EMPTY%" "!extm21.%LNG%!%RES%"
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
                if !OPTION! EQU 1 (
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
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIE1hZGUgYnkgKFNNKSBha2EgSm9lTHVybWVsIEAgZjk1em9uZS50bw0KIyBUaGlzIHNjcmlwdCBpcyBsaWNlbnNlZCB1bmRlciBHTlUgR1BMIHYzIC0gc2VlIExJQ0VOU0UgZm9yIGRldGFpbHMNCiMNCiMgQ29tcGF0aWJsZSB3aXRoIFB5dGhvbiAyLjcgYW5kIFB5dGhvbiAzLnguDQojDQojIERlZmF1bHQgYmVoYXZpb3I6IGV4dHJhY3QgcmVndWxhciBSZW4nUHkgYXJjaGl2ZXMgKC5ycGEpLg0KIyBPcHRpb25hbCBmZWF0dXJlcywgb25seSB1c2VkIHdoZW4gdGhlIGNvcnJlc3BvbmRpbmcgZGF0YSBpcyBlbmNvdW50ZXJlZDoNCiMgICAtIC5qYXMgYXJjaGl2ZXMgICAgICAgICAgICAtPiBKQVNBcmNoaXZlSGFuZGxlckxvY2FsDQojICAgLSAiSUwiLWVuY3J5cHRlZCBmaWxlcyAgICAgLT4gZGV0ZWN0ZWQgdGhyb3VnaCB0aGVpciBtYWdpYyBoZWFkZXIgYW5kDQojICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZGVjcnlwdGVkIGxpa2UgdGhlIGdhbWUncyBsb2FkZXIgaG9vayBkb2VzDQoNCmZyb20gX19mdXR1cmVfXyBpbXBvcnQgcHJpbnRfZnVuY3Rpb24NCmltcG9ydCBzeXMNCmltcG9ydCBvcw0KaW1wb3J0IGFyZ3BhcnNlDQppbXBvcnQgaGFzaGxpYg0KaW1wb3J0IHBpY2tsZQ0KaW1wb3J0IHpsaWINCmltcG9ydCBzdHJ1Y3QNCmltcG9ydCBiaW5hc2NpaQ0KaW1wb3J0IHVuaWNvZGVkYXRhDQoNCnN5cy5wYXRoLmFwcGVuZCgnLi4nKQ0KdHJ5Og0KICAgIGltcG9ydCBtYWluICAjIG5vcWE6IEY0MDENCmV4Y2VwdDoNCiAgICBwYXNzDQoNCmltcG9ydCByZW5weS5vYmplY3QgICMgbm9xYTogRjQwMQ0KIyBSZWNlbnQgUmVuJ1B5ICg4LjQrKTogcmVucHkvY29uZmlnLnB5IHJlZmVyZW5jZXMgcmVucHkuZXJyb3IgaW4gYSB0eXBlDQojIGFubm90YXRpb24sIHNvIGl0IG11c3QgYmUgaW1wb3J0ZWQgYmVmb3JlIHJlbnB5LmNvbmZpZy4gTWlzc2luZyBvbiBvbGRlciB2ZXJzaW9ucy4NCnRyeToNCiAgICBpbXBvcnQgcmVucHkuZXJyb3IgICMgbm9xYTogRjQwMQ0KZXhjZXB0IEltcG9ydEVycm9yOg0KICAgIHBhc3MNCmltcG9ydCByZW5weS5jb25maWcNCmltcG9ydCByZW5weS5sb2FkZXINCnRyeToNCiAgICBpbXBvcnQgcmVucHkudXRpbCAgIyBub3FhOiBGNDAxDQpleGNlcHQ6DQogICAgcGFzcw0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIFB5dGhvbiAyIC8gMyBoZWxwZXJzDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KDQpfVEVYVCA9IHR5cGUodScnKQ0KDQoNCmRlZiBfdG9fYnl0ZXMocyk6DQogICAgaWYgaXNpbnN0YW5jZShzLCBieXRlcyk6DQogICAgICAgIHJldHVybiBzDQogICAgcmV0dXJuIHMuZW5jb2RlKCd1dGYtOCcsICdyZXBsYWNlJykNCg0KDQpfQ1JFQVRFRF9ESVJTID0gc2V0KCkNCg0KDQpkZWYgX21ha2VkaXJzKHBhdGgpOg0KICAgIGlmIG5vdCBwYXRoIG9yIHBhdGggaW4gX0NSRUFURURfRElSUzoNCiAgICAgICAgcmV0dXJuDQogICAgaWYgbm90IG9zLnBhdGguaXNkaXIocGF0aCk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIG9zLm1ha2VkaXJzKHBhdGgpDQogICAgICAgIGV4Y2VwdCBPU0Vycm9yOg0KICAgICAgICAgICAgaWYgbm90IG9zLnBhdGguaXNkaXIocGF0aCk6DQogICAgICAgICAgICAgICAgcmFpc2UNCiAgICBfQ1JFQVRFRF9ESVJTLmFkZChwYXRoKQ0KDQoNCmRlZiBfc2FmZV9qb2luKGJhc2UsIG5hbWUpOg0KICAgICIiIkpvaW4gcGF0aHMsIHJlZnVzaW5nIG5hbWVzIHRoYXQgd291bGQgZXNjYXBlIHRoZSBvdXRwdXQgZGlyZWN0b3J5LiIiIg0KICAgIG5hbWUgPSBuYW1lLnJlcGxhY2UoJ1xcJywgJy8nKQ0KICAgIHBhcnRzID0gW3AgZm9yIHAgaW4gbmFtZS5zcGxpdCgnLycpIGlmIHAgbm90IGluICgnJywgJy4nKV0NCiAgICBpZiBub3QgcGFydHMgb3IgJy4uJyBpbiBwYXJ0czoNCiAgICAgICAgcmV0dXJuIE5vbmUNCiAgICByZXR1cm4gb3MucGF0aC5qb2luKGJhc2UsICpwYXJ0cykNCg0KDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KIyBTSEFLRS0yNTY6IGhhc2hsaWIgd2hlbiBhdmFpbGFibGUgKFB5dGhvbiAzLjYrKSwgb3RoZXJ3aXNlIGEgcHVyZSBQeXRob24NCiMgaW1wbGVtZW50YXRpb24gKG5lZWRlZCBmb3IgUHl0aG9uIDIuNykuIFNsb3dlciwgYnV0IGdpdmVzIGlkZW50aWNhbCBvdXRwdXQuDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KDQpfTTY0ID0gMHhGRkZGRkZGRkZGRkZGRkZGDQoNCl9LRUNDQUtfUkMgPSBbDQogICAgMHgwMDAwMDAwMDAwMDAwMDAxLCAweDAwMDAwMDAwMDAwMDgwODIsIDB4ODAwMDAwMDAwMDAwODA4QSwNCiAgICAweDgwMDAwMDAwODAwMDgwMDAsIDB4MDAwMDAwMDAwMDAwODA4QiwgMHgwMDAwMDAwMDgwMDAwMDAxLA0KICAgIDB4ODAwMDAwMDA4MDAwODA4MSwgMHg4MDAwMDAwMDAwMDA4MDA5LCAweDAwMDAwMDAwMDAwMDAwOEEsDQogICAgMHgwMDAwMDAwMDAwMDAwMDg4LCAweDAwMDAwMDAwODAwMDgwMDksIDB4MDAwMDAwMDA4MDAwMDAwQSwNCiAgICAweDAwMDAwMDAwODAwMDgwOEIsIDB4ODAwMDAwMDAwMDAwMDA4QiwgMHg4MDAwMDAwMDAwMDA4MDg5LA0KICAgIDB4ODAwMDAwMDAwMDAwODAwMywgMHg4MDAwMDAwMDAwMDA4MDAyLCAweDgwMDAwMDAwMDAwMDAwODAsDQogICAgMHgwMDAwMDAwMDAwMDA4MDBBLCAweDgwMDAwMDAwODAwMDAwMEEsIDB4ODAwMDAwMDA4MDAwODA4MSwNCiAgICAweDgwMDAwMDAwMDAwMDgwODAsIDB4MDAwMDAwMDA4MDAwMDAwMSwgMHg4MDAwMDAwMDgwMDA4MDA4LA0KXQ0KDQpfS0VDQ0FLX1JPVCA9IFsNCiAgICBbMCwgMzYsIDMsIDQxLCAxOF0sDQogICAgWzEsIDQ0LCAxMCwgNDUsIDJdLA0KICAgIFs2MiwgNiwgNDMsIDE1LCA2MV0sDQogICAgWzI4LCA1NSwgMjUsIDIxLCA1Nl0sDQogICAgWzI3LCAyMCwgMzksIDgsIDE0XSwNCl0NCg0KDQpkZWYgX3JvbDY0KGEsIG4pOg0KICAgIG4gJT0gNjQNCiAgICBpZiBuID09IDA6DQogICAgICAgIHJldHVybiBhDQogICAgcmV0dXJuICgoYSA8PCBuKSB8IChhID4+ICg2NCAtIG4pKSkgJiBfTTY0DQoNCg0KZGVmIF9rZWNjYWtfZihsYW5lcyk6DQogICAgZm9yIHJuZCBpbiByYW5nZSgyNCk6DQogICAgICAgICMgdGhldGENCiAgICAgICAgYyA9IFtsYW5lc1t4XSBeIGxhbmVzW3ggKyA1XSBeIGxhbmVzW3ggKyAxMF0gXiBsYW5lc1t4ICsgMTVdIF4gbGFuZXNbeCArIDIwXQ0KICAgICAgICAgICAgIGZvciB4IGluIHJhbmdlKDUpXQ0KICAgICAgICBkID0gW2NbKHggLSAxKSAlIDVdIF4gX3JvbDY0KGNbKHggKyAxKSAlIDVdLCAxKSBmb3IgeCBpbiByYW5nZSg1KV0NCiAgICAgICAgbGFuZXMgPSBbbGFuZXNbaV0gXiBkW2kgJSA1XSBmb3IgaSBpbiByYW5nZSgyNSldDQogICAgICAgICMgcmhvICsgcGkNCiAgICAgICAgYiA9IFswXSAqIDI1DQogICAgICAgIGZvciB4IGluIHJhbmdlKDUpOg0KICAgICAgICAgICAgZm9yIHkgaW4gcmFuZ2UoNSk6DQogICAgICAgICAgICAgICAgYlt5ICsgNSAqICgoMiAqIHggKyAzICogeSkgJSA1KV0gPSBfcm9sNjQobGFuZXNbeCArIDUgKiB5XSwNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBfS0VDQ0FLX1JPVFt4XVt5XSkNCiAgICAgICAgIyBjaGkNCiAgICAgICAgbGFuZXMgPSBbYlt4ICsgNSAqIHldIF4gKCh+YlsoeCArIDEpICUgNSArIDUgKiB5XSkgJiBiWyh4ICsgMikgJSA1ICsgNSAqIHldKQ0KICAgICAgICAgICAgICAgICBmb3IgeSBpbiByYW5nZSg1KSBmb3IgeCBpbiByYW5nZSg1KV0NCiAgICAgICAgIyBpb3RhDQogICAgICAgIGxhbmVzWzBdIF49IF9LRUNDQUtfUkNbcm5kXQ0KICAgIHJldHVybiBsYW5lcw0KDQoNCmRlZiBfc2hha2UyNTZfcHVyZShkYXRhLCBuKToNCiAgICByYXRlID0gMTM2DQogICAgYnVmID0gYnl0ZWFycmF5KGRhdGEpDQogICAgYnVmLmFwcGVuZCgweDFGKQ0KICAgIHdoaWxlIGxlbihidWYpICUgcmF0ZToNCiAgICAgICAgYnVmLmFwcGVuZCgwKQ0KICAgIGJ1ZlstMV0gfD0gMHg4MA0KDQogICAgbGFuZXMgPSBbMF0gKiAyNQ0KICAgIGZvciBvZmYgaW4gcmFuZ2UoMCwgbGVuKGJ1ZiksIHJhdGUpOg0KICAgICAgICBibG9jayA9IHN0cnVjdC51bnBhY2soJzwxN1EnLCBieXRlcyhidWZbb2ZmOm9mZiArIHJhdGVdKSkNCiAgICAgICAgZm9yIGkgaW4gcmFuZ2UoMTcpOg0KICAgICAgICAgICAgbGFuZXNbaV0gXj0gYmxvY2tbaV0NCiAgICAgICAgbGFuZXMgPSBfa2VjY2FrX2YobGFuZXMpDQoNCiAgICBvdXQgPSBieXRlYXJyYXkoKQ0KICAgIHdoaWxlIFRydWU6DQogICAgICAgIG91dCArPSBzdHJ1Y3QucGFjaygnPDE3UScsICpsYW5lc1s6MTddKQ0KICAgICAgICBpZiBsZW4ob3V0KSA+PSBuOg0KICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgbGFuZXMgPSBfa2VjY2FrX2YobGFuZXMpDQogICAgcmV0dXJuIGJ5dGVzKG91dFs6bl0pDQoNCg0KZGVmIF9zaGFrZTI1NihkYXRhLCBuKToNCiAgICBpZiBoYXNhdHRyKGhhc2hsaWIsICdzaGFrZV8yNTYnKToNCiAgICAgICAgcmV0dXJuIGhhc2hsaWIuc2hha2VfMjU2KGRhdGEpLmRpZ2VzdChuKQ0KICAgIHJldHVybiBfc2hha2UyNTZfcHVyZShkYXRhLCBuKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojICJJTCIgZW5jcnlwdGlvbiAob3B0aW9uYWw6IG9ubHkgYXBwbGllZCB3aGVuIHRoZSBtYWdpYyBoZWFkZXIgaXMgcHJlc2VudCkNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCl9LRCA9IFsweDEzLCAweDE2LCAweDA1LCAweDBBLCAweDA4LCAweDE1LCAweDBFLCAweDFGLA0KICAgICAgIDB4MTksIDB4MEUsIDB4MDUsIDB4NjgsIDB4NkEsIDB4NjgsIDB4NkYsIDB4MDUsIDB4MkMsIDB4NjhdDQpfU0sgPSBieXRlcyhieXRlYXJyYXkoYiBeIDB4NUEgZm9yIGIgaW4gX0tEKSkNCg0KX01IID0gYidceDAwXHg0OVx4NENceDAxJw0KX01ITCA9IGxlbihfTUgpDQoNCg0KZGVmIF9rcyhmaWxlbmFtZSwgbik6DQogICAgIiIiS2V5c3RyZWFtIGZvciBhIGZpbGU6IFNIQUtFLTI1NihzZWNyZXQgKyBmaWxlIG5hbWUpLiIiIg0KICAgIHJldHVybiBfc2hha2UyNTYoX1NLICsgX3RvX2J5dGVzKGZpbGVuYW1lKSwgbikNCg0KDQpkZWYgX3hvcihhLCBiKToNCiAgICAiIiJYT1IgdHdvIGJ5dGUgc3RyaW5ncyBvZiBlcXVhbCBsZW5ndGggKGZhc3QsIHdvcmtzIG9uIFB5dGhvbiAyIGFuZCAzKS4iIiINCiAgICBuID0gbGVuKGEpDQogICAgaWYgbiA9PSAwOg0KICAgICAgICByZXR1cm4gYicnDQogICAgdmFsID0gaW50KGJpbmFzY2lpLmhleGxpZnkoYSksIDE2KSBeIGludChiaW5hc2NpaS5oZXhsaWZ5KGIpLCAxNikNCiAgICByZXR1cm4gYmluYXNjaWkudW5oZXhsaWZ5KCclMCp4JyAlICgyICogbiwgdmFsKSkNCg0KDQpkZWYgaXNfaWxfZW5jcnlwdGVkKGRhdGEpOg0KICAgIHJldHVybiBib29sKGRhdGEpIGFuZCBsZW4oZGF0YSkgPiBfTUhMIGFuZCBkYXRhWzpfTUhMXSA9PSBfTUgNCg0KDQpkZWYgX3NpZ19jaGVjayhleHQsIGhlYWQpOg0KICAgICIiIkNoZWNrIHRoZSBmaWxlIHNpZ25hdHVyZSBmb3IgYW4gZXh0ZW5zaW9uLg0KDQogICAgUmV0dXJucyBUcnVlL0ZhbHNlIHdoZW4gdGhlIHNpZ25hdHVyZSBmb3IgYGV4dGAgaXMga25vd24sIE5vbmUgb3RoZXJ3aXNlLg0KICAgICIiIg0K"
    <nul set /p="ICAgIGlmIGV4dCA9PSAnLnBuZyc6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidceDg5UE5HJykNCiAgICBpZiBleHQgaW4gKCcuanBnJywgJy5qcGVnJywgJy5qcGUnKToNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ1x4ZmZceGQ4XHhmZicpDQogICAgaWYgZXh0ID09ICcuZ2lmJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0dJRjgnKQ0KICAgIGlmIGV4dCA9PSAnLmJtcCc6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidCTScpDQogICAgaWYgZXh0ID09ICcud2VicCc6DQogICAgICAgIHJldHVybiBoZWFkWzo0XSA9PSBiJ1JJRkYnIGFuZCBoZWFkWzg6MTJdID09IGInV0VCUCcNCiAgICBpZiBleHQgPT0gJy53YXYnOg0KICAgICAgICByZXR1cm4gaGVhZFs6NF0gPT0gYidSSUZGJyBhbmQgaGVhZFs4OjEyXSA9PSBiJ1dBVkUnDQogICAgaWYgZXh0IGluICgnLm9nZycsICcub2dhJywgJy5vZ3YnLCAnLm9wdXMnKToNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ09nZ1MnKQ0KICAgIGlmIGV4dCA9PSAnLmZsYWMnOg0KICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInZkxhQycpDQogICAgaWYgZXh0ID09ICcubXAzJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0lEMycpIG9yICgNCiAgICAgICAgICAgIGxlbihoZWFkKSA+IDEgYW5kIGJ5dGVhcnJheShoZWFkWzoyXSlbMF0gPT0gMHhGRg0KICAgICAgICAgICAgYW5kIChieXRlYXJyYXkoaGVhZFs6Ml0pWzFdICYgMHhFMCkgPT0gMHhFMCkNCiAgICBpZiBleHQgaW4gKCcud2VibScsICcubWt2Jyk6DQogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidceDFhXHg0NVx4ZGZceGEzJykNCiAgICBpZiBleHQgaW4gKCcubXA0JywgJy5tNGEnLCAnLm00dicsICcuYXZpZicpOg0KICAgICAgICByZXR1cm4gaGVhZFs0OjhdID09IGInZnR5cCcNCiAgICBpZiBleHQgPT0gJy50dGYnOg0KICAgICAgICByZXR1cm4gaGVhZFs6NF0gaW4gKGInXHgwMFx4MDFceDAwXHgwMCcsIGIndHJ1ZScsIGIndHRjZicpDQogICAgaWYgZXh0ID09ICcub3RmJzoNCiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ09UVE8nKQ0KICAgIHJldHVybiBOb25lDQoNCg0KX1NOSUZGX0VYVFMgPSAoJy5wbmcnLCAnLmpwZycsICcuZ2lmJywgJy53ZWJwJywgJy53YXYnLCAnLm9nZycsICcuZmxhYycsDQogICAgICAgICAgICAgICAnLm1wMycsICcud2VibScsICcubXA0JywgJy50dGYnLCAnLm90ZicsICcuYm1wJykNCg0KDQpkZWYgX3NuaWZmX2FueShoZWFkKToNCiAgICAiIiJUcnVlIGlmIHRoZSBkYXRhIGxvb2tzIGxpa2UgYW55IGtub3duIGZvcm1hdCwgd2hhdGV2ZXIgdGhlIGV4dGVuc2lvbi4iIiINCiAgICBmb3IgZXh0IGluIF9TTklGRl9FWFRTOg0KICAgICAgICBpZiBfc2lnX2NoZWNrKGV4dCwgaGVhZCk6DQogICAgICAgICAgICByZXR1cm4gVHJ1ZQ0KICAgIHJldHVybiBGYWxzZQ0KDQoNCmRlZiBfbmFtZV92YXJpYW50cyhmaWxlbmFtZSk6DQogICAgIiIiQ2FuZGlkYXRlIGtleSBuYW1lczogdGhlIGdhbWUgbWF5IHJlcXVlc3QgYSBuYW1lIHRoYXQgZGlmZmVycyBmcm9tIHRoZSBpbmRleC4iIiINCiAgICBvdXQgPSBbXQ0KDQogICAgZGVmIGFkZChuKToNCiAgICAgICAgaWYgbiBub3QgaW4gb3V0Og0KICAgICAgICAgICAgb3V0LmFwcGVuZChuKQ0KDQogICAgYWRkKGZpbGVuYW1lKQ0KICAgIG4gPSBmaWxlbmFtZS5yZXBsYWNlKCdcXCcsICcvJykNCiAgICBhZGQobikNCiAgICBpZiBuLnN0YXJ0c3dpdGgoJ2dhbWUvJyk6DQogICAgICAgIGFkZChuWzU6XSkNCiAgICBlbHNlOg0KICAgICAgICBhZGQoJ2dhbWUvJyArIG4pDQogICAgYWRkKG4ubG93ZXIoKSkNCiAgICBhZGQobi5zcGxpdCgnLycpWy0xXSkNCiAgICBpZiBpc2luc3RhbmNlKG4sIF9URVhUKToNCiAgICAgICAgYWRkKHVuaWNvZGVkYXRhLm5vcm1hbGl6ZSgnTkZDJywgbikpDQogICAgICAgIGFkZCh1bmljb2RlZGF0YS5ub3JtYWxpemUoJ05GRCcsIG4pKQ0KICAgIHJldHVybiBvdXQNCg0KDQpkZWYgZGVjcnlwdF9pbF9jaGVja2VkKGZpbGVuYW1lLCBkYXRhKToNCiAgICAiIiJEZWNyeXB0IElMIGRhdGEgKG1hZ2ljIGhlYWRlciBpbmNsdWRlZCkgYW5kIHZlcmlmeSB0aGUgcmVzdWx0Lg0KDQogICAgUmV0dXJucyAoY29udGVudCwgc3RhdHVzKSB3aGVyZSBzdGF0dXMgaXM6DQogICAgICAnb2snICAgICAgICAgICB0aGUgZGVjcnlwdGVkIGRhdGEgaGFzIGEgdmFsaWQgZmlsZSBzaWduYXR1cmUNCiAgICAgICd1bnZlcmlmaWVkJyAgIG5vIGtub3duIHNpZ25hdHVyZSBmb3IgdGhpcyBleHRlbnNpb24gKGZpbGUgbmFtZSB1c2VkIGFzIGtleSkNCiAgICAgICd1bnJlY29nbml6ZWQnIG5vIGtleSBuYW1lIHByb2R1Y2VkIGEgcmVjb2duaXphYmxlIGZpbGUNCiAgICAiIiINCiAgICBwYXlsb2FkID0gZGF0YVtfTUhMOl0NCiAgICBleHQgPSBvcy5wYXRoLnNwbGl0ZXh0KGZpbGVuYW1lKVsxXS5sb3dlcigpDQogICAgaGVhZF9sZW4gPSBtaW4oMTYsIGxlbihwYXlsb2FkKSkNCg0KICAgIGlmIF9zaWdfY2hlY2soZXh0LCBiJycpIGlzIE5vbmU6DQogICAgICAgICMgTm8ga25vd24gc2lnbmF0dXJlIGZvciB0aGlzIGV4dGVuc2lvbjogbm90aGluZyB0byB2ZXJpZnkgYWdhaW5zdC4NCiAgICAgICAgcmV0dXJuIF94b3IocGF5bG9hZCwgX2tzKGZpbGVuYW1lLCBsZW4ocGF5bG9hZCkpKSwgJ3VudmVyaWZpZWQnDQoNCiAgICBoZWFkID0gcGF5bG9hZFs6aGVhZF9sZW5dDQogICAgZm9yIGNhbmQgaW4gX25hbWVfdmFyaWFudHMoZmlsZW5hbWUpOg0KICAgICAgICAjIFNIQUtFIGlzIGEgc3RyZWFtOiBkaWdlc3QoMTYpIGlzIHRoZSBiZWdpbm5pbmcgb2YgZGlnZXN0KG4pLg0KICAgICAgICBpZiBfc2lnX2NoZWNrKGV4dCwgX3hvcihoZWFkLCBfa3MoY2FuZCwgaGVhZF9sZW4pKSk6DQogICAgICAgICAgICByZXR1cm4gX3hvcihwYXlsb2FkLCBfa3MoY2FuZCwgbGVuKHBheWxvYWQpKSksICdvaycNCg0KICAgICMgTm8gbmFtZSBtYXRjaGVzIHRoZSBleHRlbnNpb246IHRoZSBjb250ZW50IG1heSBzaW1wbHkgYmUgYW5vdGhlciBmb3JtYXQNCiAgICAjIHRoYW4gaXRzIGV4dGVuc2lvbiBzYXlzIChlLmcuIGFuIE1QMyBuYW1lZCAub2dnKS4gQWNjZXB0IGFueSBrbm93biBmb3JtYXQuDQogICAgaWYgX3NuaWZmX2FueShfeG9yKGhlYWQsIF9rcyhmaWxlbmFtZSwgaGVhZF9sZW4pKSk6DQogICAgICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhmaWxlbmFtZSwgbGVuKHBheWxvYWQpKSksICdvaycNCg0KICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhmaWxlbmFtZSwgbGVuKHBheWxvYWQpKSksICd1bnJlY29nbml6ZWQnDQoNCg0KY2xhc3MgSUxTdGF0cyhvYmplY3QpOg0KICAgICIiIkNvbGxlY3RzIHRoZSByZXN1bHRzIG9mIElMIGRlY3J5cHRpb24gYW5kIHByaW50cyBhIHNob3J0IHJlcG9ydC4iIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCB1bnJlY29nbml6ZWRfd3JpdHRlbj1UcnVlKToNCiAgICAgICAgc2VsZi51bnJlY29nbml6ZWRfd3JpdHRlbiA9IHVucmVjb2duaXplZF93cml0dGVuDQogICAgICAgIHNlbGYub2sgPSAwDQogICAgICAgIHNlbGYudW52ZXJpZmllZCA9IDANCiAgICAgICAgc2VsZi51bnJlY29nbml6ZWQgPSBbXQ0KDQogICAgZGVmIGFkZChzZWxmLCBmaWxlbmFtZSwgc3RhdHVzKToNCiAgICAgICAgaWYgc3RhdHVzID09ICdvayc6DQogICAgICAgICAgICBzZWxmLm9rICs9IDENCiAgICAgICAgZWxpZiBzdGF0dXMgPT0gJ3VudmVyaWZpZWQnOg0KICAgICAgICAgICAgc2VsZi51bnZlcmlmaWVkICs9IDENCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIHNlbGYudW5yZWNvZ25pemVkLmFwcGVuZChmaWxlbmFtZSkNCg0KICAgIGRlZiB0b3RhbChzZWxmKToNCiAgICAgICAgcmV0dXJuIHNlbGYub2sgKyBzZWxmLnVudmVyaWZpZWQgKyBsZW4oc2VsZi51bnJlY29nbml6ZWQpDQoNCiAgICBkZWYgcmVwb3J0KHNlbGYpOg0KICAgICAgICBpZiBub3Qgc2VsZi50b3RhbCgpOg0KICAgICAgICAgICAgcmV0dXJuDQogICAgICAgIHByaW50KCcgIElMOiAlZCBmaWxlKHMpIGRlY3J5cHRlZCAoJWQgdmVyaWZpZWQsICVkIHVudmVyaWZpZWQsICVkIHVucmVjb2duaXplZCknDQogICAgICAgICAgICAgICUgKHNlbGYudG90YWwoKSwgc2VsZi5vaywgc2VsZi51bnZlcmlmaWVkLCBsZW4oc2VsZi51bnJlY29nbml6ZWQpKSkNCiAgICAgICAgbm90ZSA9ICd3cml0dGVuJyBpZiBzZWxmLnVucmVjb2duaXplZF93cml0dGVuIGVsc2UgJ2xlZnQgdW50b3VjaGVkJw0KICAgICAgICBmb3IgbmFtZSBpbiBzZWxmLnVucmVjb2duaXplZFs6MTBdOg0KICAgICAgICAgICAgcHJpbnQoJyAgWyFdIFVucmVjb2duaXplZCBzaWduYXR1cmUgKCVzKTogJXMnICUgKG5vdGUsIG5hbWUpKQ0KICAgICAgICBpZiBsZW4oc2VsZi51bnJlY29nbml6ZWQpID4gMTA6DQogICAgICAgICAgICBwcmludCgnICBbIV0gLi4uIGFuZCAlZCBtb3JlJyAlIChsZW4oc2VsZi51bnJlY29nbml6ZWQpIC0gMTApKQ0KICAgICAgICBpZiBub3QgaGFzYXR0cihoYXNobGliLCAnc2hha2VfMjU2Jyk6DQogICAgICAgICAgICBwcmludCgnICAocHVyZSBQeXRob24gU0hBS0UtMjU2IGluIHVzZTogc2xvd2VyIHRoYW4gaGFzaGxpYiknKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIEFyY2hpdmUgaGFuZGxlcnMNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCmNsYXNzIEpBU0FyY2hpdmVIYW5kbGVyTG9jYWwob2JqZWN0KToNCiAgICAiIiINCiAgICBTdGFuZGFsb25lIEpBUyBIYW5kbGVyICh3aXRob3V0IFJlbidQeSkNCiAgICAiIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlX3BhdGgpOg0KICAgICAgICBzZWxmLmZpbGUgPSBzdHIoZmlsZV9wYXRoKQ0KICAgICAgICBzZWxmLmluZGV4ID0ge30NCiAgICAgICAgc2VsZi5fbG9hZF9pbmRleCgpDQoNCiAgICBkZWYgX2RlY29kZV9oZWFkZXIoc2VsZiwgaGVhZGVyKToNCiAgICAgICAgIyBUaGUgZGV2IGFsd2F5cyByZXR1cm5zIHRoaXMgc3RyaW5nLCBzbyB3ZSBjYW4gdXNlIGl0IHRvIGZpbmQgdGhlIG9mZnNldHMgYW5kIGtleQ0KICAgICAgICByZXR1cm4gImRhbnN0b25jdWxsYWJhbGF5ZXR0ZSINCg0KICAgIEBzdGF0aWNtZXRob2QNCiAgICBkZWYgX2xvYWRzKHJhdyk6DQogICAgICAgIGlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPj0gMzoNCiAgICAgICAgICAgIHRyeToNCiAgICAgICAgICAgICAgICByZXR1cm4gcGlja2xlLmxvYWRzKHJhdywgZW5jb2Rpbmc9InV0Zi04IikNCiAgICAgICAgICAgIGV4Y2VwdCBVbmljb2RlRGVjb2RlRXJyb3I6DQogICAgICAgICAgICAgICAgcmV0dXJuIHBpY2tsZS5sb2FkcyhyYXcsIGVuY29kaW5nPSJsYXRpbjEiKQ0KICAgICAgICByZXR1cm4gcGlja2xlLmxvYWRzKHJhdykNCg0KICAgIGRlZiBfbG9hZF9pbmRleChzZWxmKToNCiAgICAgICAgd2l0aCBvcGVuKHNlbGYuZmlsZSwgInJiIikgYXMgZjoNCiAgICAgICAgICAgIGhlYWRlciA9IGYucmVhZCg0MCkNCg0KICAgICAgICAgICAgIyAxKSBkZWNvZGUoKSAtPiByZXR1cm5zIGEgZml4ZWQgc3RyaW5nDQogICAgICAgICAgICBkZWNvZGVkID0gc2VsZi5fZGVjb2RlX2hlYWRlcihoZWFkZXIpDQoNCiAgICAgICAgICAgICMgMikgTUQ1DQogICAgICAgICAgICBtZDVoZXggPSBoYXNobGliLm1kNShkZWNvZGVkLmVuY29kZSgpKS5oZXhkaWdlc3QoKQ0KICAgICAgICAgICAgeDUwID0gaW50KG1kNWhleFswXSwgMTYpICUgOA0KICAgICAgICAgICAgeDRCID0gaW50KG1kNWhleFsxXSwgMTYpICUgNA0KDQogICAgICAgICAgICAjIDMpIGV4dHJhY3Rpb24gb2YgaGV4IGZpZWxkcw0KICAgICAg"
    <nul set /p="ICAgICAgeDIyID0gaGVhZGVyWzggKyB4NTA6IDI0ICsgeDUwXS5kZWNvZGUoKS5yZXBsYWNlKCJYIiwgIjAiKQ0KICAgICAgICAgICAgeDIzID0gaGVhZGVyWzI1ICsgeDRCOiAzMyArIHg0Ql0uZGVjb2RlKCkucmVwbGFjZSgiWCIsICIwIikNCg0KICAgICAgICAgICAgeDRGID0gaW50KHgyMiwgMTYpICAjIG9mZnNldCBpbmRleA0KICAgICAgICAgICAgeDZCID0gaW50KHgyMywgMTYpICAjIFhPUiBrZXkNCg0KICAgICAgICAgICAgIyA0KSByZWFkaW5nIHRoZSBpbmRleA0KICAgICAgICAgICAgZi5zZWVrKHg0RikNCiAgICAgICAgICAgIHJhdyA9IGYucmVhZCgpDQogICAgICAgICAgICB0cnk6DQogICAgICAgICAgICAgICAgaW5kZXggPSBzZWxmLl9sb2Fkcyh6bGliLmRlY29tcHJlc3MocmF3KSkNCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICAgICAgcmFpc2UgUnVudGltZUVycm9yKCJVbmFibGUgdG8gZGVjb21wcmVzcyB0aGUgSkFTIGluZGV4IikNCg0KICAgICAgICAgICAgIyA1KSBkZWNvZGluZyB0aGUgb2Zmc2V0cw0KICAgICAgICAgICAgZml4ZWQgPSB7fQ0KICAgICAgICAgICAgZm9yIG5hbWUsIGVudHJpZXMgaW4gaW5kZXguaXRlbXMoKToNCiAgICAgICAgICAgICAgICBuZXdfZW50cmllcyA9IFtdDQogICAgICAgICAgICAgICAgZm9yIGUgaW4gZW50cmllczoNCiAgICAgICAgICAgICAgICAgICAgaWYgbGVuKGUpID09IDI6DQogICAgICAgICAgICAgICAgICAgICAgICBvZmYsIHNpemUgPSBlDQogICAgICAgICAgICAgICAgICAgICAgICBuZXdfZW50cmllcy5hcHBlbmQoKG9mZiBeIHg2Qiwgc2l6ZSBeIHg2QikpDQogICAgICAgICAgICAgICAgICAgIGVsc2U6DQogICAgICAgICAgICAgICAgICAgICAgICBvZmYsIHNpemUsIGV4dHJhID0gZQ0KICAgICAgICAgICAgICAgICAgICAgICAgbmV3X2VudHJpZXMuYXBwZW5kKChvZmYgXiB4NkIsIHNpemUgXiB4NkIsIGV4dHJhKSkNCiAgICAgICAgICAgICAgICBmaXhlZFtuYW1lXSA9IG5ld19lbnRyaWVzDQoNCiAgICAgICAgICAgIHNlbGYuaW5kZXggPSBmaXhlZA0KDQogICAgZGVmIGxpc3Qoc2VsZik6DQogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXgua2V5cygpKQ0KDQogICAgZGVmIF9fZGVsX18oc2VsZik6DQogICAgICAgIGlmIGdldGF0dHIoc2VsZiwgImhhbmRsZSIsIE5vbmUpIGlzIG5vdCBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUuY2xvc2UoKQ0KDQogICAgZGVmIHJlYWQoc2VsZiwgZmlsZW5hbWUpOg0KICAgICAgICBlbnRyaWVzID0gc2VsZi5pbmRleC5nZXQoZmlsZW5hbWUpDQogICAgICAgIGlmIG5vdCBlbnRyaWVzOg0KICAgICAgICAgICAgcmV0dXJuIE5vbmUNCg0KICAgICAgICBvZmYsIHNpemUgPSBlbnRyaWVzWzBdWzoyXQ0KICAgICAgICBpZiBnZXRhdHRyKHNlbGYsICJoYW5kbGUiLCBOb25lKSBpcyBOb25lOg0KICAgICAgICAgICAgc2VsZi5oYW5kbGUgPSBvcGVuKHNlbGYuZmlsZSwgInJiIikNCiAgICAgICAgc2VsZi5oYW5kbGUuc2VlayhvZmYpDQogICAgICAgIHJldHVybiBzZWxmLmhhbmRsZS5yZWFkKHNpemUpDQoNCg0KY2xhc3MgUmVuUHlBcmNoaXZlKG9iamVjdCk6DQogICAgIiIiQXJjaGl2ZSByZWFkZXIgYmFzZWQgb24gUmVuJ1B5J3Mgb3duIGxvYWRlci4iIiINCg0KICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlX3BhdGgsIGluZGV4PTApOg0KICAgICAgICBzZWxmLmZpbGUgPSBzdHIoZmlsZV9wYXRoKQ0KICAgICAgICBzZWxmLmluZGV4ZXMgPSB7fQ0KICAgICAgICBzZWxmLmxvYWQoc2VsZi5maWxlLCBpbmRleCkNCg0KICAgIGRlZiBjb252ZXJ0X2ZpbGVuYW1lKHNlbGYsIGZpbGVuYW1lKToNCiAgICAgICAgZHJpdmUsIGZpbGVuYW1lID0gb3MucGF0aC5zcGxpdGRyaXZlKA0KICAgICAgICAgICAgb3MucGF0aC5ub3JtcGF0aChmaWxlbmFtZSkucmVwbGFjZShvcy5zZXAsICcvJykNCiAgICAgICAgKQ0KICAgICAgICByZXR1cm4gZmlsZW5hbWUNCg0KICAgIGRlZiBsaXN0KHNlbGYpOg0KICAgICAgICByZXR1cm4gbGlzdChzZWxmLmluZGV4ZXMpDQoNCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGZpbGVuYW1lID0gc2VsZi5jb252ZXJ0X2ZpbGVuYW1lKGZpbGVuYW1lKQ0KICAgICAgICBpZHggPSBzZWxmLmluZGV4ZXMuZ2V0KGZpbGVuYW1lKQ0KICAgICAgICBpZiBmaWxlbmFtZSAhPSAnLicgYW5kIGlzaW5zdGFuY2UoaWR4LCBsaXN0KToNCiAgICAgICAgICAgIGlmIGhhc2F0dHIocmVucHkubG9hZGVyLCAibG9hZF9mcm9tX2FyY2hpdmUiKToNCiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfZnJvbV9hcmNoaXZlKGZpbGVuYW1lKQ0KICAgICAgICAgICAgZWxzZToNCiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShmaWxlbmFtZSkNCiAgICAgICAgICAgIHJldHVybiBzdWJmaWxlLnJlYWQoKQ0KICAgICAgICByZXR1cm4gTm9uZQ0KDQogICAgZGVmIGxvYWQoc2VsZiwgZmlsZW5hbWUsIGluZGV4KToNCiAgICAgICAgYmFzZSA9IG9zLnBhdGguc3BsaXRleHQob3MucGF0aC5iYXNlbmFtZShmaWxlbmFtZSkpWzBdDQoNCiAgICAgICAgaWYgYmFzZSBub3QgaW4gcmVucHkuY29uZmlnLmFyY2hpdmVzOg0KICAgICAgICAgICAgcmVucHkuY29uZmlnLmFyY2hpdmVzLmFwcGVuZChiYXNlKQ0KDQogICAgICAgIGFyY2hpdmVfZGlyID0gb3MucGF0aC5kaXJuYW1lKG9zLnBhdGgucmVhbHBhdGgoZmlsZW5hbWUpKQ0KICAgICAgICByZW5weS5jb25maWcuc2VhcmNocGF0aCA9IFthcmNoaXZlX2Rpcl0NCiAgICAgICAgcmVucHkuY29uZmlnLmJhc2VkaXIgPSBvcy5wYXRoLmRpcm5hbWUocmVucHkuY29uZmlnLnNlYXJjaHBhdGhbMF0pDQogICAgICAgIHJlbnB5LmxvYWRlci5pbmRleF9hcmNoaXZlcygpDQoNCiAgICAgICAgYXJjaGl2ZXNfb2JqID0gcmVucHkubG9hZGVyLmFyY2hpdmVzDQoNCiAgICAgICAgIyBBdXRvLWRldGVjdGlvbjogZGljdCAob2xkZXIgUmVuJ1B5IDgpIG9yIGxpc3Qgb2YgKHByZWZpeCwgaW5kZXgpIHR1cGxlcw0KICAgICAgICBlbnRyeSA9IE5vbmUNCiAgICAgICAgaWYgaXNpbnN0YW5jZShhcmNoaXZlc19vYmosIGRpY3QpOg0KICAgICAgICAgICAgZW50cnkgPSBhcmNoaXZlc19vYmouZ2V0KGJhc2UpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBmb3IgZSBpbiBhcmNoaXZlc19vYmo6DQogICAgICAgICAgICAgICAgaWYgZVswXSA9PSBiYXNlOg0KICAgICAgICAgICAgICAgICAgICBlbnRyeSA9IGUNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgIGlmIGVudHJ5IGlzIE5vbmUgYW5kIDAgPD0gaW5kZXggPCBsZW4oYXJjaGl2ZXNfb2JqKToNCiAgICAgICAgICAgICAgICBlbnRyeSA9IGFyY2hpdmVzX29ialtpbmRleF0NCg0KICAgICAgICBpZiBlbnRyeSBpcyBOb25lOg0KICAgICAgICAgICAgcmFpc2UgUnVudGltZUVycm9yKCJSZW4nUHkgZGlkIG5vdCBpbmRleCB0aGUgYXJjaGl2ZSAnJXMnIiAlIGJhc2UpDQoNCiAgICAgICAgZm9yIGYsIGlkeCBpbiBlbnRyeVsxXS5pdGVtcygpOg0KICAgICAgICAgICAgc2VsZi5pbmRleGVzW2ZdID0gaWR4DQoNCg0KZGVmIF9waWNrbGVfbG9hZHNfYnl0ZXMocmF3KToNCiAgICBpZiBzeXMudmVyc2lvbl9pbmZvWzBdID49IDM6DQogICAgICAgIHJldHVybiBwaWNrbGUubG9hZHMocmF3LCBlbmNvZGluZz0iYnl0ZXMiKQ0KICAgIHJldHVybiBwaWNrbGUubG9hZHMocmF3KQ0KDQoNCmRlZiBfbm9ybV9uYW1lKG5hbWUpOg0KICAgIGlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPj0gMyBhbmQgaXNpbnN0YW5jZShuYW1lLCBieXRlcyk6DQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHJldHVybiBuYW1lLmRlY29kZSgidXRmLTgiKQ0KICAgICAgICBleGNlcHQgVW5pY29kZURlY29kZUVycm9yOg0KICAgICAgICAgICAgcmV0dXJuIG5hbWUuZGVjb2RlKCJsYXRpbi0xIikNCiAgICByZXR1cm4gbmFtZQ0KDQoNCmRlZiBfbm9ybV9wcmVmaXgocHJlZml4KToNCiAgICBpZiBwcmVmaXggaXMgTm9uZToNCiAgICAgICAgcmV0dXJuIGInJw0KICAgIGlmIGlzaW5zdGFuY2UocHJlZml4LCBieXRlcyk6DQogICAgICAgIHJldHVybiBwcmVmaXgNCiAgICByZXR1cm4gcHJlZml4LmVuY29kZSgibGF0aW4tMSIpDQoNCg0KY2xhc3MgUlBBTG9jYWxIYW5kbGVyKG9iamVjdCk6DQogICAgIiIiDQogICAgU3RhbmRhbG9uZSBSUEEtMi4wIC8gMy4wIC8gMy4yIHJlYWRlciAod2l0aG91dCBSZW4nUHkpLg0KICAgIFVzZWQgYXMgYSBmYWxsYmFjayB3aGVuIFJlbidQeSdzIGxvYWRlciBjYW5ub3QgaW5kZXggdGhlIGFyY2hpdmUuDQogICAgIiIiDQoNCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZV9wYXRoKToNCiAgICAgICAgc2VsZi5maWxlID0gc3RyKGZpbGVfcGF0aCkNCiAgICAgICAgc2VsZi5pbmRleCA9IHt9DQogICAgICAgIHNlbGYuX2xvYWRfaW5kZXgoKQ0KDQogICAgZGVmIF9sb2FkX2luZGV4KHNlbGYpOg0KICAgICAgICB3aXRoIG9wZW4oc2VsZi5maWxlLCAicmIiKSBhcyBmOg0KICAgICAgICAgICAgcGFydHMgPSBmLnJlYWRsaW5lKDIwMCkuc3BsaXQoKQ0KICAgICAgICAgICAgaWYgbm90IHBhcnRzIG9yIG5vdCBwYXJ0c1swXS5zdGFydHN3aXRoKGIiUlBBLSIpOg0KICAgICAgICAgICAgICAgIHJhaXNlIFJ1bnRpbWVFcnJvcigiVW5yZWNvZ25pemVkIFJQQSBoZWFkZXIiKQ0KDQogICAgICAgICAgICB2ZXJzaW9uID0gcGFydHNbMF0NCiAgICAgICAgICAgIG9mZnNldCA9IGludChwYXJ0c1sxXSwgMTYpDQogICAgICAgICAgICBpZiB2ZXJzaW9uLnN0YXJ0c3dpdGgoYiJSUEEtMy4yIik6DQogICAgICAgICAgICAgICAga2V5cyA9IHBhcnRzWzM6XQ0KICAgICAgICAgICAgZWxpZiB2ZXJzaW9uLnN0YXJ0c3dpdGgoYiJSUEEtMyIpOg0KICAgICAgICAgICAgICAgIGtleXMgPSBwYXJ0c1syOl0NCiAgICAgICAgICAgIGVsc2U6ICAjIFJQQS0yLjA6IG5vIGtleQ0KICAgICAgICAgICAgICAgIGtleXMgPSBbXQ0KDQogICAgICAgICAgICBrZXkgPSAwDQogICAgICAgICAgICBmb3IgayBpbiBrZXlzOg0KICAgICAgICAgICAgICAgIGtleSBePSBpbnQoaywgMTYpDQoNCiAgICAgICAgICAgIGYuc2VlayhvZmZzZXQpDQogICAgICAgICAgICByYXcgPSB6bGliLmRlY29tcHJlc3MoZi5yZWFkKCkpDQoNCiAgICAgICAgZGF0YSA9IF9waWNrbGVfbG9hZHNfYnl0ZXMocmF3KQ0KICAgICAgICBmb3IgbmFtZSwgZW50cmllcyBpbiBkYXRhLml0ZW1zKCk6DQogICAgICAgICAgICBmaXhlZCA9IFtdDQogICAgICAgICAgICBmb3IgZSBpbiBlbnRyaWVzOg0KICAgICAgICAgICAgICAgIG9mZiwgc2l6ZSA9IGVbMF0gXiBrZXksIGVbMV0gXiBrZXkNCiAgICAgICAgICAgICAgICBwcmVmaXggPSBfbm9ybV9wcmVmaXgoZVsyXSkgaWYgbGVuKGUpID4gMiBlbHNlIGInJw0KICAgICAgICAgICAgICAgIGZpeGVkLmFwcGVuZCgob2ZmLCBzaXplLCBwcmVmaXgpKQ0KICAgICAgICAgICAgc2VsZi5pbmRleFtfbm9ybV9uYW1lKG5hbWUpXSA9IGZpeGVkDQoNCiAgICBkZWYgbGlzdChzZWxmKToNCiAgICAgICAgcmV0dXJuIGxpc3Qoc2VsZi5pbmRleC5rZXlzKCkpDQoNCiAgICBkZWYgX19kZWxfXyhzZWxmKToNCiAgICAgICAgaWYgZ2V0YXR0cihzZWxmLCAiaGFuZGxlIiwgTm9uZSkgaXMgbm90IE5vbmU6DQogICAgICAgICAgICBzZWxmLmhhbmRsZS5jbG9zZSgpDQoNCiAgICBkZWYgcmVhZChzZWxmLCBmaWxlbmFtZSk6DQogICAgICAgIGVudHJpZXMgPSBzZWxmLmluZGV4LmdldChmaWxlbmFtZSkNCiAgICAgICAgaWYgbm90IGVudHJpZXM6DQogICAgICAgICAgICByZXR1cm4gTm9uZQ0KICAgICAgICBvZmYsIHNpemUsIHByZWZpeCA9IGVudHJpZXNbMF0NCiAgICAgICAgaWYgZ2V0YXR0cihzZWxmLCAiaGFuZGxlIiwgTm9uZSkgaXMgTm9uZToNCiAgICAgICAgICAgIHNlbGYuaGFuZGxlID0gb3BlbihzZWxmLmZpbGUsICJy"
    <nul set /p="YiIpDQogICAgICAgIHNlbGYuaGFuZGxlLnNlZWsob2ZmKQ0KICAgICAgICByZXR1cm4gcHJlZml4ICsgc2VsZi5oYW5kbGUucmVhZChzaXplIC0gbGVuKHByZWZpeCkpDQoNCg0KZGVmIHBpY2tfaGFuZGxlcihwYXRoKToNCiAgICAiIiJSZW5QeUFyY2hpdmUgYnkgZGVmYXVsdDsgSkFTIG9ubHkgZm9yIC5qYXMgZmlsZXMuIiIiDQogICAgaWYgb3MucGF0aC5zcGxpdGV4dChzdHIocGF0aCkpWzFdLmxvd2VyKCkgPT0gIi5qYXMiOg0KICAgICAgICByZXR1cm4gSkFTQXJjaGl2ZUhhbmRsZXJMb2NhbA0KICAgIHJldHVybiBSZW5QeUFyY2hpdmUNCg0KDQpkZWYgX3JlYWRfaGVhZGVyKHBhdGgsIG49NDgpOg0KICAgIHRyeToNCiAgICAgICAgd2l0aCBvcGVuKHBhdGgsICJyYiIpIGFzIGY6DQogICAgICAgICAgICByZXR1cm4gZi5yZWFkKG4pDQogICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKToNCiAgICAgICAgcmV0dXJuIGInJw0KDQoNCmRlZiBvcGVuX2FyY2hpdmUocGF0aCwgYXJjaGl2ZV9jbGFzcz1Ob25lKToNCiAgICAiIiJPcGVuIGFuIGFyY2hpdmUgd2l0aCB0aGUgY2hvc2VuIGhhbmRsZXIuDQoNCiAgICBJZiBSZW4nUHkncyBsb2FkZXIgZmFpbHMsIGZhbGwgYmFjayB0byB0aGUgYnVpbHQtaW4gUlBBIHJlYWRlciwgdGhlbiB0byBKQVMuDQogICAgIiIiDQogICAgaWYgYXJjaGl2ZV9jbGFzcyBpcyBOb25lOg0KICAgICAgICBhcmNoaXZlX2NsYXNzID0gcGlja19oYW5kbGVyKHBhdGgpDQogICAgdHJ5Og0KICAgICAgICByZXR1cm4gYXJjaGl2ZV9jbGFzcyhwYXRoKQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIGlmIGFyY2hpdmVfY2xhc3MgaXMgbm90IFJlblB5QXJjaGl2ZToNCiAgICAgICAgICAgIHJhaXNlDQoNCiAgICBpZiBfcmVhZF9oZWFkZXIocGF0aCkuc3RhcnRzd2l0aChiJ1JQQS0nKToNCiAgICAgICAgcHJpbnQoIiAgUmVuJ1B5IGxvYWRlciB1bmF2YWlsYWJsZSwgdXNpbmcgdGhlIGJ1aWx0LWluIFJQQSByZWFkZXIiKQ0KICAgICAgICByZXR1cm4gUlBBTG9jYWxIYW5kbGVyKHBhdGgpDQoNCiAgICB0cnk6DQogICAgICAgIGFyY2hpdmUgPSBKQVNBcmNoaXZlSGFuZGxlckxvY2FsKHBhdGgpDQogICAgICAgIGlmIGFyY2hpdmUuaW5kZXg6DQogICAgICAgICAgICBwcmludCgnICBKQVMgYXJjaGl2ZSBkZXRlY3RlZCcpDQogICAgICAgICAgICByZXR1cm4gYXJjaGl2ZQ0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIHBhc3MNCg0KICAgIHJhaXNlIFJ1bnRpbWVFcnJvcigiVW5yZWNvZ25pemVkIGFyY2hpdmUgZm9ybWF0OiAlcyIgJSBwYXRoKQ0KDQoNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQojIE1haW4gbG9naWMNCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tDQoNCmRlZiBsaXN0X2FyY2hpdmUoYXJjaF9wYXRoLCBhcmNoaXZlX2NsYXNzPU5vbmUpOg0KICAgIHByaW50KCdDb250ZW50cyBvZiAiJXMiOicgJSBhcmNoX3BhdGgpDQogICAgYXJjaGl2ZSA9IG9wZW5fYXJjaGl2ZShhcmNoX3BhdGgsIGFyY2hpdmVfY2xhc3MpDQogICAgZm9yIGZpbGVuYW1lIGluIGFyY2hpdmUubGlzdCgpOg0KICAgICAgICBwcmludCgiICAiLCBmaWxlbmFtZSkNCg0KDQpkZWYgX2NvbGxlY3RfZXh0cyhvYmopOg0KICAgICIiIkV4dGVuc2lvbnMgZGVjbGFyZWQgYnkgYSBoYW5kbGVyIChvciBieSBhbiBvYmplY3QgaG9sZGluZyBoYW5kbGVycykuIiIiDQogICAgZXh0cyA9IFtdDQogICAgZm9yIGF0dHIgaW4gKCJnZXRfc3VwcG9ydGVkX2V4dGVuc2lvbnMiLCAiZ2V0X3N1cHBvcnRlZF9leHQiKToNCiAgICAgICAgZm4gPSBnZXRhdHRyKG9iaiwgYXR0ciwgTm9uZSkNCiAgICAgICAgaWYgY2FsbGFibGUoZm4pOg0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIGV4dHMuZXh0ZW5kKGZuKCkpDQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICAgICAgICAgIHBhc3MNCiAgICByZXR1cm4gZXh0cw0KDQoNCmRlZiBkaXNjb3Zlcl9leHRlbnNpb25zKCk6DQogICAgZXh0cyA9IFtdDQogICAgaGFuZGxlcnMgPSBnZXRhdHRyKHJlbnB5LmxvYWRlciwgImFyY2hpdmVfaGFuZGxlcnMiLCBOb25lKQ0KDQogICAgaWYgaGFuZGxlcnMgaXMgbm90IE5vbmU6DQogICAgICAgICMgUmVjZW50IFJlbidQeTogYW4gQXJjaGl2ZUhhbmRsZXJzIG9iamVjdCBleHBvc2luZyB0aGUgZXh0ZW5zaW9ucyBkaXJlY3RseQ0KICAgICAgICBleHRzLmV4dGVuZChfY29sbGVjdF9leHRzKGhhbmRsZXJzKSkNCg0KICAgICAgICAjIE9sZGVyIFJlbidQeTogYSBwbGFpbiBsaXN0IG9mIGhhbmRsZXJzDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIGZvciBoYW5kbGVyIGluIGhhbmRsZXJzOg0KICAgICAgICAgICAgICAgIGV4dHMuZXh0ZW5kKF9jb2xsZWN0X2V4dHMoaGFuZGxlcikpDQogICAgICAgIGV4Y2VwdCBUeXBlRXJyb3I6DQogICAgICAgICAgICAjIE5vdCBpdGVyYWJsZTogdHJ5IGl0cyBpbnRlcm5hbCBjb250YWluZXJzDQogICAgICAgICAgICBmb3IgYXR0ciBpbiAoImhhbmRsZXJzIiwgIl9oYW5kbGVycyIpOg0KICAgICAgICAgICAgICAgIHN1YiA9IGdldGF0dHIoaGFuZGxlcnMsIGF0dHIsIE5vbmUpDQogICAgICAgICAgICAgICAgaWYgc3ViIGlzIE5vbmU6DQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICBmb3IgaGFuZGxlciBpbiBzdWI6DQogICAgICAgICAgICAgICAgICAgICAgICBleHRzLmV4dGVuZChfY29sbGVjdF9leHRzKGhhbmRsZXIpKQ0KICAgICAgICAgICAgICAgIGV4Y2VwdCBUeXBlRXJyb3I6DQogICAgICAgICAgICAgICAgICAgIHBhc3MNCg0KICAgICMgTm9ybWFsaXplIHRvICIuZXh0Ig0KICAgIGV4dHMgPSBbZSBpZiBlLnN0YXJ0c3dpdGgoJy4nKSBlbHNlICcuJyArIGUgZm9yIGUgaW4gZXh0cyBpZiBlXQ0KDQogICAgaWYgbm90IGV4dHM6DQogICAgICAgIGV4dHMuYXBwZW5kKCcucnBhJykNCg0KICAgICMgQWRkIG1hbnVhbGx5IGlmIHRoZSBoYW5kbGVyIGlzIG5vdCBkZXRlY3RlZA0KICAgIGlmICcuamFzJyBub3QgaW4gZXh0czoNCiAgICAgICAgZXh0cy5hcHBlbmQoJy5qYXMnKQ0KDQogICAgaWYgJy5ycGMnIG5vdCBpbiBleHRzOg0KICAgICAgICBleHRzLmFwcGVuZCgnLnJwYycpDQoNCiAgICByZXR1cm4gc29ydGVkKHNldChlLmxvd2VyKCkgZm9yIGUgaW4gZXh0cykpDQoNCg0KZGVmIGRpc2NvdmVyX2FyY2hpdmVzKHNlYXJjaF9kaXIsIGV4dGVuc2lvbnMpOg0KICAgIGFyY2hpdmVzID0gW10NCiAgICBmb3Igcm9vdCwgZGlycywgZmlsZXMgaW4gb3Mud2FsayhzdHIoc2VhcmNoX2RpcikpOg0KICAgICAgICBmb3IgZmlsZSBpbiBmaWxlczoNCiAgICAgICAgICAgIGV4dCA9IG9zLnBhdGguc3BsaXRleHQoZmlsZSlbMV0ubG93ZXIoKQ0KICAgICAgICAgICAgaWYgZXh0IGFuZCBleHQgaW4gZXh0ZW5zaW9ucyBhbmQgJyUnIG5vdCBpbiBmaWxlOg0KICAgICAgICAgICAgICAgIGFyY2hpdmVzLmFwcGVuZChvcy5wYXRoLmpvaW4ocm9vdCwgZmlsZSkpDQogICAgcmV0dXJuIGFyY2hpdmVzDQoNCg0KZGVmIGV4dHJhY3RfYXJjaGl2ZShhcmNoX3BhdGgsIG91dHB1dCwgYXJjaGl2ZV9jbGFzcz1Ob25lKToNCiAgICBpZiBhcmNoaXZlX2NsYXNzIGlzIE5vbmU6DQogICAgICAgIGFyY2hpdmVfY2xhc3MgPSBwaWNrX2hhbmRsZXIoYXJjaF9wYXRoKQ0KDQogICAgcHJpbnQoJyAgVW5wYWNraW5nICIlcyIgLi4uJyAlIGFyY2hfcGF0aCkNCiAgICBhcmNoaXZlID0gb3Blbl9hcmNoaXZlKGFyY2hfcGF0aCwgYXJjaGl2ZV9jbGFzcykNCiAgICBmaWxlcyA9IGFyY2hpdmUubGlzdCgpDQogICAgaWYgaGFzYXR0cihhcmNoaXZlLCAnaW5kZXgnKSBhbmQgaXNpbnN0YW5jZShhcmNoaXZlLmluZGV4LCBkaWN0KToNCiAgICAgICAgZmlsZXMuc29ydChrZXk9bGFtYmRhIGZuOiBhcmNoaXZlLmluZGV4W2ZuXVswXVswXSBpZiBhcmNoaXZlLmluZGV4LmdldChmbikgZWxzZSAwKQ0KDQogICAgX21ha2VkaXJzKG91dHB1dCkNCg0KICAgIGlsID0gSUxTdGF0cygpDQogICAgd3JpdHRlbiA9IDANCiAgICBza2lwcGVkID0gMA0KICAgIGZvciBmaWxlbmFtZSBpbiBmaWxlczoNCiAgICAgICAgY29udGVudHMgPSBhcmNoaXZlLnJlYWQoZmlsZW5hbWUpDQogICAgICAgIGlmIGNvbnRlbnRzIGlzIE5vbmU6DQogICAgICAgICAgICBza2lwcGVkICs9IDENCiAgICAgICAgICAgIGNvbnRpbnVlDQoNCiAgICAgICAgIyBPcHRpb25hbDogb25seSB3aGVuIHRoZSBJTCBtYWdpYyBoZWFkZXIgaXMgZGV0ZWN0ZWQNCiAgICAgICAgaWYgaXNfaWxfZW5jcnlwdGVkKGNvbnRlbnRzKToNCiAgICAgICAgICAgIGNvbnRlbnRzLCBzdGF0dXMgPSBkZWNyeXB0X2lsX2NoZWNrZWQoZmlsZW5hbWUsIGNvbnRlbnRzKQ0KICAgICAgICAgICAgaWwuYWRkKGZpbGVuYW1lLCBzdGF0dXMpDQoNCiAgICAgICAgb3V0ZmlsZSA9IF9zYWZlX2pvaW4ob3V0cHV0LCBmaWxlbmFtZSkNCiAgICAgICAgaWYgb3V0ZmlsZSBpcyBOb25lOg0KICAgICAgICAgICAgcHJpbnQoJyAgWyFdIFNraXBwZWQgaW52YWxpZCBwYXRoOiAlcycgJSBmaWxlbmFtZSkNCiAgICAgICAgICAgIHNraXBwZWQgKz0gMQ0KICAgICAgICAgICAgY29udGludWUNCg0KICAgICAgICBfbWFrZWRpcnMob3MucGF0aC5kaXJuYW1lKG91dGZpbGUpKQ0KICAgICAgICB3aXRoIG9wZW4ob3V0ZmlsZSwgJ3diJykgYXMgZjoNCiAgICAgICAgICAgIGYud3JpdGUoY29udGVudHMpDQogICAgICAgIHdyaXR0ZW4gKz0gMQ0KDQogICAgaWwucmVwb3J0KCkNCiAgICBwcmludCgnICAlZCBmaWxlKHMpIGV4dHJhY3RlZCcgJSB3cml0dGVuKQ0KICAgIGlmIHNraXBwZWQ6DQogICAgICAgIHByaW50KCcgIFshXSAlZCBlbnRyeShpZXMpIHNraXBwZWQnICUgc2tpcHBlZCkNCg0KDQpkZWYgZGVjcnlwdF90cmVlKHJvb3QsIHF1aWV0PUZhbHNlKToNCiAgICAiIiJEZWNyeXB0IElMLWVuY3J5cHRlZCBsb29zZSBmaWxlcyAob3V0c2lkZSBhcmNoaXZlcykgaW4gcGxhY2UuDQoNCiAgICBUaGUga2V5IG5hbWUgaXMgdGhlIHBhdGggcmVsYXRpdmUgdG8gYHJvb3RgIChpLmUuIHJlbGF0aXZlIHRvIHRoZSBnYW1lIGZvbGRlciwNCiAgICB3aGljaCBpcyB3aGF0IHRoZSBnYW1lIHJlcXVlc3RzKS4gRmlsZXMgd2hvc2Ugc2lnbmF0dXJlIGlzIG5vdCByZWNvZ25pemVkDQogICAgYWZ0ZXIgZGVjcnlwdGlvbiBhcmUgbGVmdCB1bnRvdWNoZWQuDQogICAgIiIiDQogICAgcm9vdCA9IG9zLnBhdGguYWJzcGF0aChyb290KQ0KICAgIHN0cmlwX2dhbWUgPSBvcy5wYXRoLmJhc2VuYW1lKHJvb3QpLmxvd2VyKCkgIT0gJ2dhbWUnDQogICAgaWwgPSBJTFN0YXRzKHVucmVjb2duaXplZF93cml0dGVuPUZhbHNlKQ0KICAgIGZvciBkaXJwYXRoLCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKHJvb3QpOg0KICAgICAgICBmb3IgZm4gaW4gZmlsZXM6DQogICAgICAgICAgICBmdWxsID0gb3MucGF0aC5qb2luKGRpcnBhdGgsIGZuKQ0KICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgIHdpdGggb3BlbihmdWxsLCAncmInKSBhcyBmOg0KICAgICAgICAgICAgICAgICAgICBoZWFkID0gZi5yZWFkKF9NSEwgKyAxKQ0KICAgICAgICAgICAgICAgICAgICBpZiBub3QgaXNfaWxfZW5jcnlwdGVkKGhlYWQpOg0KICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICAgICAgZGF0YSA9IGhlYWQgKyBmLnJlYWQoKQ0KICAgICAgICAgICAgZXhjZXB0IChJT0Vycm9yLCBPU0Vycm9yKToNCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgcmVsID0gb3MucGF0aC5yZWxwYXRoKGZ1bGwsIHJvb3QpLnJlcGxhY2Uob3Muc2VwLCAnLycpDQogICAgICAgICAgICBpZiBzdHJpcF9nYW1l"
    <nul set /p="IGFuZCByZWwuc3RhcnRzd2l0aCgnZ2FtZS8nKToNCiAgICAgICAgICAgICAgICByZWwgPSByZWxbNTpdDQogICAgICAgICAgICBjb250ZW50cywgc3RhdHVzID0gZGVjcnlwdF9pbF9jaGVja2VkKHJlbCwgZGF0YSkNCiAgICAgICAgICAgIGlsLmFkZChyZWwsIHN0YXR1cykNCiAgICAgICAgICAgIGlmIHN0YXR1cyAhPSAndW5yZWNvZ25pemVkJzoNCiAgICAgICAgICAgICAgICB3aXRoIG9wZW4oZnVsbCwgJ3diJykgYXMgZjoNCiAgICAgICAgICAgICAgICAgICAgZi53cml0ZShjb250ZW50cykNCiAgICBpZiBub3QgaWwudG90YWwoKToNCiAgICAgICAgaWYgbm90IHF1aWV0Og0KICAgICAgICAgICAgcHJpbnQoJ05vIElMLWVuY3J5cHRlZCBmaWxlcyBmb3VuZCBpbiAiJXMiLicgJSByb290KQ0KICAgICAgICByZXR1cm4NCiAgICBwcmludCgnICBJTC1lbmNyeXB0ZWQgZmlsZXMgb3V0c2lkZSBhcmNoaXZlcyBpbiAiJXMiOicgJSByb290KQ0KICAgIGlsLnJlcG9ydCgpDQoNCg0KZGVmIG1haW4oKToNCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcigNCiAgICAgICAgZGVzY3JpcHRpb249IlRvb2wgZm9yIHdvcmtpbmcgd2l0aCBSZW4nUHkgYXJjaGl2ZSBmaWxlcy4iLA0KICAgICAgICBhZGRfaGVscD1UcnVlDQogICAgKQ0KICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy1sJywgJy0tbGlzdCcsIGFjdGlvbj0ic3RvcmVfdHJ1ZSIsIGRlc3Q9J2xpc3Rfb25seScsDQogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSJMaXN0IHRoZSBjb250ZW50cyBvZiB0aGUgYXJjaGl2ZSB3aXRob3V0IGV4dHJhY3RpbmcgdGhlbSIpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLXInLCBhY3Rpb249InN0b3JlX3RydWUiLCBkZXN0PSdyZW1vdmUnLA0KICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nUmVtb3ZlIGFyY2hpdmVzIGFmdGVyIGV4dHJhY3Rpb24uJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCcteCcsIGRlc3Q9J2FyY2hpdmUnLCB0eXBlPXN0ciwNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J1NwZWNpZmljIGFyY2hpdmUgZmlsZSB0byBleHRyYWN0IChmdWxsIHBhdGgpLicpDQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWQnLCBkZXN0PSdkZWNyeXB0X2RpcicsIHR5cGU9c3RyLA0KICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nRGVjcnlwdCBJTC1lbmNyeXB0ZWQgbG9vc2UgZmlsZXMgaW4gcGxhY2UgaW4gdGhpcyBmb2xkZXIgJw0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAnKHBhdGhzIHJlbGF0aXZlIHRvIGl0LCBlLmcuIHRoZSBnYW1lIGZvbGRlcikuJykNCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctbycsIGRlc3Q9J291dHB1dCcsIHR5cGU9c3RyLCBkZWZhdWx0PScuJywNCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J091dHB1dCBkaXJlY3RvcnkgZm9yIGV4dHJhY3RlZCBmaWxlcy4nKQ0KICAgIGFyZ3MgPSBwYXJzZXIucGFyc2VfYXJncygpDQoNCiAgICBpZiBhcmdzLmRlY3J5cHRfZGlyOg0KICAgICAgICBkZWNyeXB0X3RyZWUoYXJncy5kZWNyeXB0X2RpcikNCiAgICAgICAgcmV0dXJuDQoNCiAgICBvdXRwdXQgPSBvcy5wYXRoLmFic3BhdGgoYXJncy5vdXRwdXQpDQogICAgYXJjaGl2ZV9maWx0ZXIgPSBhcmdzLmFyY2hpdmUNCiAgICByZW1vdmUgPSBhcmdzLnJlbW92ZQ0KDQogICAgZXh0ZW5zaW9ucyA9IGRpc2NvdmVyX2V4dGVuc2lvbnMoKQ0KDQogICAgIyAteCBtb2RlOiBleHRyYWN0IG9ubHkgdGhlIHNwZWNpZmllZCBhcmNoaXZlIChleGFjdCBwYXRoKQ0KICAgIGlmIGFyY2hpdmVfZmlsdGVyOg0KICAgICAgICB0YXJnZXQgPSBvcy5wYXRoLmFic3BhdGgoYXJjaGl2ZV9maWx0ZXIpDQoNCiAgICAgICAgaWYgbm90IG9zLnBhdGguZXhpc3RzKHRhcmdldCk6DQogICAgICAgICAgICBiYXNlbmFtZSA9IG9zLnBhdGguYmFzZW5hbWUoYXJjaGl2ZV9maWx0ZXIpDQogICAgICAgICAgICBmb3VuZCA9IE5vbmUNCiAgICAgICAgICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKCcuJyk6DQogICAgICAgICAgICAgICAgaWYgYmFzZW5hbWUgaW4gZmlsZXM6DQogICAgICAgICAgICAgICAgICAgIGZvdW5kID0gb3MucGF0aC5qb2luKHJvb3QsIGJhc2VuYW1lKQ0KICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgaWYgZm91bmQgaXMgTm9uZToNCiAgICAgICAgICAgICAgICBwcmludCgnQXJjaGl2ZSAiJXMiIG5vdCBmb3VuZC4nICUgYXJjaGl2ZV9maWx0ZXIpDQogICAgICAgICAgICAgICAgc3lzLmV4aXQoMSkNCiAgICAgICAgICAgIHRhcmdldCA9IG9zLnBhdGguYWJzcGF0aChmb3VuZCkNCg0KICAgICAgICBoYW5kbGVyID0gcGlja19oYW5kbGVyKHRhcmdldCkNCg0KICAgICAgICBpZiBhcmdzLmxpc3Rfb25seToNCiAgICAgICAgICAgIGxpc3RfYXJjaGl2ZSh0YXJnZXQsIGhhbmRsZXIpDQogICAgICAgICAgICByZXR1cm4NCg0KICAgICAgICBleHRyYWN0X2FyY2hpdmUodGFyZ2V0LCBvdXRwdXQsIGhhbmRsZXIpDQogICAgICAgIGRlY3J5cHRfdHJlZShvdXRwdXQsIHF1aWV0PVRydWUpICAjIElMLWVuY3J5cHRlZCBmaWxlcyBvdXRzaWRlIGFyY2hpdmVzLCBpZiBhbnkNCg0KICAgICAgICBpZiByZW1vdmU6DQogICAgICAgICAgICBvcy5yZW1vdmUodGFyZ2V0KQ0KICAgICAgICByZXR1cm4NCg0KICAgICMgRGVmYXVsdCBtb2RlDQogICAgYXJjaGl2ZXMgPSBkaXNjb3Zlcl9hcmNoaXZlcygnLicsIGV4dGVuc2lvbnMpDQoNCiAgICBpZiBub3QgYXJjaGl2ZXM6DQogICAgICAgIHByaW50KCJObyBhcmNoaXZlcyBmb3VuZC4iKQ0KICAgICAgICByZXR1cm4NCg0KICAgIGZvciBhcmNoIGluIGFyY2hpdmVzOg0KICAgICAgICBoYW5kbGVyID0gcGlja19oYW5kbGVyKGFyY2gpDQoNCiAgICAgICAgaWYgYXJncy5saXN0X29ubHk6DQogICAgICAgICAgICBsaXN0X2FyY2hpdmUoYXJjaCwgaGFuZGxlcikNCiAgICAgICAgZWxzZToNCiAgICAgICAgICAgIGV4dHJhY3RfYXJjaGl2ZShhcmNoLCBvdXRwdXQsIGhhbmRsZXIpDQoNCiAgICBpZiBub3QgYXJncy5saXN0X29ubHk6DQogICAgICAgIGRlY3J5cHRfdHJlZShvdXRwdXQsIHF1aWV0PVRydWUpICAjIElMLWVuY3J5cHRlZCBmaWxlcyBvdXRzaWRlIGFyY2hpdmVzLCBpZiBhbnkNCg0KICAgIGlmIHJlbW92ZToNCiAgICAgICAgZm9yIGFyY2ggaW4gYXJjaGl2ZXM6DQogICAgICAgICAgICBvcy5yZW1vdmUoYXJjaCkNCg0KDQppZiBfX25hbWVfXyA9PSAiX19tYWluX18iOg0KICAgIG1haW4oKQ=="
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
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KDQojIHdvc19kZWNyeXB0X2FsbC5weQ0KDQppbXBvcnQgb3MNCmltcG9ydCBoYXNobGliDQpmcm9tIHBhdGhsaWIgaW1wb3J0IFBhdGgNCmltcG9ydCBzdHJ1Y3QNCmltcG9ydCBzeXMNCmltcG9ydCB0cmFjZWJhY2sNCg0Kc3lzLnBhdGguYXBwZW5kKHN0cihQYXRoKF9fZmlsZV9fKS5wYXJlbnQgLyAicmVucHkiKSkNCmZyb20gcmVucHkud29zX3JweWNfbG9hZGVyIGltcG9ydCBNQUdJQ19SUFlDLCBTRUNSRVRfS0VZDQoNCiNNQUdJQ19SUFlDID0gYiJXT1NceDAwXHgwMlx4MDAiDQojU0VDUkVUX0tFWSA9IGIiUldBX1dvU19lc2o2N1h3RzRIYW91TGc4TnJLXzZvSmpDZnlnNVNmRDBvSld3TzlHcnV0dzFzYWsiDQoNCmRlZiBfd29zX2Rlcml2ZV9rZXlfc3RyZWFtKGtleV9tYXRlcmlhbCwgbGVuZ3RoKToNCiAgICBzdHJlYW0gPSBieXRlYXJyYXkoKQ0KICAgIGNvdW50ZXIgPSAwDQogICAgd2hpbGUgbGVuKHN0cmVhbSkgPCBsZW5ndGg6DQogICAgICAgIGggPSBoYXNobGliLnNoYTI1NihrZXlfbWF0ZXJpYWwgKyBzdHJ1Y3QucGFjaygiPEkiLCBjb3VudGVyKSkuZGlnZXN0KCkNCiAgICAgICAgc3RyZWFtLmV4dGVuZChoKQ0KICAgICAgICBjb3VudGVyICs9IDENCiAgICByZXR1cm4gYnl0ZXMoc3RyZWFtWzpsZW5ndGhdKQ0KDQpkZWYgX3dvc194b3JfY3J5cHQoZGF0YSwga2V5X21hdGVyaWFsKToNCiAgICBrZXlfc3RyZWFtID0gX3dvc19kZXJpdmVfa2V5X3N0cmVhbShrZXlfbWF0ZXJpYWwsIGxlbihkYXRhKSkNCiAgICByZXR1cm4gYnl0ZXMoYSBeIGIgZm9yIGEsIGIgaW4gemlwKGRhdGEsIGtleV9zdHJlYW0pKQ0KDQpkZWYgd29zX2RlY3J5cHRfcnB5YyhmaWxlcGF0aCk6DQogICAgd2l0aCBvcGVuKGZpbGVwYXRoLCAicmIiKSBhcyBmOg0KICAgICAgICBtYWdpYyA9IGYucmVhZChsZW4oTUFHSUNfUlBZQykpDQogICAgICAgIGlmIG1hZ2ljICE9IE1BR0lDX1JQWUM6DQogICAgICAgICAgICByZXR1cm4gTm9uZQ0KDQogICAgICAgIG5vbmNlX2xlbiA9IHN0cnVjdC51bnBhY2soIjxIIiwgZi5yZWFkKDIpKVswXQ0KICAgICAgICBub25jZSA9IGYucmVhZChub25jZV9sZW4pDQoNCiAgICAgICAgb3JpZ2luYWxfbGVuID0gc3RydWN0LnVucGFjaygiPEkiLCBmLnJlYWQoNCkpWzBdDQogICAgICAgIGNoZWNrc3VtID0gZi5yZWFkKDMyKQ0KDQogICAgICAgIGVuY3J5cHRlZF9kYXRhID0gZi5yZWFkKCkNCg0KICAgIHJweWNfa2V5ID0gaGFzaGxpYi5zaGEyNTYoU0VDUkVUX0tFWSArIGIiX3JweWMiKS5kaWdlc3QoKQ0KDQogICAgY2FuZGlkYXRlcyA9IFtdDQoNCiAgICAjIEhlcmUsIHdlIGFyZSBFWEFDVExZIHJlcGxpY2F0aW5nIHRoZSBnYW1lJ3MgYmVoYXZpb3I6DQogICAgIyByZW5weS5jb25maWcuZ2FtZWRpciA9PSDigJxnYW1l4oCdIGZvbGRlcg0KICAgIGdhbWVfZGlyID0gUGF0aCgiZ2FtZSIpLnJlc29sdmUoKQ0KDQogICAgdHJ5Og0KICAgICAgICByZWwgPSBvcy5wYXRoLnJlbHBhdGgoUGF0aChmaWxlcGF0aCkucmVzb2x2ZSgpLCBnYW1lX2RpcikucmVwbGFjZSgiXFwiLCAiLyIpDQogICAgICAgIGNhbmRpZGF0ZXMuYXBwZW5kKHJlbCkNCiAgICBleGNlcHQgRXhjZXB0aW9uOg0KICAgICAgICBwYXNzDQoNCiAgICAjIEZpbGUgbmFtZSBvbmx5IChhcyBpbiB0aGUgbG9hZGVyKQ0KICAgIGNhbmRpZGF0ZXMuYXBwZW5kKG9zLnBhdGguYmFzZW5hbWUoZmlsZXBhdGgpKQ0KDQogICAgc2VlbiA9IHNldCgpDQogICAgZm9yIGMgaW4gY2FuZGlkYXRlczoNCiAgICAgICAgaWYgYyBpbiBzZWVuOg0KICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgc2Vlbi5hZGQoYykNCg0KICAgICAgICBmaWxlX2tleSA9IGhhc2hsaWIuc2hhMjU2KHJweWNfa2V5ICsgYy5lbmNvZGUoKSkuZGlnZXN0KCkNCiAgICAgICAgY29tYmluZWRfa2V5ID0gZmlsZV9rZXkgKyBub25jZQ0KICAgICAgICBkZWNyeXB0ZWQgPSBfd29zX3hvcl9jcnlwdChlbmNyeXB0ZWRfZGF0YSwgY29tYmluZWRfa2V5KQ0KICAgICAgICBkZWNyeXB0ZWQgPSBkZWNyeXB0ZWRbOm9yaWdpbmFsX2xlbl0NCg0KICAgICAgICBpZiBoYXNobGliLnNoYTI1NihkZWNyeXB0ZWQpLmRpZ2VzdCgpID09IGNoZWNrc3VtOg0KICAgICAgICAgICAgcmV0dXJuIGRlY3J5cHRlZA0KDQogICAgcmV0dXJuIE5vbmUNCg0KDQpJTlBVVF9ESVIgPSBQYXRoKCJnYW1lIikNCg0KIyBUdXJucyBzaW11bGF0aW9uIG1vZGUgb24gb3Igb2ZmDQpEUllfUlVOID0gRmFsc2UNCg0KDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KIyBBTlNJIGNvbG91ciBoZWxwZXJzDQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQ0KIyBXaW5kb3dzIDEwKyBzdXBwb3J0cyBWVCBzZXF1ZW5jZXM7IG9sZGVyIFdpbmRvd3MgbmVlZHMgd29ya2Fyb3VuZA0KZGVmIF9lbmFibGVfdnRfd2luZG93cygpOg0KICAgIHRyeToNCiAgICAgICAgaW1wb3J0IGN0eXBlcw0KICAgICAgICBrZXJuZWwgPSBjdHlwZXMud2luZGxsLmtlcm5lbDMyDQogICAgICAgIGhhbmRsZSA9IGtlcm5lbC5HZXRTdGRIYW5kbGUoLTExKSAgIyBTVERfT1VUUFVUX0hBTkRMRQ0KICAgICAgICBtb2RlICAgPSBjdHlwZXMuY191bG9uZygwKQ0KICAgICAgICBrZXJuZWwuR2V0Q29uc29sZU1vZGUoaGFuZGxlLCBjdHlwZXMuYnlyZWYobW9kZSkpDQogICAgICAgIGtlcm5lbC5TZXRDb25zb2xlTW9kZShoYW5kbGUsIG1vZGUudmFsdWUgfCAweDAwMDQpDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgcGFzcw0KDQpfZW5hYmxlX3Z0X3dpbmRvd3MoKQ0KDQojIE9wdGlvbmFsIGNvbG9ycyAoZGlzYWJsZSBpZiBuZWVkZWQpDQpVU0VfQ09MT1JTID0gVHJ1ZQ0KQ1lBID0gIlwwMzNbOTZtIiBpZiBVU0VfQ09MT1JTIGVsc2UgIiINCkdSRSA9ICJcMDMzWzkybSIgaWYgVVNFX0NPTE9SUyBlbHNlICIiDQpSRUQgPSAiXDAzM1s5MW0iIGlmIFVTRV9DT0xPUlMgZWxzZSAiIg0KWUVMID0gIlwwMzNbOTNtIiBpZiBVU0VfQ09MT1JTIGVsc2UgIiINClJFUyA9ICJcMDMzWzBtIiBpZiBVU0VfQ09MT1JTIGVsc2UgIiINCg0KDQpkZWYgc2FmZV9yZW5hbWUoc3JjOiBQYXRoLCBkc3Q6IFBhdGgpOg0KICAgICIiIlNlY3VyZSByZW5hbWluZyB3aXRoIGRyeS1ydW4gc3VwcG9ydC4iIiINCiAgICBpZiBEUllfUlVOOg0KICAgICAgICBkaXNwbGF5X3N0YXQoZiJSZW5hbWUge3NyY30g4oaSIHtkc3R9IiwgZiJ7WUVMfURSWS1SVU4iKQ0KICAgIGVsc2U6DQogICAgICAgIHNyYy5yZW5hbWUoZHN0KQ0KDQoNCmRlZiBzYWZlX3dyaXRlKHBhdGg6IFBhdGgsIGRhdGE6IGJ5dGVzKToNCiAgICAiIiJTZWN1cmUgd3JpdGluZyB3aXRoIGRyeS1ydW4gc3VwcG9ydC4iIiINCiAgICBpZiBEUllfUlVOOg0KICAgICAgICBkaXNwbGF5X3N0YXQoZiJXcml0ZSB7cGF0aH0iLCBmIntZRUx9RFJZLVJVTiIpDQogICAgZWxzZToNCiAgICAgICAgd2l0aCBvcGVuKHBhdGgsICJ3YiIpIGFzIGY6DQogICAgICAgICAgICBmLndyaXRlKGRhdGEpDQoNCg0KZGVmIGRpc3BsYXlfc3RhdChtZXNzYWdlLCBzdGF0PU5vbmUpOg0KICAgICIiIiBEaXNwbGF5IGEgc3RhdHVzIG1lc3NhZ2Ugd2l0aCBvcHRpb25hbCBzdGF0IHZhbHVlLCBvdmVyd3JpdGluZyB0aGUgcHJldmlvdXMgbGluZS4iIiINCiAgICBpZiBzdGF0IGlzIE5vbmU6DQogICAgICAgIHN5cy5zdGRvdXQud3JpdGUoZiJcclsgICAgICBdIHttZXNzYWdlfSIpDQogICAgZWxzZToNCiAgICAgICAgc3lzLnN0ZG91dC53cml0ZShmIlxyWyB7c3RhdH17UkVTfSBdIHttZXNzYWdlfVxuIikNCiAgICBzeXMuc3Rkb3V0LmZsdXNoKCkNCg0KDQoNCmRlZiBwcm9jZXNzX2ZpbGUocGF0aDogUGF0aCwgc3RhdHMpOg0KICAgIHJlbF9uYW1lID0gc3RyKHBhdGgucmVsYXRpdmVfdG8oSU5QVVRfRElSKSkNCiAgICBkaXNwbGF5X3N0YXQoZiJ7cmVsX25hbWV9IikNCiAgICBzdGF0c1sicnB5YyJdICs9IDENCg0KICAgICMgTUFHSUMgVmVyaWZpY2F0aW9uDQogICAgdHJ5Og0KICAgICAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgIG1hZ2ljID0gZi5yZWFkKGxlbihNQUdJQ19SUFlDKSkNCiAgICAgICAgaWYgbWFnaWMgIT0gTUFHSUNfUlBZQzoNCiAgICAgICAgICAgIGRpc3BsYXlfc3RhdChmIntyZWxfbmFtZX0iLCBmIntDWUF9U0tJUCIpDQogICAgICAgICAgICBzdGF0c1sic2tpcCJdICs9IDENCiAgICAgICAgICAgIHJldHVybg0KICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgIGRpc3BsYXlfc3RhdChmIntyZWxfbmFtZX0iLCBmIntSRUR9Tk9LICIpDQogICAgICAgIHN0YXRzWyJub2siXSArPSAxDQogICAgICAgIHJldHVybg0KDQogICAgdHJ5Og0KICAgICAgICBkYXRhID0gd29zX2RlY3J5cHRfcnB5YyhzdHIocGF0aCkpDQoNCiAgICAgICAgaWYgbm90IGRhdGE6DQogICAgICAgICAgICBkaXNwbGF5X3N0YXQoZiJ7cmVsX25hbWV9IiwgZiJ7UkVEfU5PSyAiKQ0KICAgICAgICAgICAgc3RhdHNbIm5vayJdICs9IDENCiAgICAgICAgICAgIHJldHVybg0KDQogICAgICAgICMgVGVtcG9yYXJ5IGZpbGUgLmRlYyBpbiBJTlBVVF9ESVINCiAgICAgICAgZGVjX3BhdGggPSBwYXRoLndpdGhfc3VmZml4KHBhdGguc3VmZml4ICsgIi5kZWMiKQ0KICAgICAgICBzYWZlX3dyaXRlKGRlY19wYXRoLCBkYXRhKQ0KDQogICAgICAgICMgUmVuYW1lIG9yaWdpbmFsIGZpbGUg4oaSIC5vcmcNCiAgICAgICAgb3JnX3BhdGggPSBwYXRoLndpdGhfc3VmZml4KHBhdGguc3VmZml4ICsgIi5vcmciKQ0KICAgICAgICBpZiBub3Qgb3JnX3BhdGguZXhpc3RzKCk6DQogICAgICAgICAgICBzYWZlX3JlbmFtZShwYXRoLCBvcmdfcGF0aCkNCg0KICAgICAgICAjIFJlbmFtZSB0aGUgLmRlYyDihpIgZmluYWwgZmlsZSAob3JpZ2luYWwgbmFtZSkNCiAgICAgICAgZmluYWxfcGF0aCA9IHBhdGgNCiAgICAgICAgaWYgZmluYWxfcGF0aC5leGlzdHMoKToNCiAgICAgICAgICAgIGlmIG5vdCBEUllfUlVOOg0KICAgICAgICAgICAgICAgIGZpbmFsX3BhdGgudW5saW5rKCkNCiAgICAgICAgc2FmZV9yZW5hbWUoZGVjX3BhdGgsIGZpbmFsX3BhdGgpDQoNCiAgICAgICAgZGlzcGxheV9zdGF0KGYie3JlbF9uYW1lfSIsIGYie0dSRX0gT0sgIikNCiAgICAgICAgc3RhdHNbIm9rIl0gKz0gMQ0KDQogICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgZGlzcGxheV9zdGF0KGYie3JlbF9uYW1lfSIsIGYie1JFRH1OT0sgIikNCiAgICAgICAgc3RhdHNbIm5vayJdICs9IDENCiAgICAgICAgdHJhY2ViYWNrLnByaW50X2V4YygpDQoNCg0KZGVmIG1haW4oKToNCiAgICBzdGF0cyA9IHsicnB5YyI6IDAsICJvayI6IDAsICJub2siOiAwLCAic2tpcCI6IDB9DQoNCiAgICBwcmV2aW91c19kaXIgPSBOb25lDQogICAgZm9yIHBhdGggaW4gSU5QVVRfRElSLnJnbG9iKCIqLnJweWMiKToNCiAgICAgICAgY3VycmVudF9kaXIgPSBwYXRoLnBhcmVudA0KICAgICAgICBpZiBjdXJyZW50X2RpciAhPSBwcmV2aW91c19kaXI6DQogICAgICAgICAgICBwcmludChmIlxuLT4gLlxce2N1cnJlbnRfZGlyfToiKQ0KICAgICAgICAgICAgcHJldmlvdXNfZGlyID0gcGF0aC5wYXJlbnQNCiAgICAgICAgaWYgcGF0aC5pc19maWxlKCk6DQogICAgICAgICAgICBwcm9jZXNzX2ZpbGUocGF0aCwgc3RhdHMpDQoNCiAgICBwcmludCgNCiAgICAgICAgZiJcblxuUlBZQyA9ICd7c3RhdHNbJ3JweWMnXX0nLCBPSyA9IHtHUkV9J3tzdGF0c1snb2snXX0ne1JFU30sIE5PSyA9IHtSRUR9J3tzdGF0c1snbm9rJ119J3tSRVN9LCBTS0lQID0ge0NZQX0ne3N0YXRzWydza2lwJ119J3tSRVN9XG4iDQogICAgKQ0KDQoNCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6DQogICAgbWFpbigpDQo="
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
set "decm2.ru=Проверка версии rpRPYCyc"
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
    <nul set /p="ZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCBwcmludF9mdW5jdGlvbg0KaW1wb3J0IHN5cw0KaW1wb3J0IG9zDQoNCkdBTUVfRElSID0gImdhbWUiDQpDQU5ESURBVEVTID0gWyJzY3JpcHQucnB5YyIsICJzY3JlZW4ucnB5YyIsICJvcHRpb25zLnJweWMiLCAiZ3VpLnJweWMiXQ0KDQpkZWYgZmluZF9ycHljKCk6DQogICAgZm9yIGZpbGVuYW1lIGluIENBTkRJREFURVM6DQogICAgICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKEdBTUVfRElSKToNCiAgICAgICAgICAgIGlmIGZpbGVuYW1lIGluIGZpbGVzOg0KICAgICAgICAgICAgICAgIHJldHVybiBvcy5wYXRoLmpvaW4ocm9vdCwgZmlsZW5hbWUpDQogICAgcmV0dXJuIE5vbmUNCg0KZGVmIGNoZWNrX3JweWNfdmVyc2lvbihwYXRoKToNCiAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgaGVhZGVyID0gZi5yZWFkKDEwKQ0KDQogICAgaWYgaGVhZGVyLnN0YXJ0c3dpdGgoYiJSRU5QWSBSUEMyIik6DQogICAgICAgIHJldHVybiAwDQogICAgZWxpZiBoZWFkZXIuc3RhcnRzd2l0aChiIlJFTlBZIFJQQzMiKToNCiAgICAgICAgcmV0dXJuIDENCiAgICBlbHNlOg0KICAgICAgICByZXR1cm4gMQ0KDQpwYXRoID0gZmluZF9ycHljKCkNCmlmIHBhdGggaXMgTm9uZToNCiAgICBwcmludCgiTm8gcnB5YyBmaWxlIGZvdW5kIGluICd7MH0nIi5mb3JtYXQoR0FNRV9ESVIpLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgc3lzLmV4aXQoMikNCg0KdmVyc2lvbl9jb2RlID0gY2hlY2tfcnB5Y192ZXJzaW9uKHBhdGgpDQpwcmludCgiRGV0ZWN0ZWQ6IHswfSAoezF9KSIuZm9ybWF0KA0KICAgICJSRU5QWSBSUEMyIiBpZiB2ZXJzaW9uX2NvZGUgPT0gMCBlbHNlICJSRU5QWSBSUEMzL3Vua25vd24iLA0KICAgIG9zLnBhdGguYmFzZW5hbWUocGF0aCkNCiksIGZpbGU9c3lzLnN0ZGVycikNCnN5cy5leGl0KHZlcnNpb25fY29kZSk="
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
if %errorlevel% EQU 0 (
    if %RENPYVERSION% GEQ 8 (
        call :elog "%WARN%" "%RED%v2%RES%,"
        call :elog "%INFO% !decm2a.%LNG%! %YEL%v8+%RES%!decm2b.%LNG%!."
    ) else (
        call :elog "%OK%" "%YEL%v3%RES%."
    )
) else (
    if %RENPYVERSION% LEQ 7 (
        call :elog "%WARN%" "%RED%v3%RES%,"
        call :elog "%INFO% !decm2a.%LNG%! %YEL%v7-%RES%!decm2b.%LNG%!."
    ) else (
        call :elog "%OK%" "%YEL%v2%RES%."
    )
)
echo del /f /q "%detect_rpyc_version%" >> "%UNRENLOG%"
del /f /q "%detect_rpyc_version%" %DEBUGREDIR%

:: Display all the variables in the log for debugging purpose
call :DisplayVars "RPYC after detect phase"

if "%UNRPYC_NEW%" == "n" (
    REM unrpyc by CensoredUsername
    REM https://github.com/CensoredUsername/unrpyc
    REM __title__ = "Unrpyc Legacy for Ren'Py v7 and lower"
    REM __version__ = 'v1.3.2'
    >"%decompcab%.b64" (
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="M7Lb4CuxGq3ta8T3K2qOqvvJs7uXI+9Hes75u+khbmDjwucSZS8wKXFqVUnvCfgTjIrObvJqrHdXPoszATNlkk7WkSUUkdj9F82XRoNnOfOif+i0q1Dgxzs93C6g01XJKLHoy+7/uVKUVY+sqmT1qEDRtiS2vHUiV2Zd8krmMnO574bWNgKRJ+mB2nwlxUfFNEwr4TFdV1RwF2uT+m7wbzIFo2+WkLjPSa1ogZaJlyX03ewpyoTlh4JUKYplv2wAaaGkwgC301ctiUdPGtLO53IpWXciDd07fSekgAE/xFLlsuriXMM+MQ7CnrNEl6BcNf4Lw=="
    )

    set "OFFSET=--init-offset"
) else (
    REM unrpyc by CensoredUsername
    REM https://github.com/CensoredUsername/unrpyc
    REM __title__ = "Unrpyc Master for Ren'Py v8"
    REM __version__ = 'v2.0.4'
    REM Modified to include Inceton + Version display.
    >"%decompcab%.b64" (
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
        <nul set /p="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"
    )

    set "OFFSET="
)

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
set "found=0"
call :elog -n "%EMPTY%" "!decm6.%LNG%!..."
<nul set /p=!decm6.%LNG%!
mkdir "%decompilerdir%" %DEBUGREDIR%
expand -F:* "%decompcab%" "%decompilerdir%" %DEBUGREDIR%
move /y "%decompilerdir%\unrpyc.py" "%unrpycpy%" %DEBUGREDIR%
move /y "%decompilerdir%\deobfuscate.py" "%deobfuscate%" %DEBUGREDIR%
if not exist "%unrpycpy%" (
    call :elog "%NOK%" "!decm7.%LNG%! %YEL%%unrpycpy%%RES%. !UNACONT.%LNG%!%RES%"
    call :elog .
    pause>nul|set/p=.			!ANYKEY.%LNG%!...
    exit
) else (
    set "found=1"
)
if not exist "%deobfuscate%" (
    call :elog "%NOK%" "!decm7.%LNG%! %YEL%%deobfuscate%%RES%. !UNACONT.%LNG%!%RES%"
    call :elog .
    pause>nul|set/p=.			!ANYKEY.%LNG%!...
    exit
) else (
    if defined found (
        call :elog "%OK%"
    )
)

:: Decompile rpyc files
set "find_sl_py=%WORKDIR%\find_sl.py"
del /f /q "%find_sl_py%" %DEBUGREDIR%
>"%find_sl_py%.b64" (
    echo aW1wb3J0IG9zLCByZSwgc3RydWN0LCB6bGliCgpwYXQgPSByZS5jb21waWxlKAogICAgYidyZWdpc3Rlcl9zbF9kaXNwbGF5YWJsZVxcKFxccypbIlwnXShcXHcrKVsiXCddXFxzKixcXHMqKFtcXHcuXSspXFxzKixcXHMqW14sKV0rXFxzKig/OixcXHMqKFxcZCt8WyJcJ11tYW55WyJcJ10pKT8nLAogICAgcmUuRE9UQUxMLAopCmZvdW5kID0ge30KZm9yIHJvb3QsIF8sIGZpbGVzIGluIG9zLndhbGsoImdhbWUiKToKICAgIGZvciBmbiBpbiBmaWxlczoKICAgICAgICBpZiBub3QgZm4uZW5kc3dpdGgoKCIucnB5YyIsICIucnB5bWMiLCAiLnJweSIsICIucnB5bSIpKToKICAgICAgICAgICAgY29udGludWUKICAgICAgICBwID0gb3MucGF0aC5qb2luKHJvb3QsIGZuKQogICAgICAgIHRyeToKICAgICAgICAgICAgd2l0aCBvcGVuKHAsICJyYiIpIGFzIGY6CiAgICAgICAgICAgICAgICByYXcgPSBmLnJlYWQoKQogICAgICAgICAgICBkYXRhID0gYiIiCiAgICAgICAgICAgIGlmIGZuLmVuZHN3aXRoKCgiLnJweSIsICIucnB5bSIpKToKICAgICAgICAgICAgICAgIGRhdGEgPSByYXcKICAgICAgICAgICAgZWxpZiByYXcuc3RhcnRzd2l0aChiIlJFTlBZIFJQQzIiKToKICAgICAgICAgICAgICAgIHBvcyA9IDEwCiAgICAgICAgICAgICAgICB3aGlsZSBwb3MgKyAxMiA8PSBsZW4ocmF3KToKICAgICAgICAgICAgICAgICAgICBzbG90LCBzdGFydCwgbGVuZ3RoID0gc3RydWN0LnVucGFjaygiSUlJIiwgcmF3W3Bvczpwb3MrMTJdKQogICAgICAgICAgICAgICAgICAgIGlmIHNsb3QgPT0gMDoKICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICAgICAgICAgICAgICBpZiBzbG90ID09IDE6CiAgICAgICAgICAgICAgICAgICAgICAgIGRhdGEgPSB6bGliLmRlY29tcHJlc3MocmF3W3N0YXJ0OnN0YXJ0K2xlbmd0aF0pCiAgICAgICAgICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgICAgICAgICAgICAgcG9zICs9IDEyCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBkYXRhID0gemxpYi5kZWNvbXByZXNzKHJhdykKICAgICAgICAgICAgZm9yIG0gaW4gcGF0LmZpbmRpdGVyKGRhdGEpOgogICAgICAgICAgICAgICAgbmFtZSA9IG0uZ3JvdXAoMSkuZGVjb2RlKCJ1dGYtOCIpCiAgICAgICAgICAgICAgICBjbHMgPSBtLmdyb3VwKDIpLmRlY29kZSgidXRmLTgiKS5zcGxpdCgiLiIpWy0xXQogICAgICAgICAgICAgICAgbmNoaWxkX3N0ciA9IG0uZ3JvdXAoMykuZGVjb2RlKCJ1dGYtOCIpLnN0cmlwKCJcIiciKSBpZiBtLmdyb3VwKDMpIGVsc2UgIm1hbnkiCiAgICAgICAgICAgICAgICBpZiBuY2hpbGRfc3RyID09ICIwIjoKICAgICAgICAgICAgICAgICAgICBuY2hpbGQgPSAwCiAgICAgICAgICAgICAgICBlbGlmIG5jaGlsZF9zdHIgPT0gIjEiOgogICAgICAgICAgICAgICAgICAgIG5jaGlsZCA9IDEKICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgbmNoaWxkID0gIm1hbnkiCiAgICAgICAgICAgICAgICBmb3VuZFtzdHIoY2xzKV0gPSAoc3RyKG5hbWUpLCBuY2hpbGQpCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgcGFzcwoKc2xfcGF0aCA9IG9zLnBhdGguam9pbigiZGVjb21waWxlciIsICJzbDJkZWNvbXBpbGVyLnB5IikKaWYgZm91bmQgYW5kIG9zLnBhdGguZXhpc3RzKHNsX3BhdGgpOgogICAgd2l0aCBvcGVuKHNsX3BhdGgsICJyYiIpIGFzIGY6CiAgICAgICAgdHh0ID0gZi5yZWFkKCkuZGVjb2RlKCJ1dGYtOCIpCiAgICB0YXJnZXQgPSAiICAgICAgICBuYW1lQW5kQ2hpbGRyZW4gPSBzZWxmLmRpc3BsYXlhYmxlX25hbWVzLmdldChrZXkpIgogICAgcmVwbGFjZW1lbnQgPSAoCiAgICAgICAgIiAgICAgICAgbmFtZUFuZENoaWxkcmVuID0gc2VsZi5kaXNwbGF5YWJsZV9uYW1lcy5nZXQoa2V5KSBvciAlci5nZXQoZ2V0YXR0cihhc3QuZGlzcGxheWFibGUsICdfX25hbWVfXycsIE5vbmUpKSIKICAgICAgICAlIChmb3VuZCwpCiAgICApCiAgICBpZiB0YXJnZXQgaW4gdHh0OgogICAgICAgIHdpdGggb3BlbihzbF9wYXRoLCAid2IiKSBhcyBmOgogICAgICAgICAgICBmLndyaXRlKHR4dC5yZXBsYWNlKHRhcmdldCwgcmVwbGFjZW1lbnQsIDEpLmVuY29kZSgidXRmLTgiKSkKICAgICAgICBwcmludCgiQXV0by1yZWdpc3RlcmVkIGN1c3RvbSBTTCBkaXNwbGF5YWJsZXM6ICVyIiAlIChmb3VuZCwpKQ==
)
"%PWRSHELL%" -nologo -noprofile -noninteractive -command "[IO.File]::WriteAllText('%find_sl_py%.tmp', [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String((Get-Content '%find_sl_py%.b64'))))" %DEBUGREDIR%
if exist "!find_sl_py!.tmp" (
    del /f /q "!find_sl_py!.b64" %DEBUGREDIR%
    move /y "!find_sl_py!.tmp" "!find_sl_py!" %DEBUGREDIR%
    echo "!PYTHONSYST!" !PYOPTS! "!find_sl_py!" >>"%UNRENLOG%"
    "!PYTHONSYST!" !PYOPTS! "!find_sl_py!" >>"%UNRENLOG%" 2>&1
    del /f /q "!find_sl_py!" %DEBUGREDIR%
)
call :elog .
call :elog .
call :elog "!decm8.%LNG%!..."

if %PROCESSALL% EQU 0 (
    if "%UNRPYC_NEW%" == "y" (
        if "%OPTION%" == "6" set "OPTION=4"
        if "%OPTION%" == "4" (
            echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% --try-harder "game" >>"%UNRENLOG%"
            "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% --try-harder "game"
        ) else (
            echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% "game" >>"%UNRENLOG%"
            "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --unren %OFFSET% "game"
        )
    ) else (
        set "prevDir="
        for /R "game" %%f in (*.rpyc) do (
            set "currDir=%%~dpf"
            set "error=0"
            set "rpycname=%%~nf"
        	set "rpyfile=%%~dpnf.rpy"
        	set "relativerpy=!rpyfile:%WORKDIR%\game\=!"
        	set "relativePath=%%f"
        	set "relativePath=!relativePath:%WORKDIR%\game\=!"
            set "size=%%~zf"

            if not "!prevDir!" == "!currDir!" (
                call :elog .
                call :elog "!MTITLE1.%LNG%! %YEL%!currDir!%RES%"
                set "prevDir=!currDir!"
            )

        	if not exist "!rpyfile!" (
        		call :elog -n "%EMPTY%" "!decm9.%LNG%! %YEL%!rpycname!.rpyc%RES% - %YEL%!size!%RES% !UNIT.%LNG%!"
                if "%OPTION%" == "6" set "OPTION=4"
        		if "%OPTION%" == "4" (
        			echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %OFFSET% --try-harder "%%f" >>"%UNRENLOG%"
        			"!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %OFFSET% --try-harder "%%f" >>"%UNRENLOG%" 2>&1
        			set "error=!errorlevel!"
        		) else (
        			echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %OFFSET% "%%f" >>"%UNRENLOG%"
        			"!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %OFFSET% "%%f" >>"%UNRENLOG%" 2>&1
        			set "error=!errorlevel!"
        		)
                if !error! NEQ 0 (
                    call :elog "%NOK%" "!LOGCHK.%LNG%!"
                ) else (
                    call :elog "%OK%"
                )
        	) else if exist "!rpyfile!" if "%owrpy%" == "y" (
        		if not exist "!rpyfile!.org" (
                    if %NOBACKUP% EQU 0 (
                        call :elog -n "%EMPTY%" "!decm10.%LNG%! %YEL%!rpycname!.rpy%RES% !decm10a.%LNG%! %YEL%!rpycname!.rpy.org%RES%"
            			copy /y "!rpyfile!" "!rpyfile!.org" %DEBUGREDIR%
                        if !errorlevel! NEQ 0 (
                            call :elog "%NOK%" "!LOGCHK.%LNG%!"
                        ) else (
                            call :elog "%OK%"
                        )
                    )
                ) else if exist "!rpyfile!" if "%owrpy%" == "n" (
                    call :elog "%SKIP%"
        		)

        		call :elog -n "%EMPTY%" "!decm11.%LNG%! %YEL%!rpycname!.rpy%RES%"
                if "%OPTION%" == "6" set "OPTION=4"
        		if "%OPTION%" == "4" (
        			echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --clobber %OFFSET% --try-harder "%%f" >>"%UNRENLOG%"
        			"!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --clobber %OFFSET% --try-harder "%%f" >>"%UNRENLOG%" 2>&1
        			set "error=!errorlevel!"
        		) else (
        			echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --clobber %OFFSET% "%%f" >>"%UNRENLOG%"
        			"!PYTHONSYST!" !PYOPTS! "%unrpycpy%" --clobber %OFFSET% "%%f" >>"%UNRENLOG%" 2>&1
        			set "error=!errorlevel!"
        		)
                if !error! NEQ 0 (
                    call :elog "%NOK%" "!LOGCHK.%LNG%!"
                ) else (
                    call :elog "%OK%"
                )
        	) else (
                call :elog "%SKIP%" "!decm9.%LNG%! %YEL%!rpycname!.rpyc%RES% - %YEL%!size!%RES% !UNIT.%LNG%!"
            )

        )
    )
) else (
    if %NOBACKUP% EQU 0 if "%owrpy%" == "y" (
        for /R "game" %%f in (*.rpy) do (
            set "rpyfile=%%~dpnf.rpy"
            set "rpycfile=%%~dpnf.rpyc"
            set "rpycname=%%~nf"
            if exist "!rpyfile!" if not exist "!rpyfile!.org" (
                call :elog -n "%EMPTY%" "!decm10.%LNG%! %YEL%!rpycname!.rpy%RES% !decm10a.%LNG%! %YEL%!rpycname!.rpy.org%RES%"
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
    set "clobber="
    if "%owrpy%" == "y" set "clobber=--clobber"
    if "%OPTION%" == "6" set "OPTION=4"
    if "%OPTION%" == "4" (
        echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %clobber% %OFFSET% --try-harder "game" >>"%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %clobber% %OFFSET% --try-harder "game" >>"%UNRENLOG%" 2>&1
        set "error=!errorlevel!"
    ) else (
        echo "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %clobber% %OFFSET% "game" >>"%UNRENLOG%"
        "!PYTHONSYST!" !PYOPTS! "%unrpycpy%" %clobber% %OFFSET% "game" >>"%UNRENLOG%" 2>&1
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

echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%uguzip%')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%uguzip%')" %DEBUGREDIR%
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
        goto :skip_ucd
    ) else (
        call :elog "%OK%"
    )
    del /f /q "%ugusoftzip%" %DEBUGREDIR%
    del /f /q "%uguhardzip%" %DEBUGREDIR%
    del /f /q "%uguzip%" %DEBUGREDIR%
    del /f /q "%TEMP%\readme.txt" %DEBUGREDIR%
)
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
call :elog "!INCASEOF.%LNG%!%RES%"
call :elog "%MAG%https://f95zone.to/threads/universal-gallery-unlocker-2024-01-24-zlzk.136812/%RES%"
call :elog .
call :elog "!TWADD.%LNG%! %YEL%%ucddir%.%RES%"
call :elog .
call :elog "!INCASEDEL.%LNG%!%RES%"
call :elog "%YEL%%ucddir%%RES%"
call :elog .
call :elog -n "%EMPTY%" "!choicei.%LNG%!.."

echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%ucdzip%')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%ucdzip%')" %DEBUGREDIR%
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
        move /y "%ucdzip_part1%" %TEMP%\part1.zip %DEBUGREDIR%
    )
    if not exist "%ucdzip_part2%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%ucdzip_part2%%RES%"
        call :elog .
        goto :skip_ucd
    ) else (
        move /y "%ucdzip_part2%" %TEMP%\part2.zip %DEBUGREDIR%
    )
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part1.zip' '%WORKDIR%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part1.zip' '%WORKDIR%'" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%ucdzip_part1%%RES%"
        goto :skip_ucd
    )
    echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part2.zip' '%WORKDIR%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Force '%TEMP%\part2.zip' '%WORKDIR%'" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNEXTRACT.%LNG%! %YEL%%ucdzip_part2%%RES%"
        call :elog .
        goto :skip_ucd
    )
    call :elog "%OK%%"
    :skip_ucd
	del /f /q "%ucdzip%" %DEBUGREDIR%
    del /f /q "%ucdzip_part1%" %DEBUGREDIR%
    del /f /q "%TEMP%\part1.zip" %DEBUGREDIR%
    del /f /q "%ucdzip_part2%" %DEBUGREDIR%
    del /f /q "%TEMP%\part2.zip" %DEBUGREDIR%
    del /f /q "%TEMP%\readme.txt" %DEBUGREDIR%
)
timeout /T 2 >nul
goto :eof


:: Download and install Universal Transparent Text Box Mod by Penfold Mole
:add_utbox
set "utboxmsg.en=Checking for 7zip.exe availability."
set "utboxmsg.fr=Vérification de la disponibilité de 7zip.exe."
set "utboxmsg.es=Verificación de la disponibilidad de 7zip.exe."
set "utboxmsg.it=Verifica la disponibilità di 7zip.exe."
set "utboxmsg.de=7zip.exe Verfication."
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
echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%utboxzip%')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%utboxzip%')" %DEBUGREDIR%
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
if exist "%utboxzip%" if not %utboxzip% == "" (del /f /q "%utboxzip%" %DEBUGREDIR%)
if exist "%utbox_tdir%" if not %utbox_tdir% == "" (rd /s /q "%utbox_tdir%" %DEBUGREDIR%)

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

echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%urm_zip%.tmp')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%url%','%urm_zip%.tmp')" %DEBUGREDIR%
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
    :skip_urm
	del /f /q "%urm_zip%" %DEBUGREDIR%
)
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

set "enter_url.en=Enter the URL or local path to the add-on (zip, rar, or folder): "
set "enter_url.fr=Entrez l'URL ou le chemin local vers l'add-on (zip, rar ou dossier) : "
set "enter_url.es=Ingrese la URL o ruta local al add-on (zip, rar o carpeta): "
set "enter_url.it=Inserisci l'URL o il percorso locale all'add-on (zip, rar o cartella): "
set "enter_url.de=Geben Sie die URL oder den lokalen Pfad zum Add-on ein (zip, rar oder Ordner): "
set "enter_url.ru=Введите URL или локальный путь к аддону (zip, rar или папка): "
set "enter_url.zh=输入插件的 URL 或本地路径（zip、rar 或文件夹）："

call :elog .
call :elog "!TWADD.%LNG%! %YEL%%WORKDIR%\game\!custom_name.%LNG%!...%RES%"
call :elog .
call :elog "!choicep.%LNG%!.."

set /p "addon_path=!enter_url.%LNG%!"
if not defined addon_path (
    call :elog "%NOK%" "No path provided."
    goto :eof
)

set "addon_path=%addon_path:"=%"

:: Check if it's a URL or local path
echo %addon_path% | %SystemRoot%\System32\findstr.exe /r "^https\?://" >nul
if %errorlevel% EQU 0 (
    :: It's a URL
    set "temp_zip=%TEMP%\custom_addon.zip"
    call :elog -n "%EMPTY%" "!download.%LNG%!.."
    echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%addon_path%','%temp_zip%')" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%addon_path%','%temp_zip%')" %DEBUGREDIR%
    if !errorlevel! NEQ 0 (
        call :elog "%NOK%" "!UNDWNLD.%LNG%! %MAG%%addon_path%%RES%"
        goto :skip_custom
    )
    set "source=%temp_zip%"
) else (
    :: Local path
    if not exist "%addon_path%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%%addon_path%%RES%"
        goto :skip_custom
    )
    set "source=%addon_path%"
)

:: Check if it's a zip/rar or folder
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
    <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIGltcG9ydCByZQ0KDQogICAgIyBQbGFjZWhvbGRlcnMgcmVwbGFjZWQgYnkgUG93ZXJTaGVsbCBiZWZvcmUgZXhlY3V0aW9uDQogICAgT0xEID0gIm9sZG5hbWUiDQogICAgTkVXID0gIm5ld25hbWUiDQoNCiAgICBkZWYgX2Nhc2VfbGlrZShzLCBtb2RlbCk6DQogICAgICAgICMgQWxpZ24gdGhlIGNhc2Ugb2YgcyB3aXRoIHRoYXQgb2YgbW9kZWwgKHVwcGVyLCBUaXRsZSwgbG93ZXIpDQogICAgICAgIGlmIG1vZGVsLmlzdXBwZXIoKToNCiAgICAgICAgICAgIHJldHVybiBzLnVwcGVyKCkNCiAgICAgICAgZWxpZiBtb2RlbFs6MV0uaXN1cHBlcigpIGFuZCBtb2RlbFsxOl0uaXNsb3dlcigpOg0KICAgICAgICAgICAgcmV0dXJuIHMuY2FwaXRhbGl6ZSgpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByZXR1cm4gcy5sb3dlcigpDQoNCiAgICBkZWYgcmVwbGFjZV90ZXh0KHQpOg0KICAgICAgICBvbGQgPSBPTEQNCiAgICAgICAgbmV3ID0gTkVXDQoNCiAgICAgICAgb19lc2MgPSByZS5lc2NhcGUob2xkKQ0KICAgICAgICBmX29sZCA9IG9sZFs6MV0NCiAgICAgICAgZl9uZXcgPSBuZXdbOjFdDQoNCiAgICAgICAgIyAxKSBSZXBsYWNlbWVudCBvZiB0aGUgZW50aXJlIHdvcmQgKGNhc2UtaW5zZW5zaXRpdmUpIHdpdGggY2FzZSByZXN0b3JhdGlvbg0KICAgICAgICBiYXNlX3BhdCA9IHJlLmNvbXBpbGUocmYiXGIoP2k6KHtvX2VzY30pKVxiIikNCiAgICAgICAgZGVmIGJhc2VfcmVwbChtKToNCiAgICAgICAgICAgIHJldHVybiBfY2FzZV9saWtlKG5ldywgbS5ncm91cCgxKSkNCiAgICAgICAgdCA9IGJhc2VfcGF0LnN1YihiYXNlX3JlcGwsIHQpDQoNCiAgICAgICAgIyAyKSBTdHV0dGVyaW5nIHR5cGU6IGMtY29ubm9yIOKGkiBqLWpvZSAoYW5kIGNhc2UgdmFyaWFudHMpDQogICAgICAgIHN0MV9wYXQgPSByZS5jb21waWxlKHJmIlxiKFt7Zl9vbGQubG93ZXIoKX17Zl9vbGQudXBwZXIoKX1dKS0oP2k6KHtvX2VzY30pKVxiIikNCiAgICAgICAgZGVmIHN0MV9yZXBsKG0pOg0KICAgICAgICAgICAgcHJlZiA9IG0uZ3JvdXAoMSkgICAgICAgIyBwcmVmaXggbGV0dGVyIChjL0MpDQogICAgICAgICAgICBvbGRfcGFydCA9IG0uZ3JvdXAoMikgICAjIHdvcmQgKGNvbm5vci9Db25ub3IvQ09OTk9SKQ0KICAgICAgICAgICAgbmV3X3dvcmQgPSBfY2FzZV9saWtlKG5ldywgb2xkX3BhcnQpDQogICAgICAgICAgICBuZXdfZmlyc3QgPSBmX25ldy51cHBlcigpIGlmIHByZWYuaXN1cHBlcigpIGVsc2UgZl9uZXcubG93ZXIoKQ0KICAgICAgICAgICAgcmV0dXJuIGYie25ld19maXJzdH0te25ld193b3JkfSINCiAgICAgICAgdCA9IHN0MV9wYXQuc3ViKHN0MV9yZXBsLCB0KQ0KDQogICAgICAgICMgMykgU3R1dHRlcmluZyB0eXBlOiBjby1jb25ub3Ig4oaSIGpvLWpvZSAoYW5kIGNhc2UgdmFyaWFudHMpDQogICAgICAgIHN0Ml9wYXQgPSByZS5jb21waWxlKHJmIlxiKFt7Zl9vbGQubG93ZXIoKX17Zl9vbGQudXBwZXIoKX1dKShbb09dKS0oP2k6KHtvX2VzY30pKVxiIikNCiAgICAgICAgZGVmIHN0Ml9yZXBsKG0pOg0KICAgICAgICAgICAgcHJlZiA9IG0uZ3JvdXAoMSkgICAgICAgIyBwcmVmaXggbGV0dGVyIChjL0MpDQogICAgICAgICAgICBvY2hhciA9IG0uZ3JvdXAoMikgICAgICAjICdvJyBvciAnTycNCiAgICAgICAgICAgIG9sZF9wYXJ0ID0gbS5ncm91cCgzKSAgICMgd29yZCAoY29ubm9yL0Nvbm5vci9DT05OT1IpDQogICAgICAgICAgICBuZXdfd29yZCA9IF9jYXNlX2xpa2UobmV3LCBvbGRfcGFydCkNCiAgICAgICAgICAgIG5ld19maXJzdCA9IGZfbmV3LnVwcGVyKCkgaWYgcHJlZi5pc3VwcGVyKCkgZWxzZSBmX25ldy5sb3dlcigpDQogICAgICAgICAgICAjIEtlZXAgdGhlIGNhc2Ugb2YgdGhlICdvJyBsZXR0ZXIgYXMgZW5jb3VudGVyZWQNCiAgICAgICAgICAgIHJldHVybiBmIntuZXdfZmlyc3R9e29jaGFyfS17bmV3X3dvcmR9Ig0KICAgICAgICB0ID0gc3QyX3BhdC5zdWIoc3QyX3JlcGwsIHQpDQoNCiAgICAgICAgcmV0dXJuIHQNCg0KICAgIGNvbmZpZy5yZXBsYWNlX3RleHQgPSByZXBsYWNlX3RleHQNCiAgICBkZWwgcmVwbGFjZV90ZXh0DQo="
)
call :elog .
call :pwsh_exp "!choicel.%LNG%!.." "%unr-unkonwn%"
if not exist "%unr-unkonwn%" (
    call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%!unr-unkonwn!%RES%"
    call :elog .
    goto :anynameend
) else (
    del /f /q "%unr-unkonwn%.b64" %DEBUGREDIR%
    echo "%PWRSHELL%" -NoProfile -Command "(Get-Content '%unr-unkonwn%.tmp') -replace 'newname', '%newname%' | Set-Content '%unr-unkonwn%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "(Get-Content '%unr-unkonwn%.tmp') -replace 'newname', '%newname%' | Set-Content '%unr-unkonwn%'" %DEBUGREDIR%
    echo "%PWRSHELL%" -NoProfile -Command "(Get-Content '%unr-unkonwn%') -replace 'oldname', '%oldname%' | Set-Content '%unr-unkonwn%'" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "(Get-Content '%unr-unkonwn%') -replace 'oldname', '%oldname%' | Set-Content '%unr-unkonwn%'" %DEBUGREDIR%
    if not exist "%unr-unkonwn%" (
        call :elog "%NOK%" "!FNOTFOUND.%LNG%! %YEL%!unr-unkonwn!%RES%"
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
    :anynameend
    del /f /q "%unr-unkonwn%.tmp" %DEBUGREDIR%
)

:anynameend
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
for /R ".\game" %%f in (*.rpa.org *.rpy.org *.rpyc.org) do (
    set "currDir=%%~dpf"
    set "orgfile=%%f"
    set "filename=%%~nxf"
    set "dstfilename=!filename:.org=!"
    set "dstfile=!orgfile:.org=!"

    set "rmsg.en=Moving %YEL%!filename!%RES% to %YEL%!dstfilename!%RES%"
    set "rmsg.fr=Renommage de %YEL%!filename!%RES% en %YEL%!dstfilename!%RES%"
    set "rmsg.es=Cambio de nombre de %YEL%!filename!%RES% a %YEL%!dstfilename!%RES%"
    set "rmsg.it=Rinominare %YEL%!filename!%RES% in %YEL%!dstfilename!%RES%"
    set "rmsg.de=Umbenennung von %YEL%!filename!%RES% in %YEL%!dstfilename!%RES%"
    set "rmsg.tu=Переименование %YEL%!filename!%RES% в %YEL%!dstfilename!%RES%"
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
for /R ".\game" %%f in (*.rpa.org *.rpy.org *.rpyc.org) do (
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
set "etext2.es=No se encontraron archivos de juego con las extensiones .exe -o .py."
set "etext2.it=Nessun file di gioco trovato con le estensioni .exe -o .py."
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
set "etext7.de=Bitte verwenden Sie zuerst Option 2, um das Spiel zudekompilieren."
set "etext7.ru=Пожалуйста, сначала используйте опцию 2, чтобы декомпилировать игру."
set "etext7.zh=请先使用选项 2 来反编译游戏。"

set "etext8.en=Please use option 1 to unpack the game first."
set "etext8.fr=Veuillez utiliser l'option 1 pour désarchiver le jeu d'abord."
set "etext8.es=Por favor, use la opcion 1 para descomprimir el juego primero."
set "etext8.it=Si prega di utilizzare l'opzione 1 per disarchivare il gioco prima."
set "etext8.de=Bitte verwenden Sie zuerst Option 1, um das Spiel zu entpacken."
set "etext8.ru=Пожалуйста, сначала используйте опцию 1, чтобы распаковать игру."
set "etext8.zh=请先使用选项 1 来解压游戏。"

:: Check if needed files for extraction are present
set "RpysFound=0"
for /r ".\game" %%F in (*.rpy) do (
    echo %%F | %SystemRoot%\System32\findstr.exe /i /c:"\\tl\\" >nul
    if errorlevel 1 set /a RpysFound+=1
)
if %RpysFound% LEQ 3 (
    call :elog .
    call :elog "%NOK%" "!etext6.%LNG%!"
    set "RpycFound=0"
    for /r ".\game" %%F in (*.rpyc) do (
        echo %%F | %SystemRoot%\System32\findstr.exe /i /c:"\\tl\\" >nul
        if errorlevel 1 set /a RpycFound+=1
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
if not "%OPTION%" == "m" echo.
call :elog -n "%EMPTY%" "!etext1.%LNG%!..."

:: find the current game name by checking the presence of same name with .exe, .py and .sh extension
set "processed="
set "fname="
:: Do not test with sh, it can be not shipped
for %%e in (exe py) do (
    for %%f in (*.%%e) do (
        set "tempfname=%%~nf"

        REM Check if this name has already been processed
        echo !processed! | %SystemRoot%\System32\findstr.exe /i "\!tempfname!" >nul
        if errorlevel 1 (
            REM Count how many files with this name exist
            set /a count=0
            for %%x in (exe py) do (
                if exist "%%~dpf!tempfname!.%%x" (
                    set /a count+=1
                )
            )
            if !count! EQU 2 (
                call :elog "%OK%" "%YEL%!tempfname!%RES%"
                set "processed=!processed! !tempfname!"
                set "fname=!tempfname!"
                goto :found_name
            )
        )
    )
)

:: If no name found, ask user to input the name
if "%fname%"  == "" (
    call :elog "%NOK%" "!etext2.%LNG%!"
    goto :input_name
)

:input_name
call :elog .
set /p "fname=!etext5.%LNG%!"
if "%fname%" == "" (
    call :elog "%NOK%" "!etext2.%LNG%!"
    goto :input_name
) else (
    if not exist "%WORKDIR%\%fname%.exe" (
        call :elog "%NOK%" "!etext2.%LNG%!"
        goto :input_name
    )
)

:found_name
call :elog .
set /p "translation_lang=!etext3.%LNG%!"

if not defined translation_lang (
	set "translation_lang=french"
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
set "areg3.es=Adding the right-click menu entry to the registry"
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
set "areg5.fr=Vous deez d'abord supprimer l'ancienne clé du registre avec l'option -."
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
set error=%errorlevel%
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


:: Replace batch file if updated an set relauch if needed
:update_file
goto :eof
set "updating.en=Updating batch file: "
set "updating.fr=Mise à jour du fichier batch : "
set "updating.es=Actualizando archivo por lotes: "
set "updating.it=Aggiornamento del file batch: "
set "updating.de=Aktualisierung der Batch-Datei: "
set "updating.ru=Обновление пакетного файла: "
set "updating.zh=正在更新批处理文件："

set "rupdating.en=Updating the running batch file: "
set "rupdating.fr=Mise à jour du fichier batch en cours : "
set "rupdating.es=Actualizando el archivo por lotes en ejecución: "
set "rupdating.it=Aggiornamento del file batch in esecuzione: "
set "rupdating.de=Aktualisierung der laufenden Batch-Datei: "
set "rupdating.ru=Обновление запущенного пакетного файла: "
set "rupdating.zh=正在更新运行中的批处理文件："

set "batch_name=%~1"
set "running_batch=%~nx0"

:: If no difference do nothing
%SystemRoot%\System32\fc.exe "%UPD_TDIR%\%batch_name%.bat" "%SCRIPTDIR%%batch_name%.bat" %DEBUGREDIR%
if %errorlevel% EQU 0 (
    goto :eof
)

:: Check if the new batch file is different from the running one
if "%batch_name%.bat" == "%running_batch%" goto :special_upd

call :elog -n "%EMPTY%" "!updating.%LNG%! %YEL%%SCRIPTDIR%%batch_name%.bat%RES%"
move /y "%SCRIPTDIR%%batch_name%.bat" "%SCRIPTDIR%%batch_name%.old" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 2
)
copy /y "%UPD_TDIR%\%batch_name%.bat" "%SCRIPTDIR%%batch_name%.bat" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 2
) else (
    call :elog "%OK%"
)
timeout /T 2 >nul
goto :eof


:special_upd
call :elog -n "%EMPTY%" "!rupdating.%LNG%! %YEL%%SCRIPTDIR%%batch_name%.bat %RES%"
copy /y "%SCRIPTDIR%%batch_name%.bat" "%SCRIPTDIR%%batch_name%.old" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 2
)
copy /y "%UPD_TDIR%\%batch_name%.bat" "%SCRIPTDIR%%batch_name%-new.bat" %DEBUGREDIR%
if %errorlevel% NEQ 0 (
    call :elog "%NOK%" "!LOGCHK.%LNG%!"
    call :elog .
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    call :exitn 2
) else (
    call :elog "%OK%"
)
set "relaunch=1"
goto :eof


:: When it's not unavailable, show message and exit
:unavailable
setlocal enabledelayedexpansion
if "%RENPYVERSION%" == "7" (
    set "unavailable.en=This feature is unavailable in this version."
    set "unavailable.fr=Cette fonctionnalité n'est pas disponible dans cette version."
    set "unavailable.es=Esta función no está disponible en esta versión."
    set "unavailable.it=Questa funzione non è disponibile in questa versione."
    set "unavailable.de=Diese Funktion ist in dieser Version nicht verfügbar."
    set "unavailable.ru=Эта функция недоступна в этой версии."
    set "unavailable.zh=此功能在此版本中不可用。"
)
if "%RENPYVERSION%" == "8" (
    set "unavailable.en=This feature is unavailable for now, need more coding."
    set "unavailable.fr=Cette fonctionnalité n'est pas disponible pour le moment, nécessite plus de codage."
    set "unavailable.es=Esta función no está disponible por ahora, necesita más codificación."
    set "unavailable.it=Questa funzione non è disponibile per ora, necessita di più codice."
    set "unavailable.de=Diese Funktion ist derzeit nicht verfügbar, es wird mehr Programmierung benötigt."
    set "unavailable.ru=Эта функция недоступна, требуется больше кода."
    set "unavailable.zh=此功能暂不可用，需要更多编码。"
)

call :elog .
call :elog "%WARN%" "!unavailable.%LNG%!"

timeout /T 2 >nul
endlocal
goto :menu


:: Verify if an update is necessary
:check_update
goto :eof
:: This URL should point to a text file containing the latest version link
set "upd_url=https://github.com/Lurmel/UnRen-forall/blob/main/UnRen-link.txt?raw=true"
set "upd_link=UnRen-link"
set "upd_file=UnRen-new"
set "upd_clog=UnRen-Changelog"
set "new_upd=0"
set "relaunch=0"

set "cupd1.en=Checking for updates"
set "cupd1.fr=Vérification des mises à jour"
set "cupd1.es=Comprobando si hay actualizaciones"
set "cupd1.it=Controllo degli aggiornamenti"
set "cupd1.de=Überprüfung auf Updates"
set "cupd1.ru=Проверка обновлений"
set "cupd1.zh=正在检查更新"

set "cupd2.en=No updates found."
set "cupd2.fr=Aucune mise à jour trouvée."
set "cupd2.es=No se encontraron actualizaciones."
set "cupd2.it=Nessun aggiornamento trovato."
set "cupd2.de=Keine Updates gefunden."
set "cupd2.ru=Обновлений не найдено."
set "cupd2.zh=未找到更新。"

set "cupd3.en=An update is available."
set "cupd3.fr=Une mise à jour est disponible."
set "cupd3.es=Una actualización está disponible."
set "cupd3.it=Un aggiornamento è disponibile."
set "cupd3.de=Ein Update ist verfügbar."
set "cupd3.ru=Доступно обновление."
set "cupd3.zh=有可用的更新。"

set "cupd4.en=Downloading the latest version from:"
set "cupd4.fr=Téléchargement de la dernière version depuis :"
set "cupd4.es=Descargando la última versión desde:"
set "cupd4.it=Download dell'ultima versione da:"
set "cupd4.de=Herunterladen der neuesten Version von:"
set "cupd4.ru=Загрузка последней версии с:"
set "cupd4.zh=正在从以下位置下载最新版本："

set "cupd5.en=Update complete."
set "cupd5.fr=Mise à jour terminée."
set "cupd5.es=Actualización completa."
set "cupd5.it=Aggiornamento completato."
set "cupd5.de=Update abgeschlossen."
set "cupd5.ru=Обновление завершено."
set "cupd5.zh=更新完成。"

set "cupd6.en=Error downloading update."
set "cupd6.fr=Erreur lors du téléchargement de la mise à jour."
set "cupd6.es=Error al descargar la actualización."
set "cupd6.it=Errore durante il download dell'aggiornamento."
set "cupd6.de=Fehler beim Herunterladen des Updates."
set "cupd6.ru=Ошибка при загрузке обновления."
set "cupd6.zh=下载更新时出错。"

set "cupd7.en=Do you want to update now? [Y/N] (default: N):"
set "cupd7.fr=Voulez-vous faire la mise à jour maintenant ? [O/N] (défaut : N) :"
set "cupd7.es=¿Desea actualizar ahora? [S/N] (predeterminado: N):"
set "cupd7.it=Vuoi aggiornare adesso? [S/N] (impostazione predefinita: N):"
set "cupd7.de=Möchten Sie jetzt aktualisieren? [Y/N] (Standard: N):"
set "cupd7.ru=Хотите обновиться сейчас? [Y/N] (по умолчанию: N):"
set "cupd7.zh=是否立即更新？[Y/N]（默认 N）："

set "cupd8.en=No download update link found."
set "cupd8.fr=Aucun lien de téléchargement de mise à jour trouvé."
set "cupd8.es=No se encontró el enlace de descarga de la actualización."
set "cupd8.it=Non è stato trovato il link per il download dell'aggiornamento."
set "cupd8.de=Kein Download-Update-Link gefunden."
set "cupd8.ru=Ссылка для загрузки обновления не найдена."
set "cupd8.zh=未找到下载更新链接。"

call :elog .
call :elog -n "%EMPTY%" "!cupd1.%LNG%!..."
del /f /q "%TEMP%\%upd_link%.tmp" %DEBUGREDIR%
echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%upd_url%', '%TEMP%\%upd_link%.tmp')" >> "%UNRENLOG%"
"%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%upd_url%', '%TEMP%\%upd_link%.tmp')" %DEBUGREDIR%
if not exist "%TEMP%\%upd_link%.tmp" (
    call :elog "%NOK%" "!cupd6.%LNG%!"
    goto :eof
) else (
    REM First time
    if not exist "%SCRIPTDIR%%upd_link%.txt" (
        copy /y nul "%SCRIPTDIR%%upd_link%.txt" %DEBUGREDIR%
    )
    %SystemRoot%\System32\fc.exe "%TEMP%\%upd_link%.tmp" "%SCRIPTDIR%%upd_link%.txt" %DEBUGREDIR%
    if !errorlevel! GEQ 1 (
        call :elog "%OK%" "%YEL%!cupd3.%LNG%!%RES%"

        REM Rename and launch %upd_link%.bat to generate UnRen-Changelog.txt
        copy /y "%TEMP%\%upd_link%.tmp" "%SCRIPTDIR%%upd_link%.bat" %DEBUGREDIR%
        set "forall_url="
        call "%SCRIPTDIR%%upd_link%.bat" %DEBUGREDIR%
        del /f /q "%SCRIPTDIR%%upd_link%.bat" %DEBUGREDIR%
        if not defined forall_url (
            call :elog "%NOK%" "%YEL%!cupd8.%LNG%!%RES%"
            call :elog .
            timeout /T 2 >nul
            goto :eof
        )
        move /y "%SCRIPTDIR%%upd_clog%.txt" "%SCRIPTDIR%%upd_clog%.b64" %DEBUGREDIR%
        echo "%PWRSHELL%" -NoProfile -Command "[IO.File]::WriteAllBytes('%SCRIPTDIR%%upd_clog%.tmp', [Convert]::FromBase64String((Get-Content '%SCRIPTDIR%%upd_clog%.b64' -Raw)))" >> "%UNRENLOG%"
        "%PWRSHELL%" -NoProfile -Command "[IO.File]::WriteAllBytes('%SCRIPTDIR%%upd_clog%.tmp', [Convert]::FromBase64String((Get-Content '%SCRIPTDIR%%upd_clog%.b64' -Raw)))" %DEBUGREDIR%
        call :elog .
        type "%SCRIPTDIR%%upd_clog%.tmp"
        del /f /q "%SCRIPTDIR%%upd_clog%.b64" %DEBUGREDIR%
        del /f /q "%SCRIPTDIR%%upd_clog%.tmp" %DEBUGREDIR%

        call :elog .
        call :elog .
        call :choiceEx "!cupd7.%LNG%!" "OSJYN" "N" "%CTIME%" "-rawMsg"
        if !errorlevel! EQU 5 goto :eof
        set "new_upd=1"
    ) else (
        call :elog "%SKIP%" "%YEL%!cupd2.%LNG%!%RES%"

        goto :eof
    )
)

call :elog .
call :elog "!INCASEOF.%LNG%!%RES%"
call :elog "%MAG%%URL_REF%%RES%"
if %new_upd% EQU 1 (
    call :elog .
    call :elog -n "%EMPTY%" "!cupd4.%LNG%! %YEL%%forall_url%%RES%..."
    echo "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%forall_url%','%TEMP%\%upd_file%.tmp')" >> "%UNRENLOG%"
    "%PWRSHELL%" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile('%forall_url%','%TEMP%\%upd_file%.tmp')" %DEBUGREDIR%
    if not exist "%TEMP%\%upd_file%.tmp" (
        call :elog "%NOK%" "%YEL%!cupd6.%LNG%!%RES%"
        call :elog .
        timeout /T 2 >nul

        goto :eof
    ) else (
        move /y "%TEMP%\%upd_file%.tmp" "%TEMP%\%upd_file%.zip" %DEBUGREDIR%
        if not exist "%TEMP%\%upd_file%.zip" (
            call :elog "%NOK%" "%YEL%!cupd6.%LNG%!%RES%"
            call :elog .
            timeout /T 2 >nul

            goto :eof
        ) else (
            if exist "%UPD_TDIR%" rd /s /q "%UPD_TDIR%" %DEBUGREDIR%
            mkdir "%UPD_TDIR%" %DEBUGREDIR%
            echo "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Path '%TEMP%\%upd_file%.zip' -DestinationPath '%UPD_TDIR%' -Force" >> "%UNRENLOG%"
            "%PWRSHELL%" -NoProfile -Command "Expand-Archive -Path '%TEMP%\%upd_file%.zip' -DestinationPath '%UPD_TDIR%' -Force" %DEBUGREDIR%
            if !errorlevel! NEQ 0 (
                call :elog "%NOK%" "%YEL%!cupd6.%LNG%!%RES%"
                call :elog .
                timeout /T 2 >nul

                goto :eof
            ) else (
                del /f /q "%TEMP%\%upd_file%.zip" %DEBUGREDIR%
            )
            for %%f in (forall legacy current) do (
                call :update_file "UnRen-%%~f"
            )
            copy /y "%TEMP%\%upd_link%.tmp" "%SCRIPTDIR%%upd_link%.txt" %DEBUGREDIR%
            rd /s /q "%UPD_TDIR%" %DEBUGREDIR%
            if !relaunch! EQU 1 (
                call :elog .
                timeout /T 2 >nul
                call "%SCRIPTDIR%!BASENAME!-new.bat" "%WORKDIR%"

                call :exitn 0
            )
            call :elog .
            call :elog "%OK%" "%YEL%!cupd5.%LNG%!%RES%"
            call :elog .
        )
    )
)
timeout /T 2 >nul
goto :eof


