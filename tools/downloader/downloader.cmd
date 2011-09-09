@echo off
setlocal enableextensions
:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Title:           WPKG download helper
:: Author:          Rainer Meier <r.meier@wpkg.org>
:: Version:         1.0
:: Description:
:: Please see included README.TXT.
::
:: Usage:
:: downloader.cmd <download-url> <target> [MD5] [SHA1]
::
:: Examples:
:: Download file with MD5 and SHA1 verification.
:: downloader.cmd "http://host/file.exe" "%TEMP%\file.exe" "0123456789abcdef0123456789abcdef" "0123456789abcdef0123456789abcdef01234567"
:: Download file with MD5 verfication only.
:: downloader.cmd "http://host/file.exe" "%TEMP%\file.exe" "0123456789abcdef0123456789abcdef"
:: Download file with SHA1 verification only
:: downloader.cmd "http://host/file.exe" "%TEMP%\file.exe" "" "0123456789abcdef0123456789abcdef01234567"
::
:: Exit codes:
::  0   All OK. File downloaded and verified successfully.
::  1   Error during file download.
::  2   MD5 verfication failed.
::  3   SHA1 verification failed.
:: 98   Incomplete command-line parameters.
:: 99   Pre-condition not met (for example required tool missing).
:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::



:: Set location where to find required tools.
set TOOLS_PATH=%~dp0

: Additional options to pass to the downloader application (wget).
:: e.g.
:: set DOWNLOADER_OPTIONS=--user=username --password=password
set DOWNLOADER_OPTIONS=

:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: No need to change anything below this line
:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

:: Enable debugging
:: Note: This should not be enabled in productive environment as WSH has some
:: issues dealing with commands printing output on console.
:: See <http://wpkg.org/FAQ#My_install_command_just_stalls_and_never_finishes>
set DEBUG_FLAG=0

:: Path to downloader tool (wget).
set DOWNLOADER_TOOL=%TOOLS_PATH%wget.exe

:: Default options passed to downloader.
set DOWNLOADER_DEFAULT_OPTIONS=-q -N
if %DEBUG_FLAG% NEQ 0 set DOWNLOADER_DEFAULT_OPTIONS=-nv -N

:: Set path to MD5 checksumming tool.
set MD5_TOOL=%TOOLS_PATH%md5sum.exe

:: Set path to SHA1 checksumming tool.
set SHA1_TOOL=%TOOLS_PATH%sha1sum.exe

:: Get URL.
set DOWNLOAD_URL=%~1

:: Get target file path.
set TARGET_FILE_PATH=%~dp2

:: Get target file name.
set TARGET_FILE_NAME=%~nx2

:: Get MD5 sum.
set MD5SUM=%~3

:: Get SHA1 sum.
set SHA1SUM=%~4

:: Set exit code.
set EXIT_CODE=0

:: Debug path components read.
if %DEBUG_FLAG% NEQ 0 echo Path: %TARGET_FILE_PATH% - %TARGET_FILE_NAME%

:: Check if everything is ready to start.
if not exist "%DOWNLOADER_TOOL%" (
	echo Error: Unable to locate downloader tool: %DOWNLOADER_TOOL%
	exit /b 99
)
if not exist "%MD5_TOOL%" (
	echo Error: Unable to locate MD5 checksum tool: %MD5_TOOL%
	exit /b 99
)
if not exist "%SHA1_TOOL%" (
	echo Error: Unable to locate SHA1 checksum tool: %SHA1_TOOL%
	exit /b 99
)
:: Check required command line parameters.

:: Check download URL.
if "%DOWNLOAD_URL%" == "" (
	call :usage
	set EXIT_CODE=98
	goto end
)

:: Check file path.
if "%TARGET_FILE_PATH%" == "%~dp0" (
	echo Error: Invalid download target specified!
	call :usage
	set EXIT_CODE=98
	goto end
)
if "%TARGET_FILE_PATH%" == "" (
	echo Error: No download target specified!
	call :usage
	set EXIT_CODE=98
	goto end
)

if "%TARGET_FILE_NAME%" == "" (
	echo Warning: No target file name specified. No checksum verficiation will be done!"
)

goto runDownload

:: Print usage information.
:usage
echo.
echo Usage:
echo.
echo %~nx0 ^<download-url^> ^<target^> [MD5] [SHA1]
echo.
echo While:
echo   ^<download-url^>  URL to file which should be downloaded
echo                     eg. "http://host/installer.exe"
echo   ^<target^>        Target path where the file shall be stored.
echo                     eg. "%%TEMP%%\folder\setup.exe"
echo   [MD5]             Expected MD5 checksum of file.
echo                     eg. "0123456789abcdef0123456789abcdef"
echo   [SHA1]            Expected SHA1 checksum of file.
echo                     eg. "0123456789abcdef0123456789abcdef01234567"
echo.
echo Examples:
echo Download file with MD5 and SHA1 verification.
echo downloader.cmd "http://host/file.exe" "%%TEMP%%\file.exe" "0123456789abcdef0123456789abcdef" "0123456789abcdef0123456789abcdef01234567"
echo.
echo Download file with MD5 verfication only.
echo downloader.cmd "http://host/file.exe" "%%TEMP%%\file.exe" "0123456789abcdef0123456789abcdef"
echo.
echo Download file with SHA1 verification only
echo downloader.cmd "http://host/file.exe" "%%TEMP%%\file.exe" "" "0123456789abcdef0123456789abcdef01234567"
goto :eof


