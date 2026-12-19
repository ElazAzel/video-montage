@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "client=%~1"
if not defined client set "client=setup"
set "release=v0.8.1"
set "root=%USERPROFILE%\.video-montage"
set "dir=%root%\%release%-x64"
set "base=https://github.com/eugeneware/ffmpeg-static/releases/download/b6.1.1"
if exist "%dir%\run.cjs" goto setup
set "stage=%root%\.install-%RANDOM%-%RANDOM%"
mkdir "%stage%\app" || exit /b 1
call :fetch "https://github.com/ElazAzel/video-montage/releases/download/%release%/video-montage-windows-x64.zip" "%stage%\package.zip" "26c0fb51adbd6a573ced09bc8014dea8dc4bdf219445392618a9852d95ac22dd" || exit /b 1
tar.exe -xf "%stage%\package.zip" -C "%stage%\app" || exit /b 1
move "%stage%\app" "%dir%" >nul || exit /b 1
del "%stage%\package.zip"
rmdir "%stage%"
:setup
pushd "%dir%" || exit /b 1
node.exe run.cjs setup >setup.log 2>&1
if not errorlevel 1 goto registered
findstr /L /C:"Install FFmpeg with libass" setup.log >nul
if errorlevel 1 goto failed
echo Downloading portable FFmpeg and FFprobe...
if not exist media-tools mkdir media-tools
call :fetch "%base%/ffmpeg-win32-x64" "media-tools\ffmpeg.exe" "04e1307997530f9cf2fe35cba2ca7e8875ca91da02f89d6c7243df819c94ad00" || goto failed
call :fetch "%base%/ffprobe-win32-x64" "media-tools\ffprobe.exe" "3a7e2dc003dc2cd1472827e4c7c4f056ae1ae0ae7c5bbc580c99b49827351ba4" || goto failed
node.exe run.cjs setup >setup.log 2>&1 || goto failed
:registered
type setup.log
echo Installed in "%dir%"
if /i "%~2"=="studio" (
  .\node.exe run.cjs studio-setup
  if errorlevel 1 goto failed
)
if /i not "%client%"=="setup" .\node.exe run.cjs connect "%client%"
set "rc=%errorlevel%"
popd
exit /b %rc%
:failed
type setup.log
popd
exit /b 1
:fetch
set "VM_OUT=%~2"
set "VM_SHA=%~3"
curl.exe --proto "=https" --proto-redir "=https" --retry 3 -fsSL "%~1" -o "%VM_OUT%.part" || exit /b 1
powershell.exe -NoProfile -NonInteractive -Command "if ((Get-FileHash -LiteralPath ($env:VM_OUT+'.part') -Algorithm SHA256).Hash -ne $env:VM_SHA) { throw 'Invalid SHA256' }" || exit /b 1
move /Y "%VM_OUT%.part" "%VM_OUT%" >nul || exit /b 1
exit /b 0
