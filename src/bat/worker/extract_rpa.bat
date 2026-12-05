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
{{B64:python/detect_rpa_ext.py|    }}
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
{{B64:python/check_rpa_space.py|    }}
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
{{RPATOOL_COMMENT}}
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
{{B64:{{RPATOOL_FAST_FILE}}|        }}
    )
) else (
    >"%rpatool%.b64" (
{{B64:{{RPATOOL_LOADER_FILE}}|        }}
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
{{B64:python/altrpatool.py|    }}
)
call :pwsh_exp "!extm9a.%LNG%!..." "%altrpatool%"
if not exist "%altrpatool%" (
    call :elog "%NOK%" "!FCREATE.%LNG%! %YEL%%altrpatool%%RES%"
) else (
    call :elog "%OK%"
)
goto :eof


