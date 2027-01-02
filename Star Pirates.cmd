@echo off
setlocal
for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*") do for %%F in ("%%D\Godot*win64.exe") do set "GODOT=%%F"
if not defined GODOT (echo Godot wurde nicht gefunden. & pause & exit /b 1)
start "" "%GODOT%" --path "%~dp0." %*
