:: Splash screen
:menu
set "sscreen1.en=is no longer a script for processing RPYC and RPA but a launcher,"
set "sscreen1.fr=n'est plus un script pour les traitements des RPYC et RPA mais un lanceur,"
set "sscreen1.es=ya no es un script para procesar RPYC y RPA, sino un lanzador."
set "sscreen1.it=Non è più uno script per elaborare RPYC e RPA, ma un launcher,"
set "sscreen1.de=ist kein Skript mehr zur Verarbeitung von RPYC und RPA, sondern ein Launcher,"
set "sscreen1.ru=больше не является скриптом для обработки RPYC и RPA, а является программой запуска,"
set "sscreen1.zh=不再是一个用于处理 RPYC 和 RPA 的脚本，而是一个启动器，"

set "sscreen2.en=to launch UnRen-legacy.bat or UnRen-current.bat."
set "sscreen2.fr=pour exécuter UnRen-legacy.bat ou UnRen-current.bat."
set "sscreen2.es=para lanzar UnRen-legacy.bat o UnRen-current.bat."
set "sscreen2.it=per lanciare UnRen-legacy.bat o UnRen-current.bat."
set "sscreen2.de=um UnRen-legacy.bat oder UnRen-current.bat zu starten."
set "sscreen2.ru=для запуска UnRen-legacy.bat или UnRen-current.bat."
set "sscreen2.zh=用于启动 UnRen-legacy.bat 或 UnRen-current.bat。"

set "sscreen3.en=Made with %RED%<3%YEL% for the fans - by JoeLurmel @ f95zone.to"
set "sscreen3.fr=Fait avec %RED%<3%YEL% pour les fans - par JoeLurmel @ f95zone.to"
set "sscreen3.es=Hecho con %RED%<3%YEL% para los fans - por JoeLurmel @ f95zone.to"
set "sscreen3.it=Fatto con %RED%<3%YEL% per i fan - di JoeLurmel @ f95zone.to"
set "sscreen3.de=Hergestellt mit %RED%<3%YEL% für die Fans - von JoeLurmel @ f95zone.to"
set "sscreen3.ru=Сделано с %RED%<3%YEL% для фанатов - JoeLurmel @ f95zone.to"
set "sscreen3.zh=由 JoeLurmel @ f95zone.to 为粉丝制作 - %RED%<3%YEL%"

