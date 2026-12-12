@echo off
title ISTA+ 一键许可补丁
setlocal
cd /d "%~dp0"
set "PS1=%~dp0ISTA_patch.ps1"
if not exist "%PS1%" goto NOPKG

rem ---- 参数: -y 跳过确认 ; 其它参数视为 ISTA 根目录 ----
set "SILENT="
set "ROOT="
:PARSE
if "%~1"=="" goto PARSED
if /i "%~1"=="-y" (
  set "SILENT=1"
  shift
  goto PARSE
)
if /i "%~1"=="/y" (
  set "SILENT=1"
  shift
  goto PARSE
)
set "ROOT=%~1"
shift
goto PARSE
:PARSED

cls
echo ================================================================
echo    ISTA+ 4.32.x   一键许可补丁 / One-click license patch
echo ================================================================
echo.
echo 【这个补丁会做什么】
echo   1. 修改 ISTA 安装目录内的 .NET 程序集（约 22 个 dll/exe）：
echo      把内置的许可证判定
echo        LicenseStatusChecker.Check
echo        LicenseStatusChecker.IsLicenseValid
echo        LicenseStatusChecker.IsValidToyotaLicense
echo      改成恒返回 VALID，即跳过 hardwareId 硬件指纹、RSA 签名和有效期校验，
echo      让安装包自带的 offline 授权（2050-01-01）生效。
echo   2. 把 RheingoldCoreFramework.dll 里的
echo        VerifyAssemblyHelper.VerifyStrongName
echo      改成恒返回 true，跳过 ISTAGUI.exe 自身的 MD5 防篡改校验。
echo      没有这一步，第 1 步改完 ISTA 会以
echo      "Assembly signature of cannot be verified" 直接退出。
echo   3. 改动前把每个文件原样备份为 同目录 文件名.orig ，
echo      并生成回滚脚本 TesterGUI\bin\Release\restore_ista_original.cmd 。
echo.
echo 【这个补丁不会做什么】
echo   - 不联网、不下载、不写注册表、不碰数据库、不装服务、不留后台进程。
echo   - 不修改 License.xml，保留安装包自带的授权文件。
echo.
echo 【影响与风险，请看清后自己决定是否继续】
echo   - 被改文件的强名称签名会失效、MD5 会变化：本机全信任加载不受影响，
echo     但任何按哈希或签名做完整性校验的工具（含 ISTA 自身的部分自检）
echo     可能报异常；出现「文件损坏」类提示时用回滚脚本恢复即可。
echo   - 只解锁许可证判定，不改产品功能；诊断、编程、刷写等操作的实际风险
echo     仍由操作者承担。
echo   - 重新解压安装包或升级 ISTA 会覆盖补丁，需要重新运行本脚本。
echo   - 回滚：运行 TesterGUI\bin\Release\restore_ista_original.cmd ，
echo     或删掉补丁文件后把同目录的 .orig 覆盖回去。
echo.
echo 【运行前提】
echo   - 已解压 ISTA，能看到 TesterGUI\bin\Release\ISTAGUI.exe 。
echo   - 关闭所有 ISTA 窗口（脚本也会尝试自动结束 ISTAGUI / IstaServicesHost）。
echo   - 若提示拒绝访问，请右键本文件选「以管理员身份运行」。
echo.
echo 【用法】
echo   双击本文件                = 提示确认后执行
echo   本文件 -y                 = 跳过确认直接执行
echo   本文件 "D:\ISTA\Rheingold" = 手动指定 ISTA 根目录
echo.

set ARGS=-NoticeShown
if defined SILENT set ARGS=-SkipConfirm -NoticeShown
if defined ROOT set ARGS=%ARGS% -IstaRoot "%ROOT%"

echo 正在运行补丁引擎，请稍等（首次约 1-3 分钟）...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" %ARGS%
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="0" echo === 补丁流程结束 ===
if not "%RC%"=="0" echo === 补丁流程结束，返回码 %RC% ，请看上面输出 ===
echo.
pause
exit /b %RC%

:NOPKG
echo [错误] 找不到 ISTA_patch.ps1 。
echo         请把补丁包里的两个文件放在同一个文件夹里再运行本文件。
echo.
pause
exit /b 1
