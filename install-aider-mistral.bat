@echo off
rem ============================================================
rem  install-aider-mistral.bat
rem  Patches Aider 0.12.0 (Python 3.8 site-packages) for Mistral.
rem  Backs up original files to backup-original-aider\ before copy.
rem  Usage: run this .bat from the folder containing this repo files.
rem ============================================================
setlocal enabledelayedexpansion

set PYEXE=E:\Program Files\Python38\python.exe
if not exist "%PYEXE%" set PYEXE=python.exe

echo [1/4] Locating the installed aider package...
"%PYEXE%" -c "import aider,os;print(os.path.dirname(aider.__file__))" > "%TEMP%\aiderdir.txt" 2>nul
if errorlevel 1 (
    echo ERROR: aider not found for this Python. Install it first:
    echo    "%PYEXE%" -m pip install aider-chat==0.12.0
    goto :fail
)
set /p AIDER_DIR=<"%TEMP%\aiderdir.txt"
echo Found: %AIDER_DIR%

if not exist "%AIDER_DIR%" (
    echo ERROR: folder not found: %AIDER_DIR%
    goto :fail
)

set SRC=%~dp0aider

echo [2/4] Checking patch files are present...
if not exist "%SRC%\models.py"            (echo ERROR: missing %SRC%\models.py & goto :fail)
if not exist "%SRC%\commands.py"          (echo ERROR: missing %SRC%\commands.py & goto :fail)
if not exist "%SRC%\coders\base_coder.py" (echo ERROR: missing %SRC%\coders\base_coder.py & goto :fail)

set BAK=%~dp0backup-original-aider
echo [3/4] Backing up your original files to %BAK% ...
if not exist "%BAK%"            mkdir "%BAK%"
if not exist "%BAK%\coders"     mkdir "%BAK%\coders"
if exist "%AIDER_DIR%\models.py"            copy /y "%AIDER_DIR%\models.py"            "%BAK%\models.py" >nul
if exist "%AIDER_DIR%\commands.py"          copy /y "%AIDER_DIR%\commands.py"          "%BAK%\commands.py" >nul
if exist "%AIDER_DIR%\coders\base_coder.py" copy /y "%AIDER_DIR%\coders\base_coder.py" "%BAK%\coders\base_coder.py" >nul

echo [4/4] Copying patched files...
copy /y "%SRC%\models.py"            "%AIDER_DIR%\models.py" >nul
if errorlevel 1 goto :fail
copy /y "%SRC%\commands.py"          "%AIDER_DIR%\commands.py" >nul
if errorlevel 1 goto :fail
copy /y "%SRC%\coders\base_coder.py" "%AIDER_DIR%\coders\base_coder.py" >nul
if errorlevel 1 goto :fail

echo.
echo DONE. Aider is now patched for Mistral.
echo Test with:  aider --model mistral-large-latest --no-git
echo To revert:  copy the files from backup-original-aider\ back into %AIDER_DIR%
pause
exit /b 0

:fail
echo.
echo INSTALLATION ABORTED.
pause
exit /b 1