if "%NOCLS%" == "0" cls
:: call :center "%ORG%__________________________________________________________________________________%RES%"
call :center "%ORG%╔═══════════════════════════════════════════════════════════════════════════════════╗%RES%"
echo               %ORG%    __  __      ____                  __          __%RES%
echo               %ORG%   / / / /___  / __ \___  ____       / /_  ____ _/ /_%RES%
echo               %ORG%  / / / / __ \/ /_/ / _ \/ __ \     / __ \/ __ ^`/ __/%RES%
echo               %ORG% / /_/ / / / / __  /  __/ / / / _  / /_/ / /_/ / /_%RES%
echo               %ORG% \____/_/ /_/_/  \_\___/_/ /_/ (_) \_.__/\__^,_/\__/ - %NAME% %CYA%%VERSION%%RES%
echo.
echo                 !sscreen1.%LNG%!
echo                 !sscreen2.%LNG%!
echo.
call :center "%YEL%!INCASEOF.%LNG%!%RES%"
call :center "%MAG%%URL_REF%%RES%"
echo.
call :center "%YEL%!sscreen3.%LNG%!%RES%"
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

set "choice1.en=Launch UnRen-legacy.bat."
set "choice1.fr=Lancer UnRen-legacy.bat."
set "choice1.es=Lanzar UnRen-legacy.bat."
set "choice1.it=Eseguire UnRen-legacy.bat."
set "choice1.de=UnRen-legacy.bat ausführen."
set "choice1.ru=Запустить UnRen-legacy.bat."
set "choice1.zh=启动 UnRen-legacy.bat。"

set "choice2.en=Launch UnRen-current.bat."
set "choice2.fr=Lancer UnRen-current.bat."
set "choice2.es=Lanzar UnRen-current.bat."
set "choice2.it=Eseguire UnRen-current.bat."
set "choice2.de=UnRen-current.bat ausführen."
set "choice2.ru=Запустить UnRen-current.bat."
set "choice2.zh=启动 UnRen-current.bat。"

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

set "choicem.en=Multiple choice in one shot"
set "choicem.fr=Choix multiples en une seule fois"
set "choicem.es=Selección múltiple de una sola vez"
set "choicem.it=Scelta multipla in un colpo solo"
set "choicem.de=Mehrfachauswahl auf einmal"
set "choicem.ru=Множественный выбор за один раз"
set "choicem.zh=一次性应用多个选项"

set "choicen.en=Remove the nasty sync folder in the %YEL%AppData subfolder%RES%."
set "choicen.fr=Supprimer le dossier de synchronisation nuisible dans le %YEL%sous dossier AppData%RES%."
set "choicen.es=Eliminar el carpeta de sincronización peligrosa en el %YEL%subcarpeta AppData%RES%."
set "choicen.it=Rimuovi la cartella di sincronizzazione pericolosa nel %YEL%sotto cartella AppData%RES%."
set "choicen.de=Entferne das schmutzige Synchronisationsverzeichnis im %YEL%Unterverzeichnis AppData%RES%."
set "choicen.ru=Удалить нежелательную папку синхронизации в подпапке %YEL%AppData%RES%."
set "choicen.zh=在 %YEL%AppData%RES% 子文件夹中删除那个不好的同步文件夹。"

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

set "mquest.en=Your choice (1,2,a-n,p,r,s,t,+,-,x,z by default "
set "mquest.fr=Votre choix (1, 2, a-n, p, r, s, t, +, -, x, z par défaut "
set "mquest.es=Su elección (1,2,a-n,p,r,s,t,+,-,x,z por defecto "
set "mquest.it=La tua scelta (1,2,a-n,p,r,s,t,+,-,x,z predefinito "
set "mquest.de=Ihre Wahl (1,2,a-n,p,r,s,t,+,-,x,z für Standard "
set "mquest.ru=Ваш выбор (1,2,a-n,p,r,s,t,+,-,x,z по умолчанию "
set "mquest.zh=您的选择（1, 2, a-n, p, r, s, t, +, -, x, z 默认 "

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

:: Menu display
echo.
call :center "!MTITLE1.%LNG%!%YEL%!WORKDIR!%RES%"
if not defined EXTRACTDIR set "EXTRACTDIR=!WORKDIR!\game"
call :center "!MTITLE2.%LNG%!%YEL%!EXTRACTDIR!%RES%"
echo.
echo        1) %ESC1%!choice1.%LNG%!%RES%
echo        2) %ESC2%!choice2.%LNG%!%RES%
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
echo        m) %CYA%!choicem.%LNG%!%RES%
echo        n) %CYA%!choicen.%LNG%!%RES%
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

set "def.en=[%YEL%%def%%RES%]: "
set "def.fr=[%YEL%%def%%RES%] : "
set "def.es=[%YEL%%def%%RES%]: "
set "def.it=[%YEL%%def%%RES%]: "
set "def.de=[%YEL%%def%%RES%]: "
set "def.ru=[%YEL%%def%%RES%]: "
set "def.zh=[%YEL%%def%%RES%] : "

:: Reading the selection
echo.
echo.
set "OPTION="
set /p "OPTION=!mquest.%LNG%!!def.%LNG%!"
:: Default to the first OPTION if no input is given
if not defined OPTION set "OPTION=%def%"
set "OPTION=%OPTION: =%"
:: Handle single choices
if "%OPTION%" == "1" (
    call "%SCRIPTDIR%UnRen-legacy.bat" "!WORKDIR!"
    goto exitn
)
if "%OPTION%" == "2" (
    call "%SCRIPTDIR%UnRen-current.bat" "!WORKDIR!"
    goto exitn
)
if /i "%OPTION%" == "a" goto :console
if /i "%OPTION%" == "b" goto :debug
if /i "%OPTION%" == "c" goto :skip
if /i "%OPTION%" == "d" goto :skipall
if /i "%OPTION%" == "e" goto :rollback
if /i "%OPTION%" == "f" goto :quick
if /i "%OPTION%" == "g" goto :qmenu
if /i "%OPTION%" == "h" goto :add_ugu
if /i "%OPTION%" == "i" goto :add_ucd
if /i "%OPTION%" == "j" goto :add_utbox
if /i "%OPTION%" == "k" goto :add_urm
if /i "%OPTION%" == "l" goto :replace_anyname
if /i "%OPTION%" == "m" goto :multiChoice
if /i "%OPTION%" == "n" goto :nasty_sync
if /i "%OPTION%" == "p" goto :add_custom_addon
if /i "%OPTION%" == "r" goto :restore_files
if /i "%OPTION%" == "s" goto :delete_backups
if /i "%OPTION%" == "t" goto :extract_text
if /i "%OPTION%" == "z" goto :remove_username


if "%OPTION%" == "+" goto :add_reg
if "%OPTION%" == "-" goto :remove_reg

if /i "%OPTION%" == "x" goto exitn

echo.
<nul set /p="%RED%!uchoice.%LNG%! %YEL%%OPTION%%RES%"
echo.
timeout /T 2 >nul
goto :menu


:: All your choices in one shot
:multiChoice
if not defined MDEFS (
    set "MDEFS=acefg"
)

set "muquest.en=Your choice (a-l,t,+,- by default [%MDEFS%]):"
set "muquest.fr=Votre choix (a-l,t,+,- par défaut [%MDEFS%]) :"
set "muquest.es=Su elección (a-l,t,+,- por defecto [%MDEFS%]):"
set "muquest.it=La tua scelta (a-l,t,+,- predefinita [%MDEFS%]):"
set "muquest.de=Ihre Auswahl (a-l,t,+,- standardmäßig [%MDEFS%]):"
set "muquest.ru=Ваш выбор (a-l,t,+,- по умолчанию [%MDEFS%]):"
set "muquest.zh=你的选择 (a-l,t,+,-, 默认为 [%MDEFS%]):"

:: Ask user to enter multiple choices (e.g. a b c or abc)
echo.
echo.
set "mchoice="
set /p "mchoice=!muquest.%LNG%! "
if not defined mchoice set "mchoice=%MDEFS%"
set "mchoice=!mchoice: =!"

(
set "MACT.a=console"
set "MACT.b=debug"
set "MACT.c=skip"
set "MACT.d=skipall"
set "MACT.e=rollback"
set "MACT.f=quick"
set "MACT.g=qmenu"
set "MACT.h=add_ugu"
set "MACT.i=add_ucd"
set "MACT.j=add_utbox"
set "MACT.k=add_urm"
set "MACT.l=replace_anyname"
set "MACT.t=extract_text"
set "MACT.+=add_reg"
set "MACT.-=remove_reg"
)

:: Process each character in input, in order (pure batch, zero external spawns)
for /L %%I in (0,1,15) do (
    set "CHAR=!mchoice:~%%I,1!"
    if "!CHAR!" == "" goto :end_check
    set "MLABEL="
    for %%# in (!CHAR!) do set "MLABEL=!MACT.%%#!"
    if not defined MLABEL (
        echo.
        echo %RED%!uchoice.%LNG%! %YEL%!CHAR!%RES%
        timeout /t 2 %DEBUGREDIR%
        echo.
    ) else (
        call :!MLABEL!
    )
)
:end_check

echo.
echo.
pause
goto :menu


