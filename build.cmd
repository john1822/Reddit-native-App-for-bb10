@echo off
rem ==========================================
rem BB10 Reddit Client - Build Script
rem ==========================================

rem Set the QMAKESPEC for the BB10 ARM device build
set "QMAKESPEC=C:\bbndk_api\target_10_3_1_995\qnx6\usr\share\qt4\mkspecs\qnx-armv7le-qcc"

rem Change to the project directory
cd /d "D:\BB10-Reddit-Client"

rem Step 1: Run qmake to generate the Makefile
echo.
echo == Building BB10 Reddit Client ==
echo.
echo Running qmake...
qmake BB10-Reddit-Client.pro

if errorlevel 1 (
    echo.
    echo ERROR: qmake failed!
    echo.
    pause
    exit /b 1
)

echo.
echo qmake completed successfully.

rem Step 2: Run make to compile
echo.
echo Running make...
make

if errorlevel 1 (
    echo.
    echo ERROR: make failed!
    echo.
    pause
    exit /b 1
)

echo.
echo make completed successfully.

rem Step 3: Package into BAR using blackberry-nativepackager
echo.
echo Packaging into BAR...
blackberry-nativepackager -package BB10RedditClient.bar -installId BB10RedditClient -version 1.0.0.0 -storeOption development -cfa BB10Reddit-Client.qpf -f BAR_DESCRIPTOR=bbproject

if errorlevel 1 (
    echo.
    echo ERROR: BAR packaging failed!
    echo.
    pause
    exit /b 1
)

echo.
echo BAR packaging completed successfully.

rem Step 4: Deploy to device
echo.
echo Deploying to device 192.168.31.77...
blackberry-deploy -device 192.168.31.77 -install BB10RedditClient.bar -appid BB10RedditClient -password 123456789 -virtualkeyboard yes -accept-eula

if errorlevel 1 (
    echo.
    echo WARNING: Device deploy failed. The BAR file has been created successfully.
    echo Please install manually if needed.
)

echo.
echo ==========================================
echo BUILD COMPLETE
echo ==========================================
echo.
echo BAR file location: D:\BB10-Reddit-Client\BB10RedditClient.bar
echo.
pause