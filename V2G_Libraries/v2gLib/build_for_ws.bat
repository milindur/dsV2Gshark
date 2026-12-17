:: Script to build v2gLib. Takes the path to installed Wireshark as parameter
:: Will create a new v2gLib for each Lua version found in the given directory
:: You may run this script multiple times with different arguments to support more Wireshark versions
:: Should be run in MinGW Bash (e.g. git-bash)

@echo off
setlocal enabledelayedexpansion

if "%~1"=="" (
    echo Please provide the path to your Wireshark installation
    exit /b 1
)

if not exist "%~1" (
    echo The directory "%~1" does not exist.
    exit /b 1
)

set "dir=%~1"
set "built="

:: Loop over all Lua binaries
for /f "delims=" %%F in ('dir /b /a-d "%dir%\lua*.dll" 2^>nul') do (
    set "filename=%%F"
    if /I "%%F"=="lua.dll" (
        set "cleanversion=55"
        set "headers=52"
    ) else (
        set "version=!filename:~3,-4!"
        set "cleanversion=!version:.=!"
        set "headers=!cleanversion!"
    )

    echo Detected Lua !cleanversion! in %dir%

    :: create v2gLib for detected Lua version
    set LFLAGS_WIRESHARK_DIR=-L"%dir%"
    set IFLAGS_LUA=-I"../Third_Party/lua/lua-!headers!/include"
    set BINARY_OUT_NAME=v2gLib_!cleanversion!.dll
    set LFLAGS_LUA=-l%%~nF

    make clean-obj all

    if errorlevel 1 (
        echo failed to build v2gLib for !cleanversion!!
        exit /B 1
    ) else (
        set "built=1"
        echo successfully built v2gLib for Lua !cleanversion!!
    )
)

if not defined built (
    echo No Lua DLL found in "%dir%"
    exit /b 1
)
echo Lua libs built successfully!
endlocal
