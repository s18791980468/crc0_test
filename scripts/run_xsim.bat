@echo off
setlocal
set ROOT=%~dp0..
set SIMDIR=%ROOT%\sim

if not exist "%SIMDIR%" mkdir "%SIMDIR%"

cd /d "%SIMDIR%" || exit /b 1

if exist xvlog.log del xvlog.log
if exist xelab.log del xelab.log
if exist xsim.log del xsim.log

echo [1/3] xvlog compile ...
call xvlog -log xvlog.log "%ROOT%\rtl\crc8.v" "%ROOT%\rtl\crc16.v" "%ROOT%\rtl\crc32.v" "%ROOT%\tb\tb_crc.v" || exit /b 1

echo [2/3] xelab elaborate ...
call xelab -log xelab.log tb_crc -s tb_crc_sim || exit /b 1

echo [3/3] xsim run ...
call xsim tb_crc_sim -log xsim.log -runall || exit /b 1

echo.
echo Simulation log: %SIMDIR%\xsim.log
exit /b 0