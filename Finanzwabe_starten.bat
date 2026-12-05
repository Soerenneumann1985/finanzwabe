@echo off
rem Startet Finanzwabe. Beim ersten Mal wird alles Noetige installiert.
rem Vor dem Start wird der neueste Stand von GitHub geholt (git pull).
rem Es wird nie automatisch committet oder gepusht.
cd /d "%~dp0"

rem --- 1. Neuesten Stand holen (Fehler/kein Internet: mit vorhandenem Stand starten) ---
where git >nul 2>nul || goto :nogit
set "GIT_TERMINAL_PROMPT=0"
set "OLDHEAD="
for /f %%h in ('git rev-parse HEAD 2^>nul') do set "OLDHEAD=%%h"
if not defined OLDHEAD goto :aftergit
echo Suche Updates auf GitHub ...
git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=15 pull --ff-only --quiet >nul 2>nul
if errorlevel 1 goto :pullfailed
set "NEWHEAD="
for /f %%h in ('git rev-parse HEAD 2^>nul') do set "NEWHEAD=%%h"
if "%OLDHEAD%"=="%NEWHEAD%" goto :aftergit
echo Update geladen.
rem requirements.txt geaendert? Dann Pakete nachinstallieren.
set "REQCHANGED="
for /f %%f in ('git diff --name-only %OLDHEAD% %NEWHEAD% -- requirements.txt 2^>nul') do set "REQCHANGED=1"
if not defined REQCHANGED goto :aftergit
if not exist ".venv\Scripts\python.exe" goto :aftergit
echo requirements.txt hat sich geaendert: Pakete werden nachinstalliert ...
".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -r requirements.txt
if errorlevel 1 echo Hinweis: Pakete konnten nicht installiert werden. Start mit vorhandenem Stand.
goto :aftergit

:nogit
echo Hinweis: Git wurde nicht gefunden. Start mit vorhandenem Stand.
goto :aftergit

:pullfailed
echo Hinweis: Update von GitHub nicht moeglich (kein Internet oder Pull fehlgeschlagen).
echo          Finanzwabe startet mit dem vorhandenen Stand.

:aftergit
rem --- 2. Erster Start: Python-Umgebung einrichten ---
if not exist ".venv\Scripts\python.exe" (
  echo Erster Start: Python-Umgebung wird eingerichtet ...
  py -3.12 -m venv .venv || python -m venv .venv
  ".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -r requirements.txt
)

rem --- 3. App starten ---
start "" http://localhost:8000
".venv\Scripts\python.exe" serve.py %*
pause
