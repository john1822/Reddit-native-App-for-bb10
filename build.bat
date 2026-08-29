@echo off
set QNX_HOST=C:\bbndk_api\host_10_3_1_12\win32\x86
set QNX_TARGET=C:\bbndk_api\target_10_3_1_995\qnx6
set PATH=%QNX_HOST%\usr\bin;%QNX_HOST%\bin;%PATH%
set QMAKESPEC=%QNX_TARGET%\usr\share\qt4\mkspecs\blackberry-armv7le-qcc

cd /d "D:\BB10-Reddit-Client"

echo ==========================================
echo Building BB10 Reddit Client
echo ==========================================

qmake.exe -spec "%QMAKESPEC%" -o Makefile BB10-Reddit-Client.pro
if errorlevel 1 goto error

make
if errorlevel 1 goto error

echo.
echo Packaging BAR...
call blackberry-nativepackager.bat -package BB10RedditClient.bar -devMode bar-descriptor.xml
if errorlevel 1 goto error

echo.
echo Deploying to device (192.168.31.77)...
call blackberry-deploy.bat -installApp -launchApp -device 192.168.31.77 -password 123456789 -package BB10RedditClient.bar

echo.
echo Done!
exit /b 0

:error
echo.
echo [ERROR] Build/Deploy step failed!
exit /b 1