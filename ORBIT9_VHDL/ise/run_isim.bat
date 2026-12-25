@echo off
rem Command-line ISim run (Xilinx ISE 14.7). Open an "ISE Design Suite Command Prompt" first,
rem or call settings64.bat / settings32.bat from the ISE install folder.
cd /d "%~dp0"
fuse work.tb_orbit9 -prj orbit9_sim.prj -o tb_orbit9_isim.exe
if errorlevel 1 exit /b 1
tb_orbit9_isim.exe -tclbatch isim_run.tcl
