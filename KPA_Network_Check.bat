@echo off
title KPA Bridge - amplifier connection check
cd /d "%~dp0"
set "PYC=py -3"
where py >nul 2>nul || set "PYC=python"
echo.
echo  KPA Bridge - AMPLIFIER CONNECTION CHECK
echo  It finds out why the amplifier does not answer (wrong address, firewall,
echo  router, Wi-Fi, another program). It changes nothing and takes about 30 seconds.
echo.
echo  If you know the amplifier's address (amp front panel: NET menu) type it and press Enter.
echo  If not, just press Enter: the check uses the saved address or searches the network.
set "AMPIP="
set /p "AMPIP= Amplifier address: "
echo.
%PYC% kpa_bridge.py --diagnose %AMPIP%
echo.
echo  The report is also in kpa_connection_check.txt in this folder. It opens now.
start "" notepad "%~dp0kpa_connection_check.txt"
timeout /t 5 >nul
