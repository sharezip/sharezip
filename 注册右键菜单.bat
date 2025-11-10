@echo off
setlocal enabledelayedexpansion
:menu
echo Share-Zip 右键菜单管理工具
echo =============================
echo 1. 安装右键菜单
echo 2. 卸载右键菜单
echo 3. 退出
echo.
choice /c 123 /m "请选择操作"
if errorlevel 3 goto end
if errorlevel 2 goto uninstall
if errorlevel 1 goto install
goto menu

:install
echo.
echo 正在安装Share-Zip右键菜单...
echo.

REM 检查是否以管理员权限运行
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 错误: 此脚本需要以管理员权限运行。
    echo 请右键点击此批处理文件，选择"以管理员身份运行"。
    echo.
    pause
    exit /b
)

REM 获取当前目录
set "CURRENT_DIR=%~dp0"
set "EXE_PATH=%CURRENT_DIR%dist\share_zip.exe"

REM 如果exe文件不存在，尝试在当前目录查找
if not exist "%EXE_PATH%" (
    set "EXE_PATH=%CURRENT_DIR%share_zip.exe"
)

REM 再次检查exe文件是否存在
if not exist "%EXE_PATH%" (
    echo 未找到share_zip.exe文件，请确保程序已正确打包
    pause
    exit /b
)

REM 需要添加右键菜单的文件类型
set "FILE_TYPES=.zip .7z .rar .tar .gz .bz2 .xz .lz .lzma"

echo 正在添加右键菜单...

for %%T in (%FILE_TYPES%) do (
    echo 处理文件类型: %%T
    
    REM 获取文件类型名称
    set "FILE_TYPE_NAME="
    for /f "tokens=2*" %%A in ('reg query "HKEY_CLASSES_ROOT\%%T" /ve 2^>nul') do set "FILE_TYPE_NAME=%%B"
    
    REM 如果文件类型不存在，创建一个新的
    if "!FILE_TYPE_NAME!"=="" (
        set "FILE_TYPE_NAME=%%Tfile"
        reg add "HKEY_CLASSES_ROOT\%%T" /ve /d "!FILE_TYPE_NAME!" /f >nul
    )
    
    REM 创建"Share-Zip解压到当前位置"菜单项
    reg add "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-here" /ve /d "Share-Zip解压到当前位置" /f >nul
    reg add "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-here" /v "Icon" /d "%EXE_PATH%" /f >nul
    reg add "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-here\command" /ve /d "\"%EXE_PATH%\" -f\"%%1\"" /f >nul
    
    REM 创建"Share-Zip解压到指定位置"菜单项
    reg add "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-to" /ve /d "Share-Zip解压到指定位置" /f >nul
    reg add "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-to" /v "Icon" /d "%EXE_PATH%" /f >nul
    reg add "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-to\command" /ve /d "\"%EXE_PATH%\" -f\"%%1\" -o" /f >nul
)

echo.
echo 右键菜单安装完成。
echo.
echo 提示：如果右键菜单没有立即显示，可以运行 refresh_explorer.bat 刷新资源管理器。
echo.
goto menu

:uninstall
echo.
echo 正在卸载Share-Zip右键菜单...
echo.

REM 检查是否以管理员权限运行
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 错误: 此脚本需要以管理员权限运行。
    echo 请右键点击此批处理文件，选择"以管理员身份运行"。
    echo.
    pause
    exit /b
)

REM 需要移除右键菜单的文件类型
set "FILE_TYPES=.zip .7z .rar .tar .gz .bz2 .xz .lz .lzma"

echo 正在移除右键菜单...

for %%T in (%FILE_TYPES%) do (
    echo 处理文件类型: %%T
    
    REM 获取文件类型名称
    set "FILE_TYPE_NAME="
    for /f "tokens=2*" %%A in ('reg query "HKEY_CLASSES_ROOT\%%T" /ve 2^>nul') do set "FILE_TYPE_NAME=%%B"
    
    REM 如果文件类型存在，删除share-zip菜单项
    if not "!FILE_TYPE_NAME!"=="" (
        reg delete "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-here" /f >nul 2>&1
        reg delete "HKEY_CLASSES_ROOT\!FILE_TYPE_NAME!\shell\share-zip-extract-to" /f >nul 2>&1
    )
)

echo.
echo 右键菜单卸载完成。
echo.
REM 删除SubCommands相关的注册表项
reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\CommandStore\Commands\sharezip.extract.here" /f >nul 2>&1
reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\CommandStore\Commands\sharezip.extract.to" /f >nul 2>&1
echo.
echo 已清理SubCommands相关项。
echo.
goto menu

:end
pause
