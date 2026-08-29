@echo off
rem BB10 Reddit Client - Build Script
rem Uses BlackBerry NDK installed at C:\bbndk_api

rem Set up the environment
set QMAKESPEC=C:\bbndk_api\host_10_3_1_12\win32\x86\usr\qt4\mkspecs
set PATH=C:\bbndk_api\host_10_3_1_12\win32\x86\usr\bin;%PATH%

rem Change to project directory
cd /d "D:\BB10-Reddit-Client"

echo.
echo ==========================================
echo Building BB10 Reddit Client
echo ==========================================
echo.

rem Step 1: Run qmake to generate Makefile
echo Running qmake...
qmake -o Makefile BB10-Reddit-Client.pro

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

rem Step 4: Deploy to device (if available)
echo.
echo Deploying to device...
blackberry-deploy -device -install BB10RedditClient.bar -appid BB10RedditClient -virtualkeyboard yes -accept-eula

if errorlevel 1 (
    echo.
    echo WARNING: Device deploy failed (device may not be connected).
    echo The BAR file has been created successfully.
)

echo.
echo ==========================================
echo BUILD COMPLETE
echo ==========================================
echo.
echo BAR file location: D:\BB10-Reddit-Client\BB10RedditClient.bar
echo.
pause