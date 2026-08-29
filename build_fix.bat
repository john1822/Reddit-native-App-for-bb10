@echo off
setlocal
set QMAKESPEC=C:\bbndk_api\target_10_3_1_995\qnx6\usr\share\qt4\mkspecs\qnx-armv7le-qcc
cd /d "D:\BB10-Reddit-Client"
C:\bbndk_api\host_10_3_1_12\win32\x86\usr\bin\qmake.exe BB10-Reddit-Client.pro
if errorlevel 1 (
    echo QMAKE FAILED
    exit /b 1
)
C:\bbndk_api\host_10_3_1_12\win32\x86\usr\bin\make -f Makefile 2>&1
exit /b %errorlevel%