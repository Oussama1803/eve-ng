@ECHO OFF
REM wireshark_wrapper.bat, version cle SSH (lab EVE-NG).
REM Plus de mot de passe root en clair : connexion avec la cle %USERPROFILE%\.ssh\eve-ng-lab.
REM L'original (sans son mot de passe) est garde dans wireshark_wrapper.bat.orig.

SET USERNAME=root
SET KEY=%USERPROFILE%\.ssh\eve-ng-lab

REM %1 vaut capture://IP/interface, envoye par l'interface web d'EVE-NG.
SET S=%1
SET S=%S:capture://=%
FOR /f "tokens=1,2 delims=/ " %%a IN ("%S%") DO SET HOST=%%a&SET INT=%%b

REM Sur pnet0 (le reseau de gestion), on exclut SSH pour ne pas capturer la capture elle-meme.
SET FILTER=
IF "%INT%" == "pnet0" SET FILTER= not port 22

ECHO Connexion a %USERNAME%@%HOST%, interface %INT%...

"%SystemRoot%\System32\OpenSSH\ssh.exe" -i "%KEY%" -o BatchMode=yes -o IdentitiesOnly=yes %USERNAME%@%HOST% "tcpdump -U -i %INT% -s 0 -w -%FILTER%" | "C:\Program Files\Wireshark\Wireshark.exe" -k -i -