:runDownload

:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Everything ready to start.

:: Assure target path to exist
set FOLDER_CREATED=0
if not exist "%TARGET_FILE_PATH%" (
	set FOLDER_CREATED=1
	mkdir "%TARGET_FILE_PATH%"
)

:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Download file.
:: Check whether there is a filename specified
if not "%TARGET_FILE_NAME%" == "" (
	if exist "%TARGET_FILE_PATH%%TARGET_FILE_NAME%" del /F /Q "%TARGET_FILE_PATH%%TARGET_FILE_NAME%"
	set DOWNLOADER_DEFAULT_OPTIONS=%DOWNLOADER_DEFAULT_OPTIONS% -O "%TARGET_FILE_PATH%%TARGET_FILE_NAME%"
)
set DOWNLOADER_DEFAULT_OPTIONS=%DOWNLOADER_DEFAULT_OPTIONS% --directory-prefix="%TARGET_FILE_PATH%\."

if %DEBUG_FLAG% NEQ 0 echo Starting download from %DOWNLOAD_URL%.
"%DOWNLOADER_TOOL%" %DOWNLOADER_DEFAULT_OPTIONS% %DOWNLOADER_OPTIONS% "%DOWNLOAD_URL%"
if %ERRORLEVEL% NEQ 0 (
	echo Error downloading %DOWNLOAD_URL%. Exit code %ERRORLEVEL%.
	set EXIT_CODE=1
	goto end
)
if %DEBUG_FLAG% NEQ 0 echo Download successfully finished.

:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Verify MD5 sum (if requested)
if "%MD5SUM%" == "" goto skipMD5
:: If no filename was specified we don't know how the downloaded file is named.
if "%TARGET_FILE_NAME%" == "" goto skipMD5
if not exist "%TARGET_FILE_PATH%%TARGET_FILE_NAME%" (
	echo Error: Downloaded file "%TARGET_FILE_PATH%%TARGET_FILE_NAME%" does not exist!
	set EXIT_CODE=1
	goto end
)

:: Get MD5 sum.
:: Need to change to target path as md5sum seems to have issues with paths
:: containing spaces.
pushd "%TARGET_FILE_PATH%"
"%MD5_TOOL%" "%TARGET_FILE_NAME%" | findstr /B /L /I "%MD5SUM%" >NUL
set MD5_VERIFICATION=%ERRORLEVEL%
popd
if %MD5_VERIFICATION% NEQ 0 (
	set EXIT_CODE=2
	echo Error: MD5 verification failed!
	if %FOLDER_CREATED% NEQ 0 (
		rd /s /q "%TARGET_FILE_PATH%"
	) else (
		del /F /Q "%TARGET_FILE_PATH%%TARGET_FILE_NAME%"
	)
	goto end
)
if %DEBUG_FLAG% NEQ 0 echo MD5 verfication successfully finished.
:skipMD5

:: :::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Verify SHA1 sum (if requested)
if "%SHA1SUM%" == "" goto skipSHA1
:: If no filename was specified we don't know how the downloaded file is named.
if "%TARGET_FILE_NAME%" == "" goto skipSHA1
if not exist "%TARGET_FILE_PATH%%TARGET_FILE_NAME%" (
	echo Error: Downloaded file "%TARGET_FILE_PATH%%TARGET_FILE_NAME%" does not exist!
	set EXIT_CODE=1
	goto end
)

:: Get SHA1 sum.
:: Need to change to target path as md5sum seems to have issues with paths
:: containing spaces.
:: pushd "%TARGET_FILE_PATH%"
"%SHA1_TOOL%" "%TARGET_FILE_PATH%%TARGET_FILE_NAME%" | findstr /B /L /I "%SHA1SUM%" >NUL
set SHA1_VERIFICATION=%ERRORLEVEL%
if %SHA1_VERIFICATION% NEQ 0 (
	set EXIT_CODE=3
	echo Error: SHA1 verification failed!
	if %FOLDER_CREATED% NEQ 0 (
		rd /s /q "%TARGET_FILE_PATH%"
	) else (
		del /F /Q "%TARGET_FILE_PATH%%TARGET_FILE_NAME%"
	)
	goto end
)
if %DEBUG_FLAG% NEQ 0 echo SHA1 verfication successfully finished.
:: popd
:skipSHA1

:end
exit /b %EXIT_CODE%
